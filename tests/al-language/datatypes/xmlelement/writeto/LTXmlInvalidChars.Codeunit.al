// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-writeto-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 76820
// Probe: written against a BC service tier (standalone extension first, then the corpus CI legs); every literal asserted below is what that tier produced.
//   BC 27.5, 28.5 and 29.0 gave the same result for every observation.
// Facts: which characters XML 1.0 does not allow are refused by the Xml types, and at which call. Every observation is the list of code points
//   that gave one result (ok, or the error text and code); -1 is a valid surrogate pair, -2 a reversed pair (low half, then high half).
//   - Creating never raises: XmlElement.Create with such text, XmlText, XmlAttribute, XmlCData, XmlComment and XmlProcessingInstruction Create,
//     SetAttribute and Add of a node all accept U+0001..U+0008, U+000B, U+000C, U+000E..U+001F, the lone surrogate halves, U+FFFE and U+FFFF,
//     and the value reads back unchanged.
//   - Writing raises the same error for those characters: XmlElement.WriteTo (Text and OutStream), XmlNode.WriteTo, XmlText.WriteTo and
//     XmlDocument.WriteTo (Text and OutStream), for text, attribute values, CDATA, comments and processing instructions alike:
//     'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.' with error code Argument.
//     datatypes/xmldocument/data-type/XmlDocReadWrite.al:878 pins the document form for U+0001, U+000B and a lone high surrogate; this file adds the other call forms
//     and the other characters. The lengths show that tab, LF and CR in an attribute value are written as character references.
//   - Valid and written without error: tab, LF, CR, U+007F, U+0080, U+009F, U+00A0, U+D7FF, U+E000, U+FFFD and a valid surrogate pair.
//   - A Text cannot hold U+0000: assigning code 0 to a Text character gives a text without it (see Nul_Is_Not_Held_By_Text), so the
//     U+0000 entry in the lists above is the plain text xy.
//   - XmlDocument.ReadFrom of text or an attribute value that holds U+0001..U+0008, U+000B, U+000C, U+000E..U+001F, U+FFFE or U+FFFF
//     raises an Xml error (code Xml:Xml, text starting "The following exception was encountered when processing XML data") that names the
//     character as "is an invalid character" and by its hexadecimal value.
//   - The lone surrogate halves (U+D800, U+DBFF, U+DC00, U+DFFF) and the reversed pair behave like the other invalid characters in every
//     operation above; they are observed in the tests named *_LoneHalves, apart from the other code points, because a runner may refuse them
//     (al-runner issue 10071) and must still run the rest.
//   - datatypes/text/data-type/XmlReadFromErrors.al has the full ReadFrom error texts, datatypes/xmlelement/writeto/XmlWriteToErrors.al the other places a character can sit and the state after
//     the error.
// BC versions: 27, 28, 29

