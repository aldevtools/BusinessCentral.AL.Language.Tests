// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlprocessinginstruction/xmlprocessinginstruction-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table LT P104 Blob where an OutStream is written
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlProcessingInstruction.Remove, GetParent, GetDocument and ReplaceWith
// BC versions: 29 (27 and 28 by CI)

codeunit 57163 "LT P104 Tree2 PI GetParent"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure MakeNode(var Nd: XmlProcessingInstruction; V: Integer)
    begin
        case V of
            1:
                Nd := XmlProcessingInstruction.Create('tgt', 'dat');
            2:
                Nd := XmlProcessingInstruction.Create('tgt', 'a<b>&"q"');
            3:
                Nd := XmlProcessingInstruction.Create('tgt', '');
        end;
    end;

    local procedure BuildDoc(var Doc: XmlDocument; var Nd: XmlProcessingInstruction; V: Integer)
    var
        R: XmlElement;
    begin
        MakeNode(Nd, V);
        Doc := XmlDocument.Create();
        R := XmlElement.Create('r');
        R.Add(XmlElement.Create('a'));
        R.Add(Nd);
        R.Add(XmlElement.Create('b'));
        
        Doc.Add(R);
    end;

    local procedure Ser(var Doc: XmlDocument): Text
    var
        S: Text;
    begin
        Doc.WriteTo(S);
        exit(S);
    end;

    [TryFunction]
    local procedure TryParent(var Nd: XmlProcessingInstruction; var Found: Boolean; var Name: Text)
    var
        P: XmlElement;
    begin
        Found := Nd.GetParent(P);
        if Found then
            Name := P.Name();
    end;

    [TryFunction]
    local procedure TryDocument(var Nd: XmlProcessingInstruction; var Found: Boolean; var Result: Text)
    var
        D: XmlDocument;
    begin
        Found := Nd.GetDocument(D);
        if Found then
            Result := Ser(D);
    end;

    local procedure Parent(var Observer: Codeunit "Probe Observer"; var Nd: XmlProcessingInstruction; Name: Text)
    var
        Found: Boolean;
        PName: Text;
    begin
        if TryParent(Nd, Found, PName) then
            Observer.Observe(Name, Format(Found) + ':' + PName)
        else
            Observer.ObserveError(Name);
    end;

    local procedure DocOf(var Observer: Codeunit "Probe Observer"; var Nd: XmlProcessingInstruction; Name: Text)
    var
        Found: Boolean;
        S: Text;
    begin
        if TryDocument(Nd, Found, S) then
            Observer.Observe(Name, Format(Found) + ':' + S)
        else
            Observer.ObserveError(Name);
    end;

    [Test]
    procedure P104_GetParent_GetDocument()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Nd: XmlProcessingInstruction;
        V: Integer;
    begin
        MakeNode(Nd, 1);
        Parent(Observer, Nd, 'detached_parent');
        DocOf(Observer, Nd, 'detached_doc');
        for V := 1 to 3 do begin
            BuildDoc(Doc, Nd, V);
            Parent(Observer, Nd, 'parent' + Format(V));
            DocOf(Observer, Nd, 'doc' + Format(V));
        end;
        Observer.Expect('detached_parent', 'No:');
        Observer.Expect('detached_doc', 'No:');
        Observer.Expect('parent1', 'Yes:r');
        Observer.Expect('doc1', 'Yes:<?xml version="1.0" encoding="utf-16"?>\r\n<r>\r\n  <a />\r\n  <?tgt dat?>\r\n  <b />\r\n</r>');
        Observer.Expect('parent2', 'Yes:r');
        Observer.Expect('doc2', 'Yes:<?xml version="1.0" encoding="utf-16"?>\r\n<r>\r\n  <a />\r\n  <?tgt a<b>&"q"?>\r\n  <b />\r\n</r>');
        Observer.Expect('parent3', 'Yes:r');
        Observer.Expect('doc3', 'Yes:<?xml version="1.0" encoding="utf-16"?>\r\n<r>\r\n  <a />\r\n  <?tgt?>\r\n  <b />\r\n</r>');
        Observer.Verify();
    end;

    [Test]
    procedure P104_GetParent_DocumentLevel()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Nd: XmlProcessingInstruction;
        Same: Boolean;
        S1: Text;
        S2: Text;
        D: XmlDocument;
    begin
        BuildDoc(Doc, Nd, 1);
        if Nd.GetDocument(D) then begin
            D.WriteTo(S2);
            Doc.WriteTo(S1);
            Same := S1 = S2;
        end;
        Observer.Observe('same_doc', Format(Same));
        Observer.Expect('same_doc', 'Yes');
        Observer.Verify();
    end;
}
