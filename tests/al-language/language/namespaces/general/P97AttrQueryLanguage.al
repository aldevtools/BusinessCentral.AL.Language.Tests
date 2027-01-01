// Split from P97AttrQuery.al (corpus restructure): the tests of this file that belong to language/namespaces/general.

codeunit 50196 "LT P97 Attr Query Lang"
{
    Subtype = Test;
    TestPermissions = Disabled;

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
}
