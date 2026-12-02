// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlDocument Remove, GetParent, GetDocument and uninitialised variables
// BC versions: 29 (27 and 28 by CI)

codeunit 57175 "LT P97 Doc Misc GetDocument"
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

    local procedure Ser(var Doc: XmlDocument): Text
    var
        S: Text;
    begin
        Doc.WriteTo(S);
        exit(S);
    end;

    [TryFunction]
    local procedure TryGetDocument(var Doc: XmlDocument; var Found: Boolean; var Same: Text)
    var
        D2: XmlDocument;
    begin
        Found := Doc.GetDocument(D2);
        Same := Ser(D2);
    end;

    [Test]
    procedure GetDocument_Variants()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Found: Boolean;
        Same: Text;
        V: Integer;
    begin
        for V := 1 to 3 do begin
            Build(Doc, V);
            Same := '';
            if TryGetDocument(Doc, Found, Same) then
                Observer.Observe('v' + Format(V), Format(Found) + '|' + Same + '|' + Format(Same = Ser(Doc)))
            else
                Observer.ObserveError('v' + Format(V));
        end;
        Observer.Expect('v1', 'Yes|<?xml version="1.0" encoding="utf-16"?>\r\n<r />|Yes');
        Observer.Expect('v2|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('v2|code', 'InvalidOperation');
        Observer.Expect('v3', 'Yes|<?xml version="1.0" encoding="utf-8" standalone="yes"?>\r\n<!--lead-->\r\n<r>\r\n  <c />\r\n</r>|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GetDocument_ReturnsTheSameInstance()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        D2: XmlDocument;
        Root: XmlElement;
    begin
        Build(Doc, 1);
        Doc.GetDocument(D2);
        D2.GetRoot(Root);
        Root.SetAttribute('touched', 'yes');
        Observer.Observe('original', Ser(Doc));
        Observer.Observe('copy', Ser(D2));
        Observer.Expect('original', '<?xml version="1.0" encoding="utf-16"?>\r\n<r touched="yes" />');
        Observer.Expect('copy', '<?xml version="1.0" encoding="utf-16"?>\r\n<r touched="yes" />');
        Observer.Verify();
    end;
}
