// A table's unqualified TableRelation or CalcFormula table name is resolved by the compiler in
// the scope of the file that wrote it: its own namespace first, then its using directives. This
// file pins the case where the name is found in BOTH the file's own namespace and an imported
// one, and one of the two is a Base Application table while the other is declared in this app.
//
// ALTRelationNameCollisionTables.al declares "Shipping Agent" (60990) and "Config. Package
// Table" (60991) in ALLanguage.Coverage.RelationNameCollision. Base Application declares tables
// of the same names, 291 in Microsoft.Foundation.Shipping and 8613 in System.IO. The sibling
// codeunit 69210 pins the shapes where only ONE of the two is in scope.
//
// - 69222 and 69223 are written in Microsoft.Foundation.Shipping and import the app's namespace:
//   the own-namespace table is Base Application's, so "Shipping Agent" means 291 and the app's
//   60990 never takes over. 69229 and 69230 are the CalcFormula half, written in System.IO:
//   "Config. Package Table" means 8613, not 60991.
// - 69226 and 69227 are written in the app's namespace and import both Base Application
//   namespaces: the own-namespace tables are the app's, so the names mean 60990 and 60991. The
//   other direction of the same rule.
// - Each shape has a twin whose table a tableextension touches with modify(...): 69223, 69230
//   and 69227; 69222, 69229 and 69226 are not touched. Same names, same expected answers.
//   Table extension 69224 also adds a field, "Ext Agent Code", written in the same file as
//   table 69223.
//
// Each test asserts a concrete id or count. The Validate tests also assert the OTHER table is
// refused, and each FlowField test fills the two tables with different row counts.

