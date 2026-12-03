// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-writeto-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 76824
// Probe: written against a BC service tier (standalone extension first, then the corpus CI legs); every literal asserted below is what that tier produced.
//   BC 27.5, 28.5 and 29.0 gave the same result for every observation.
// Facts: where WriteTo raises for a character XML 1.0 does not allow (see xml/XmlInvalidChars.al for the text, attribute value, CDATA, comment and processing
//   instruction data under an element), for the other places a character can sit: a namespace URI, a namespace declaration, a processing instruction
//   target, the XmlDeclaration, the document type, a comment and a processing instruction at the top of a document, an element and an attribute name; for the
//   receivers XmlText, XmlNode, XmlComment, XmlCData, XmlProcessingInstruction and XmlAttribute with Text and OutStream; and the state after the error
//   (the Text variable, the length of the stream). Every observation is named by the list of code points that gave one result (the value is ok with the
//   length, or the error text and code); 9 (tab) and 127 are valid.
//   Results (identical on 27.5, 28.5 and 29.0):
//   - The NavNCLArgumentException text and code Argument are raised for a character in a namespace URI of an element or an attribute, in a namespace
//     declaration, in the subset and the public identifier of a document type, in a comment and a processing instruction data at the top of a
//     document, and for every receiver listed above (XmlText, XmlNode of an element, of a text and of a document, XmlComment, XmlCData,
//     XmlProcessingInstruction, XmlAttribute, with Text and with OutStream), also for a document with an XmlDeclaration.
//   - Not raised: a character in the encoding and the standalone value of an XmlDeclaration (written as given).
//   - A character in an element name, an attribute name or a processing instruction target raises an Xml:Xml error already at the call that builds
//     the node (Create, SetAttribute), not at WriteTo (tab and U+007F too), with the text 'The ''<char>'' character, hexadecimal value 0x.., cannot
//     be included in a name.' at line 0 and position 3.
//   - After an error WriteTo(Text) leaves the Text variable as it was. WriteTo(OutStream) has already written the part before the character:
//     the stream is longer than before the call and the next write continues after it.
// BC versions: 27, 28, 29