codeunit 76820 "LT Xml Invalid Chars"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Codes(): List of [Integer]
    var
        L: List of [Integer];
        I: Integer;
    begin
        for I := 0 to 31 do
            L.Add(I);
        // -1: a valid surrogate pair. The lone halves and the reversed pair are in LoneCodes() and their own tests (issue 10071).
        L.AddRange(127, 128, 159, 160, 55295, 57344, 65533, 65534, 65535, -1);
        exit(L);
    end;

    local procedure LoneCodes(): List of [Integer]
    var
        L: List of [Integer];
    begin
        // the lone surrogate halves U+D800, U+DBFF, U+DC00, U+DFFF and -2: a reversed pair (low half, then high half)
        L.AddRange(55296, 56319, 56320, 57343, -2);
        exit(L);
    end;

    local procedure MakeValue(Code: Integer): Text
    var
        C: Text[2];
    begin
        case Code of
            -1:
                begin
                    C[1] := 55357;
                    C[2] := 56832;
                end;
            -2:
                begin
                    C[1] := 56832;
                    C[2] := 55357;
                end;
            else
                C[1] := Code;
        end;
        if Code < 0 then
            exit('x' + C + 'y');
        exit('x' + CopyStr(C, 1, 1) + 'y');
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

    local procedure Out(Elem: XmlElement): Text
    var
        S: Text;
    begin
        Elem.WriteTo(S);
        exit('len=' + Format(StrLen(S)));
    end;

    [TryFunction]
    local procedure TryOp(Op: Integer; Value: Text; var Result: Text)
    var
        Doc: XmlDocument;
        Elem: XmlElement;
        Node: XmlNode;
        Txt: XmlText;
        Attr: XmlAttribute;
        CData: XmlCData;
        Comment: XmlComment;
        PI: XmlProcessingInstruction;
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        S: Text;
    begin
        Result := 'ok';
        case Op of
            1:
                begin
                    Elem := XmlElement.Create('a', '', Value);
                    Result := 'ok inner=' + Format(Elem.InnerText() = Value);
                end;
            2:
                Result := 'ok ' + Out(XmlElement.Create('a', '', Value));
            3:
                begin
                    Elem := XmlElement.Create('a', '', Value);
                    TempBlob.CreateOutStream(OutS);
                    Elem.WriteTo(OutS);
                    Result := 'ok blob=' + Format(TempBlob.Length());
                end;
            4:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(XmlElement.Create('a', '', Value));
                    Doc.WriteTo(S);
                    Result := 'ok len=' + Format(StrLen(S));
                end;
            5:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(XmlElement.Create('a', '', Value));
                    TempBlob.CreateOutStream(OutS);
                    Doc.WriteTo(OutS);
                    Result := 'ok blob=' + Format(TempBlob.Length());
                end;
            6:
                begin
                    Elem := XmlElement.Create('a', '', Value);
                    Node := Elem.AsXmlNode();
                    Node.WriteTo(S);
                    Result := 'ok len=' + Format(StrLen(S));
                end;
            7:
                begin
                    Txt := XmlText.Create(Value);
                    Result := 'ok value=' + Format(Txt.Value() = Value);
                end;
            8:
                begin
                    Txt := XmlText.Create(Value);
                    Txt.WriteTo(S);
                    Result := 'ok len=' + Format(StrLen(S));
                end;
            9:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.SetAttribute('b', Value);
                    Result := 'ok attr=' + Format(Elem.Attributes().Count());
                end;
            10:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.SetAttribute('b', Value);
                    Result := 'ok ' + Out(Elem);
                end;
            11:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.SetAttribute('b', 'urn:x', Value);
                    Result := 'ok ' + Out(Elem);
                end;
            12:
                begin
                    Attr := XmlAttribute.Create('b', Value);
                    Result := 'ok value=' + Format(Attr.Value() = Value);
                end;
            13:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.Add(XmlAttribute.Create('b', Value));
                    Result := 'ok ' + Out(Elem);
                end;
            14:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.Add(XmlText.Create(Value));
                    Result := 'ok ' + Out(Elem);
                end;
            15:
                begin
                    CData := XmlCData.Create(Value);
                    Result := 'ok value=' + Format(CData.Value() = Value);
                end;
            16:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.Add(XmlCData.Create(Value));
                    Result := 'ok ' + Out(Elem);
                end;
            17:
                begin
                    Comment := XmlComment.Create(Value);
                    Result := 'ok value=' + Format(Comment.Value() = Value);
                end;
            18:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.Add(XmlComment.Create(Value));
                    Result := 'ok ' + Out(Elem);
                end;
            19:
                begin
                    PI := XmlProcessingInstruction.Create('t', Value);
                    PI.GetData(S);
                    Result := 'ok value=' + Format(S = Value);
                end;
            20:
                begin
                    Elem := XmlElement.Create('a');
                    Elem.Add(XmlProcessingInstruction.Create('t', Value));
                    Result := 'ok ' + Out(Elem);
                end;
            21:
                begin
                    XmlDocument.ReadFrom('<a>' + Value + '</a>', Doc);
                    Doc.GetRoot(Elem);
                    Result := 'ok inner=' + Format(Elem.InnerText() = Value);
                end;
            22:
                begin
                    XmlDocument.ReadFrom('<a b="' + Value + '"/>', Doc);
                    Doc.GetRoot(Elem);
                    Result := 'ok attr=' + Format(Elem.Attributes().Count());
                end;
        end;
    end;

    local procedure Run(Name: Text; Op: Integer)
    begin
        RunWith(Name, Op, Codes(), 160);
    end;

    local procedure RunWith(Name: Text; Op: Integer; CodeList: List of [Integer]; MaxText: Integer)
    var
        Groups: Dictionary of [Text, List of [Integer]];
        Members: List of [Integer];
        Code: Integer;
        Result: Text;
        Grp: Text;
    begin
        foreach Code in CodeList do begin
            Clear(Result);
            ClearLastError();
            if TryOp(Op, MakeValue(Code), Result) then
                Grp := Result
            else
                Grp := 'E[' + CopyStr(GetLastErrorText(), 1, MaxText) + '|' + GetLastErrorCode() + ']';
            ClearLastError();
            if not Groups.Get(Grp, Members) then
                Clear(Members);
            Members.Add(Code);
            Groups.Set(Grp, Members);
        end;
        foreach Grp in Groups.Keys() do begin
            Groups.Get(Grp, Members);
            Observer.Observe(Name + '|' + Grp, Ranges(Members));
        end;
    end;

    [Test]
    procedure Element_Create()
    begin
        Run('create', 1);
        Observer.Expect('create|ok inner=Yes', '0-31,127-128,159-160,55295,57344,65533-65535,-1');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Create_WriteTo_Text()
    begin
        Run('write_text', 2);
        Observer.Expect('write_text|ok len=9', '0');
        Observer.Expect('write_text|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '1-8,11-12,14-31,65534-65535');
        Observer.Expect('write_text|ok len=10', '9,127-128,159-160,55295,57344,65533');
        Observer.Expect('write_text|ok len=11', '10,13,-1');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Create_WriteTo_OutStream()
    begin
        Run('write_stream', 3);
        Observer.Expect('write_stream|ok blob=12', '0');
        Observer.Expect('write_stream|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '1-8,11-12,14-31,65534-65535');
        Observer.Expect('write_stream|ok blob=13', '9,127');
        Observer.Expect('write_stream|ok blob=14', '10,13,128,159-160');
        Observer.Expect('write_stream|ok blob=15', '55295,57344,65533');
        Observer.Expect('write_stream|ok blob=16', '-1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_WriteTo_Text()
    begin
        Run('doc_text', 4);
        Observer.Expect('doc_text|ok len=50', '0');
        Observer.Expect('doc_text|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '1-8,11-12,14-31,65534-65535');
        Observer.Expect('doc_text|ok len=51', '9,127-128,159-160,55295,57344,65533');
        Observer.Expect('doc_text|ok len=52', '10,13,-1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_WriteTo_OutStream()
    begin
        Run('doc_stream', 5);
        Observer.Expect('doc_stream|ok blob=52', '0');
        Observer.Expect('doc_stream|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '1-8,11-12,14-31,65534-65535');
        Observer.Expect('doc_stream|ok blob=53', '9,127');
        Observer.Expect('doc_stream|ok blob=54', '10,13,128,159-160');
        Observer.Expect('doc_stream|ok blob=55', '55295,57344,65533');
        Observer.Expect('doc_stream|ok blob=56', '-1');
        Observer.Verify();
    end;

    [Test]
    procedure Node_WriteTo_Text()
    begin
        Run('node_text', 6);
        Observer.Expect('node_text|ok len=9', '0');
        Observer.Expect('node_text|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '1-8,11-12,14-31,65534-65535');
        Observer.Expect('node_text|ok len=10', '9,127-128,159-160,55295,57344,65533');
        Observer.Expect('node_text|ok len=11', '10,13,-1');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Create()
    begin
        Run('xmltext', 7);
        Observer.Expect('xmltext|ok value=Yes', '0-31,127-128,159-160,55295,57344,65533-65535,-1');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Create_WriteTo()
    begin
        Run('xmltext_write', 8);
        Observer.Expect('xmltext_write|ok len=2', '0');
        Observer.Expect('xmltext_write|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '1-8,11-12,14-31,65534-65535');
        Observer.Expect('xmltext_write|ok len=3', '9,127-128,159-160,55295,57344,65533');
        Observer.Expect('xmltext_write|ok len=4', '10,13,-1');
        Observer.Verify();
    end;

    [Test]
    procedure SetAttribute()
    begin
        Run('setattr', 9);
        Observer.Expect('setattr|ok attr=1', '0-31,127-128,159-160,55295,57344,65533-65535,-1');
        Observer.Verify();
    end;

    [Test]
    procedure SetAttribute_WriteTo()
    begin
        Run('setattr_write', 10);
        Observer.Expect('setattr_write|ok len=12', '0');
        Observer.Expect('setattr_write|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '1-8,11-12,14-31,65534-65535');
        Observer.Expect('setattr_write|ok len=17', '9-10,13');
        Observer.Expect('setattr_write|ok len=13', '127-128,159-160,55295,57344,65533');
        Observer.Expect('setattr_write|ok len=14', '-1');
        Observer.Verify();
    end;

    [Test]
    procedure SetAttribute_Namespace_WriteTo()
    begin
        Run('setattr_ns_write', 11);
        Observer.Expect('setattr_ns_write|ok len=32', '0');
        Observer.Expect('setattr_ns_write|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '1-8,11-12,14-31,65534-65535');
        Observer.Expect('setattr_ns_write|ok len=37', '9-10,13');
        Observer.Expect('setattr_ns_write|ok len=33', '127-128,159-160,55295,57344,65533');
        Observer.Expect('setattr_ns_write|ok len=34', '-1');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Create()
    begin
        Run('attr_create', 12);
        Observer.Expect('attr_create|ok value=Yes', '0-31,127-128,159-160,55295,57344,65533-65535,-1');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Add_WriteTo()
    begin
        Run('attr_add_write', 13);
        Observer.Expect('attr_add_write|ok len=12', '0');
        Observer.Expect('attr_add_write|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '1-8,11-12,14-31,65534-65535');
        Observer.Expect('attr_add_write|ok len=17', '9-10,13');
        Observer.Expect('attr_add_write|ok len=13', '127-128,159-160,55295,57344,65533');
        Observer.Expect('attr_add_write|ok len=14', '-1');
        Observer.Verify();
    end;

    [Test]
    procedure Add_Text_WriteTo()
    begin
        Run('add_text_write', 14);
        Observer.Expect('add_text_write|ok len=9', '0');
        Observer.Expect('add_text_write|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '1-8,11-12,14-31,65534-65535');
        Observer.Expect('add_text_write|ok len=10', '9,127-128,159-160,55295,57344,65533');
        Observer.Expect('add_text_write|ok len=11', '10,13,-1');
        Observer.Verify();
    end;

    [Test]
    procedure CData_Create()
    begin
        Run('cdata', 15);
        Observer.Expect('cdata|ok value=Yes', '0-31,127-128,159-160,55295,57344,65533-65535,-1');
        Observer.Verify();
    end;

    [Test]
    procedure CData_Add_WriteTo()
    begin
        Run('cdata_write', 16);
        Observer.Expect('cdata_write|ok len=21', '0');
        Observer.Expect('cdata_write|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '1-8,11-12,14-31,65534-65535');
        Observer.Expect('cdata_write|ok len=22', '9,127-128,159-160,55295,57344,65533');
        Observer.Expect('cdata_write|ok len=23', '10,13,-1');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_Create()
    begin
        Run('comment', 17);
        Observer.Expect('comment|ok value=Yes', '0-31,127-128,159-160,55295,57344,65533-65535,-1');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_Add_WriteTo()
    begin
        Run('comment_write', 18);
        Observer.Expect('comment_write|ok len=22', '0');
        Observer.Expect('comment_write|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '1-8,11-12,14-31,65534-65535');
        Observer.Expect('comment_write|ok len=23', '9,127-128,159-160,55295,57344,65533');
        Observer.Expect('comment_write|ok len=24', '10,13,-1');
        Observer.Verify();
    end;

    [Test]
    procedure ProcessingInstruction_Create()
    begin
        Run('pi', 19);
        Observer.Expect('pi|ok value=Yes', '0-31,127-128,159-160,55295,57344,65533-65535,-1');
        Observer.Verify();
    end;

    [Test]
    procedure ProcessingInstruction_Add_WriteTo()
    begin
        Run('pi_write', 20);
        Observer.Expect('pi_write|ok len=21', '0');
        Observer.Expect('pi_write|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '1-8,11-12,14-31,65534-65535');
        Observer.Expect('pi_write|ok len=22', '9,127-128,159-160,55295,57344,65533');
        Observer.Expect('pi_write|ok len=23', '10,13,-1');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Text_Content()
    begin
        RunWith('readfrom_text', 21, Codes(), 64);
        Observer.Expect('readfrom_text|ok inner=Yes', '0,9-10,127-128,159-160,55295,57344,65533,-1');
        Observer.Expect('readfrom_text|E[The following exception was encountered when processing XML data|Xml:Xml]', '1-8,11-12,14-31,65534-65535');
        Observer.Expect('readfrom_text|ok inner=No', '13');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Attribute_Value()
    begin
        RunWith('readfrom_attr', 22, Codes(), 64);
        Observer.Expect('readfrom_attr|ok attr=1', '0,9-10,13,127-128,159-160,55295,57344,65533,-1');
        Observer.Expect('readfrom_attr|E[The following exception was encountered when processing XML data|Xml:Xml]', '1-8,11-12,14-31,65534-65535');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Create_LoneHalves()
    begin
        RunWith('create', 1, LoneCodes(), 160);
        Observer.Expect('create|ok inner=Yes', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Create_WriteTo_Text_LoneHalves()
    begin
        RunWith('write_text', 2, LoneCodes(), 160);
        Observer.Expect('write_text|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Create_WriteTo_OutStream_LoneHalves()
    begin
        RunWith('write_stream', 3, LoneCodes(), 160);
        Observer.Expect('write_stream|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure Document_WriteTo_Text_LoneHalves()
    begin
        RunWith('doc_text', 4, LoneCodes(), 160);
        Observer.Expect('doc_text|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure Document_WriteTo_OutStream_LoneHalves()
    begin
        RunWith('doc_stream', 5, LoneCodes(), 160);
        Observer.Expect('doc_stream|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure Node_WriteTo_Text_LoneHalves()
    begin
        RunWith('node_text', 6, LoneCodes(), 160);
        Observer.Expect('node_text|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Create_LoneHalves()
    begin
        RunWith('xmltext', 7, LoneCodes(), 160);
        Observer.Expect('xmltext|ok value=Yes', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Create_WriteTo_LoneHalves()
    begin
        RunWith('xmltext_write', 8, LoneCodes(), 160);
        Observer.Expect('xmltext_write|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure SetAttribute_LoneHalves()
    begin
        RunWith('setattr', 9, LoneCodes(), 160);
        Observer.Expect('setattr|ok attr=1', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure SetAttribute_WriteTo_LoneHalves()
    begin
        RunWith('setattr_write', 10, LoneCodes(), 160);
        Observer.Expect('setattr_write|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure SetAttribute_Namespace_WriteTo_LoneHalves()
    begin
        RunWith('setattr_ns_write', 11, LoneCodes(), 160);
        Observer.Expect('setattr_ns_write|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Create_LoneHalves()
    begin
        RunWith('attr_create', 12, LoneCodes(), 160);
        Observer.Expect('attr_create|ok value=Yes', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Add_WriteTo_LoneHalves()
    begin
        RunWith('attr_add_write', 13, LoneCodes(), 160);
        Observer.Expect('attr_add_write|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure Add_Text_WriteTo_LoneHalves()
    begin
        RunWith('add_text_write', 14, LoneCodes(), 160);
        Observer.Expect('add_text_write|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure CData_Create_LoneHalves()
    begin
        RunWith('cdata', 15, LoneCodes(), 160);
        Observer.Expect('cdata|ok value=Yes', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure CData_Add_WriteTo_LoneHalves()
    begin
        RunWith('cdata_write', 16, LoneCodes(), 160);
        Observer.Expect('cdata_write|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_Create_LoneHalves()
    begin
        RunWith('comment', 17, LoneCodes(), 160);
        Observer.Expect('comment|ok value=Yes', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_Add_WriteTo_LoneHalves()
    begin
        RunWith('comment_write', 18, LoneCodes(), 160);
        Observer.Expect('comment_write|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure ProcessingInstruction_Create_LoneHalves()
    begin
        RunWith('pi', 19, LoneCodes(), 160);
        Observer.Expect('pi|ok value=Yes', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure ProcessingInstruction_Add_WriteTo_LoneHalves()
    begin
        RunWith('pi_write', 20, LoneCodes(), 160);
        Observer.Expect('pi_write|E[Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.|Argument]', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Text_Content_LoneHalves()
    begin
        RunWith('readfrom_text', 21, LoneCodes(), 64);
        Observer.Expect('readfrom_text|E[The following exception was encountered when processing XML data|Xml:Xml]', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Attribute_Value_LoneHalves()
    begin
        RunWith('readfrom_attr', 22, LoneCodes(), 64);
        Observer.Expect('readfrom_attr|E[The following exception was encountered when processing XML data|Xml:Xml]', '55296,56319-56320,57343,-2');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFrom_Text_Content_NamesTheCharacter()
    var
        Codes: List of [Integer];
        Code: Integer;
        Hex: Text;
    begin
        Codes.AddRange(1, 11, 31, 65534, 65535);
        foreach Code in Codes do begin
            ClearLastError();
            Hex := '';
            if not TryOp(21, MakeValue(Code), Hex) then
                Observer.Observe(Format(Code) + ' text', Format(GetLastErrorText().Contains('is an invalid character')) + ' ' + Format(GetLastErrorText().Contains('hexadecimal value 0x' + HexOf(Code) + ',')) + ' ' + GetLastErrorCode())
            else
                Observer.Observe(Format(Code) + ' text', 'no error');
        end;
        Observer.Expect('1 text', 'Yes Yes Xml:Xml');
        Observer.Expect('11 text', 'Yes Yes Xml:Xml');
        Observer.Expect('31 text', 'Yes Yes Xml:Xml');
        Observer.Expect('65534 text', 'Yes Yes Xml:Xml');
        Observer.Expect('65535 text', 'Yes Yes Xml:Xml');
        Observer.Verify();
    end;

    local procedure HexOf(Code: Integer): Text
    var
        Digits: Text;
        Result: Text;
    begin
        Digits := '0123456789ABCDEF';
        while Code > 0 do begin
            Result := CopyStr(Digits, (Code mod 16) + 1, 1) + Result;
            Code := Code div 16;
        end;
        while StrLen(Result) < 2 do
            Result := '0' + Result;
        exit(Result);
    end;

    [Test]
    procedure Nul_Is_Not_Held_By_Text()
    var
        C: Text[1];
        T: Text;
    begin
        C[1] := 0;
        T := 'x' + C + 'y';
        Observer.Observe('strlen of x, U+0000, y', Format(StrLen(T)));
        Observer.Observe('strlen of the Text[1]', Format(StrLen(C)));
        Observer.Observe('text equals xy', Format(T = 'xy'));
        Observer.Expect('strlen of x, U+0000, y', '2');
        Observer.Expect('strlen of the Text[1]', '0');
        Observer.Expect('text equals xy', 'Yes');
        Observer.Verify();
    end;
}
