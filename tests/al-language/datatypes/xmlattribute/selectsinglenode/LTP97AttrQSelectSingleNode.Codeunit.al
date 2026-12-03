// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlattribute/xmlattribute-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlAttribute SelectNodes and SelectSingleNode with and without a namespace manager, relative XPath from an attribute, attached and detached, and invalid paths
// BC versions: 29 (27 and 28 by CI)

codeunit 57172 "LT P97 Attr Q SelectSingleNode"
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
    procedure SelectSingleNode_Attached()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        X: XmlAttribute;
    begin
        Build(Doc, X);
        SingleObs(Observer, 'self', X, '.');
        SingleObs(Observer, 'parent', X, '..');
        SingleObs(Observer, 'first_sibling_attr', X, '../@*');
        SingleObs(Observer, 'root_abs', X, '/r');
        SingleObs(Observer, 'first_child_c', X, '../c');
        SingleObs(Observer, 'deep', X, '//d');
        SingleObs(Observer, 'none', X, '../zzz');
        SingleObs(Observer, 'doc_root', X, '/');
        SingleObs(Observer, 'ancestor', X, 'ancestor::r');
        SingleObs(Observer, 'attr_value_pred', X, '../c[@k=''b'']/d');
        Observer.Expect('self', 'No|');
        Observer.Expect('parent', 'No|');
        Observer.Expect('first_sibling_attr', 'No|');
        Observer.Expect('root_abs', 'No|');
        Observer.Expect('first_child_c', 'No|');
        Observer.Expect('deep', 'No|');
        Observer.Expect('none', 'No|');
        Observer.Expect('doc_root', 'No|');
        Observer.Expect('ancestor', 'No|');
        Observer.Expect('attr_value_pred', 'No|');
        Observer.Verify();
    end;
}