codeunit 69217 "Test Relation Own NS Dep"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Observer: Codeunit "Probe Observer";
        Seen: Codeunit "BD XP State";

    [Test]
    procedure RelationOwnNS_OwnDep_RelationAnswersTheOwnNamespaceTable()
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(69222);

        Assert.AreEqual(291, RecRef.Field(2).Relation(),
            'the unqualified "Shipping Agent" in table 69222 relates to Base Application table 291 (the own-namespace table), not the imported 60990');
    end;

    [Test]
    procedure RelationOwnNS_OwnDep_Validate_AcceptsOwnNamespaceRefusesImported()
    var
        RecRef: RecordRef;
    begin
        InsertAgents();

        RecRef.Open(69222);
        RecRef.Init();
        RecRef.Field(1).Value := 'A';
        RecRef.Field(2).Validate('ALTBASE');
        Assert.AreEqual('ALTBASE', Format(RecRef.Field(2).Value),
            'a value present only in Base Application table 291 validates');

        asserterror RecRef.Field(2).Validate('ALTLOCAL');
        Assert.ExpectedError('cannot be found in the related table');
    end;

    [Test]
    procedure RelationOwnNS_OwnDepModified_RelationAnswersTheOwnNamespaceTable()
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(69223);

        Assert.AreEqual(291, RecRef.Field(2).Relation(),
            'the unqualified "Shipping Agent" in table 69223 relates to Base Application table 291 (the own-namespace table), not the imported 60990');
    end;

    [Test]
    procedure RelationOwnNS_OwnDepModified_Validate_AcceptsOwnNamespaceRefusesImported()
    var
        RecRef: RecordRef;
    begin
        InsertAgents();

        RecRef.Open(69223);
        RecRef.Init();
        RecRef.Field(1).Value := 'A';
        RecRef.Field(2).Validate('ALTBASE');
        Assert.AreEqual('ALTBASE', Format(RecRef.Field(2).Value),
            'a value present only in Base Application table 291 validates');

        asserterror RecRef.Field(2).Validate('ALTLOCAL');
        Assert.ExpectedError('cannot be found in the related table');
    end;

    [Test]
    procedure RelationOwnNS_OwnDepModified_ExtensionField_RelationAnswersTheOwnNamespaceTable()
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(69223);

        Assert.AreEqual(291, RecRef.Field(69225).Relation(),
            'the extension field is written in the file of table 69223, where "Shipping Agent" means Base Application table 291, not the imported 60990');
    end;

    [Test]
    procedure RelationOwnNS_OwnDepModified_ExtensionField_Validate_AcceptsBaseRefusesImported()
    var
        RecRef: RecordRef;
    begin
        InsertAgents();

        RecRef.Open(69223);
        RecRef.Init();
        RecRef.Field(1).Value := 'A';
        RecRef.Field(69225).Validate('ALTBASE');
        Assert.AreEqual('ALTBASE', Format(RecRef.Field(69225).Value),
            'a value present only in Base Application table 291 validates');

        asserterror RecRef.Field(69225).Validate('ALTLOCAL');
        Assert.ExpectedError('cannot be found in the related table');
    end;

    [Test]
    procedure RelationOwnNS_OwnDep_FlowField_CountsTheOwnNamespaceTable()
    var
        RecRef: RecordRef;
    begin
        InsertPackageTables('ALTPKG69229');

        RecRef.Open(69229);
        RecRef.Init();
        RecRef.Field(1).Value := 'ALTPKG69229';
        RecRef.Field(2).CalcField();

        Assert.AreEqual(1, RecRef.Field(2).Value,
            'the FlowField in table 69229 counts Base Application "Config. Package Table" (1 row), not the imported 60991 (2 rows)');
    end;

    [Test]
    procedure RelationOwnNS_OwnDepModified_FlowField_CountsTheOwnNamespaceTable()
    var
        RecRef: RecordRef;
    begin
        InsertPackageTables('ALTPKG69230');

        RecRef.Open(69230);
        RecRef.Init();
        RecRef.Field(1).Value := 'ALTPKG69230';
        RecRef.Field(2).CalcField();

        Assert.AreEqual(1, RecRef.Field(2).Value,
            'the FlowField in table 69230 counts Base Application "Config. Package Table" (1 row), not the imported 60991 (2 rows)');
    end;

    [Test]
    procedure RelationOwnNS_OwnBundle_RelationAnswersTheOwnNamespaceTable()
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(69226);

        Assert.AreEqual(60990, RecRef.Field(2).Relation(),
            'the unqualified "Shipping Agent" in table 69226 relates to the same-namespace table 60990, not Base Application table 291 that the using brings in');
    end;

    [Test]
    procedure RelationOwnNS_OwnBundle_Validate_AcceptsOwnNamespaceRefusesImported()
    var
        RecRef: RecordRef;
    begin
        InsertAgents();

        RecRef.Open(69226);
        RecRef.Init();
        RecRef.Field(1).Value := 'A';
        RecRef.Field(2).Validate('ALTLOCAL');
        Assert.AreEqual('ALTLOCAL', Format(RecRef.Field(2).Value),
            'a value present only in the same-namespace table 60990 validates');

        asserterror RecRef.Field(2).Validate('ALTBASE');
        Assert.ExpectedError('cannot be found in the related table');
    end;

    [Test]
    procedure RelationOwnNS_OwnBundle_FlowField_CountsTheOwnNamespaceTable()
    var
        RecRef: RecordRef;
    begin
        InsertPackageTables('ALTPKG69226');

        RecRef.Open(69226);
        RecRef.Init();
        RecRef.Field(1).Value := 'ALTPKG69226';
        RecRef.Field(3).CalcField();

        Assert.AreEqual(2, RecRef.Field(3).Value,
            'the FlowField in table 69226 counts the same-namespace "Config. Package Table" 60991 (2 rows), not the imported Base Application one (1 row)');
    end;

    [Test]
    procedure RelationOwnNS_OwnBundleModified_RelationAnswersTheOwnNamespaceTable()
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(69227);

        Assert.AreEqual(60990, RecRef.Field(2).Relation(),
            'the unqualified "Shipping Agent" in table 69227 relates to the same-namespace table 60990, not Base Application table 291 that the using brings in');
    end;

    [Test]
    procedure RelationOwnNS_OwnBundleModified_Validate_AcceptsOwnNamespaceRefusesImported()
    var
        RecRef: RecordRef;
    begin
        InsertAgents();

        RecRef.Open(69227);
        RecRef.Init();
        RecRef.Field(1).Value := 'A';
        RecRef.Field(2).Validate('ALTLOCAL');
        Assert.AreEqual('ALTLOCAL', Format(RecRef.Field(2).Value),
            'a value present only in the same-namespace table 60990 validates');

        asserterror RecRef.Field(2).Validate('ALTBASE');
        Assert.ExpectedError('cannot be found in the related table');
    end;

    [Test]
    procedure RelationOwnNS_OwnBundleModified_FlowField_CountsTheOwnNamespaceTable()
    var
        RecRef: RecordRef;
    begin
        InsertPackageTables('ALTPKG69227');

        RecRef.Open(69227);
        RecRef.Init();
        RecRef.Field(1).Value := 'ALTPKG69227';
        RecRef.Field(3).CalcField();

        Assert.AreEqual(2, RecRef.Field(3).Value,
            'the FlowField in table 69227 counts the same-namespace "Config. Package Table" 60991 (2 rows), not the imported Base Application one (1 row)');
    end;

    local procedure InsertAgents()
    var
        BaseAgent: Record Microsoft.Foundation.Shipping."Shipping Agent";
        LocalAgent: Record ALLanguage.Coverage.RelationNameCollision."Shipping Agent";
    begin
        if not BaseAgent.Get('ALTBASE') then begin
            BaseAgent.Init();
            BaseAgent.Code := 'ALTBASE';
            BaseAgent.Insert(false);
        end;
        if not LocalAgent.Get('ALTLOCAL') then begin
            LocalAgent.Init();
            LocalAgent.Code := 'ALTLOCAL';
            LocalAgent.Insert(false);
        end;
    end;

    // Base Application's "Config. Package Table" gets one row for the package code, the
    // same-named app table gets two.
    local procedure InsertPackageTables(PackageCode: Code[20])
    var
        BaseTable: Record System.IO."Config. Package Table";
        LocalTable: Record ALLanguage.Coverage.RelationNameCollision."Config. Package Table";
    begin
        BaseTable.Init();
        BaseTable."Package Code" := PackageCode;
        BaseTable."Table ID" := 18;
        BaseTable.Insert(false);

        LocalTable.Init();
        LocalTable."Package Code" := PackageCode;
        LocalTable."Table ID" := 18;
        LocalTable.Insert(false);
        LocalTable.Init();
        LocalTable."Package Code" := PackageCode;
        LocalTable."Table ID" := 27;
        LocalTable.Insert(false);
    end;

    local procedure TryExportText(XmlPortId: Integer): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Big: BigText;
        Result: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        if not Xmlport.Export(XmlPortId, OutS) then
            exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        Big.Read(InS);
        Big.GetSubText(Result, 1, Big.Length());
        exit(Result);
    end;

    [Test]
    procedure Item108_NamespaceRules()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "LT DG Item";
    begin
        Item.DeleteAll();
        Item.Id := 9;
        Item.Insert();
        Observer.Observe('empty_prefix', TryExportText(Xmlport::"LT DG Ns Empty Prefix"));
        Observer.Observe('undeclared', TryExportText(Xmlport::"LT DG Ns Undeclared"));
        Observer.Expect('empty_prefix', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>\r\n<Root xmlns="urn:microsoft-dynamics-nav/xmlports/x86031">\r\n  <Item>\r\n    <Id>9</Id>\r\n  </Item>\r\n</Root>');
        Observer.Expect('undeclared', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>\r\n<q:Root xmlns:p="urn:lt-dg-p" xmlns:q="q">\r\n  <Item>\r\n    <Id>9</Id>\r\n  </Item>\r\n</q:Root>');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        LogRec: Record ALLanguage.Coverage.TxnShared."TXN Log";
    begin
        LogRec.DeleteAll();
    end;

    local procedure CountOf(TriggerName: Text): Integer
    var
        LogRec: Record ALLanguage.Coverage.TxnShared."TXN Log";
    begin
        LogRec.SetRange("Trigger Name", TriggerName);
        exit(LogRec.Count());
    end;

    // A bare clause resolves in the file's own namespace first, so an extension declared in Base
    // Application's namespace extends its table although the file imports this app's same-named
    // table: the trigger runs for Base Application's table and its field is stored there.
    [Test]
    procedure BareClauseFromTheBaseNamespaceExtendsTheBaseTableDespiteAnImportedLocalTable()
    var
        Entry: Record Microsoft.Foundation.Shipping."Shipment Method";
    begin
        Initialize();
        if Entry.Get('TXN-O') then
            Entry.Delete();

        Entry.Code := 'TXN-O';
        Entry."TXN Own Namespace Added" := 7;
        Entry.Insert(true);

        Assert.AreEqual(1, CountOf('base-own-namespace'), 'the extension declared in Base Application''s namespace must run once for Base Application''s table');
        Entry.Get('TXN-O');
        Assert.AreEqual(7, Entry."TXN Own Namespace Added", 'the field that extension adds must be stored on Base Application''s table');
        Entry.Delete();
    end;

    [Test]
    procedure XPath_NamespaceManager()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Mgr: XmlNamespaceManager;
        Nodes: XmlNodeList;
        LookedUp: Text;
    begin
        XmlDocument.ReadFrom('<r xmlns:p="urn:p" xmlns="urn:d"><p:x/><x/></r>', Doc);
        O.Observe('prefixed_without_manager', TryNs(Doc, '/r/p:x', false));
        O.Observe('unprefixed_name_in_default_ns', TryNs(Doc, '/r/x', false));
        Mgr.NameTable(Doc.NameTable());
        Mgr.AddNamespace('p', 'urn:p');
        Mgr.AddNamespace('d', 'urn:d');
        O.Observe('mgr_p_x', TryNsMgr(Doc, '/d:r/p:x', Mgr));
        O.Observe('mgr_d_x', TryNsMgr(Doc, '/d:r/d:x', Mgr));
        O.Observe('mgr_unknown_prefix', TryNsMgr(Doc, '/d:r/q:x', Mgr));
        O.Observe('mgr_lookup_p', Format(Mgr.LookupNamespace('p', LookedUp)) + ' ' + LookedUp);
        O.Observe('mgr_has_p', Format(Mgr.HasNamespace('p')));
        O.Observe('mgr_has_q', Format(Mgr.HasNamespace('q')));
        O.Expect('prefixed_without_manager', 'No count=0');
        O.Expect('unprefixed_name_in_default_ns', 'Yes count=0');
        O.Expect('mgr_p_x', 'Yes count=1');
        O.Expect('mgr_d_x', 'Yes count=1');
        O.Expect('mgr_unknown_prefix', 'No count=0');
        O.Expect('mgr_lookup_p', 'Yes urn:p');
        O.Expect('mgr_has_p', 'Yes');
        O.Expect('mgr_has_q', 'No');
        O.Verify();
    end;

    local procedure TryNs(Doc: XmlDocument; P: Text; Dummy: Boolean): Text
    var
        R: Text;
    begin
        if TryNsF(Doc, P, R) then
            exit(R);
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryNsF(Doc: XmlDocument; P: Text; var R: Text)
    var
        Nodes: XmlNodeList;
        Ok: Boolean;
    begin
        Ok := Doc.SelectNodes(P, Nodes);
        R := Format(Ok) + ' count=' + Format(Nodes.Count());
    end;

    local procedure TryNsMgr(Doc: XmlDocument; P: Text; Mgr: XmlNamespaceManager): Text
    var
        R: Text;
    begin
        if TryNsMgrF(Doc, P, Mgr, R) then
            exit(R);
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryNsMgrF(Doc: XmlDocument; P: Text; Mgr: XmlNamespaceManager; var R: Text)
    var
        Nodes: XmlNodeList;
        Ok: Boolean;
    begin
        Ok := Doc.SelectNodes(P, Mgr, Nodes);
        R := Format(Ok) + ' count=' + Format(Nodes.Count());
    end;

    local procedure Load(Src: Text; var Root: XmlElement)
    var
        Doc: XmlDocument;
    begin
        XmlDocument.ReadFrom(Src, Doc);
        Doc.GetRoot(Root);
    end;

    [Test]
    procedure Navigation_Children_Namespaced()
    var
        E: XmlElement;
        L: XmlNodeList;
    begin
        Load('<a xmlns="urn:d" xmlns:p="urn:p"><b/><p:b/><p:c/></a>', E);
        L := E.GetChildElements('b');
        Observer.Observe('b_noNs', Format(L.Count()));
        L := E.GetChildElements('b', 'urn:d');
        Observer.Observe('b_d', Format(L.Count()));
        L := E.GetChildElements('b', 'urn:p');
        Observer.Observe('b_p', Format(L.Count()));
        L := E.GetChildElements('b', '');
        Observer.Observe('b_empty_ns', Format(L.Count()));
        L := E.GetChildElements('c', 'urn:p');
        Observer.Observe('c_p', Format(L.Count()));
        L := E.GetDescendantElements('b', 'urn:p');
        Observer.Observe('desc_b_p', Format(L.Count()));
        L := E.GetDescendantElements('b', 'urn:d');
        Observer.Observe('desc_b_d', Format(L.Count()));
        L := E.GetDescendantElements('b');
        Observer.Observe('desc_b', Format(L.Count()));
        Observer.Expect('b_noNs', '0');
        Observer.Expect('b_d', '1');
        Observer.Expect('b_p', '1');
        Observer.Expect('b_empty_ns', '0');
        Observer.Expect('c_p', '1');
        Observer.Expect('desc_b_p', '1');
        Observer.Expect('desc_b_d', '1');
        Observer.Expect('desc_b', '0');
        Observer.Verify();
    end;

    local procedure Build(var Doc: XmlDocument; var X: XmlAttribute)
    var
        Root: XmlElement;
        Ok: Boolean;
    begin
        Ok := XmlDocument.ReadFrom('<r xmlns:n="urn:n" p="1" x="2" n:q="3"><c k="a"/><c k="b"><d/></c><n:c k="ns"/></r>', Doc);
        Doc.GetRoot(Root);
        Root.Attributes().Get('x', X);
    end;

    local procedure Describe(L: XmlNodeList): Text
    var
        N: XmlNode;
        S: Text;
        T: Text;
    begin
        S := 'count=' + Format(L.Count()) + ':';
        foreach N in L do begin
            T := '';
            N.WriteTo(T);
            S += T + ';';
        end;
        exit(S);
    end;

    [TryFunction]
    local procedure TrySelectNodesNs(var X: XmlAttribute; XPath: Text; var Mgr: XmlNamespaceManager; var Result: Text)
    var
        L: XmlNodeList;
        Found: Boolean;
    begin
        Found := X.SelectNodes(XPath, Mgr, L);
        Result := Format(Found) + '|' + Describe(L);
    end;

    [TryFunction]
    local procedure TrySingle(var X: XmlAttribute; XPath: Text; var Result: Text)
    var
        N: XmlNode;
        Found: Boolean;
        S: Text;
    begin
        Found := X.SelectSingleNode(XPath, N);
        if Found then
            N.WriteTo(S);
        Result := Format(Found) + '|' + S;
    end;

    [TryFunction]
    local procedure TrySingleNs(var X: XmlAttribute; XPath: Text; var Mgr: XmlNamespaceManager; var Result: Text)
    var
        N: XmlNode;
        Found: Boolean;
        S: Text;
    begin
        Found := X.SelectSingleNode(XPath, Mgr, N);
        if Found then
            N.WriteTo(S);
        Result := Format(Found) + '|' + S;
    end;

    local procedure SingleObs(var Observer: Codeunit "Probe Observer"; Name: Text; var X: XmlAttribute; XPath: Text)
    var
        R: Text;
    begin
        if TrySingle(X, XPath, R) then
            Observer.Observe(Name, R)
        else
            Observer.ObserveError(Name);
    end;

    [Test]
    procedure Select_WithNamespaceManager()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        X: XmlAttribute;
        Mgr: XmlNamespaceManager;
        Empty: XmlNamespaceManager;
        R: Text;
    begin
        Build(Doc, X);
        Mgr.AddNamespace('m', 'urn:n');
        if TrySelectNodesNs(X, '../m:c', Mgr, R) then
            Observer.Observe('nodes_prefixed', R)
        else
            Observer.ObserveError('nodes_prefixed');
        if TrySelectNodesNs(X, '../n:c', Mgr, R) then
            Observer.Observe('nodes_document_prefix', R)
        else
            Observer.ObserveError('nodes_document_prefix');
        if TrySelectNodesNs(X, '../@m:q', Mgr, R) then
            Observer.Observe('nodes_prefixed_attr', R)
        else
            Observer.ObserveError('nodes_prefixed_attr');
        if TrySingleNs(X, '../m:c', Mgr, R) then
            Observer.Observe('single_prefixed', R)
        else
            Observer.ObserveError('single_prefixed');
        if TrySingleNs(X, '../c', Mgr, R) then
            Observer.Observe('single_unprefixed', R)
        else
            Observer.ObserveError('single_unprefixed');
        if TrySingleNs(X, '../zz:c', Mgr, R) then
            Observer.Observe('single_unknown', R)
        else
            Observer.ObserveError('single_unknown');
        if TrySelectNodesNs(X, '../m:c', Empty, R) then
            Observer.Observe('nodes_uninit_mgr', R)
        else
            Observer.ObserveError('nodes_uninit_mgr');
        if TrySingleNs(X, '../m:c', Empty, R) then
            Observer.Observe('single_uninit_mgr', R)
        else
            Observer.ObserveError('single_uninit_mgr');
        SingleObs(Observer, 'single_noprefix_mgr', X, '../m:c');
        Observer.Expect('nodes_prefixed', 'No|count=0:');
        Observer.Expect('nodes_document_prefix', 'No|count=0:');
        Observer.Expect('nodes_prefixed_attr', 'No|count=0:');
        Observer.Expect('single_prefixed', 'No|');
        Observer.Expect('single_unprefixed', 'No|');
        Observer.Expect('single_unknown', 'No|');
        Observer.Expect('nodes_uninit_mgr', 'No|count=0:');
        Observer.Expect('single_uninit_mgr', 'No|');
        Observer.Expect('single_noprefix_mgr', 'No|');
        Observer.Verify();
    end;

    local procedure Seed()
    var
        Item: Record "LT Y Item";
        Line: Record "LT Y Item Line";
    begin
        Item.DeleteAll();
        Line.DeleteAll();
        Item.Init();
        Item.Id := 1;
        Item.Name := 'one';
        Item.Qty := 5;
        Item.Insert();
        Item.Init();
        Item.Id := 2;
        Item.Name := 'two';
        Item.Qty := 6;
        Item.Insert();
        Commit();
    end;

    local procedure Rows(): Text
    var
        Item: Record "LT Y Item";
        Result: Text;
    begin
        if Item.FindSet() then
            repeat
                Result += Format(Item.Id) + '/' + Item.Name + '/' + Format(Item.Qty) + ';';
            until Item.Next() = 0;
        exit(Result);
    end;

    local procedure ImportText(XmlPortId: Integer; Xml: Text): Text
    begin
        Seen.Put('import_text', Xml);
        Seen.Put('import_id', Format(XmlPortId));
        Commit();
        ClearLastError();
        if Codeunit.Run(Codeunit::"BD XP Import Runner") then
            exit('ok');
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure Import(var Observer: Codeunit "Probe Observer"; Name: Text; XmlPortId: Integer; Xml: Text)
    begin
        Seed();
        Observer.Observe(Name, ImportText(XmlPortId, Xml));
        Observer.Observe(Name + ' rows', Rows());
    end;

    [Test]
    procedure BdUseLax_OtherNamespaceMidSequence()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Import(Observer, 'lax', 75553, '<Root><Item><Id>6</Id><Unknown xmlns="urn:other">x</Unknown><Name>six</Name></Item></Root>');
        Import(Observer, 'strict', 75554, '<Root><Item><Id>6</Id><Unknown xmlns="urn:other">x</Unknown><Name>six</Name></Item></Root>');
        Import(Observer, 'lax between items', 75553, '<Root><Item><Id>9</Id><Name>nine</Name></Item><Other xmlns="urn:other"/><Item><Id>10</Id><Name>ten</Name></Item></Root>');
        Import(Observer, 'lax first', 75553, '<Root><Item><Unknown xmlns="urn:other">x</Unknown><Id>11</Id><Name>eleven</Name></Item></Root>');
        Observer.Expect('lax', 'ok');
        Observer.Expect('lax rows', '1/one/5;2/two/6;6/six/0;');
        Observer.Expect('strict', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Unknown'' in namespace ''urn:other''. List of possible elements expected: ''Name''.|XmlPortInvalidXml');
        Observer.Expect('strict rows', '1/one/5;2/two/6;');
        Observer.Expect('lax between items', 'error:Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''Item''. List of possible elements expected: any element in namespace ''##other''.|XmlPortInvalidXml');
        Observer.Expect('lax between items rows', '1/one/5;2/two/6;');
        Observer.Expect('lax first', 'ok');
        Observer.Expect('lax first rows', '1/one/5;2/two/6;11/eleven/0;');
        Observer.Verify();
    end;
}
