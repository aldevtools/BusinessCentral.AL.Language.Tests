// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlDocument Remove, GetParent, GetDocument and uninitialised variables
// BC versions: 29 (27 and 28 by CI)

codeunit 57177 "LT P97 Doc Misc GetParent"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Build(var Doc: XmlDocument; Variant: Integer)
    begin
        Doc := XmlDocument.Create();
        case Variant of
            1:
                Doc.Add(XmlElement.Create('r'));
            3:
                begin
                    Doc.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-8', 'yes'));
                    Doc.Add(XmlComment.Create('lead'));
                    Doc.Add(XmlElement.Create('r', XmlElement.Create('c')));
                end;
        end;
    end;

    [TryFunction]
    local procedure TryGetParent(var Doc: XmlDocument; var Found: Boolean)
    var
        P: XmlElement;
    begin
        Found := Doc.GetParent(P);
    end;

    [Test]
    procedure GetParent_Variants()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Found: Boolean;
        V: Integer;
    begin
        for V := 1 to 3 do begin
            Build(Doc, V);
            if TryGetParent(Doc, Found) then
                Observer.Observe('v' + Format(V), Format(Found))
            else
                Observer.ObserveError('v' + Format(V));
        end;
        Observer.Expect('v1', 'No');
        Observer.Expect('v2', 'No');
        Observer.Expect('v3', 'No');
        Observer.Verify();
    end;
}
