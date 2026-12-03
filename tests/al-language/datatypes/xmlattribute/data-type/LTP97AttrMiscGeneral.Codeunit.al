// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlattribute/xmlattribute-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlAttribute Remove, GetParent, GetDocument, ReplaceWith and uninitialised variables, attached, detached and removed
// BC versions: 29 (27 and 28 by CI)

codeunit 57170 "LT P97 Attr Misc General"
{
    Subtype = Test;
    TestPermissions = Disabled;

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

    [TryFunction]
    local procedure TryGetDocument(var X: XmlAttribute; var D: XmlDocument; var Found: Boolean)
    begin
        Found := X.GetDocument(D);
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

    [TryFunction]
    local procedure TryProp(var X: XmlAttribute; Prop: Integer; var R: Text)
    var
        S: Text;
        Root: XmlElement;
    begin
        case Prop of
            1:
                R := X.Name();
            2:
                R := X.Value();
            3:
                R := X.LocalName();
            4:
                R := X.NamespaceUri();
            5:
                R := X.NamespacePrefix();
            6:
                begin
                    R := Format(X.WriteTo(S));
                    R += '|' + S;
                end;
            7:
                R := Format(X.AsXmlNode().IsXmlAttribute());
            8:
                begin
                    X.Value('changed');
                    R := 'set';
                end;
            9:
                begin
                    X.AddAfterSelf(XmlAttribute.Create('n', '1'));
                    R := 'after';
                end;
            10:
                begin
                    X.AddBeforeSelf(XmlAttribute.Create('n', '1'));
                    R := 'before';
                end;
            11:
                begin
                    X.ReplaceWith(XmlAttribute.Create('n', '1'));
                    R := 'replace';
                end;
            12:
                begin
                    Root := XmlElement.Create('r');
                    Root.Add(X);
                    Root.WriteTo(R);
                end;
        end;
    end;

    [Test]
    procedure Uninitialised_Attribute()
    var
        Observer: Codeunit "Probe Observer";
        X: XmlAttribute;
        P: XmlElement;
        Found: Boolean;
        R: Text;
        Prop: Integer;
    begin
        if TryRemove(X) then
            Observer.Observe('remove', 'ok')
        else
            Observer.ObserveError('remove');
        if TryGetParent(X, P, Found) then
            Observer.Observe('parent', Format(Found))
        else
            Observer.ObserveError('parent');
        DocText(Observer, 'd', X);
        for Prop := 1 to 12 do begin
            Clear(X);
            R := '';
            if TryProp(X, Prop, R) then
                Observer.Observe('prop' + Format(Prop), R)
            else
                Observer.ObserveError('prop' + Format(Prop));
        end;
        Observer.Expect('remove|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('remove|code', 'NotInitialized');
        Observer.Expect('parent|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('parent|code', 'NotInitialized');
        Observer.Expect('d_err|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('d_err|code', 'NotInitialized');
        Observer.Expect('prop1|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.');
        Observer.Expect('prop1|code', 'NotInitialized');
        Observer.Expect('prop2|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.');
        Observer.Expect('prop2|code', 'NotInitialized');
        Observer.Expect('prop3|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.');
        Observer.Expect('prop3|code', 'NotInitialized');
        Observer.Expect('prop4|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.');
        Observer.Expect('prop4|code', 'NotInitialized');
        Observer.Expect('prop5|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.');
        Observer.Expect('prop5|code', 'NotInitialized');
        Observer.Expect('prop6|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('prop6|code', 'NotInitialized');
        Observer.Expect('prop7', 'Yes');
        Observer.Expect('prop8|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.');
        Observer.Expect('prop8|code', 'NotInitialized');
        Observer.Expect('prop9|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('prop9|code', 'NotInitialized');
        Observer.Expect('prop10|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('prop10|code', 'NotInitialized');
        Observer.Expect('prop11|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('prop11|code', 'NotInitialized');
        Observer.Expect('prop12|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.');
        Observer.Expect('prop12|code', 'NotInitialized');
        Observer.Verify();
    end;
}
