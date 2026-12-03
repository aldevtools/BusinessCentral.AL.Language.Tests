// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlprocessinginstruction/xmlprocessinginstruction-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table LT P104 Blob where an OutStream is written
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlProcessingInstruction.Remove, GetParent, GetDocument and ReplaceWith
// BC versions: 29 (27 and 28 by CI)

codeunit 71812 "LT P104 Tree2 PI"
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
    local procedure TryRemove(var Nd: XmlProcessingInstruction)
    begin
        Nd.Remove();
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

    local procedure RemoveIt(var Observer: Codeunit "Probe Observer"; var Nd: XmlProcessingInstruction; Name: Text)
    begin
        if TryRemove(Nd) then
            Observer.Observe(Name, 'ok')
        else
            Observer.ObserveError(Name);
    end;

    [Test]
    procedure P104_Remove_InDoc()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Nd: XmlProcessingInstruction;
        S: Text;
        V: Integer;
    begin
        for V := 1 to 3 do begin
            BuildDoc(Doc, Nd, V);
            RemoveIt(Observer, Nd, 'rm' + Format(V));
            Observer.Observe('doc' + Format(V), Ser(Doc));
            Parent(Observer, Nd, 'parent' + Format(V));
            DocOf(Observer, Nd, 'document' + Format(V));
            Nd.WriteTo(S);
            Observer.Observe('node' + Format(V), S);
        end;
        Observer.Expect('rm1', 'ok');
        Observer.Expect('doc1', '<?xml version="1.0" encoding="utf-16"?>\r\n<r>\r\n  <a />\r\n  <b />\r\n</r>');
        Observer.Expect('parent1', 'No:');
        Observer.Expect('document1', 'No:');
        Observer.Expect('node1', '<?tgt dat?>');
        Observer.Expect('rm2', 'ok');
        Observer.Expect('doc2', '<?xml version="1.0" encoding="utf-16"?>\r\n<r>\r\n  <a />\r\n  <b />\r\n</r>');
        Observer.Expect('parent2', 'No:');
        Observer.Expect('document2', 'No:');
        Observer.Expect('node2', '<?tgt a<b>&"q"?>');
        Observer.Expect('rm3', 'ok');
        Observer.Expect('doc3', '<?xml version="1.0" encoding="utf-16"?>\r\n<r>\r\n  <a />\r\n  <b />\r\n</r>');
        Observer.Expect('parent3', 'No:');
        Observer.Expect('document3', 'No:');
        Observer.Expect('node3', '<?tgt?>');
        Observer.Verify();
    end;

    [Test]
    procedure P104_Remove_Twice_And_Detached()
    var
        Observer: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Nd: XmlProcessingInstruction;
    begin
        BuildDoc(Doc, Nd, 1);
        RemoveIt(Observer, Nd, 'first');
        RemoveIt(Observer, Nd, 'second');
        Observer.Observe('doc', Ser(Doc));
        MakeNode(Nd, 1);
        RemoveIt(Observer, Nd, 'detached');
        Parent(Observer, Nd, 'detached_parent');
        DocOf(Observer, Nd, 'detached_doc');
        Observer.Expect('first', 'ok');
        Observer.Expect('second|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('second|code', 'InvalidOperation');
        Observer.Expect('doc', '<?xml version="1.0" encoding="utf-16"?>\r\n<r>\r\n  <a />\r\n  <b />\r\n</r>');
        Observer.Expect('detached|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('detached|code', 'InvalidOperation');
        Observer.Expect('detached_parent', 'No:');
        Observer.Expect('detached_doc', 'No:');
        Observer.Verify();
    end;

    [Test]
    procedure P104_Remove_Uninitialised()
    var
        Observer: Codeunit "Probe Observer";
        Nd: XmlProcessingInstruction;
    begin
        RemoveIt(Observer, Nd, 'rm');
        Parent(Observer, Nd, 'parent');
        DocOf(Observer, Nd, 'doc');
        Observer.Expect('rm|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('rm|code', 'NotInitialized');
        Observer.Expect('parent|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('parent|code', 'NotInitialized');
        Observer.Expect('doc|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('doc|code', 'NotInitialized');
        Observer.Verify();
    end;
}
