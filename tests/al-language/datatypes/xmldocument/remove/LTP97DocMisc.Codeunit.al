// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlDocument Remove, GetParent, GetDocument and uninitialised variables
// BC versions: 29 (27 and 28 by CI)

codeunit 74806 "LT P97 Doc Misc"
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
    local procedure TryRemove(var Doc: XmlDocument)
    begin
        Doc.Remove();
    end;

    [Test]
    procedure Remove_Variants()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        V: Integer;
    begin
        for V := 1 to 3 do begin
            Build(Doc, V);
            if TryRemove(Doc) then
                Observer.Observe('v' + Format(V), 'ok:' + Ser(Doc))
            else
                Observer.ObserveError('v' + Format(V));
        end;
        Observer.Expect('v1|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('v1|code', 'InvalidOperation');
        Observer.Expect('v2|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('v2|code', 'InvalidOperation');
        Observer.Expect('v3|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('v3|code', 'InvalidOperation');
        Observer.Verify();
    end;

    [Test]
    procedure Remove_Twice()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
    begin
        Build(Doc, 1);
        if TryRemove(Doc) then
            Observer.Observe('first', 'ok')
        else
            Observer.ObserveError('first');
        if TryRemove(Doc) then
            Observer.Observe('second', 'ok')
        else
            Observer.ObserveError('second');
        Observer.Expect('first|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('first|code', 'InvalidOperation');
        Observer.Expect('second|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('second|code', 'InvalidOperation');
        Observer.Verify();
    end;
}
