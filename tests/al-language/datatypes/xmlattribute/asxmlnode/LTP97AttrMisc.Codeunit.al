// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlattribute/xmlattribute-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlAttribute Remove, GetParent, GetDocument, ReplaceWith and uninitialised variables, attached, detached and removed
// BC versions: 29 (27 and 28 by CI)

codeunit 74803 "LT P97 Attr Misc"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Writer SL (2026-10-25): AsXmlNode() of an unassigned variable of each node kind (prop7 above pins IsXmlAttribute for XmlAttribute):
    // which Is* flags the node gives, and what reading it does.
    local procedure Flags(N: XmlNode): Text
    begin
        exit(Format(N.IsXmlAttribute()) + ',' + Format(N.IsXmlCData()) + ',' + Format(N.IsXmlComment()) + ',' + Format(N.IsXmlDeclaration()) + ',' +
            Format(N.IsXmlDocument()) + ',' + Format(N.IsXmlDocumentType()) + ',' + Format(N.IsXmlElement()) + ',' +
            Format(N.IsXmlProcessingInstruction()) + ',' + Format(N.IsXmlText()));
    end;

    [TryFunction]
    local procedure TryAsNode(Kind: Integer; var N: XmlNode)
    var
        A: XmlAttribute;
        T: XmlText;
        C: XmlCData;
        Cm: XmlComment;
        E: XmlElement;
        Pi: XmlProcessingInstruction;
        Dt: XmlDocumentType;
        D: XmlDocument;
    begin
        case Kind of
            1:
                N := A.AsXmlNode();
            2:
                N := T.AsXmlNode();
            3:
                N := C.AsXmlNode();
            4:
                N := Cm.AsXmlNode();
            5:
                N := E.AsXmlNode();
            6:
                N := Pi.AsXmlNode();
            7:
                N := Dt.AsXmlNode();
            8:
                N := D.AsXmlNode();
        end;
    end;

    [TryFunction]
    local procedure TryUse(var N: XmlNode; Use: Integer; var R: Text)
    var
        S: Text;
        P: XmlElement;
    begin
        case Use of
            1:
                begin
                    N.WriteTo(S);
                    R := S;
                end;
            2:
                R := Format(N.GetParent(P));
            3:
                R := N.AsXmlAttribute().Name();
            4:
                R := N.AsXmlText().Value();
            5:
                R := N.AsXmlElement().Name();
            6:
                R := Format(Flags(N.AsXmlAttribute().AsXmlNode()));
        end;
    end;

    local procedure RunAsNodeKinds(var Observer: Codeunit "Probe Observer"; FromKind: Integer; ToKind: Integer)
    var
        N: XmlNode;
        Kind: Integer;
        Use: Integer;
        R: Text;
    begin
        for Kind := FromKind to ToKind do begin
            Clear(N);
            if TryAsNode(Kind, N) then begin
                Observer.Observe('k' + Format(Kind), Flags(N));
                for Use := 1 to 6 do begin
                    R := '';
                    if TryUse(N, Use, R) then
                        Observer.Observe('k' + Format(Kind) + 'u' + Format(Use), R)
                    else
                        Observer.ObserveError('k' + Format(Kind) + 'u' + Format(Use));
                end;
            end else
                Observer.ObserveError('k' + Format(Kind));
        end;
    end;

    [Test]
    procedure Uninitialised_AsXmlNode_Attribute_Text()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAsNodeKinds(Observer, 1, 2);
        Observer.Expect('k1', 'Yes,No,No,No,No,No,No,No,No');
        Observer.Expect('k1u1|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('k1u1|code', 'NotInitialized');
        Observer.Expect('k1u2|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('k1u2|code', 'NotInitialized');
        Observer.Expect('k1u3|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.');
        Observer.Expect('k1u3|code', 'NotInitialized');
        Observer.Expect('k1u4|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute to Microsoft.Dynamics.Nav.Runtime.NavXmlText.');
        Observer.Expect('k1u4|code', 'Conversion');
        Observer.Expect('k1u5|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute to Microsoft.Dynamics.Nav.Runtime.NavXmlElement.');
        Observer.Expect('k1u5|code', 'Conversion');
        Observer.Expect('k1u6', 'Yes,No,No,No,No,No,No,No,No');
        Observer.Expect('k2', 'No,No,No,No,No,No,No,No,Yes');
        Observer.Expect('k2u1|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('k2u1|code', 'NotInitialized');
        Observer.Expect('k2u2|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('k2u2|code', 'NotInitialized');
        Observer.Expect('k2u3|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlText to Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute.');
        Observer.Expect('k2u3|code', 'Conversion');
        Observer.Expect('k2u4|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlText variable not initialized.');
        Observer.Expect('k2u4|code', 'NotInitialized');
        Observer.Expect('k2u5|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlText to Microsoft.Dynamics.Nav.Runtime.NavXmlElement.');
        Observer.Expect('k2u5|code', 'Conversion');
        Observer.Expect('k2u6|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlText to Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute.');
        Observer.Expect('k2u6|code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure Uninitialised_AsXmlNode_CData_Comment()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAsNodeKinds(Observer, 3, 4);
        Observer.Expect('k3', 'No,Yes,No,No,No,No,No,No,No');
        Observer.Expect('k3u1|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('k3u1|code', 'NotInitialized');
        Observer.Expect('k3u2|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('k3u2|code', 'NotInitialized');
        Observer.Expect('k3u3|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlCData to Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute.');
        Observer.Expect('k3u3|code', 'Conversion');
        Observer.Expect('k3u4|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlCData to Microsoft.Dynamics.Nav.Runtime.NavXmlText.');
        Observer.Expect('k3u4|code', 'Conversion');
        Observer.Expect('k3u5|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlCData to Microsoft.Dynamics.Nav.Runtime.NavXmlElement.');
        Observer.Expect('k3u5|code', 'Conversion');
        Observer.Expect('k3u6|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlCData to Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute.');
        Observer.Expect('k3u6|code', 'Conversion');
        Observer.Expect('k4', 'No,No,Yes,No,No,No,No,No,No');
        Observer.Expect('k4u1|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('k4u1|code', 'NotInitialized');
        Observer.Expect('k4u2|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('k4u2|code', 'NotInitialized');
        Observer.Expect('k4u3|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlComment to Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute.');
        Observer.Expect('k4u3|code', 'Conversion');
        Observer.Expect('k4u4|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlComment to Microsoft.Dynamics.Nav.Runtime.NavXmlText.');
        Observer.Expect('k4u4|code', 'Conversion');
        Observer.Expect('k4u5|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlComment to Microsoft.Dynamics.Nav.Runtime.NavXmlElement.');
        Observer.Expect('k4u5|code', 'Conversion');
        Observer.Expect('k4u6|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlComment to Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute.');
        Observer.Expect('k4u6|code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure Uninitialised_AsXmlNode_Element_ProcessingInstruction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAsNodeKinds(Observer, 5, 6);
        Observer.Expect('k5', 'No,No,No,No,No,No,Yes,No,No');
        Observer.Expect('k5u1|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('k5u1|code', 'NotInitialized');
        Observer.Expect('k5u2|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('k5u2|code', 'NotInitialized');
        Observer.Expect('k5u3|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlElement to Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute.');
        Observer.Expect('k5u3|code', 'Conversion');
        Observer.Expect('k5u4|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlElement to Microsoft.Dynamics.Nav.Runtime.NavXmlText.');
        Observer.Expect('k5u4|code', 'Conversion');
        Observer.Expect('k5u5|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.');
        Observer.Expect('k5u5|code', 'NotInitialized');
        Observer.Expect('k5u6|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlElement to Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute.');
        Observer.Expect('k5u6|code', 'Conversion');
        Observer.Expect('k6', 'No,No,No,No,No,No,No,Yes,No');
        Observer.Expect('k6u1|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('k6u1|code', 'NotInitialized');
        Observer.Expect('k6u2|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('k6u2|code', 'NotInitialized');
        Observer.Expect('k6u3|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlProcessingInstruction to Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute.');
        Observer.Expect('k6u3|code', 'Conversion');
        Observer.Expect('k6u4|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlProcessingInstruction to Microsoft.Dynamics.Nav.Runtime.NavXmlText.');
        Observer.Expect('k6u4|code', 'Conversion');
        Observer.Expect('k6u5|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlProcessingInstruction to Microsoft.Dynamics.Nav.Runtime.NavXmlElement.');
        Observer.Expect('k6u5|code', 'Conversion');
        Observer.Expect('k6u6|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlProcessingInstruction to Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute.');
        Observer.Expect('k6u6|code', 'Conversion');
        Observer.Verify();
    end;

    [Test]
    procedure Uninitialised_AsXmlNode_DocumentType_Document()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAsNodeKinds(Observer, 7, 8);
        Observer.Expect('k7', 'No,No,No,No,No,Yes,No,No,No');
        Observer.Expect('k7u1|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('k7u1|code', 'NotInitialized');
        Observer.Expect('k7u2|text', 'Microsoft.Dynamics.Nav.Runtime.NavXmlNode variable not initialized.');
        Observer.Expect('k7u2|code', 'NotInitialized');
        Observer.Expect('k7u3|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlDocumentType to Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute.');
        Observer.Expect('k7u3|code', 'Conversion');
        Observer.Expect('k7u4|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlDocumentType to Microsoft.Dynamics.Nav.Runtime.NavXmlText.');
        Observer.Expect('k7u4|code', 'Conversion');
        Observer.Expect('k7u5|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlDocumentType to Microsoft.Dynamics.Nav.Runtime.NavXmlElement.');
        Observer.Expect('k7u5|code', 'Conversion');
        Observer.Expect('k7u6|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlDocumentType to Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute.');
        Observer.Expect('k7u6|code', 'Conversion');
        Observer.Expect('k8', 'No,No,No,No,Yes,No,No,No,No');
        Observer.Expect('k8u1|text', 'The requested operation cannot be performed in this context.');
        Observer.Expect('k8u1|code', 'InvalidOperation');
        Observer.Expect('k8u2', 'No');
        Observer.Expect('k8u3|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlDocument to Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute.');
        Observer.Expect('k8u3|code', 'Conversion');
        Observer.Expect('k8u4|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlDocument to Microsoft.Dynamics.Nav.Runtime.NavXmlText.');
        Observer.Expect('k8u4|code', 'Conversion');
        Observer.Expect('k8u5|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlDocument to Microsoft.Dynamics.Nav.Runtime.NavXmlElement.');
        Observer.Expect('k8u5|code', 'Conversion');
        Observer.Expect('k8u6|text', 'Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavXmlDocument to Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute.');
        Observer.Expect('k8u6|code', 'Conversion');
        Observer.Verify();
    end;
}
