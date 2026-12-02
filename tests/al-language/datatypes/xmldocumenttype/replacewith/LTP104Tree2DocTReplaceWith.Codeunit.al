// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocumenttype/xmldocumenttype-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table LT P104 Blob where an OutStream is written
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlDocumentType.Remove, GetParent, GetDocument and ReplaceWith
// BC versions: 29 (27 and 28 by CI)

codeunit 57160 "LT P104 Tree2 DocT ReplaceWith"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure MakeNode(var Nd: XmlDocumentType; V: Integer)
    begin
        case V of
            1:
                Nd := XmlDocumentType.Create('r');
            2:
                Nd := XmlDocumentType.Create('r', 'pub');
            3:
                Nd := XmlDocumentType.Create('r', 'pub', 'sys.dtd');
        end;
    end;

    local procedure BuildDoc(var Doc: XmlDocument; var Nd: XmlDocumentType; V: Integer)
    var
        R: XmlElement;
    begin
        MakeNode(Nd, V);
        Doc := XmlDocument.Create();
        R := XmlElement.Create('r');
        R.Add(XmlElement.Create('a'));
        
        R.Add(XmlElement.Create('b'));
        Doc.Add(Nd);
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
    local procedure TryReplace(var Nd: XmlDocumentType; V: Integer)
    begin
        case V of
            1:
                Nd.ReplaceWith(XmlComment.Create('new'));
            2:
                Nd.ReplaceWith(XmlText.Create('txt'));
            3:
                Nd.ReplaceWith(XmlElement.Create('n'));
            4:
                Nd.ReplaceWith(XmlCData.Create('cd'));
            5:
                Nd.ReplaceWith(XmlProcessingInstruction.Create('pi', 'dat'));
            6:
                Nd.ReplaceWith(XmlElement.Create('n1'), XmlElement.Create('n2'));
            7:
                Nd.ReplaceWith('plain text');
            8:
                Nd.ReplaceWith(42);
            9:
                Nd.ReplaceWith(XmlAttribute.Create('at', 'v'));
            10:
                Nd.ReplaceWith(XmlDocument.Create());
            11:
                Nd.ReplaceWith(Nd);
            12:
                Nd.ReplaceWith(XmlDeclaration.Create('1.0', 'utf-8', 'yes'));
            13:
                Nd.ReplaceWith(XmlDocumentType.Create('d'));
            14:
                Nd.ReplaceWith(XmlComment.Create('c1'), XmlText.Create('t2'), XmlElement.Create('e3'));
            15:
                Nd.ReplaceWith('');
        end;
    end;

    local procedure RunReplace(var Observer: Codeunit "Probe Observer"; Name: Text; Variant: Integer; Content: Integer)
    var
        Doc: XmlDocument;
        Nd: XmlDocumentType;
    begin
        BuildDoc(Doc, Nd, Variant);
        if TryReplace(Nd, Content) then
            Observer.Observe(Name, Ser(Doc))
        else
            Observer.ObserveError(Name);
    end;

    local procedure RunReplaceDetached(var Observer: Codeunit "Probe Observer"; Name: Text; Content: Integer)
    var
        Nd: XmlDocumentType;
        S: Text;
    begin
        MakeNode(Nd, 1);
        if TryReplace(Nd, Content) then begin
            Nd.WriteTo(S);
            Observer.Observe(Name, 'ok:' + S);
        end else
            Observer.ObserveError(Name);
    end;

    [Test]
    procedure P104_ReplaceWith_Contents()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunReplace(Observer, 'c1', 1, 1);
        RunReplace(Observer, 'c2', 1, 2);
        RunReplace(Observer, 'c3', 1, 3);
        RunReplace(Observer, 'c4', 1, 4);
        RunReplace(Observer, 'c5', 1, 5);
        RunReplace(Observer, 'c6', 1, 6);
        RunReplace(Observer, 'c7', 1, 7);
        RunReplace(Observer, 'c8', 1, 8);
        RunReplace(Observer, 'c9', 1, 9);
        RunReplace(Observer, 'c10', 1, 10);
        RunReplace(Observer, 'c11', 1, 11);
        RunReplace(Observer, 'c12', 1, 12);
        RunReplace(Observer, 'c13', 1, 13);
        RunReplace(Observer, 'c14', 1, 14);
        RunReplace(Observer, 'c15', 1, 15);
        Observer.Expect('c1', '<?xml version="1.0" encoding="utf-16"?>\r\n<!--new-->\r\n<r>\r\n  <a />\r\n  <b />\r\n</r>');
        Observer.Expect('c2|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('c2|code', 'Argument');
        Observer.Expect('c3|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('c3|code', 'InvalidOperation');
        Observer.Expect('c4|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('c4|code', 'Argument');
        Observer.Expect('c5', '<?xml version="1.0" encoding="utf-16"?>\r\n<?pi dat?>\r\n<r>\r\n  <a />\r\n  <b />\r\n</r>');
        Observer.Expect('c6|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('c6|code', 'InvalidOperation');
        Observer.Expect('c7|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('c7|code', 'Argument');
        Observer.Expect('c8|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('c8|code', 'Argument');
        Observer.Expect('c9|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('c9|code', 'Argument');
        Observer.Expect('c10|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('c10|code', 'Argument');
        Observer.Expect('c11', '<?xml version="1.0" encoding="utf-16"?>\r\n<!DOCTYPE r >\r\n<r>\r\n  <a />\r\n  <b />\r\n</r>');
        Observer.Expect('c12|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('c12|code', 'Argument');
        Observer.Expect('c13', '<?xml version="1.0" encoding="utf-16"?>\r\n<!DOCTYPE d >\r\n<r>\r\n  <a />\r\n  <b />\r\n</r>');
        Observer.Expect('c14|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('c14|code', 'Argument');
        Observer.Expect('c15', '<?xml version="1.0" encoding="utf-16"?>\r\n<r>\r\n  <a />\r\n  <b />\r\n</r>');
        Observer.Verify();
    end;

    [Test]
    procedure P104_ReplaceWith_OtherValues()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunReplace(Observer, 'v2c1', 2, 1);
        RunReplace(Observer, 'v3c1', 3, 1);
        RunReplace(Observer, 'v2c2', 2, 2);
        RunReplace(Observer, 'v3c2', 3, 2);
        RunReplace(Observer, 'v2c6', 2, 6);
        RunReplace(Observer, 'v3c6', 3, 6);
        RunReplace(Observer, 'v2c7', 2, 7);
        RunReplace(Observer, 'v3c7', 3, 7);
        RunReplace(Observer, 'v2c11', 2, 11);
        RunReplace(Observer, 'v3c11', 3, 11);
        Observer.Expect('v2c1', '<?xml version="1.0" encoding="utf-16"?>\r\n<!--new-->\r\n<r>\r\n  <a />\r\n  <b />\r\n</r>');
        Observer.Expect('v3c1', '<?xml version="1.0" encoding="utf-16"?>\r\n<!--new-->\r\n<r>\r\n  <a />\r\n  <b />\r\n</r>');
        Observer.Expect('v2c2|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('v2c2|code', 'Argument');
        Observer.Expect('v3c2|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('v3c2|code', 'Argument');
        Observer.Expect('v2c6|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('v2c6|code', 'InvalidOperation');
        Observer.Expect('v3c6|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('v3c6|code', 'InvalidOperation');
        Observer.Expect('v2c7|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('v2c7|code', 'Argument');
        Observer.Expect('v3c7|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('v3c7|code', 'Argument');
        Observer.Expect('v2c11', '<?xml version="1.0" encoding="utf-16"?>\r\n<!DOCTYPE r PUBLIC "pub" "">\r\n<r>\r\n  <a />\r\n  <b />\r\n</r>');
        Observer.Expect('v3c11', '<?xml version="1.0" encoding="utf-16"?>\r\n<!DOCTYPE r PUBLIC "pub" "sys.dtd">\r\n<r>\r\n  <a />\r\n  <b />\r\n</r>');
        Observer.Verify();
    end;

    [Test]
    procedure P104_ReplaceWith_Detached()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunReplaceDetached(Observer, 'd1', 1);
        RunReplaceDetached(Observer, 'd2', 2);
        RunReplaceDetached(Observer, 'd3', 3);
        RunReplaceDetached(Observer, 'd6', 6);
        RunReplaceDetached(Observer, 'd7', 7);
        RunReplaceDetached(Observer, 'd11', 11);
        RunReplaceDetached(Observer, 'd12', 12);
        RunReplaceDetached(Observer, 'd13', 13);
        Observer.Expect('d1|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('d1|code', 'InvalidOperation');
        Observer.Expect('d2|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('d2|code', 'InvalidOperation');
        Observer.Expect('d3|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('d3|code', 'InvalidOperation');
        Observer.Expect('d6|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('d6|code', 'InvalidOperation');
        Observer.Expect('d7|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('d7|code', 'InvalidOperation');
        Observer.Expect('d11|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('d11|code', 'InvalidOperation');
        Observer.Expect('d12|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('d12|code', 'InvalidOperation');
        Observer.Expect('d13|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('d13|code', 'InvalidOperation');
        Observer.Verify();
    end;
}
