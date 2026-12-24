// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacemanager/xmlnamespacemanager-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table LT Y71 Blob Row where an OutStream is written
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlNamespaceManager.LookupPrefix, PushScope, PopScope and RemoveNamespace; a manager or a name table kept in a List or a Dictionary (the last four
//   tests, written against a local BC 28.5.54976.60484)
// BC versions: 29 (27 and 28 by CI)

codeunit 71830 "LT P104 NsManager"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryLookup(var Mgr: XmlNamespaceManager; Uri: Text; var Found: Boolean; var Result: Text)
    begin
        Found := Mgr.LookupPrefix(Uri, Result);
    end;

    local procedure Lk(var Observer: Codeunit "Probe Observer"; var Mgr: XmlNamespaceManager; Name: Text; Uri: Text)
    var
        Found: Boolean;
        R: Text;
    begin
        R := 'unset';
        if TryLookup(Mgr, Uri, Found, R) then
            Observer.Observe(Name, Format(Found) + ':[' + R + ']')
        else
            Observer.ObserveError(Name);
    end;

    local procedure Has(var Observer: Codeunit "Probe Observer"; var Mgr: XmlNamespaceManager; Name: Text; Prefix: Text)
    var
        Uri: Text;
        Found: Boolean;
    begin
        Found := Mgr.LookupNamespace(Prefix, Uri);
        Observer.Observe(Name, Format(Mgr.HasNamespace(Prefix)) + ':' + Format(Found) + ':[' + Uri + ']');
    end;

    [TryFunction]
    local procedure TryPop(var Mgr: XmlNamespaceManager)
    begin
        Mgr.PopScope();
    end;

    [TryFunction]
    local procedure TryRemove(var Mgr: XmlNamespaceManager; Prefix: Text; Uri: Text)
    begin
        Mgr.RemoveNamespace(Prefix, Uri);
    end;

    [Test]
    procedure P104_LookupPrefix()
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
    begin
        Lk(Observer, Mgr, 'empty_manager', 'urn:p');
        Mgr.AddNamespace('p', 'urn:p');
        Lk(Observer, Mgr, 'found', 'urn:p');
        Lk(Observer, Mgr, 'missing', 'urn:zz');
        Lk(Observer, Mgr, 'empty_uri', '');
        Lk(Observer, Mgr, 'case_differs', 'URN:P');
        Lk(Observer, Mgr, 'xml_uri', 'http://www.w3.org/XML/1998/namespace');
        Lk(Observer, Mgr, 'xmlns_uri', 'http://www.w3.org/2000/xmlns/');
        Mgr.AddNamespace('q', 'urn:p');
        Lk(Observer, Mgr, 'two_prefixes_same_uri', 'urn:p');
        Mgr.AddNamespace('', 'urn:default');
        Lk(Observer, Mgr, 'default_prefix', 'urn:default');
        Mgr.AddNamespace('r', '');
        Lk(Observer, Mgr, 'empty_uri_added', '');
        Mgr.AddNamespace('p', 'urn:other');
        Lk(Observer, Mgr, 'redefined_old', 'urn:p');
        Lk(Observer, Mgr, 'redefined_new', 'urn:other');
        Observer.Expect('empty_manager', 'No:[unset]');
        Observer.Expect('found', 'Yes:[p]');
        Observer.Expect('missing', 'No:[unset]');
        Observer.Expect('empty_uri', 'Yes:[]');
        Observer.Expect('case_differs', 'No:[unset]');
        Observer.Expect('xml_uri', 'Yes:[xml]');
        Observer.Expect('xmlns_uri', 'Yes:[xmlns]');
        Observer.Expect('two_prefixes_same_uri', 'Yes:[q]');
        Observer.Expect('default_prefix', 'Yes:[]');
        Observer.Expect('empty_uri_added', 'Yes:[r]');
        Observer.Expect('redefined_old', 'Yes:[q]');
        Observer.Expect('redefined_new', 'Yes:[p]');
        Observer.Verify();
    end;

    [Test]
    procedure P104_PushScope_PopScope()
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
    begin
        Mgr.AddNamespace('p', 'urn:outer');
        Mgr.PushScope();
        Has(Observer, Mgr, 'inner_sees_outer', 'p');
        Mgr.AddNamespace('q', 'urn:inner');
        Has(Observer, Mgr, 'inner_q', 'q');
        Mgr.AddNamespace('p', 'urn:shadow');
        Has(Observer, Mgr, 'inner_p_shadow', 'p');
        Lk(Observer, Mgr, 'inner_lookup_outer_uri', 'urn:outer');
        Lk(Observer, Mgr, 'inner_lookup_shadow_uri', 'urn:shadow');
        Mgr.PopScope();
        Has(Observer, Mgr, 'popped_q', 'q');
        Has(Observer, Mgr, 'popped_p', 'p');
        Lk(Observer, Mgr, 'popped_lookup_inner', 'urn:inner');
        Lk(Observer, Mgr, 'popped_lookup_outer', 'urn:outer');
        Observer.Expect('inner_sees_outer', 'No:Yes:[urn:outer]');
        Observer.Expect('inner_q', 'Yes:Yes:[urn:inner]');
        Observer.Expect('inner_p_shadow', 'Yes:Yes:[urn:shadow]');
        Observer.Expect('inner_lookup_outer_uri', 'No:[unset]');
        Observer.Expect('inner_lookup_shadow_uri', 'Yes:[p]');
        Observer.Expect('popped_q', 'No:No:[]');
        Observer.Expect('popped_p', 'Yes:Yes:[urn:outer]');
        Observer.Expect('popped_lookup_inner', 'No:[unset]');
        Observer.Expect('popped_lookup_outer', 'Yes:[p]');
        Observer.Verify();
    end;

    [Test]
    procedure P104_Scopes_Nested()
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
    begin
        Mgr.PushScope();
        Mgr.AddNamespace('a', 'urn:1');
        Mgr.PushScope();
        Mgr.AddNamespace('b', 'urn:2');
        Mgr.PushScope();
        Mgr.AddNamespace('c', 'urn:3');
        Has(Observer, Mgr, 'level3_a', 'a');
        Has(Observer, Mgr, 'level3_b', 'b');
        Has(Observer, Mgr, 'level3_c', 'c');
        Mgr.PopScope();
        Has(Observer, Mgr, 'level2_b', 'b');
        Has(Observer, Mgr, 'level2_c', 'c');
        Mgr.PopScope();
        Has(Observer, Mgr, 'level1_a', 'a');
        Has(Observer, Mgr, 'level1_b', 'b');
        Mgr.PopScope();
        Has(Observer, Mgr, 'level0_a', 'a');
        Observer.Expect('level3_a', 'No:Yes:[urn:1]');
        Observer.Expect('level3_b', 'No:Yes:[urn:2]');
        Observer.Expect('level3_c', 'Yes:Yes:[urn:3]');
        Observer.Expect('level2_b', 'Yes:Yes:[urn:2]');
        Observer.Expect('level2_c', 'No:No:[]');
        Observer.Expect('level1_a', 'Yes:Yes:[urn:1]');
        Observer.Expect('level1_b', 'No:No:[]');
        Observer.Expect('level0_a', 'No:No:[]');
        Observer.Verify();
    end;

    [Test]
    procedure P104_PopScope_Unbalanced()
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
    begin
        if TryPop(Mgr) then
            Observer.Observe('pop_fresh', 'ok')
        else
            Observer.ObserveError('pop_fresh');
        Mgr.AddNamespace('p', 'urn:p');
        if TryPop(Mgr) then
            Observer.Observe('pop_without_push', 'ok')
        else
            Observer.ObserveError('pop_without_push');
        Has(Observer, Mgr, 'p_after_unbalanced_pop', 'p');
        Mgr.PushScope();
        Mgr.PopScope();
        if TryPop(Mgr) then
            Observer.Observe('pop_second', 'ok')
        else
            Observer.ObserveError('pop_second');
        Mgr.PushScope();
        Mgr.PushScope();
        Mgr.PopScope();
        Mgr.PopScope();
        Has(Observer, Mgr, 'balanced_p', 'p');
        Observer.Expect('pop_fresh', 'ok');
        Observer.Expect('pop_without_push', 'ok');
        Observer.Expect('p_after_unbalanced_pop', 'Yes:Yes:[urn:p]');
        Observer.Expect('pop_second', 'ok');
        Observer.Expect('balanced_p', 'Yes:Yes:[urn:p]');
        Observer.Verify();
    end;

    [Test]
    procedure P104_Scope_With_XPath()
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
        Doc: XmlDocument;
        R: XmlElement;
        NL: XmlNodeList;
    begin
        R := XmlElement.Create('r', 'urn:a');
        R.Add(XmlElement.Create('c', 'urn:a'));
        R.Add(XmlElement.Create('c', 'urn:b'));
        Doc := XmlDocument.Create();
        Doc.Add(R);
        Mgr.AddNamespace('p', 'urn:a');
        Observer.Observe('outer', Format(Doc.SelectNodes('/p:r/p:c', Mgr, NL)) + ':' + Format(NL.Count()));
        Mgr.PushScope();
        Mgr.AddNamespace('p', 'urn:b');
        Observer.Observe('shadowed', Format(Doc.SelectNodes('/p:r/p:c', Mgr, NL)) + ':' + Format(NL.Count()));
        Observer.Observe('shadowed_c', Format(Doc.SelectNodes('/*/p:c', Mgr, NL)) + ':' + Format(NL.Count()));
        Mgr.PopScope();
        Observer.Observe('restored', Format(Doc.SelectNodes('/p:r/p:c', Mgr, NL)) + ':' + Format(NL.Count()));
        Mgr.RemoveNamespace('p', 'urn:a');
        asserterror Doc.SelectNodes('/p:r/p:c', Mgr, NL);
        Observer.ObserveError('after_remove');
        Observer.Expect('outer', 'Yes:1');
        Observer.Expect('shadowed', 'Yes:0');
        Observer.Expect('shadowed_c', 'Yes:1');
        Observer.Expect('restored', 'Yes:1');
        Observer.Expect('after_remove|text', 'Namespace prefix ''p'' is not defined.');
        Observer.Expect('after_remove|code', 'Xml:XPath');
        Observer.Verify();
    end;

    [Test]
    procedure P104_RemoveNamespace()
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
    begin
        Mgr.AddNamespace('p', 'urn:p');
        Mgr.AddNamespace('q', 'urn:q');
        Mgr.RemoveNamespace('p', 'urn:p');
        Has(Observer, Mgr, 'p_removed', 'p');
        Has(Observer, Mgr, 'q_kept', 'q');
        Lk(Observer, Mgr, 'p_uri_gone', 'urn:p');
        if TryRemove(Mgr, 'p', 'urn:p') then
            Observer.Observe('remove_again', 'ok')
        else
            Observer.ObserveError('remove_again');
        if TryRemove(Mgr, 'zz', 'urn:zz') then
            Observer.Observe('remove_unknown', 'ok')
        else
            Observer.ObserveError('remove_unknown');
        if TryRemove(Mgr, 'q', 'urn:wrong') then
            Observer.Observe('remove_wrong_uri', 'ok')
        else
            Observer.ObserveError('remove_wrong_uri');
        Has(Observer, Mgr, 'q_after_wrong_uri', 'q');
        if TryRemove(Mgr, '', '') then
            Observer.Observe('remove_empty', 'ok')
        else
            Observer.ObserveError('remove_empty');
        if TryRemove(Mgr, 'xml', 'http://www.w3.org/XML/1998/namespace') then
            Observer.Observe('remove_xml', 'ok')
        else
            Observer.ObserveError('remove_xml');
        Has(Observer, Mgr, 'xml_after', 'xml');
        Observer.Expect('p_removed', 'No:No:[]');
        Observer.Expect('q_kept', 'Yes:Yes:[urn:q]');
        Observer.Expect('p_uri_gone', 'No:[unset]');
        Observer.Expect('remove_again', 'ok');
        Observer.Expect('remove_unknown', 'ok');
        Observer.Expect('remove_wrong_uri', 'ok');
        Observer.Expect('q_after_wrong_uri', 'Yes:Yes:[urn:q]');
        Observer.Expect('remove_empty', 'ok');
        Observer.Expect('remove_xml', 'ok');
        Observer.Expect('xml_after', 'No:Yes:[http://www.w3.org/XML/1998/namespace]');
        Observer.Verify();
    end;

    [Test]
    procedure P104_RemoveNamespace_InScope()
    var
        Observer: Codeunit "Probe Observer";
        Mgr: XmlNamespaceManager;
    begin
        Mgr.AddNamespace('p', 'urn:outer');
        Mgr.PushScope();
        Mgr.AddNamespace('q', 'urn:inner');
        Mgr.RemoveNamespace('p', 'urn:outer');
        Has(Observer, Mgr, 'inner_p_removed', 'p');
        Mgr.RemoveNamespace('q', 'urn:inner');
        Has(Observer, Mgr, 'inner_q_removed', 'q');
        Mgr.PopScope();
        Has(Observer, Mgr, 'outer_p_after_pop', 'p');
        Has(Observer, Mgr, 'outer_q_after_pop', 'q');
        Mgr.AddNamespace('p', 'urn:one');
        Mgr.AddNamespace('p', 'urn:two');
        Mgr.RemoveNamespace('p', 'urn:one');
        Has(Observer, Mgr, 'p_redefined_remove_old', 'p');
        Mgr.RemoveNamespace('p', 'urn:two');
        Has(Observer, Mgr, 'p_redefined_remove_new', 'p');
        Observer.Expect('inner_p_removed', 'No:Yes:[urn:outer]');
        Observer.Expect('inner_q_removed', 'No:No:[]');
        Observer.Expect('outer_p_after_pop', 'Yes:Yes:[urn:outer]');
        Observer.Expect('outer_q_after_pop', 'No:No:[]');
        Observer.Expect('p_redefined_remove_old', 'Yes:Yes:[urn:two]');
        Observer.Expect('p_redefined_remove_new', 'No:No:[]');
        Observer.Verify();
    end;

    // What a manager answers about the prefixes p and q: HasNamespace, LookupNamespace, LookupPrefix, and SelectNodes with the prefix.
    local procedure PrefixState(Mgr: XmlNamespaceManager; Prefix: Text; Doc: XmlDocument): Text
    var
        Nodes: XmlNodeList;
        Found: Text;
        Answer: Text;
    begin
        Answer := Format(Mgr.HasNamespace(Prefix)) + '|' + Format(Mgr.LookupNamespace(Prefix, Found)) + '|' + Found;
        Found := '';
        Answer += '|' + Format(Mgr.LookupPrefix('urn:' + Prefix, Found)) + '|' + Found;
        exit(Answer + '|' + Format(Doc.SelectNodes('//' + Prefix + ':b', Mgr, Nodes)));
    end;

    local procedure ManagerState(Mgr: XmlNamespaceManager; Doc: XmlDocument): Text
    begin
        exit(PrefixState(Mgr, 'p', Doc) + ' ' + PrefixState(Mgr, 'q', Doc));
    end;

    local procedure ListAdd_SourceTakes(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L.Add(A);
        A.NameTable(Doc.NameTable());
        B := L.Get(1);
        Observer.Observe('ListAdd_SourceTakes_source', ManagerState(A, Doc));
        Observer.Observe('ListAdd_SourceTakes_item', ManagerState(B, Doc));
    end;

    local procedure ListAdd_SourceTook(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        A.NameTable(Doc.NameTable());
        L.Add(A);
        B := L.Get(1);
        Observer.Observe('ListAdd_SourceTook_source', ManagerState(A, Doc));
        Observer.Observe('ListAdd_SourceTook_item', ManagerState(B, Doc));
    end;

    local procedure ListAdd_ItemTakes(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L.Add(A);
        B := L.Get(1);
        B.NameTable(Doc.NameTable());
        Observer.Observe('ListAdd_ItemTakes_source', ManagerState(A, Doc));
        Observer.Observe('ListAdd_ItemTakes_item', ManagerState(B, Doc));
    end;

    local procedure ListAdd_DirectItemTakes(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L.Add(A);
        L.Get(1).NameTable(Doc.NameTable());
        B := L.Get(1);
        Observer.Observe('ListAdd_DirectItemTakes_source', ManagerState(A, Doc));
        Observer.Observe('ListAdd_DirectItemTakes_item', ManagerState(B, Doc));
    end;

    local procedure ListAdd_SourceTakesThenDeclares(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L.Add(A);
        A.NameTable(Doc.NameTable());
        A.AddNamespace('q', 'urn:q');
        B := L.Get(1);
        Observer.Observe('ListAdd_SourceTakesThenDeclares_source', ManagerState(A, Doc));
        Observer.Observe('ListAdd_SourceTakesThenDeclares_item', ManagerState(B, Doc));
    end;

    local procedure ListAdd_ItemTakesThenDeclares(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L.Add(A);
        B := L.Get(1);
        B.NameTable(Doc.NameTable());
        B.AddNamespace('q', 'urn:q');
        Observer.Observe('ListAdd_ItemTakesThenDeclares_source', ManagerState(A, Doc));
        Observer.Observe('ListAdd_ItemTakesThenDeclares_item', ManagerState(B, Doc));
    end;

    local procedure ListAdd_NothingTaken(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L.Add(A);
        A.AddNamespace('q', 'urn:q');
        B := L.Get(1);
        Observer.Observe('ListAdd_NothingTaken_source', ManagerState(A, Doc));
        Observer.Observe('ListAdd_NothingTaken_item', ManagerState(B, Doc));
    end;

    local procedure ListAdd_NeverUsed(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        L.Add(A);
        A.AddNamespace('p', 'urn:p');
        A.NameTable(Doc.NameTable());
        B := L.Get(1);
        Observer.Observe('ListAdd_NeverUsed_source', ManagerState(A, Doc));
        Observer.Observe('ListAdd_NeverUsed_item', ManagerState(B, Doc));
    end;

    local procedure ListAdd_NeverUsedItemDeclares(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        L.Add(A);
        B := L.Get(1);
        B.AddNamespace('p', 'urn:p');
        Observer.Observe('ListAdd_NeverUsedItemDeclares_source', ManagerState(A, Doc));
        Observer.Observe('ListAdd_NeverUsedItemDeclares_item', ManagerState(B, Doc));
    end;

    local procedure ListGetVar(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L.Add(A);
        A.NameTable(Doc.NameTable());
        L.Get(1, B);
        Observer.Observe('ListGetVar_source', ManagerState(A, Doc));
        Observer.Observe('ListGetVar_item', ManagerState(B, Doc));
    end;

    local procedure ListForeach(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        Item: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L.Add(A);
        A.NameTable(Doc.NameTable());
        foreach Item in L do
            B := Item;
        Observer.Observe('ListForeach_source', ManagerState(A, Doc));
        Observer.Observe('ListForeach_item', ManagerState(B, Doc));
    end;

    local procedure ListInsert(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L.Insert(1, A);
        A.NameTable(Doc.NameTable());
        B := L.Get(1);
        Observer.Observe('ListInsert_source', ManagerState(A, Doc));
        Observer.Observe('ListInsert_item', ManagerState(B, Doc));
    end;

    local procedure ListSet(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        Other: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L.Add(Other);
        L.Set(1, A);
        A.NameTable(Doc.NameTable());
        B := L.Get(1);
        Observer.Observe('ListSet_source', ManagerState(A, Doc));
        Observer.Observe('ListSet_item', ManagerState(B, Doc));
    end;

    local procedure ListSetOld(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        Other: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L.Add(A);
        A.NameTable(Doc.NameTable());
        L.Set(1, Other, B);
        Observer.Observe('ListSetOld_source', ManagerState(A, Doc));
        Observer.Observe('ListSetOld_item', ManagerState(B, Doc));
    end;

    local procedure ListAddRangeList(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        L2: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L2.Add(A);
        L.AddRange(L2);
        A.NameTable(Doc.NameTable());
        B := L.Get(1);
        Observer.Observe('ListAddRangeList_source', ManagerState(A, Doc));
        Observer.Observe('ListAddRangeList_item', ManagerState(B, Doc));
    end;

    local procedure ListAddRangeValues(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        Other: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L.AddRange(A, Other);
        A.NameTable(Doc.NameTable());
        B := L.Get(1);
        Observer.Observe('ListAddRangeValues_source', ManagerState(A, Doc));
        Observer.Observe('ListAddRangeValues_item', ManagerState(B, Doc));
    end;

    local procedure ListGetRange(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        L2: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L2.Add(A);
        L := L2.GetRange(1, 1);
        A.NameTable(Doc.NameTable());
        B := L.Get(1);
        Observer.Observe('ListGetRange_source', ManagerState(A, Doc));
        Observer.Observe('ListGetRange_item', ManagerState(B, Doc));
    end;

    local procedure ListAssigned(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        L2: List of [XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L2.Add(A);
        L := L2;
        A.NameTable(Doc.NameTable());
        B := L.Get(1);
        Observer.Observe('ListAssigned_source', ManagerState(A, Doc));
        Observer.Observe('ListAssigned_item', ManagerState(B, Doc));
    end;

    local procedure ListInList(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        L2: List of [XmlNamespaceManager];
        Lists: List of [List of [XmlNamespaceManager]];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L2.Add(A);
        Lists.Add(L2);
        A.NameTable(Doc.NameTable());
        B := Lists.Get(1).Get(1);
        Observer.Observe('ListInList_source', ManagerState(A, Doc));
        Observer.Observe('ListInList_item', ManagerState(B, Doc));
    end;

    [Test]
    procedure XmlNamespaceManager_InList_IsTheVariablesManager()
    // CLAIM: a manager in a List is the manager of the variable it came from: one of them takes a table, and both lose their declarations
    var
        Observer: Codeunit "Probe Observer";
    begin
        ListAdd_SourceTakes(Observer);
        ListAdd_SourceTook(Observer);
        ListAdd_ItemTakes(Observer);
        ListAdd_DirectItemTakes(Observer);
        ListAdd_SourceTakesThenDeclares(Observer);
        ListAdd_ItemTakesThenDeclares(Observer);
        ListAdd_NothingTaken(Observer);
        ListAdd_NeverUsed(Observer);
        ListAdd_NeverUsedItemDeclares(Observer);
        ListGetVar(Observer);
        ListForeach(Observer);
        ListInsert(Observer);
        ListSet(Observer);
        ListSetOld(Observer);
        ListAddRangeList(Observer);
        ListAddRangeValues(Observer);
        ListGetRange(Observer);
        ListAssigned(Observer);
        ListInList(Observer);
        Observer.Expect('ListAdd_SourceTakes_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListAdd_SourceTakes_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListAdd_SourceTook_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListAdd_SourceTook_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListAdd_ItemTakes_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListAdd_ItemTakes_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListAdd_DirectItemTakes_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListAdd_DirectItemTakes_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListAdd_SourceTakesThenDeclares_source', 'No|No||No||No Yes|Yes|urn:q|Yes|q|Yes');
        Observer.Expect('ListAdd_SourceTakesThenDeclares_item', 'No|No||No||No Yes|Yes|urn:q|Yes|q|Yes');
        Observer.Expect('ListAdd_ItemTakesThenDeclares_source', 'No|No||No||No Yes|Yes|urn:q|Yes|q|Yes');
        Observer.Expect('ListAdd_ItemTakesThenDeclares_item', 'No|No||No||No Yes|Yes|urn:q|Yes|q|Yes');
        Observer.Expect('ListAdd_NothingTaken_source', 'Yes|Yes|urn:p|Yes|p|Yes Yes|Yes|urn:q|Yes|q|Yes');
        Observer.Expect('ListAdd_NothingTaken_item', 'Yes|Yes|urn:p|Yes|p|Yes Yes|Yes|urn:q|Yes|q|Yes');
        Observer.Expect('ListAdd_NeverUsed_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListAdd_NeverUsed_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListAdd_NeverUsedItemDeclares_source', 'Yes|Yes|urn:p|Yes|p|Yes No|No||No||No');
        Observer.Expect('ListAdd_NeverUsedItemDeclares_item', 'Yes|Yes|urn:p|Yes|p|Yes No|No||No||No');
        Observer.Expect('ListGetVar_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListGetVar_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListForeach_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListForeach_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListInsert_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListInsert_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListSet_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListSet_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListSetOld_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListSetOld_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListAddRangeList_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListAddRangeList_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListAddRangeValues_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListAddRangeValues_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListGetRange_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListGetRange_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListAssigned_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListAssigned_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListInList_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('ListInList_item', 'No|No||No||No No|No||No||No');
        Observer.Verify();
    end;

    local procedure DictionaryAdd_SourceTakes(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        D: Dictionary of [Text, XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        D.Add('k', A);
        A.NameTable(Doc.NameTable());
        B := D.Get('k');
        Observer.Observe('DictionaryAdd_SourceTakes_source', ManagerState(A, Doc));
        Observer.Observe('DictionaryAdd_SourceTakes_item', ManagerState(B, Doc));
    end;

    local procedure DictionaryAdd_SourceTook(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        D: Dictionary of [Text, XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        A.NameTable(Doc.NameTable());
        D.Add('k', A);
        B := D.Get('k');
        Observer.Observe('DictionaryAdd_SourceTook_source', ManagerState(A, Doc));
        Observer.Observe('DictionaryAdd_SourceTook_item', ManagerState(B, Doc));
    end;

    local procedure DictionaryAdd_ItemTakes(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        D: Dictionary of [Text, XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        D.Add('k', A);
        B := D.Get('k');
        B.NameTable(Doc.NameTable());
        Observer.Observe('DictionaryAdd_ItemTakes_source', ManagerState(A, Doc));
        Observer.Observe('DictionaryAdd_ItemTakes_item', ManagerState(B, Doc));
    end;

    local procedure DictionaryAdd_DirectItemTakes(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        D: Dictionary of [Text, XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        D.Add('k', A);
        D.Get('k').NameTable(Doc.NameTable());
        B := D.Get('k');
        Observer.Observe('DictionaryAdd_DirectItemTakes_source', ManagerState(A, Doc));
        Observer.Observe('DictionaryAdd_DirectItemTakes_item', ManagerState(B, Doc));
    end;

    local procedure DictionaryAdd_SourceTakesThenDeclares(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        D: Dictionary of [Text, XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        D.Add('k', A);
        A.NameTable(Doc.NameTable());
        A.AddNamespace('q', 'urn:q');
        B := D.Get('k');
        Observer.Observe('DictionaryAdd_SourceTakesThenDeclares_source', ManagerState(A, Doc));
        Observer.Observe('DictionaryAdd_SourceTakesThenDeclares_item', ManagerState(B, Doc));
    end;

    local procedure DictionaryAdd_NothingTaken(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        D: Dictionary of [Text, XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        D.Add('k', A);
        A.AddNamespace('q', 'urn:q');
        B := D.Get('k');
        Observer.Observe('DictionaryAdd_NothingTaken_source', ManagerState(A, Doc));
        Observer.Observe('DictionaryAdd_NothingTaken_item', ManagerState(B, Doc));
    end;

    local procedure DictionaryGetVar(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        D: Dictionary of [Text, XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        D.Add('k', A);
        A.NameTable(Doc.NameTable());
        D.Get('k', B);
        Observer.Observe('DictionaryGetVar_source', ManagerState(A, Doc));
        Observer.Observe('DictionaryGetVar_item', ManagerState(B, Doc));
    end;

    local procedure DictionaryForeachValues(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        Item: XmlNamespaceManager;
        D: Dictionary of [Text, XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        D.Add('k', A);
        A.NameTable(Doc.NameTable());
        foreach Item in D.Values() do
            B := Item;
        Observer.Observe('DictionaryForeachValues_source', ManagerState(A, Doc));
        Observer.Observe('DictionaryForeachValues_item', ManagerState(B, Doc));
    end;

    local procedure DictionarySet(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        D: Dictionary of [Text, XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        D.Set('k', A);
        A.NameTable(Doc.NameTable());
        B := D.Get('k');
        Observer.Observe('DictionarySet_source', ManagerState(A, Doc));
        Observer.Observe('DictionarySet_item', ManagerState(B, Doc));
    end;

    local procedure DictionarySetExisting(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        Other: XmlNamespaceManager;
        D: Dictionary of [Text, XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        D.Add('k', Other);
        D.Set('k', A);
        A.NameTable(Doc.NameTable());
        B := D.Get('k');
        Observer.Observe('DictionarySetExisting_source', ManagerState(A, Doc));
        Observer.Observe('DictionarySetExisting_item', ManagerState(B, Doc));
    end;

    local procedure DictionarySetOld(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        Other: XmlNamespaceManager;
        D: Dictionary of [Text, XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        D.Add('k', A);
        A.NameTable(Doc.NameTable());
        D.Set('k', Other, B);
        Observer.Observe('DictionarySetOld_source', ManagerState(A, Doc));
        Observer.Observe('DictionarySetOld_item', ManagerState(B, Doc));
    end;

    local procedure DictionaryAssigned(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        D: Dictionary of [Text, XmlNamespaceManager];
        D2: Dictionary of [Text, XmlNamespaceManager];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        D2.Add('k', A);
        D := D2;
        A.NameTable(Doc.NameTable());
        B := D.Get('k');
        Observer.Observe('DictionaryAssigned_source', ManagerState(A, Doc));
        Observer.Observe('DictionaryAssigned_item', ManagerState(B, Doc));
    end;

    local procedure DictionaryOfLists(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        L2: List of [XmlNamespaceManager];
        DL: Dictionary of [Text, List of [XmlNamespaceManager]];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L2.Add(A);
        DL.Add('k', L2);
        A.NameTable(Doc.NameTable());
        B := DL.Get('k').Get(1);
        Observer.Observe('DictionaryOfLists_source', ManagerState(A, Doc));
        Observer.Observe('DictionaryOfLists_item', ManagerState(B, Doc));
    end;

    [Test]
    procedure XmlNamespaceManager_InDictionary_IsTheVariablesManager()
    // CLAIM: a manager in a Dictionary is the manager of the variable it came from: one of them takes a table, and both lose their declarations
    var
        Observer: Codeunit "Probe Observer";
    begin
        DictionaryAdd_SourceTakes(Observer);
        DictionaryAdd_SourceTook(Observer);
        DictionaryAdd_ItemTakes(Observer);
        DictionaryAdd_DirectItemTakes(Observer);
        DictionaryAdd_SourceTakesThenDeclares(Observer);
        DictionaryAdd_NothingTaken(Observer);
        DictionaryGetVar(Observer);
        DictionaryForeachValues(Observer);
        DictionarySet(Observer);
        DictionarySetExisting(Observer);
        DictionarySetOld(Observer);
        DictionaryAssigned(Observer);
        DictionaryOfLists(Observer);
        Observer.Expect('DictionaryAdd_SourceTakes_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionaryAdd_SourceTakes_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionaryAdd_SourceTook_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionaryAdd_SourceTook_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionaryAdd_ItemTakes_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionaryAdd_ItemTakes_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionaryAdd_DirectItemTakes_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionaryAdd_DirectItemTakes_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionaryAdd_SourceTakesThenDeclares_source', 'No|No||No||No Yes|Yes|urn:q|Yes|q|Yes');
        Observer.Expect('DictionaryAdd_SourceTakesThenDeclares_item', 'No|No||No||No Yes|Yes|urn:q|Yes|q|Yes');
        Observer.Expect('DictionaryAdd_NothingTaken_source', 'Yes|Yes|urn:p|Yes|p|Yes Yes|Yes|urn:q|Yes|q|Yes');
        Observer.Expect('DictionaryAdd_NothingTaken_item', 'Yes|Yes|urn:p|Yes|p|Yes Yes|Yes|urn:q|Yes|q|Yes');
        Observer.Expect('DictionaryGetVar_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionaryGetVar_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionaryForeachValues_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionaryForeachValues_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionarySet_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionarySet_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionarySetExisting_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionarySetExisting_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionarySetOld_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionarySetOld_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionaryAssigned_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionaryAssigned_item', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionaryOfLists_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('DictionaryOfLists_item', 'No|No||No||No No|No||No||No');
        Observer.Verify();
    end;

    local procedure TableFromList(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        LT: List of [XmlNameTable];
        NT: XmlNameTable;
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        LT.Add(NT);
        A.NameTable(LT.Get(1));
        B := A;
        Observer.Observe('TableFromList_source', ManagerState(A, Doc));
        Observer.Observe('TableFromList_copy', ManagerState(B, Doc));
    end;

    local procedure DocumentTableFromList(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        LT: List of [XmlNameTable];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        LT.Add(Doc.NameTable());
        A.NameTable(LT.Get(1));
        B := A;
        Observer.Observe('DocumentTableFromList_source', ManagerState(A, Doc));
        Observer.Observe('DocumentTableFromList_copy', ManagerState(B, Doc));
    end;

    local procedure TableFromDictionary(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        DT: Dictionary of [Text, XmlNameTable];
        NT: XmlNameTable;
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        DT.Add('k', NT);
        A.NameTable(DT.Get('k'));
        B := A;
        Observer.Observe('TableFromDictionary_source', ManagerState(A, Doc));
        Observer.Observe('TableFromDictionary_copy', ManagerState(B, Doc));
    end;

    local procedure DocumentTableFromDictionary(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        DT: Dictionary of [Text, XmlNameTable];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        DT.Add('k', Doc.NameTable());
        A.NameTable(DT.Get('k'));
        B := A;
        Observer.Observe('DocumentTableFromDictionary_source', ManagerState(A, Doc));
        Observer.Observe('DocumentTableFromDictionary_copy', ManagerState(B, Doc));
    end;

    local procedure TableFromListThenDeclares(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        B: XmlNamespaceManager;
        LT: List of [XmlNameTable];
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        LT.Add(Doc.NameTable());
        A.NameTable(LT.Get(1));
        A.AddNamespace('q', 'urn:q');
        B := A;
        Observer.Observe('TableFromListThenDeclares_source', ManagerState(A, Doc));
        Observer.Observe('TableFromListThenDeclares_copy', ManagerState(B, Doc));
    end;

    [Test]
    procedure XmlNamespaceManager_NameTable_TableFromCollection_DropsDeclarations()
    // CLAIM: a manager that takes a table out of a List or Dictionary loses its declarations
    var
        Observer: Codeunit "Probe Observer";
    begin
        TableFromList(Observer);
        DocumentTableFromList(Observer);
        TableFromDictionary(Observer);
        DocumentTableFromDictionary(Observer);
        TableFromListThenDeclares(Observer);
        Observer.Expect('TableFromList_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('TableFromList_copy', 'No|No||No||No No|No||No||No');
        Observer.Expect('DocumentTableFromList_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('DocumentTableFromList_copy', 'No|No||No||No No|No||No||No');
        Observer.Expect('TableFromDictionary_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('TableFromDictionary_copy', 'No|No||No||No No|No||No||No');
        Observer.Expect('DocumentTableFromDictionary_source', 'No|No||No||No No|No||No||No');
        Observer.Expect('DocumentTableFromDictionary_copy', 'No|No||No||No No|No||No||No');
        Observer.Expect('TableFromListThenDeclares_source', 'No|No||No||No Yes|Yes|urn:q|Yes|q|Yes');
        Observer.Expect('TableFromListThenDeclares_copy', 'No|No||No||No Yes|Yes|urn:q|Yes|q|Yes');
        Observer.Verify();
    end;

    local procedure ListDirect(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
        Doc: XmlDocument;
        Nodes: XmlNodeList;
        Txt: Text;
        Read: Text;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        L.Add(A);
        A.NameTable(Doc.NameTable());
        A.AddNamespace('q', 'urn:q');
        Read := Format(L.Get(1).HasNamespace('p')) + '|' + Format(L.Get(1).LookupNamespace('p', Txt)) + '|' + Txt;
        Txt := '';
        Read += '|' + Format(L.Get(1).LookupPrefix('urn:p', Txt)) + '|' + Txt + '|' + Format(Doc.SelectNodes('//p:b', L.Get(1), Nodes));
        Txt := '';
        Read += ' ' + Format(L.Get(1).HasNamespace('q')) + '|' + Format(L.Get(1).LookupNamespace('q', Txt)) + '|' + Txt;
        Txt := '';
        Read += '|' + Format(L.Get(1).LookupPrefix('urn:q', Txt)) + '|' + Txt + '|' + Format(Doc.SelectNodes('//q:b', L.Get(1), Nodes));
        Observer.Observe('ListDirect', Read);
    end;

    local procedure DictionaryDirect(var Observer: Codeunit "Probe Observer")
    var
        A: XmlNamespaceManager;
        D: Dictionary of [Text, XmlNamespaceManager];
        Doc: XmlDocument;
        Nodes: XmlNodeList;
        Txt: Text;
        Read: Text;
    begin
        XmlDocument.ReadFrom('<a xmlns:p="urn:p" xmlns:q="urn:q"><p:b/><q:b/></a>', Doc);
        A.AddNamespace('p', 'urn:p');
        D.Add('k', A);
        A.NameTable(Doc.NameTable());
        A.AddNamespace('q', 'urn:q');
        Read := Format(D.Get('k').HasNamespace('p')) + '|' + Format(D.Get('k').LookupNamespace('p', Txt)) + '|' + Txt;
        Txt := '';
        Read += '|' + Format(D.Get('k').LookupPrefix('urn:p', Txt)) + '|' + Txt + '|' + Format(Doc.SelectNodes('//p:b', D.Get('k'), Nodes));
        Txt := '';
        Read += ' ' + Format(D.Get('k').HasNamespace('q')) + '|' + Format(D.Get('k').LookupNamespace('q', Txt)) + '|' + Txt;
        Txt := '';
        Read += '|' + Format(D.Get('k').LookupPrefix('urn:q', Txt)) + '|' + Txt + '|' + Format(Doc.SelectNodes('//q:b', D.Get('k'), Nodes));
        Observer.Observe('DictionaryDirect', Read);
    end;

    [Test]
    procedure XmlNamespaceManager_CalledOnListOrDictionaryItem_ReadsTheSameManager()
    // CLAIM: a method called on the item itself reads the same manager: what it lost, and what its variable declared after that
    var
        Observer: Codeunit "Probe Observer";
    begin
        ListDirect(Observer);
        DictionaryDirect(Observer);
        Observer.Expect('ListDirect', 'No|No||No||No Yes|Yes|urn:q|Yes|q|Yes');
        Observer.Expect('DictionaryDirect', 'No|No||No||No Yes|Yes|urn:q|Yes|q|Yes');
        Observer.Verify();
    end;
}
