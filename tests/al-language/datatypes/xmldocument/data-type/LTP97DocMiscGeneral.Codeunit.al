// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlDocument Remove, GetParent, GetDocument and uninitialised variables
// BC versions: 29 (27 and 28 by CI)

codeunit 57176 "LT P97 Doc Misc General"
{
    Subtype = Test;
    TestPermissions = Disabled;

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

    [TryFunction]
    local procedure TryGetParent(var Doc: XmlDocument; var Found: Boolean)
    var
        P: XmlElement;
    begin
        Found := Doc.GetParent(P);
    end;

    [TryFunction]
    local procedure TryGetDocument(var Doc: XmlDocument; var Found: Boolean; var Same: Text)
    var
        D2: XmlDocument;
    begin
        Found := Doc.GetDocument(D2);
        Same := Ser(D2);
    end;

    [TryFunction]
    local procedure TryGetRoot(var Doc: XmlDocument; var Result: Text)
    var
        Root: XmlElement;
    begin
        Result := Format(Doc.GetRoot(Root));
    end;

    [TryFunction]
    local procedure TryEdit(var Doc: XmlDocument; Op: Integer)
    begin
        case Op of
            1:
                Doc.AddAfterSelf(XmlComment.Create('x'));
            2:
                Doc.AddBeforeSelf(XmlComment.Create('x'));
            3:
                Doc.ReplaceWith(XmlComment.Create('x'));
            4:
                Doc.Add(XmlComment.Create('x'));
            5:
                Doc.AddFirst(XmlComment.Create('x'));
            6:
                Doc.RemoveNodes();
        end;
    end;

    [Test]
    procedure Uninitialised_Document()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Found: Boolean;
        Same: Text;
        R: Text;
        S: Text;
    begin
        if TryRemove(Doc) then
            Observer.Observe('remove', 'ok')
        else
            Observer.ObserveError('remove');
        if TryGetParent(Doc, Found) then
            Observer.Observe('parent', Format(Found))
        else
            Observer.ObserveError('parent');
        if TryGetDocument(Doc, Found, Same) then
            Observer.Observe('document', Format(Found) + '|' + Same)
        else
            Observer.ObserveError('document');
        if TryGetRoot(Doc, R) then
            Observer.Observe('getroot', R)
        else
            Observer.ObserveError('getroot');
        if TryText(Doc, S) then
            Observer.Observe('writeto', S)
        else
            Observer.ObserveError('writeto');
        Observer.Expect('remove|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('remove|code', 'InvalidOperation');
        Observer.Expect('parent', 'No');
        Observer.Expect('document|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('document|code', 'InvalidOperation');
        Observer.Expect('getroot', 'No');
        Observer.Expect('writeto|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('writeto|code', 'InvalidOperation');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryText(var Doc: XmlDocument; var S: Text)
    begin
        Doc.WriteTo(S);
    end;

    [Test]
    procedure Uninitialised_Document_Edits()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        R: Text;
        Op: Integer;
    begin
        for Op := 1 to 6 do begin
            Clear(Doc);
            if TryEdit(Doc, Op) then begin
                if TryText(Doc, R) then
                    Observer.Observe('op' + Format(Op), R)
                else
                    Observer.ObserveError('op' + Format(Op) + '_ser');
            end else
                Observer.ObserveError('op' + Format(Op));
        end;
        Observer.Expect('op1|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('op1|code', 'InvalidOperation');
        Observer.Expect('op2|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('op2|code', 'InvalidOperation');
        Observer.Expect('op3|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('op3|code', 'InvalidOperation');
        Observer.Expect('op4_ser|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('op4_ser|code', 'InvalidOperation');
        Observer.Expect('op5_ser|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('op5_ser|code', 'InvalidOperation');
        Observer.Expect('op6_ser|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('op6_ser|code', 'InvalidOperation');
        Observer.Verify();
    end;
}
