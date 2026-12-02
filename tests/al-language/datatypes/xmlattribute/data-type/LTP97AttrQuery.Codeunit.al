// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlattribute/xmlattribute-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlAttribute SelectNodes and SelectSingleNode with and without a namespace manager, relative XPath from an attribute, attached and detached, and invalid paths
// BC versions: 29 (27 and 28 by CI)

codeunit 74804 "LT P97 Attr Query"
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
    local procedure TrySelectNodes(var X: XmlAttribute; XPath: Text; var Result: Text)
    var
        L: XmlNodeList;
        Found: Boolean;
    begin
        Found := X.SelectNodes(XPath, L);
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

    local procedure NodesObs(var Observer: Codeunit "Probe Observer"; Name: Text; var X: XmlAttribute; XPath: Text)
    var
        R: Text;
    begin
        if TrySelectNodes(X, XPath, R) then
            Observer.Observe(Name, R)
        else
            Observer.ObserveError(Name);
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
    procedure Select_Detached()
    var
        Observer: Codeunit "Probe Observer";
        X: XmlAttribute;
    begin
        X := XmlAttribute.Create('x', '2');
        NodesObs(Observer, 'n_self', X, '.');
        NodesObs(Observer, 'n_parent', X, '..');
        NodesObs(Observer, 'n_root', X, '/');
        NodesObs(Observer, 'n_ancestor', X, 'ancestor::*');
        NodesObs(Observer, 'n_attrs', X, '@*');
        SingleObs(Observer, 's_self', X, '.');
        SingleObs(Observer, 's_parent', X, '..');
        SingleObs(Observer, 's_root', X, '/');
        SingleObs(Observer, 's_none', X, 'zzz');
        Observer.Expect('n_self', 'No|count=0:');
        Observer.Expect('n_parent', 'No|count=0:');
        Observer.Expect('n_root', 'No|count=0:');
        Observer.Expect('n_ancestor', 'No|count=0:');
        Observer.Expect('n_attrs', 'No|count=0:');
        Observer.Expect('s_self', 'No|');
        Observer.Expect('s_parent', 'No|');
        Observer.Expect('s_root', 'No|');
        Observer.Expect('s_none', 'No|');
        Observer.Verify();
    end;

    [Test]
    procedure Select_InvalidPaths()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        X: XmlAttribute;
    begin
        Build(Doc, X);
        NodesObs(Observer, 'n_empty', X, '');
        NodesObs(Observer, 'n_bracket', X, '[[');
        NodesObs(Observer, 'n_slashes', X, '///');
        NodesObs(Observer, 'n_count_fn', X, 'count(../c)');
        NodesObs(Observer, 'n_string_fn', X, 'string(.)');
        NodesObs(Observer, 'n_unknown_prefix', X, '../zz:c');
        NodesObs(Observer, 'n_unknown_fn', X, 'nofunction()');
        SingleObs(Observer, 's_empty', X, '');
        SingleObs(Observer, 's_bracket', X, '[[');
        SingleObs(Observer, 's_count_fn', X, 'count(../c)');
        SingleObs(Observer, 's_unknown_prefix', X, '../zz:c');
        SingleObs(Observer, 's_blank', X, ' ');
        Observer.Expect('n_empty', 'No|count=0:');
        Observer.Expect('n_bracket', 'No|count=0:');
        Observer.Expect('n_slashes', 'No|count=0:');
        Observer.Expect('n_count_fn', 'No|count=0:');
        Observer.Expect('n_string_fn', 'No|count=0:');
        Observer.Expect('n_unknown_prefix', 'No|count=0:');
        Observer.Expect('n_unknown_fn', 'No|count=0:');
        Observer.Expect('s_empty', 'No|');
        Observer.Expect('s_bracket', 'No|');
        Observer.Expect('s_count_fn', 'No|');
        Observer.Expect('s_unknown_prefix', 'No|');
        Observer.Expect('s_blank', 'No|');
        Observer.Verify();
    end;

    [Test]
    procedure Select_Uninitialised()
    var
        Observer: Codeunit "Probe Observer";
        X: XmlAttribute;
    begin
        NodesObs(Observer, 'nodes', X, '.');
        SingleObs(Observer, 'single', X, '.');
        NodesObs(Observer, 'nodes_empty', X, '');
        Observer.Expect('nodes|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('nodes|code', 'NotInitialized');
        Observer.Expect('single|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('single|code', 'NotInitialized');
        Observer.Expect('nodes_empty|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('nodes_empty|code', 'NotInitialized');
        Observer.Verify();
    end;
}