codeunit 76824 "LT Xml WriteTo Errors"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Codes(): List of [Integer]
    var
        L: List of [Integer];
    begin
        L.AddRange(1, 9, 11, 31, 127, 65534, 65535);
        exit(L);
    end;

    local procedure Ch(Code: Integer): Text
    var
        C: Text[1];
    begin
        C[1] := Code;
        exit(C);
    end;

    local procedure Ranges(Codes: List of [Integer]): Text
    var
        Result: Text;
        I: Integer;
        Start: Integer;
        Prev: Integer;
        Continues: Boolean;
    begin
        if Codes.Count() = 0 then
            exit('');
        Start := Codes.Get(1);
        Prev := Start;
        for I := 2 to Codes.Count() + 1 do begin
            if I <= Codes.Count() then
                Continues := Codes.Get(I) = Prev + 1
            else
                Continues := false;
            if Continues then
                Prev := Codes.Get(I)
            else begin
                if Result <> '' then
                    Result += ',';
                if Prev = Start then
                    Result += Format(Start)
                else
                    Result += Format(Start) + '-' + Format(Prev);
                if I <= Codes.Count() then begin
                    Start := Codes.Get(I);
                    Prev := Start;
                end;
            end;
        end;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryOp(Op: Integer; V: Text; var Result: Text)
    var
        Doc: XmlDocument;
        Elem: XmlElement;
        Node: XmlNode;
        Txt: XmlText;
        Attr: XmlAttribute;
        CData: XmlCData;
        Comment: XmlComment;
        PI: XmlProcessingInstruction;
        DocType: XmlDocumentType;
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        S: Text;
    begin
        Result := 'ok';
        case Op of
            1:
                begin
                    Elem := XmlElement.Create('a', 'urn:' + V, 'xy');
                    Elem.WriteTo(S);
                end;
            2:
                begin
                    Doc := XmlDocument.Create();
                    Doc.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-8', ''));
                    Doc.Add(XmlElement.Create('a', '', V));
                    Doc.WriteTo(S);
                end;
            3:
                begin
                    Doc := XmlDocument.Create();
                    Doc.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-8', ''));
                    Doc.Add(XmlElement.Create('a', 'urn:' + V, 'xy'));
                    Doc.WriteTo(S);
                end;
            4:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.SetAttribute('b', 'urn:' + V, '1');
                    Elem.WriteTo(S);
                end;
            5:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.Add(XmlAttribute.CreateNamespaceDeclaration('p', 'urn:' + V));
                    Elem.WriteTo(S);
                end;
            6:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.Add(XmlProcessingInstruction.Create('t' + V, 'data'));
                    Elem.WriteTo(S);
                end;
            7:
                begin
                    Doc := XmlDocument.Create();
                    Doc.SetDeclaration(XmlDeclaration.Create('1.0', V, ''));
                    Doc.Add(XmlElement.Create('a'));
                    Doc.WriteTo(S);
                end;
            8:
                begin
                    Doc := XmlDocument.Create();
                    Doc.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-8', V));
                    Doc.Add(XmlElement.Create('a'));
                    Doc.WriteTo(S);
                end;
            9:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(XmlDocumentType.Create('a', V, 'sys', ''));
                    Doc.Add(XmlElement.Create('a'));
                    Doc.WriteTo(S);
                end;
            10:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(XmlDocumentType.Create('a', 'pub', 'sys', V));
                    Doc.Add(XmlElement.Create('a'));
                    Doc.WriteTo(S);
                end;
            11:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(XmlComment.Create(V));
                    Doc.Add(XmlElement.Create('a'));
                    Doc.WriteTo(S);
                end;
            12:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(XmlProcessingInstruction.Create('t', V));
                    Doc.Add(XmlElement.Create('a'));
                    Doc.WriteTo(S);
                end;
            13:
                begin
                    Elem := XmlElement.Create('a' + V);
                    Elem.WriteTo(S);
                end;
            14:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.SetAttribute('b' + V, '1');
                    Elem.WriteTo(S);
                end;
            15:
                begin
                    Txt := XmlText.Create(V);
                    TempBlob.CreateOutStream(OutS);
                    Txt.WriteTo(OutS);
                    Result := 'ok blob=' + Format(TempBlob.Length());
                end;
            16:
                begin
                    Node := XmlElement.Create('a', '', V).AsXmlNode();
                    TempBlob.CreateOutStream(OutS);
                    Node.WriteTo(OutS);
                    Result := 'ok blob=' + Format(TempBlob.Length());
                end;
            17:
                begin
                    Node := XmlText.Create(V).AsXmlNode();
                    TempBlob.CreateOutStream(OutS);
                    Node.WriteTo(OutS);
                    Result := 'ok blob=' + Format(TempBlob.Length());
                end;
            18:
                begin
                    Node := XmlText.Create(V).AsXmlNode();
                    Node.WriteTo(S);
                end;
            19:
                begin
                    Comment := XmlComment.Create(V);
                    Comment.WriteTo(S);
                end;
            20:
                begin
                    CData := XmlCData.Create(V);
                    CData.WriteTo(S);
                end;
            21:
                begin
                    PI := XmlProcessingInstruction.Create('t', V);
                    PI.WriteTo(S);
                end;
            22:
                begin
                    Attr := XmlAttribute.Create('b', V);
                    Attr.WriteTo(S);
                end;
            23:
                begin
                    Comment := XmlComment.Create(V);
                    TempBlob.CreateOutStream(OutS);
                    Comment.WriteTo(OutS);
                    Result := 'ok blob=' + Format(TempBlob.Length());
                end;
            24:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(XmlElement.Create('a', '', V));
                    Node := Doc.AsXmlNode();
                    Node.WriteTo(S);
                end;
        end;
        if (Result = 'ok') and (StrLen(S) > 0) then
            Result := 'ok len=' + Format(StrLen(S));
    end;

    local procedure Run(Name: Text; Op: Integer)
    var
        Groups: Dictionary of [Text, List of [Integer]];
        Members: List of [Integer];
        Code: Integer;
        Result: Text;
        Grp: Text;
    begin
        foreach Code in Codes() do begin
            Clear(Result);
            ClearLastError();
            if TryOp(Op, 'x' + Ch(Code) + 'y', Result) then
                Grp := Result
            else
                Grp := 'E[' + GetLastErrorText() + '|' + GetLastErrorCode() + ']';
            ClearLastError();
            Grp := Grp.Replace(Ch(127), '<U+007F>');
            if not Groups.Get(Grp, Members) then
                Clear(Members);
            Members.Add(Code);
            Groups.Set(Grp, Members);
        end;
        foreach Grp in Groups.Keys() do begin
            Groups.Get(Grp, Members);
            Observer.Observe(Name + ' codes ' + Ranges(Members), Grp);
        end;
    end;

    [Test]
    procedure NamespaceUri_Element_WriteTo()
    begin
        Run('ns_element', 1);
        Observer.Expect('ns_element codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('ns_element codes 9', 'ok len=29');
        Observer.Expect('ns_element codes 127', 'ok len=25');
        Observer.Verify();
    end;

    [Test]
    procedure Document_WithDeclaration_CharInText()
    begin
        Run('decl_text', 2);
        Observer.Expect('decl_text codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('decl_text codes 9,127', 'ok len=64');
        Observer.Verify();
    end;

    [Test]
    procedure Document_WithDeclaration_CharInNamespaceUri()
    begin
        Run('decl_ns', 3);
        Observer.Expect('decl_ns codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('decl_ns codes 9', 'ok len=83');
        Observer.Expect('decl_ns codes 127', 'ok len=79');
        Observer.Verify();
    end;

    [Test]
    procedure NamespaceUri_Attribute_WriteTo()
    begin
        Run('ns_attr', 4);
        Observer.Expect('ns_attr codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('ns_attr codes 9', 'ok len=37');
        Observer.Expect('ns_attr codes 127', 'ok len=33');
        Observer.Verify();
    end;

    [Test]
    procedure NamespaceDeclaration_WriteTo()
    begin
        Run('ns_decl', 5);
        Observer.Expect('ns_decl codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('ns_decl codes 9', 'ok len=27');
        Observer.Expect('ns_decl codes 127', 'ok len=23');
        Observer.Verify();
    end;

    [Test]
    procedure ProcessingInstruction_Target_WriteTo()
    begin
        Run('pi_target', 6);
        Observer.Expect('pi_target codes 1', 'E[The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('pi_target codes 9', 'E[The following exception was encountered when processing XML data: ''The ''\t'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('pi_target codes 11', 'E[The following exception was encountered when processing XML data: ''The ''\u000B'' character, hexadecimal value 0x0B, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('pi_target codes 31', 'E[The following exception was encountered when processing XML data: ''The ''\u001F'' character, hexadecimal value 0x1F, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('pi_target codes 127', 'E[The following exception was encountered when processing XML data: ''The ''<U+007F>'' character, hexadecimal value 0x7F, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('pi_target codes 65534', 'E[The following exception was encountered when processing XML data: ''The ''\uFFFE'' character, hexadecimal value 0xFFFE, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('pi_target codes 65535', 'E[The following exception was encountered when processing XML data: ''The ''\uFFFF'' character, hexadecimal value 0xFFFF, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Verify();
    end;

    [Test]
    procedure Declaration_Encoding_WriteTo()
    begin
        Run('decl_encoding', 7);
        Observer.Expect('decl_encoding codes 1,9,11,31,127,65534-65535', 'ok len=57');
        Observer.Verify();
    end;

    [Test]
    procedure Declaration_Standalone_WriteTo()
    begin
        Run('decl_standalone', 8);
        Observer.Expect('decl_standalone codes 1,9,11,31,127,65534-65535', 'ok len=62');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentType_PublicId_WriteTo()
    begin
        Run('doctype_public', 9);
        Observer.Expect('doctype_public codes 1,9,11,31,127,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Verify();
    end;

    [Test]
    procedure DocumentType_Subset_WriteTo()
    begin
        Run('doctype_subset', 10);
        Observer.Expect('doctype_subset codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('doctype_subset codes 9,127', 'ok len=84');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TopLevel_Comment_WriteTo()
    begin
        Run('top_comment', 11);
        Observer.Expect('top_comment codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('top_comment codes 9,127', 'ok len=58');
        Observer.Verify();
    end;

    [Test]
    procedure Document_TopLevel_ProcessingInstruction_WriteTo()
    begin
        Run('top_pi', 12);
        Observer.Expect('top_pi codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('top_pi codes 9,127', 'ok len=57');
        Observer.Verify();
    end;

    [Test]
    procedure ElementName_WriteTo()
    begin
        Run('element_name', 13);
        Observer.Expect('element_name codes 1', 'E[The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('element_name codes 9', 'E[The following exception was encountered when processing XML data: ''The ''\t'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('element_name codes 11', 'E[The following exception was encountered when processing XML data: ''The ''\u000B'' character, hexadecimal value 0x0B, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('element_name codes 31', 'E[The following exception was encountered when processing XML data: ''The ''\u001F'' character, hexadecimal value 0x1F, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('element_name codes 127', 'E[The following exception was encountered when processing XML data: ''The ''<U+007F>'' character, hexadecimal value 0x7F, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('element_name codes 65534', 'E[The following exception was encountered when processing XML data: ''The ''\uFFFE'' character, hexadecimal value 0xFFFE, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('element_name codes 65535', 'E[The following exception was encountered when processing XML data: ''The ''\uFFFF'' character, hexadecimal value 0xFFFF, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Verify();
    end;

    [Test]
    procedure AttributeName_WriteTo()
    begin
        Run('attribute_name', 14);
        Observer.Expect('attribute_name codes 1', 'E[The following exception was encountered when processing XML data: ''The ''\u0001'' character, hexadecimal value 0x01, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('attribute_name codes 9', 'E[The following exception was encountered when processing XML data: ''The ''\t'' character, hexadecimal value 0x09, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('attribute_name codes 11', 'E[The following exception was encountered when processing XML data: ''The ''\u000B'' character, hexadecimal value 0x0B, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('attribute_name codes 31', 'E[The following exception was encountered when processing XML data: ''The ''\u001F'' character, hexadecimal value 0x1F, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('attribute_name codes 127', 'E[The following exception was encountered when processing XML data: ''The ''<U+007F>'' character, hexadecimal value 0x7F, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('attribute_name codes 65534', 'E[The following exception was encountered when processing XML data: ''The ''\uFFFE'' character, hexadecimal value 0xFFFE, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Expect('attribute_name codes 65535', 'E[The following exception was encountered when processing XML data: ''The ''\uFFFF'' character, hexadecimal value 0xFFFF, cannot be included in a name.'' at line 0 and position 3.|Xml:Xml]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlText_WriteTo_OutStream()
    begin
        Run('text_stream', 15);
        Observer.Expect('text_stream codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('text_stream codes 9,127', 'ok blob=6');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNode_Element_WriteTo_OutStream()
    begin
        Run('node_element_stream', 16);
        Observer.Expect('node_element_stream codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('node_element_stream codes 9,127', 'ok blob=13');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNode_Text_WriteTo_OutStream()
    begin
        Run('node_text_stream', 17);
        Observer.Expect('node_text_stream codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('node_text_stream codes 9,127', 'ok blob=6');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNode_Text_WriteTo_Text()
    begin
        Run('node_text_text', 18);
        Observer.Expect('node_text_text codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('node_text_text codes 9,127', 'ok len=3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlComment_WriteTo_Text()
    begin
        Run('comment_text', 19);
        Observer.Expect('comment_text codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('comment_text codes 9,127', 'ok len=10');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCData_WriteTo_Text()
    begin
        Run('cdata_text', 20);
        Observer.Expect('cdata_text codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('cdata_text codes 9,127', 'ok len=15');
        Observer.Verify();
    end;

    [Test]
    procedure XmlProcessingInstruction_WriteTo_Text()
    begin
        Run('pi_text', 21);
        Observer.Expect('pi_text codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('pi_text codes 9,127', 'ok len=9');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttribute_WriteTo_Text()
    begin
        Run('attribute_text', 22);
        Observer.Expect('attribute_text codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('attribute_text codes 9', 'ok len=11');
        Observer.Expect('attribute_text codes 127', 'ok len=7');
        Observer.Verify();
    end;

    [Test]
    procedure XmlComment_WriteTo_OutStream()
    begin
        Run('comment_stream', 23);
        Observer.Expect('comment_stream codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('comment_stream codes 9,127', 'ok blob=13');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNode_Document_WriteTo_Text()
    begin
        Run('node_document_text', 24);
        Observer.Expect('node_document_text codes 1,11,31,65534-65535', 'E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]');
        Observer.Expect('node_document_text codes 9,127', 'ok len=51');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryName(Form: Integer; Bad: Text; WriteToo: Boolean)
    var
        Elem: XmlElement;
        S: Text;
    begin
        case Form of
            1:
                Elem := XmlElement.Create('a' + Bad);
            2:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.SetAttribute('b' + Bad, '1');
                end;
            3:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.Add(XmlProcessingInstruction.Create('t' + Bad, 'data'));
                end;
            4:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.Add(XmlAttribute.Create('b' + Bad, '1'));
                end;
        end;
        if WriteToo then
            Elem.WriteTo(S);
    end;

    local procedure NameStage(Name: Text; Form: Integer)
    var
        Created: Boolean;
        Written: Boolean;
    begin
        ClearLastError();
        Created := TryName(Form, Ch(1), false);
        ClearLastError();
        Written := TryName(Form, Ch(1), true);
        Observer.Observe(Name, 'without WriteTo raised=' + Format(not Created) + ', with WriteTo raised=' + Format(not Written));
    end;

    [Test]
    procedure Names_Raise_At_Create_Or_WriteTo()
    begin
        NameStage('element name', 1);
        NameStage('attribute name SetAttribute', 2);
        NameStage('PI target', 3);
        NameStage('attribute name XmlAttribute.Create', 4);
        Observer.Expect('element name', 'without WriteTo raised=Yes, with WriteTo raised=Yes');
        Observer.Expect('attribute name SetAttribute', 'without WriteTo raised=Yes, with WriteTo raised=Yes');
        Observer.Expect('PI target', 'without WriteTo raised=Yes, with WriteTo raised=Yes');
        Observer.Expect('attribute name XmlAttribute.Create', 'without WriteTo raised=Yes, with WriteTo raised=Yes');
        Observer.Verify();
    end;

    local procedure Tree(Bad: Text) Elem: XmlElement
    begin
        Elem := XmlElement.Create('a');
        Elem.Add(XmlElement.Create('b', '', 'ok'));
        Elem.Add(XmlElement.Create('c', '', 'x' + Bad + 'y'));
    end;

    [TryFunction]
    local procedure TryTextState(Form: Integer; Bad: Text; var S: Text)
    var
        Doc: XmlDocument;
        Txt: XmlText;
    begin
        case Form of
            1:
                Tree(Bad).WriteTo(S);
            2:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(Tree(Bad));
                    Doc.WriteTo(S);
                end;
            3:
                Tree(Bad).AsXmlNode().WriteTo(S);
            4:
                begin
                    Txt := XmlText.Create('x' + Bad + 'y');
                    Txt.WriteTo(S);
                end;
        end;
    end;

    [TryFunction]
    local procedure TryStreamState(Form: Integer; Bad: Text; var OutS: OutStream)
    var
        Doc: XmlDocument;
        Txt: XmlText;
    begin
        case Form of
            1:
                Tree(Bad).WriteTo(OutS);
            2:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(Tree(Bad));
                    Doc.WriteTo(OutS);
                end;
            3:
                Tree(Bad).AsXmlNode().WriteTo(OutS);
            4:
                begin
                    Txt := XmlText.Create('x' + Bad + 'y');
                    Txt.WriteTo(OutS);
                end;
        end;
    end;

    local procedure TextState(Name: Text; Form: Integer)
    var
        S: Text;
        Ok: Boolean;
    begin
        S := 'old';
        ClearLastError();
        Ok := TryTextState(Form, Ch(1), S);
        Observer.Observe(Name + ' bad', Format(Ok) + ' S=' + S + ' len=' + Format(StrLen(S)));
        ClearLastError();
        S := 'old';
        Ok := TryTextState(Form, 'ok', S);
        Observer.Observe(Name + ' valid', Format(Ok) + ' S=' + S + ' len=' + Format(StrLen(S)));
    end;

    local procedure StreamState(Name: Text; Form: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Ok: Boolean;
        Before: Integer;
        After: Integer;
        Later: Integer;
    begin
        TempBlob.CreateOutStream(OutS);
        OutS.WriteText('abc');
        Before := TempBlob.Length();
        ClearLastError();
        Ok := TryStreamState(Form, Ch(1), OutS);
        After := TempBlob.Length();
        OutS.WriteText('z');
        Later := TempBlob.Length();
        Observer.Observe(Name + ' bad', Format(Ok) + ' before=' + Format(Before) + ' after=' + Format(After) + ' later=' + Format(Later));
        ClearLastError();
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        OutS.WriteText('abc');
        Ok := TryStreamState(Form, 'ok', OutS);
        Observer.Observe(Name + ' valid', Format(Ok) + ' after=' + Format(TempBlob.Length()));
    end;

    [Test]
    procedure State_Text_Variable()
    begin
        TextState('element', 1);
        TextState('document', 2);
        TextState('node', 3);
        TextState('xmltext', 4);
        Observer.Expect('element bad', 'No S=old len=3');
        Observer.Expect('element valid', 'Yes S=<a>\r\n  <b>ok</b>\r\n  <c>xoky</c>\r\n</a> len=37');
        Observer.Expect('document bad', 'No S=old len=3');
        Observer.Expect('document valid', 'Yes S=<?xml version="1.0" encoding="utf-16"?>\r\n<a>\r\n  <b>ok</b>\r\n  <c>xoky</c>\r\n</a> len=78');
        Observer.Expect('node bad', 'No S=old len=3');
        Observer.Expect('node valid', 'Yes S=<a>\r\n  <b>ok</b>\r\n  <c>xoky</c>\r\n</a> len=37');
        Observer.Expect('xmltext bad', 'No S=old len=3');
        Observer.Expect('xmltext valid', 'Yes S=xoky len=4');
        Observer.Verify();
    end;

    [Test]
    procedure State_OutStream_Length()
    begin
        StreamState('element', 1);
        StreamState('document', 2);
        StreamState('node', 3);
        StreamState('xmltext', 4);
        Observer.Expect('element bad', 'No before=3 after=26 later=26');
        Observer.Expect('element valid', 'Yes after=40');
        Observer.Expect('document bad', 'No before=3 after=66 later=66');
        Observer.Expect('document valid', 'Yes after=80');
        Observer.Expect('node bad', 'No before=3 after=26 later=26');
        Observer.Expect('node valid', 'Yes after=40');
        Observer.Expect('xmltext bad', 'No before=3 after=3 later=4');
        Observer.Expect('xmltext valid', 'Yes after=7');
        Observer.Verify();
    end;
}
