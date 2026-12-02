// Observe-only probes (writer A). Rows: XML WriteTo shape, whitespace, adjacent text, add parent copy/share, root/parent,
// XPath, ReadFrom invalid, DocumentType, ReadFrom(InStream).
codeunit 57062 "PA Xml Contracts Add"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Vis(T: Text): Text
    var
        Lf: Text;
        Cr: Text;
        Tb: Text;
    begin
        Lf[1] := 10;
        Cr[1] := 13;
        Tb[1] := 9;
        T := T.Replace(Cr, '<CR>');
        T := T.Replace(Lf, '<LF>');
        T := T.Replace(Tb, '<TAB>');
        exit(T);
    end;

    local procedure Written(Doc: XmlDocument): Text
    var
        T: Text;
    begin
        Doc.WriteTo(T);
        exit(Vis(T));
    end;

    [Test]
    procedure Add_NodeWithParent_CopyOrShare()
    var
        O: Codeunit "Probe Observer";
        D1: XmlDocument;
        D2: XmlDocument;
        R1: XmlElement;
        R2: XmlElement;
        C: XmlElement;
        Nodes: XmlNodeList;
        N: XmlNode;
    begin
        R1 := XmlElement.Create('r1');
        R2 := XmlElement.Create('r2');
        C := XmlElement.Create('c');
        R1.Add(C);
        R2.Add(C);
        C.SetAttribute('late', '1');
        D1.Add(R1);
        D2.Add(R2);
        O.Observe('d1_after_second_add', Written(D1));
        O.Observe('d2_after_second_add', Written(D2));
        O.Observe('r1_children', Format(R1.GetChildNodes().Count()));
        R1.GetChildNodes().Get(1, N);
        N.AsXmlElement().SetAttribute('viaparent', '1');
        O.Observe('d1_after_parent_side_change', Written(D1));
        O.Observe('d2_after_parent_side_change', Written(D2));
        O.Expect('d1_after_second_add', '<?xml version="1.0" encoding="utf-16"?><CR><LF><r1><CR><LF>  <c late="1" /><CR><LF></r1>');
        O.Expect('d2_after_second_add', '<?xml version="1.0" encoding="utf-16"?><CR><LF><r2><CR><LF>  <c /><CR><LF></r2>');
        O.Expect('r1_children', '1');
        O.Expect('d1_after_parent_side_change', '<?xml version="1.0" encoding="utf-16"?><CR><LF><r1><CR><LF>  <c late="1" viaparent="1" /><CR><LF></r1>');
        O.Expect('d2_after_parent_side_change', '<?xml version="1.0" encoding="utf-16"?><CR><LF><r2><CR><LF>  <c /><CR><LF></r2>');
        O.Verify();
    end;

    [Test]
    procedure Add_SecondRoot_Error()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
    begin
        Doc.Add(XmlElement.Create('a'));
        asserterror Doc.Add(XmlElement.Create('b'));
        O.ObserveError('second_root');
        O.Expect('second_root|text', 'The requested operation cannot be performed in this context.');
        O.Expect('second_root|code', 'InvalidOperation');
        O.Verify();
    end;

    [Test]
    procedure Add_AttributeTwice_Error()
    var
        O: Codeunit "Probe Observer";
        E: XmlElement;
        A: XmlAttribute;
    begin
        E := XmlElement.Create('e');
        E.Add(XmlAttribute.Create('x', '1'));
        asserterror E.Add(XmlAttribute.Create('x', '2'));
        O.ObserveError('same_attribute_name_twice');
        A := XmlAttribute.Create('y', '1');
        E.Add(A);
        asserterror E.Add(A);
        O.ObserveError('same_attribute_instance_twice');
        O.Expect('same_attribute_name_twice|text', 'The requested operation cannot be performed in this context.');
        O.Expect('same_attribute_name_twice|code', 'InvalidOperation');
        O.Expect('same_attribute_instance_twice|text', 'The requested operation cannot be performed in this context.');
        O.Expect('same_attribute_instance_twice|code', 'InvalidOperation');
        O.Verify();
    end;

    [Test]
    procedure Add_NodeIntoWrongContainer_Error()
    var
        O: Codeunit "Probe Observer";
        Doc: XmlDocument;
        Doc2: XmlDocument;
        E: XmlElement;
    begin
        E := XmlElement.Create('e');
        asserterror E.Add(XmlDocument.Create());
        O.ObserveError('document_into_element_via_add_node');
        Doc.Add(XmlElement.Create('r'));
        asserterror Doc.Add(XmlText.Create('text at doc level'));
        O.ObserveError('text_into_document_with_root');
        asserterror Doc.Add(XmlAttribute.Create('a', 'b'));
        O.ObserveError('attribute_into_document');
        O.Expect('document_into_element_via_add_node|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        O.Expect('document_into_element_via_add_node|code', 'Argument');
        O.Expect('text_into_document_with_root|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        O.Expect('text_into_document_with_root|code', 'Argument');
        O.Expect('attribute_into_document|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        O.Expect('attribute_into_document|code', 'Argument');
        O.Verify();
    end;
}
