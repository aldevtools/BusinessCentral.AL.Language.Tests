// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlattribute/xmlattribute-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlAttribute Remove, GetParent, GetDocument, ReplaceWith and uninitialised variables, attached, detached and removed
// BC versions: 29 (27 and 28 by CI)

codeunit 57168 "LT P97 Attr Misc Remove"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Ser(E: XmlElement): Text
    var
        S: Text;
    begin
        E.WriteTo(S);
        exit(S);
    end;

    local procedure Build(var Doc: XmlDocument; var Root: XmlElement; var X: XmlAttribute)
    begin
        Doc := XmlDocument.Create();
        Root := XmlElement.Create('r');
        Root.SetAttribute('p', '1');
        Root.SetAttribute('x', '2');
        Root.SetAttribute('q', '3');
        Doc.Add(Root);
        Doc.GetRoot(Root);
        Root.Attributes().Get('x', X);
    end;

    [TryFunction]
    local procedure TryRemove(var X: XmlAttribute)
    begin
        X.Remove();
    end;

    [TryFunction]
    local procedure TryGetParent(var X: XmlAttribute; var P: XmlElement; var Found: Boolean)
    begin
        Found := X.GetParent(P);
    end;

    local procedure ParentText(var Observer: Codeunit "Probe Observer"; Name: Text; var X: XmlAttribute)
    var
        P: XmlElement;
        Found: Boolean;
    begin
        if TryGetParent(X, P, Found) then begin
            Observer.Observe(Name + '_found', Format(Found));
            if Found then
                Observer.Observe(Name + '_name', P.Name());
        end else
            Observer.ObserveError(Name + '_err');
    end;

    [Test]
    procedure Remove_Attached()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Root: XmlElement;
        X: XmlAttribute;
        Q: XmlAttribute;
    begin
        Build(Doc, Root, X);
        Observer.Observe('before', Ser(Root));
        if TryRemove(X) then
            Observer.Observe('removed', Ser(Root))
        else
            Observer.ObserveError('remove');
        Observer.Observe('value_after', X.Value());
        Observer.Observe('name_after', X.Name());
        ParentText(Observer, 'parent_after', X);
        if TryRemove(X) then
            Observer.Observe('removed_twice', Ser(Root))
        else
            Observer.ObserveError('remove_twice');
        Observer.Observe('has_x', Format(Root.Attributes().Get('x', Q)));
        Root.Add(X);
        Observer.Observe('readded', Ser(Root));
        Observer.Expect('before', '<r p="1" x="2" q="3" />');
        Observer.Expect('removed', '<r p="1" q="3" />');
        Observer.Expect('value_after', '2');
        Observer.Expect('name_after', 'x');
        Observer.Expect('parent_after_found', 'No');
        Observer.Expect('remove_twice|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('remove_twice|code', 'InvalidOperation');
        Observer.Expect('has_x', 'No');
        Observer.Expect('readded', '<r p="1" q="3" x="2" />');
        Observer.Verify();
    end;

    [Test]
    procedure Remove_Detached()
    var
        Observer: Codeunit "Probe Observer";
        X: XmlAttribute;
        S: Text;
    begin
        X := XmlAttribute.Create('x', '2');
        if TryRemove(X) then
            Observer.Observe('removed', 'ok')
        else
            Observer.ObserveError('remove');
        X.WriteTo(S);
        Observer.Observe('after', S);
        Observer.Expect('remove|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('remove|code', 'InvalidOperation');
        Observer.Expect('after', 'x="2"');
        Observer.Verify();
    end;

    [Test]
    procedure Remove_FirstMiddleLast()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Root: XmlElement;
        X: XmlAttribute;
    begin
        Build(Doc, Root, X);
        Root.Attributes().Get('p', X);
        X.Remove();
        Observer.Observe('first', Ser(Root));
        Root.Attributes().Get('q', X);
        X.Remove();
        Observer.Observe('last', Ser(Root));
        Root.Attributes().Get('x', X);
        X.Remove();
        Observer.Observe('only', Ser(Root));
        Observer.Observe('count', Format(Root.Attributes().Count()));
        Observer.Expect('first', '<r x="2" q="3" />');
        Observer.Expect('last', '<r x="2" />');
        Observer.Expect('only', '<r />');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;
}
