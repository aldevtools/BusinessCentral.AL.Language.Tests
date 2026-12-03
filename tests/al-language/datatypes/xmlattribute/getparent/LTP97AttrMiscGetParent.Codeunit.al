// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlattribute/xmlattribute-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlAttribute Remove, GetParent, GetDocument, ReplaceWith and uninitialised variables, attached, detached and removed
// BC versions: 29 (27 and 28 by CI)

codeunit 57169 "LT P97 Attr Misc GetParent"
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
    local procedure TryGetParent(var X: XmlAttribute; var P: XmlElement; var Found: Boolean)
    begin
        Found := X.GetParent(P);
    end;

    [TryFunction]
    local procedure TryGetDocument(var X: XmlAttribute; var D: XmlDocument; var Found: Boolean)
    begin
        Found := X.GetDocument(D);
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

    local procedure DocText(var Observer: Codeunit "Probe Observer"; Name: Text; var X: XmlAttribute)
    var
        D: XmlDocument;
        Found: Boolean;
        S: Text;
    begin
        if TryGetDocument(X, D, Found) then begin
            Observer.Observe(Name + '_found', Format(Found));
            if Found then begin
                D.WriteTo(S);
                Observer.Observe(Name + '_doc', S);
            end;
        end else
            Observer.ObserveError(Name + '_err');
    end;

    [Test]
    procedure GetParent_GetDocument_States()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Root: XmlElement;
        X: XmlAttribute;
        Loose: XmlElement;
    begin
        Build(Doc, Root, X);
        ParentText(Observer, 'attached', X);
        DocText(Observer, 'attached', X);
        X.Remove();
        ParentText(Observer, 'removed', X);
        DocText(Observer, 'removed', X);
        X := XmlAttribute.Create('y', '1');
        ParentText(Observer, 'detached', X);
        DocText(Observer, 'detached', X);
        Loose := XmlElement.Create('loose');
        Loose.Add(X);
        ParentText(Observer, 'loose', X);
        DocText(Observer, 'loose', X);
        Observer.Expect('attached_found', 'Yes');
        Observer.Expect('attached_name', 'r');
        Observer.Expect('attached_found', 'Yes');
        Observer.Expect('attached_doc', '<?xml version="1.0" encoding="utf-16"?>\r\n<r p="1" x="2" q="3" />');
        Observer.Expect('removed_found', 'No');
        Observer.Expect('removed_found', 'No');
        Observer.Expect('detached_found', 'No');
        Observer.Expect('detached_found', 'No');
        Observer.Expect('loose_found', 'Yes');
        Observer.Expect('loose_name', 'loose');
        Observer.Expect('loose_found', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure GetParent_AfterReplaceAndMove()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Root: XmlElement;
        X: XmlAttribute;
        Y: XmlAttribute;
        Other: XmlElement;
    begin
        Build(Doc, Root, X);
        Y := XmlAttribute.Create('y', '9');
        X.ReplaceWith(Y);
        Observer.Observe('replaced', Ser(Root));
        ParentText(Observer, 'old', X);
        ParentText(Observer, 'new', Y);
        Other := XmlElement.Create('other');
        Y.Remove();
        Other.Add(Y);
        ParentText(Observer, 'moved', Y);
        Observer.Observe('other', Ser(Other));
        Observer.Observe('root', Ser(Root));
        Observer.Expect('replaced', '<r p="1" y="9" q="3" />');
        Observer.Expect('old_found', 'No');
        Observer.Expect('new_found', 'Yes');
        Observer.Expect('new_name', 'r');
        Observer.Expect('moved_found', 'Yes');
        Observer.Expect('moved_name', 'other');
        Observer.Expect('other', '<other y="9" />');
        Observer.Expect('root', '<r p="1" q="3" />');
        Observer.Verify();
    end;
}
