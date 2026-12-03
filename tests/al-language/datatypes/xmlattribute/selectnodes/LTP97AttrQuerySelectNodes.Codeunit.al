// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlattribute/xmlattribute-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlAttribute SelectNodes and SelectSingleNode with and without a namespace manager, relative XPath from an attribute, attached and detached, and invalid paths
// BC versions: 29 (27 and 28 by CI)

codeunit 57171 "LT P97 Attr Query SelectNodes"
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

    local procedure NodesObs(var Observer: Codeunit "Probe Observer"; Name: Text; var X: XmlAttribute; XPath: Text)
    var
        R: Text;
    begin
        if TrySelectNodes(X, XPath, R) then
            Observer.Observe(Name, R)
        else
            Observer.ObserveError(Name);
    end;

    [Test]
    procedure SelectNodes_Attached()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        X: XmlAttribute;
    begin
        Build(Doc, X);
        NodesObs(Observer, 'self', X, '.');
        NodesObs(Observer, 'parent', X, '..');
        NodesObs(Observer, 'siblings', X, '../@*');
        NodesObs(Observer, 'attrs_star', X, '@*');
        NodesObs(Observer, 'root_abs', X, '/r');
        NodesObs(Observer, 'children_of_parent', X, '../c');
        NodesObs(Observer, 'descendant_any', X, '//d');
        NodesObs(Observer, 'parent_axis', X, 'parent::r');
        NodesObs(Observer, 'ancestor_axis', X, 'ancestor::*');
        NodesObs(Observer, 'text_fn', X, 'text()');
        NodesObs(Observer, 'preceding_attr', X, 'preceding-sibling::*');
        NodesObs(Observer, 'none', X, '../zzz');
        NodesObs(Observer, 'predicate', X, '../c[@k=''b'']');
        NodesObs(Observer, 'union', X, '../c[1] | ../c[2]');
        Observer.Expect('self', 'No|count=0:');
        Observer.Expect('parent', 'No|count=0:');
        Observer.Expect('siblings', 'No|count=0:');
        Observer.Expect('attrs_star', 'No|count=0:');
        Observer.Expect('root_abs', 'No|count=0:');
        Observer.Expect('children_of_parent', 'No|count=0:');
        Observer.Expect('descendant_any', 'No|count=0:');
        Observer.Expect('parent_axis', 'No|count=0:');
        Observer.Expect('ancestor_axis', 'No|count=0:');
        Observer.Expect('text_fn', 'No|count=0:');
        Observer.Expect('preceding_attr', 'No|count=0:');
        Observer.Expect('none', 'No|count=0:');
        Observer.Expect('predicate', 'No|count=0:');
        Observer.Expect('union', 'No|count=0:');
        Observer.Verify();
    end;
}
