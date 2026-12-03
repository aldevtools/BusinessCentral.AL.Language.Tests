// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlnamespacemanager/xmlnamespacemanager-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73404
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57135 "LT XmT XPath Namespa NameTable"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Load(Src: Text; var Doc: XmlDocument)
    begin
        XmlDocument.ReadFrom(Src, Doc);
    end;

    [Test]
    procedure NamespaceManager_NameTable()
    var
        Doc: XmlDocument;
        NsMgr: XmlNamespaceManager;
        NT: XmlNameTable;
        L: XmlNodeList;
    begin
        Load('<a xmlns:p="urn:p"><p:b/></a>', Doc);
        NsMgr.NameTable(NT);
        NsMgr.AddNamespace('p', 'urn:p');
        Observer.Observe('select', Format(Doc.SelectNodes('//p:b', NsMgr, L)));
        Observer.Observe('count', Format(L.Count()));
        Observer.Expect('select', 'Yes');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure NameTable_Basics()
    var
        NT: XmlNameTable;
        Txt: Text;
    begin
        Observer.Observe('get_missing', Format(NT.Get('abc', Txt)));
        Observer.Observe('get_missing_value', '[' + Txt + ']');
        Observer.Observe('add', NT.Add('abc'));
        Observer.Observe('get_present', Format(NT.Get('abc', Txt)));
        Observer.Observe('get_present_value', Txt);
        Observer.Observe('add_empty', '[' + NT.Add('') + ']');
        Observer.Observe('add_again', NT.Add('abc'));
        Observer.Expect('get_missing', 'No');
        Observer.Expect('get_missing_value', '[]');
        Observer.Expect('add', 'abc');
        Observer.Expect('get_present', 'Yes');
        Observer.Expect('get_present_value', 'abc');
        Observer.Expect('add_empty', '[]');
        Observer.Expect('add_again', 'abc');
        Observer.Verify();
    end;

    // al-runner 6526 (writer Y29): the assignment form `Mgr.NameTable := Doc.NameTable` compiles (alc 18.1 with runtime 16.0
    // and alc 30 with runtime 18.0 alike) and is checked as the one-argument call `Mgr.NameTable(Doc.NameTable())`.
    // Getter-only members are refused: tests/must-not-compile/cases/2365-2372.
    [Test]
    procedure Y29_NameTable_AssignForm_SelectsLikeCallForm()
    var
        DocA: XmlDocument;
        DocC: XmlDocument;
        MgrA: XmlNamespaceManager;
        MgrC: XmlNamespaceManager;
        Node: XmlNode;
        L: XmlNodeList;
        Txt: Text;
    begin
        Load('<r xmlns="urn:repro"><docNo>PSI-1001</docNo><docNo>PSI-1002</docNo></r>', DocA);
        Load('<r xmlns="urn:repro"><docNo>PSI-1001</docNo><docNo>PSI-1002</docNo></r>', DocC);
        MgrA.NameTable := DocA.NameTable;
        MgrA.AddNamespace('urn', 'urn:repro');
        MgrC.NameTable(DocC.NameTable());
        MgrC.AddNamespace('urn', 'urn:repro');
        Txt := '';
        if DocA.SelectSingleNode('//urn:docNo', MgrA, Node) then
            Txt := Node.AsXmlElement().InnerText();
        Observer.Observe('assign_single', Txt);
        Txt := '';
        if DocC.SelectSingleNode('//urn:docNo', MgrC, Node) then
            Txt := Node.AsXmlElement().InnerText();
        Observer.Observe('call_single', Txt);
        Observer.Observe('assign_nodes', Format(DocA.SelectNodes('//urn:docNo', MgrA, L)) + '|' + Format(L.Count()));
        Observer.Observe('call_nodes', Format(DocC.SelectNodes('//urn:docNo', MgrC, L)) + '|' + Format(L.Count()));
        Txt := '';
        Observer.Observe('assign_lookup', Format(MgrA.LookupNamespace('urn', Txt)) + '|' + Txt);
        Txt := '';
        Observer.Observe('call_lookup', Format(MgrC.LookupNamespace('urn', Txt)) + '|' + Txt);
        Txt := '';
        Observer.Observe('assign_prefix', Format(MgrA.LookupPrefix('urn:repro', Txt)) + '|' + Txt);
        Observer.Observe('assign_unprefixed', Format(DocA.SelectNodes('//docNo', MgrA, L)) + '|' + Format(L.Count()));
        Observer.Expect('assign_single', 'PSI-1001');
        Observer.Expect('call_single', 'PSI-1001');
        Observer.Expect('assign_nodes', 'Yes|2');
        Observer.Expect('call_nodes', 'Yes|2');
        Observer.Expect('assign_lookup', 'Yes|urn:repro');
        Observer.Expect('call_lookup', 'Yes|urn:repro');
        Observer.Expect('assign_prefix', 'Yes|urn');
        Observer.Expect('assign_unprefixed', 'Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure Y29_NameTable_AssignForm_SharesTheTable()
    var
        Doc: XmlDocument;
        DocC: XmlDocument;
        DocN: XmlDocument;
        Mgr: XmlNamespaceManager;
        MgrC: XmlNamespaceManager;
        MgrN: XmlNamespaceManager;
        NT: XmlNameTable;
        NT2: XmlNameTable;
        Txt: Text;
    begin
        Load('<a/>', Doc);
        Load('<a/>', DocC);
        Load('<a/>', DocN);
        NT := Doc.NameTable();
        Mgr.NameTable := NT;
        Mgr.AddNamespace('qy29', 'urn:q-y29');
        Observer.Observe('assign_doc_table', Format(Doc.NameTable().Get('urn:q-y29', Txt)) + '|' + Txt);
        Txt := '';
        Observer.Observe('assign_var_table', Format(NT.Get('qy29', Txt)) + '|' + Txt);
        NT2 := Mgr.NameTable;
        Txt := '';
        Observer.Observe('assign_mgr_table', Format(NT2.Get('urn:q-y29', Txt)) + '|' + Txt);
        MgrC.NameTable(DocC.NameTable());
        MgrC.AddNamespace('qy29', 'urn:q-y29');
        Txt := '';
        Observer.Observe('call_doc_table', Format(DocC.NameTable().Get('urn:q-y29', Txt)) + '|' + Txt);
        MgrN.AddNamespace('qy29', 'urn:q-y29');
        Txt := '';
        Observer.Observe('none_doc_table', Format(DocN.NameTable().Get('urn:q-y29', Txt)) + '|' + Txt);
        Observer.Expect('assign_doc_table', 'No|');
        Observer.Expect('assign_var_table', 'Yes|qy29');
        Observer.Expect('assign_mgr_table', 'Yes|urn:q-y29');
        Observer.Expect('call_doc_table', 'No|');
        Observer.Expect('none_doc_table', 'No|');
        Observer.Verify();
    end;

    [Test]
    procedure Y29_NameTable_AssignForm_AfterAddNamespace()
    var
        Doc: XmlDocument;
        MgrA: XmlNamespaceManager;
        MgrC: XmlNamespaceManager;
        L: XmlNodeList;
        Txt: Text;
    begin
        Load('<a xmlns:p="urn:p"><p:b/></a>', Doc);
        MgrA.AddNamespace('p', 'urn:p');
        MgrA.NameTable := Doc.NameTable;
        MgrC.AddNamespace('p', 'urn:p');
        MgrC.NameTable(Doc.NameTable());
        Observer.Observe('assign_lookup', Format(MgrA.LookupNamespace('p', Txt)) + '|' + Txt);
        Txt := '';
        Observer.Observe('call_lookup', Format(MgrC.LookupNamespace('p', Txt)) + '|' + Txt);
        Observer.Observe('assign_select', Format(Doc.SelectNodes('//p:b', MgrA, L)) + '|' + Format(L.Count()));
        Observer.Observe('call_select', Format(Doc.SelectNodes('//p:b', MgrC, L)) + '|' + Format(L.Count()));
        Observer.Expect('assign_lookup', 'No|');
        Observer.Expect('call_lookup', 'No|');
        Observer.Expect('assign_select', 'No|0');
        Observer.Expect('call_select', 'No|0');
        Observer.Verify();
    end;

    [Test]
    procedure Y29_NameTable_AssignForm_FromAnotherManager()
    var
        Doc: XmlDocument;
        MgrA: XmlNamespaceManager;
        MgrB: XmlNamespaceManager;
        L: XmlNodeList;
        Txt: Text;
    begin
        Load('<a xmlns:p="urn:p" xmlns:s="urn:s"><p:b/><s:c/><s:c/></a>', Doc);
        MgrA.NameTable := Doc.NameTable;
        MgrA.AddNamespace('p', 'urn:p');
        MgrB.NameTable := MgrA.NameTable;
        MgrB.AddNamespace('s', 'urn:s');
        Observer.Observe('b_lookup_own', Format(MgrB.LookupNamespace('s', Txt)) + '|' + Txt);
        Txt := '';
        Observer.Observe('b_lookup_of_a', Format(MgrB.LookupNamespace('p', Txt)) + '|' + Txt);
        Observer.Observe('b_select', Format(Doc.SelectNodes('//s:c', MgrB, L)) + '|' + Format(L.Count()));
        Txt := '';
        Observer.Observe('a_table_has_s', Format(MgrA.NameTable().Get('urn:s', Txt)) + '|' + Txt);
        Observer.Expect('b_lookup_own', 'Yes|urn:s');
        Observer.Expect('b_lookup_of_a', 'No|');
        Observer.Expect('b_select', 'Yes|2');
        Observer.Expect('a_table_has_s', 'Yes|urn:s');
        Observer.Verify();
    end;
}
