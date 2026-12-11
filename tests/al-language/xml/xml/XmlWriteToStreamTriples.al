// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-writeto-outstream-method
//   and the WriteTo(OutStream) methods of XmlElement, XmlNode, XmlText, XmlComment, XmlCData, XmlProcessingInstruction, XmlAttribute
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer"; codeunit 77592 "XML StreamState Kinds More" (XmlWriteToStreamKindsMore.al).
// Probe (review of the runner change for al-runner issue 10094), written against BC 29.0, 28.5 and 27.5:
//   - 77594: three valid WriteTo calls into one stream for every triple of the forms 1, 2, 4, 5, 6, 7, 8, 15, 16 and 31.
//   - 77598: three WriteTo calls over the forms 1, 2, 5, 8 and 31 where one or all of them hold U+0001 (patterns SVV, VSV, VVS, SSS).
// Each observation is More.Sequence: the writes into one fresh Temp Blob stream, per write ok or E[error code] and the stream length
// after it, then the length after WriteText('z') and the bytes. Pattern letters: V = valid payload ('one', 'two', 'six'), S = U+0001.
// Forms (codeunit 77592 "XML StreamState Kinds More"): 1 element <a><b>ok</b><c>P</c></a>, 2 a document holding it, 3 form 1 as
// XmlNode, 4 XmlText, 5 XmlComment, 6 XmlCData, 7 XmlProcessingInstruction pi, 8 XmlAttribute x, 13 XmlText as XmlNode, 15 a document
// with XmlDeclaration 1.0/utf-8 holding form 1, 16 the same with iso-8859-1, 21-24 attribute, comment, CDATA and processing instruction as
// XmlNode, 25 form 2 as XmlNode, 31 a document with the processing instruction P before the root <a/>, 41-43 forms 15, 16 and 31 as XmlNode.
//   Facts: the same rules as XmlWriteToStreamPairs.al hold for every third write: each write starts at the position the earlier writes
//   left (BOM only at position 0), so three elements leave 39 bytes and the bytes of a longer earlier write stay behind a shorter one.
//   A document with its own XmlDeclaration (forms 15, 16, 41, 42) writes its body at the end of the stream and leaves the position at
//   that old end; a stopped write drops the whole value that holds U+0001 and, for such a document, its body.
// BC versions: 27, 28, 29
codeunit 77594 "XML WriteTo Triples"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        More: Codeunit "XML StreamState Kinds More";

    [Test]
    procedure Element_Element_Then_Each()
    begin
        Observer.Observe('element element element VVV', More.Sequence(1, 1, 1, 'VVV'));
        Observer.Observe('element element document VVV', More.Sequence(1, 1, 2, 'VVV'));
        Observer.Observe('element element text VVV', More.Sequence(1, 1, 4, 'VVV'));
        Observer.Observe('element element comment VVV', More.Sequence(1, 1, 5, 'VVV'));
        Observer.Observe('element element cdata VVV', More.Sequence(1, 1, 6, 'VVV'));
        Observer.Observe('element element pi VVV', More.Sequence(1, 1, 7, 'VVV'));
        Observer.Observe('element element attribute VVV', More.Sequence(1, 1, 8, 'VVV'));
        Observer.Observe('element element utf8 doc VVV', More.Sequence(1, 1, 15, 'VVV'));
        Observer.Observe('element element latin1 doc VVV', More.Sequence(1, 1, 16, 'VVV'));
        Observer.Observe('element element pi-first doc VVV', More.Sequence(1, 1, 31, 'VVV'));
        Observer.Expect('element element element VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element element document VVV', 'ok=39 ok=39 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element element text VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF7369780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element element comment VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element element cdata VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element element pi VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element element attribute VVV', 'ok=39 ok=39 ok=39 z=39 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element element utf8 doc VVV', 'ok=39 ok=39 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element element latin1 doc VVV', 'ok=39 ok=39 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element element pi-first doc VVV', 'ok=39 ok=39 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Document_Then_Each()
    begin
        Observer.Observe('element document element VVV', More.Sequence(1, 2, 1, 'VVV'));
        Observer.Observe('element document document VVV', More.Sequence(1, 2, 2, 'VVV'));
        Observer.Observe('element document text VVV', More.Sequence(1, 2, 4, 'VVV'));
        Observer.Observe('element document comment VVV', More.Sequence(1, 2, 5, 'VVV'));
        Observer.Observe('element document cdata VVV', More.Sequence(1, 2, 6, 'VVV'));
        Observer.Observe('element document pi VVV', More.Sequence(1, 2, 7, 'VVV'));
        Observer.Observe('element document attribute VVV', More.Sequence(1, 2, 8, 'VVV'));
        Observer.Observe('element document utf8 doc VVV', More.Sequence(1, 2, 15, 'VVV'));
        Observer.Observe('element document latin1 doc VVV', More.Sequence(1, 2, 16, 'VVV'));
        Observer.Observe('element document pi-first doc VVV', More.Sequence(1, 2, 31, 'VVV'));
        Observer.Expect('element document element VVV', 'ok=39 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element document document VVV', 'ok=39 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element document text VVV', 'ok=39 ok=79 ok=79 z=79 7ABBBF7369786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element document comment VVV', 'ok=39 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element document cdata VVV', 'ok=39 ok=79 ok=79 z=79 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element document pi VVV', 'ok=39 ok=79 ok=79 z=79 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element document attribute VVV', 'ok=39 ok=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element document utf8 doc VVV', 'ok=39 ok=79 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element document latin1 doc VVV', 'ok=39 ok=79 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element document pi-first doc VVV', 'ok=39 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Text_Then_Each()
    begin
        Observer.Observe('element text element VVV', More.Sequence(1, 4, 1, 'VVV'));
        Observer.Observe('element text document VVV', More.Sequence(1, 4, 2, 'VVV'));
        Observer.Observe('element text text VVV', More.Sequence(1, 4, 4, 'VVV'));
        Observer.Observe('element text comment VVV', More.Sequence(1, 4, 5, 'VVV'));
        Observer.Observe('element text cdata VVV', More.Sequence(1, 4, 6, 'VVV'));
        Observer.Observe('element text pi VVV', More.Sequence(1, 4, 7, 'VVV'));
        Observer.Observe('element text attribute VVV', More.Sequence(1, 4, 8, 'VVV'));
        Observer.Observe('element text utf8 doc VVV', More.Sequence(1, 4, 15, 'VVV'));
        Observer.Observe('element text latin1 doc VVV', More.Sequence(1, 4, 16, 'VVV'));
        Observer.Observe('element text pi-first doc VVV', More.Sequence(1, 4, 31, 'VVV'));
        Observer.Expect('element text element VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element text document VVV', 'ok=39 ok=39 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element text text VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF7369780D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element text comment VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element text cdata VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C215B43444154415B7369785D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element text pi VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C3F7069207369783F3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element text attribute VVV', 'ok=39 ok=39 ok=39 z=39 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element text utf8 doc VVV', 'ok=39 ok=39 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element text latin1 doc VVV', 'ok=39 ok=39 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element text pi-first doc VVV', 'ok=39 ok=39 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Comment_Then_Each()
    begin
        Observer.Observe('element comment element VVV', More.Sequence(1, 5, 1, 'VVV'));
        Observer.Observe('element comment document VVV', More.Sequence(1, 5, 2, 'VVV'));
        Observer.Observe('element comment text VVV', More.Sequence(1, 5, 4, 'VVV'));
        Observer.Observe('element comment comment VVV', More.Sequence(1, 5, 5, 'VVV'));
        Observer.Observe('element comment cdata VVV', More.Sequence(1, 5, 6, 'VVV'));
        Observer.Observe('element comment pi VVV', More.Sequence(1, 5, 7, 'VVV'));
        Observer.Observe('element comment attribute VVV', More.Sequence(1, 5, 8, 'VVV'));
        Observer.Observe('element comment utf8 doc VVV', More.Sequence(1, 5, 15, 'VVV'));
        Observer.Observe('element comment latin1 doc VVV', More.Sequence(1, 5, 16, 'VVV'));
        Observer.Observe('element comment pi-first doc VVV', More.Sequence(1, 5, 31, 'VVV'));
        Observer.Expect('element comment element VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element comment document VVV', 'ok=39 ok=39 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element comment text VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF7369782D74776F2D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element comment comment VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element comment cdata VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C215B43444154415B7369785D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element comment pi VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C3F7069207369783F3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element comment attribute VVV', 'ok=39 ok=39 ok=39 z=39 783D22736978227A776F2D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element comment utf8 doc VVV', 'ok=39 ok=39 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element comment latin1 doc VVV', 'ok=39 ok=39 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element comment pi-first doc VVV', 'ok=39 ok=39 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Element_CData_Then_Each()
    begin
        Observer.Observe('element cdata element VVV', More.Sequence(1, 6, 1, 'VVV'));
        Observer.Observe('element cdata document VVV', More.Sequence(1, 6, 2, 'VVV'));
        Observer.Observe('element cdata text VVV', More.Sequence(1, 6, 4, 'VVV'));
        Observer.Observe('element cdata comment VVV', More.Sequence(1, 6, 5, 'VVV'));
        Observer.Observe('element cdata cdata VVV', More.Sequence(1, 6, 6, 'VVV'));
        Observer.Observe('element cdata pi VVV', More.Sequence(1, 6, 7, 'VVV'));
        Observer.Observe('element cdata attribute VVV', More.Sequence(1, 6, 8, 'VVV'));
        Observer.Observe('element cdata utf8 doc VVV', More.Sequence(1, 6, 15, 'VVV'));
        Observer.Observe('element cdata latin1 doc VVV', More.Sequence(1, 6, 16, 'VVV'));
        Observer.Observe('element cdata pi-first doc VVV', More.Sequence(1, 6, 31, 'VVV'));
        Observer.Expect('element cdata element VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element cdata document VVV', 'ok=39 ok=39 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element cdata text VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF73697843444154415B74776F5D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element cdata comment VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C212D2D7369782D2D3E776F5D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element cdata cdata VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C215B43444154415B7369785D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element cdata pi VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C3F7069207369783F3E776F5D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element cdata attribute VVV', 'ok=39 ok=39 ok=39 z=39 783D22736978227A4154415B74776F5D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element cdata utf8 doc VVV', 'ok=39 ok=39 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element cdata latin1 doc VVV', 'ok=39 ok=39 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element cdata pi-first doc VVV', 'ok=39 ok=39 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Element_PI_Then_Each()
    begin
        Observer.Observe('element pi element VVV', More.Sequence(1, 7, 1, 'VVV'));
        Observer.Observe('element pi document VVV', More.Sequence(1, 7, 2, 'VVV'));
        Observer.Observe('element pi text VVV', More.Sequence(1, 7, 4, 'VVV'));
        Observer.Observe('element pi comment VVV', More.Sequence(1, 7, 5, 'VVV'));
        Observer.Observe('element pi cdata VVV', More.Sequence(1, 7, 6, 'VVV'));
        Observer.Observe('element pi pi VVV', More.Sequence(1, 7, 7, 'VVV'));
        Observer.Observe('element pi attribute VVV', More.Sequence(1, 7, 8, 'VVV'));
        Observer.Observe('element pi utf8 doc VVV', More.Sequence(1, 7, 15, 'VVV'));
        Observer.Observe('element pi latin1 doc VVV', More.Sequence(1, 7, 16, 'VVV'));
        Observer.Observe('element pi pi-first doc VVV', More.Sequence(1, 7, 31, 'VVV'));
        Observer.Expect('element pi element VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element pi document VVV', 'ok=39 ok=39 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element pi text VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF736978692074776F3F3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element pi comment VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element pi cdata VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C215B43444154415B7369785D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element pi pi VVV', 'ok=39 ok=39 ok=39 z=39 7ABBBF3C3F7069207369783F3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element pi attribute VVV', 'ok=39 ok=39 ok=39 z=39 783D22736978227A74776F3F3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element pi utf8 doc VVV', 'ok=39 ok=39 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element pi latin1 doc VVV', 'ok=39 ok=39 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element pi pi-first doc VVV', 'ok=39 ok=39 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Attribute_Then_Each()
    begin
        Observer.Observe('element attribute element VVV', More.Sequence(1, 8, 1, 'VVV'));
        Observer.Observe('element attribute document VVV', More.Sequence(1, 8, 2, 'VVV'));
        Observer.Observe('element attribute text VVV', More.Sequence(1, 8, 4, 'VVV'));
        Observer.Observe('element attribute comment VVV', More.Sequence(1, 8, 5, 'VVV'));
        Observer.Observe('element attribute cdata VVV', More.Sequence(1, 8, 6, 'VVV'));
        Observer.Observe('element attribute pi VVV', More.Sequence(1, 8, 7, 'VVV'));
        Observer.Observe('element attribute attribute VVV', More.Sequence(1, 8, 8, 'VVV'));
        Observer.Observe('element attribute utf8 doc VVV', More.Sequence(1, 8, 15, 'VVV'));
        Observer.Observe('element attribute latin1 doc VVV', More.Sequence(1, 8, 16, 'VVV'));
        Observer.Observe('element attribute pi-first doc VVV', More.Sequence(1, 8, 31, 'VVV'));
        Observer.Expect('element attribute element VVV', 'ok=39 ok=39 ok=43 z=43 783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute document VVV', 'ok=39 ok=39 ok=83 z=83 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute text VVV', 'ok=39 ok=39 ok=39 z=39 783D2274776F227A69783C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute comment VVV', 'ok=39 ok=39 ok=39 z=39 783D2274776F227A212D2D7369782D2D3E623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute cdata VVV', 'ok=39 ok=39 ok=39 z=39 783D2274776F227A215B43444154415B7369785D5D3E203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute pi VVV', 'ok=39 ok=39 ok=39 z=39 783D2274776F227A3F7069207369783F3E623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute attribute VVV', 'ok=39 ok=39 ok=39 z=39 783D2274776F22783D22736978227A3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute utf8 doc VVV', 'ok=39 ok=39 ok=97 z=97 783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute latin1 doc VVV', 'ok=39 ok=39 ok=102 z=102 783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute pi-first doc VVV', 'ok=39 ok=39 ok=64 z=64 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Utf8Doc_Then_Each()
    begin
        Observer.Observe('element utf8 doc element VVV', More.Sequence(1, 15, 1, 'VVV'));
        Observer.Observe('element utf8 doc document VVV', More.Sequence(1, 15, 2, 'VVV'));
        Observer.Observe('element utf8 doc text VVV', More.Sequence(1, 15, 4, 'VVV'));
        Observer.Observe('element utf8 doc comment VVV', More.Sequence(1, 15, 5, 'VVV'));
        Observer.Observe('element utf8 doc cdata VVV', More.Sequence(1, 15, 6, 'VVV'));
        Observer.Observe('element utf8 doc pi VVV', More.Sequence(1, 15, 7, 'VVV'));
        Observer.Observe('element utf8 doc attribute VVV', More.Sequence(1, 15, 8, 'VVV'));
        Observer.Observe('element utf8 doc utf8 doc VVV', More.Sequence(1, 15, 15, 'VVV'));
        Observer.Observe('element utf8 doc latin1 doc VVV', More.Sequence(1, 15, 16, 'VVV'));
        Observer.Observe('element utf8 doc pi-first doc VVV', More.Sequence(1, 15, 31, 'VVV'));
        Observer.Expect('element utf8 doc element VVV', 'ok=39 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element utf8 doc document VVV', 'ok=39 ok=93 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element utf8 doc text VVV', 'ok=39 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element utf8 doc comment VVV', 'ok=39 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element utf8 doc cdata VVV', 'ok=39 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element utf8 doc pi VVV', 'ok=39 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element utf8 doc attribute VVV', 'ok=39 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element utf8 doc utf8 doc VVV', 'ok=39 ok=93 ok=147 z=147 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element utf8 doc latin1 doc VVV', 'ok=39 ok=93 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element utf8 doc pi-first doc VVV', 'ok=39 ok=93 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Latin1Doc_Then_Each()
    begin
        Observer.Observe('element latin1 doc element VVV', More.Sequence(1, 16, 1, 'VVV'));
        Observer.Observe('element latin1 doc document VVV', More.Sequence(1, 16, 2, 'VVV'));
        Observer.Observe('element latin1 doc text VVV', More.Sequence(1, 16, 4, 'VVV'));
        Observer.Observe('element latin1 doc comment VVV', More.Sequence(1, 16, 5, 'VVV'));
        Observer.Observe('element latin1 doc cdata VVV', More.Sequence(1, 16, 6, 'VVV'));
        Observer.Observe('element latin1 doc pi VVV', More.Sequence(1, 16, 7, 'VVV'));
        Observer.Observe('element latin1 doc attribute VVV', More.Sequence(1, 16, 8, 'VVV'));
        Observer.Observe('element latin1 doc utf8 doc VVV', More.Sequence(1, 16, 15, 'VVV'));
        Observer.Observe('element latin1 doc latin1 doc VVV', More.Sequence(1, 16, 16, 'VVV'));
        Observer.Observe('element latin1 doc pi-first doc VVV', More.Sequence(1, 16, 31, 'VVV'));
        Observer.Expect('element latin1 doc element VVV', 'ok=39 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element latin1 doc document VVV', 'ok=39 ok=95 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element latin1 doc text VVV', 'ok=39 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element latin1 doc comment VVV', 'ok=39 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element latin1 doc cdata VVV', 'ok=39 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element latin1 doc pi VVV', 'ok=39 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element latin1 doc attribute VVV', 'ok=39 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element latin1 doc utf8 doc VVV', 'ok=39 ok=95 ok=149 z=149 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element latin1 doc latin1 doc VVV', 'ok=39 ok=95 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element latin1 doc pi-first doc VVV', 'ok=39 ok=95 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Element_PiFirstDoc_Then_Each()
    begin
        Observer.Observe('element pi-first doc element VVV', More.Sequence(1, 31, 1, 'VVV'));
        Observer.Observe('element pi-first doc document VVV', More.Sequence(1, 31, 2, 'VVV'));
        Observer.Observe('element pi-first doc text VVV', More.Sequence(1, 31, 4, 'VVV'));
        Observer.Observe('element pi-first doc comment VVV', More.Sequence(1, 31, 5, 'VVV'));
        Observer.Observe('element pi-first doc cdata VVV', More.Sequence(1, 31, 6, 'VVV'));
        Observer.Observe('element pi-first doc pi VVV', More.Sequence(1, 31, 7, 'VVV'));
        Observer.Observe('element pi-first doc attribute VVV', More.Sequence(1, 31, 8, 'VVV'));
        Observer.Observe('element pi-first doc utf8 doc VVV', More.Sequence(1, 31, 15, 'VVV'));
        Observer.Observe('element pi-first doc latin1 doc VVV', More.Sequence(1, 31, 16, 'VVV'));
        Observer.Observe('element pi-first doc pi-first doc VVV', More.Sequence(1, 31, 31, 'VVV'));
        Observer.Expect('element pi-first doc element VVV', 'ok=39 ok=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('element pi-first doc document VVV', 'ok=39 ok=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element pi-first doc text VVV', 'ok=39 ok=60 ok=60 z=60 7ABBBF7369786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('element pi-first doc comment VVV', 'ok=39 ok=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('element pi-first doc cdata VVV', 'ok=39 ok=60 ok=60 z=60 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('element pi-first doc pi VVV', 'ok=39 ok=60 ok=60 z=60 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('element pi-first doc attribute VVV', 'ok=39 ok=60 ok=60 z=60 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('element pi-first doc utf8 doc VVV', 'ok=39 ok=60 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element pi-first doc latin1 doc VVV', 'ok=39 ok=60 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element pi-first doc pi-first doc VVV', 'ok=39 ok=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Element_Then_Each()
    begin
        Observer.Observe('document element element VVV', More.Sequence(2, 1, 1, 'VVV'));
        Observer.Observe('document element document VVV', More.Sequence(2, 1, 2, 'VVV'));
        Observer.Observe('document element text VVV', More.Sequence(2, 1, 4, 'VVV'));
        Observer.Observe('document element comment VVV', More.Sequence(2, 1, 5, 'VVV'));
        Observer.Observe('document element cdata VVV', More.Sequence(2, 1, 6, 'VVV'));
        Observer.Observe('document element pi VVV', More.Sequence(2, 1, 7, 'VVV'));
        Observer.Observe('document element attribute VVV', More.Sequence(2, 1, 8, 'VVV'));
        Observer.Observe('document element utf8 doc VVV', More.Sequence(2, 1, 15, 'VVV'));
        Observer.Observe('document element latin1 doc VVV', More.Sequence(2, 1, 16, 'VVV'));
        Observer.Observe('document element pi-first doc VVV', More.Sequence(2, 1, 31, 'VVV'));
        Observer.Expect('document element element VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document element document VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document element text VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF7369780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document element comment VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document element cdata VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document element pi VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document element attribute VVV', 'ok=79 ok=79 ok=79 z=79 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document element utf8 doc VVV', 'ok=79 ok=79 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document element latin1 doc VVV', 'ok=79 ok=79 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document element pi-first doc VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Document_Then_Each()
    begin
        Observer.Observe('document document element VVV', More.Sequence(2, 2, 1, 'VVV'));
        Observer.Observe('document document document VVV', More.Sequence(2, 2, 2, 'VVV'));
        Observer.Observe('document document text VVV', More.Sequence(2, 2, 4, 'VVV'));
        Observer.Observe('document document comment VVV', More.Sequence(2, 2, 5, 'VVV'));
        Observer.Observe('document document cdata VVV', More.Sequence(2, 2, 6, 'VVV'));
        Observer.Observe('document document pi VVV', More.Sequence(2, 2, 7, 'VVV'));
        Observer.Observe('document document attribute VVV', More.Sequence(2, 2, 8, 'VVV'));
        Observer.Observe('document document utf8 doc VVV', More.Sequence(2, 2, 15, 'VVV'));
        Observer.Observe('document document latin1 doc VVV', More.Sequence(2, 2, 16, 'VVV'));
        Observer.Observe('document document pi-first doc VVV', More.Sequence(2, 2, 31, 'VVV'));
        Observer.Expect('document document element VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document document document VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document document text VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF7369786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document document comment VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document document cdata VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document document pi VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document document attribute VVV', 'ok=79 ok=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document document utf8 doc VVV', 'ok=79 ok=79 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document document latin1 doc VVV', 'ok=79 ok=79 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document document pi-first doc VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Text_Then_Each()
    begin
        Observer.Observe('document text element VVV', More.Sequence(2, 4, 1, 'VVV'));
        Observer.Observe('document text document VVV', More.Sequence(2, 4, 2, 'VVV'));
        Observer.Observe('document text text VVV', More.Sequence(2, 4, 4, 'VVV'));
        Observer.Observe('document text comment VVV', More.Sequence(2, 4, 5, 'VVV'));
        Observer.Observe('document text cdata VVV', More.Sequence(2, 4, 6, 'VVV'));
        Observer.Observe('document text pi VVV', More.Sequence(2, 4, 7, 'VVV'));
        Observer.Observe('document text attribute VVV', More.Sequence(2, 4, 8, 'VVV'));
        Observer.Observe('document text utf8 doc VVV', More.Sequence(2, 4, 15, 'VVV'));
        Observer.Observe('document text latin1 doc VVV', More.Sequence(2, 4, 16, 'VVV'));
        Observer.Observe('document text pi-first doc VVV', More.Sequence(2, 4, 31, 'VVV'));
        Observer.Expect('document text element VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document text document VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document text text VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF7369786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document text comment VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document text cdata VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document text pi VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document text attribute VVV', 'ok=79 ok=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document text utf8 doc VVV', 'ok=79 ok=79 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document text latin1 doc VVV', 'ok=79 ok=79 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document text pi-first doc VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Comment_Then_Each()
    begin
        Observer.Observe('document comment element VVV', More.Sequence(2, 5, 1, 'VVV'));
        Observer.Observe('document comment document VVV', More.Sequence(2, 5, 2, 'VVV'));
        Observer.Observe('document comment text VVV', More.Sequence(2, 5, 4, 'VVV'));
        Observer.Observe('document comment comment VVV', More.Sequence(2, 5, 5, 'VVV'));
        Observer.Observe('document comment cdata VVV', More.Sequence(2, 5, 6, 'VVV'));
        Observer.Observe('document comment pi VVV', More.Sequence(2, 5, 7, 'VVV'));
        Observer.Observe('document comment attribute VVV', More.Sequence(2, 5, 8, 'VVV'));
        Observer.Observe('document comment utf8 doc VVV', More.Sequence(2, 5, 15, 'VVV'));
        Observer.Observe('document comment latin1 doc VVV', More.Sequence(2, 5, 16, 'VVV'));
        Observer.Observe('document comment pi-first doc VVV', More.Sequence(2, 5, 31, 'VVV'));
        Observer.Expect('document comment element VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document comment document VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document comment text VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF7369782D74776F2D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document comment comment VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document comment cdata VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document comment pi VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document comment attribute VVV', 'ok=79 ok=79 ok=79 z=79 783D22736978227A776F2D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document comment utf8 doc VVV', 'ok=79 ok=79 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document comment latin1 doc VVV', 'ok=79 ok=79 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document comment pi-first doc VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Document_CData_Then_Each()
    begin
        Observer.Observe('document cdata element VVV', More.Sequence(2, 6, 1, 'VVV'));
        Observer.Observe('document cdata document VVV', More.Sequence(2, 6, 2, 'VVV'));
        Observer.Observe('document cdata text VVV', More.Sequence(2, 6, 4, 'VVV'));
        Observer.Observe('document cdata comment VVV', More.Sequence(2, 6, 5, 'VVV'));
        Observer.Observe('document cdata cdata VVV', More.Sequence(2, 6, 6, 'VVV'));
        Observer.Observe('document cdata pi VVV', More.Sequence(2, 6, 7, 'VVV'));
        Observer.Observe('document cdata attribute VVV', More.Sequence(2, 6, 8, 'VVV'));
        Observer.Observe('document cdata utf8 doc VVV', More.Sequence(2, 6, 15, 'VVV'));
        Observer.Observe('document cdata latin1 doc VVV', More.Sequence(2, 6, 16, 'VVV'));
        Observer.Observe('document cdata pi-first doc VVV', More.Sequence(2, 6, 31, 'VVV'));
        Observer.Expect('document cdata element VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document cdata document VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document cdata text VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF73697843444154415B74776F5D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document cdata comment VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E776F5D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document cdata cdata VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document cdata pi VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F7069207369783F3E776F5D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document cdata attribute VVV', 'ok=79 ok=79 ok=79 z=79 783D22736978227A4154415B74776F5D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document cdata utf8 doc VVV', 'ok=79 ok=79 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document cdata latin1 doc VVV', 'ok=79 ok=79 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document cdata pi-first doc VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Document_PI_Then_Each()
    begin
        Observer.Observe('document pi element VVV', More.Sequence(2, 7, 1, 'VVV'));
        Observer.Observe('document pi document VVV', More.Sequence(2, 7, 2, 'VVV'));
        Observer.Observe('document pi text VVV', More.Sequence(2, 7, 4, 'VVV'));
        Observer.Observe('document pi comment VVV', More.Sequence(2, 7, 5, 'VVV'));
        Observer.Observe('document pi cdata VVV', More.Sequence(2, 7, 6, 'VVV'));
        Observer.Observe('document pi pi VVV', More.Sequence(2, 7, 7, 'VVV'));
        Observer.Observe('document pi attribute VVV', More.Sequence(2, 7, 8, 'VVV'));
        Observer.Observe('document pi utf8 doc VVV', More.Sequence(2, 7, 15, 'VVV'));
        Observer.Observe('document pi latin1 doc VVV', More.Sequence(2, 7, 16, 'VVV'));
        Observer.Observe('document pi pi-first doc VVV', More.Sequence(2, 7, 31, 'VVV'));
        Observer.Expect('document pi element VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi document VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document pi text VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF736978692074776F3F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi comment VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi cdata VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi pi VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi attribute VVV', 'ok=79 ok=79 ok=79 z=79 783D22736978227A74776F3F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi utf8 doc VVV', 'ok=79 ok=79 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document pi latin1 doc VVV', 'ok=79 ok=79 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document pi pi-first doc VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Attribute_Then_Each()
    begin
        Observer.Observe('document attribute element VVV', More.Sequence(2, 8, 1, 'VVV'));
        Observer.Observe('document attribute document VVV', More.Sequence(2, 8, 2, 'VVV'));
        Observer.Observe('document attribute text VVV', More.Sequence(2, 8, 4, 'VVV'));
        Observer.Observe('document attribute comment VVV', More.Sequence(2, 8, 5, 'VVV'));
        Observer.Observe('document attribute cdata VVV', More.Sequence(2, 8, 6, 'VVV'));
        Observer.Observe('document attribute pi VVV', More.Sequence(2, 8, 7, 'VVV'));
        Observer.Observe('document attribute attribute VVV', More.Sequence(2, 8, 8, 'VVV'));
        Observer.Observe('document attribute utf8 doc VVV', More.Sequence(2, 8, 15, 'VVV'));
        Observer.Observe('document attribute latin1 doc VVV', More.Sequence(2, 8, 16, 'VVV'));
        Observer.Observe('document attribute pi-first doc VVV', More.Sequence(2, 8, 31, 'VVV'));
        Observer.Expect('document attribute element VVV', 'ok=79 ok=79 ok=79 z=79 783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute document VVV', 'ok=79 ok=79 ok=83 z=83 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute text VVV', 'ok=79 ok=79 ok=79 z=79 783D2274776F227A6978657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute comment VVV', 'ok=79 ok=79 ok=79 z=79 783D2274776F227A212D2D7369782D2D3E22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute cdata VVV', 'ok=79 ok=79 ok=79 z=79 783D2274776F227A215B43444154415B7369785D5D3E20656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute pi VVV', 'ok=79 ok=79 ok=79 z=79 783D2274776F227A3F7069207369783F3E22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute attribute VVV', 'ok=79 ok=79 ok=79 z=79 783D2274776F22783D22736978227A6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute utf8 doc VVV', 'ok=79 ok=79 ok=115 z=115 783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute latin1 doc VVV', 'ok=79 ok=79 ok=115 z=115 783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A6F6E653C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute pi-first doc VVV', 'ok=79 ok=79 ok=79 z=79 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Utf8Doc_Then_Each()
    begin
        Observer.Observe('document utf8 doc element VVV', More.Sequence(2, 15, 1, 'VVV'));
        Observer.Observe('document utf8 doc document VVV', More.Sequence(2, 15, 2, 'VVV'));
        Observer.Observe('document utf8 doc text VVV', More.Sequence(2, 15, 4, 'VVV'));
        Observer.Observe('document utf8 doc comment VVV', More.Sequence(2, 15, 5, 'VVV'));
        Observer.Observe('document utf8 doc cdata VVV', More.Sequence(2, 15, 6, 'VVV'));
        Observer.Observe('document utf8 doc pi VVV', More.Sequence(2, 15, 7, 'VVV'));
        Observer.Observe('document utf8 doc attribute VVV', More.Sequence(2, 15, 8, 'VVV'));
        Observer.Observe('document utf8 doc utf8 doc VVV', More.Sequence(2, 15, 15, 'VVV'));
        Observer.Observe('document utf8 doc latin1 doc VVV', More.Sequence(2, 15, 16, 'VVV'));
        Observer.Observe('document utf8 doc pi-first doc VVV', More.Sequence(2, 15, 31, 'VVV'));
        Observer.Expect('document utf8 doc element VVV', 'ok=79 ok=115 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document utf8 doc document VVV', 'ok=79 ok=115 ok=155 z=155 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document utf8 doc text VVV', 'ok=79 ok=115 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document utf8 doc comment VVV', 'ok=79 ok=115 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document utf8 doc cdata VVV', 'ok=79 ok=115 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document utf8 doc pi VVV', 'ok=79 ok=115 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document utf8 doc attribute VVV', 'ok=79 ok=115 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document utf8 doc utf8 doc VVV', 'ok=79 ok=115 ok=169 z=169 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document utf8 doc latin1 doc VVV', 'ok=79 ok=115 ok=174 z=174 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document utf8 doc pi-first doc VVV', 'ok=79 ok=115 ok=136 z=136 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Latin1Doc_Then_Each()
    begin
        Observer.Observe('document latin1 doc element VVV', More.Sequence(2, 16, 1, 'VVV'));
        Observer.Observe('document latin1 doc document VVV', More.Sequence(2, 16, 2, 'VVV'));
        Observer.Observe('document latin1 doc text VVV', More.Sequence(2, 16, 4, 'VVV'));
        Observer.Observe('document latin1 doc comment VVV', More.Sequence(2, 16, 5, 'VVV'));
        Observer.Observe('document latin1 doc cdata VVV', More.Sequence(2, 16, 6, 'VVV'));
        Observer.Observe('document latin1 doc pi VVV', More.Sequence(2, 16, 7, 'VVV'));
        Observer.Observe('document latin1 doc attribute VVV', More.Sequence(2, 16, 8, 'VVV'));
        Observer.Observe('document latin1 doc utf8 doc VVV', More.Sequence(2, 16, 15, 'VVV'));
        Observer.Observe('document latin1 doc latin1 doc VVV', More.Sequence(2, 16, 16, 'VVV'));
        Observer.Observe('document latin1 doc pi-first doc VVV', More.Sequence(2, 16, 31, 'VVV'));
        Observer.Expect('document latin1 doc element VVV', 'ok=79 ok=115 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document latin1 doc document VVV', 'ok=79 ok=115 ok=155 z=155 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document latin1 doc text VVV', 'ok=79 ok=115 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document latin1 doc comment VVV', 'ok=79 ok=115 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document latin1 doc cdata VVV', 'ok=79 ok=115 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document latin1 doc pi VVV', 'ok=79 ok=115 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document latin1 doc attribute VVV', 'ok=79 ok=115 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E6F6E653C2F633E0D0A3C2F613E783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document latin1 doc utf8 doc VVV', 'ok=79 ok=115 ok=169 z=169 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E6F6E653C2F633E0D0A3C2F613E3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document latin1 doc latin1 doc VVV', 'ok=79 ok=115 ok=174 z=174 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E6F6E653C2F633E0D0A3C2F613E3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document latin1 doc pi-first doc VVV', 'ok=79 ok=115 ok=136 z=136 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E6F6E653C2F633E0D0A3C2F613E7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Document_PiFirstDoc_Then_Each()
    begin
        Observer.Observe('document pi-first doc element VVV', More.Sequence(2, 31, 1, 'VVV'));
        Observer.Observe('document pi-first doc document VVV', More.Sequence(2, 31, 2, 'VVV'));
        Observer.Observe('document pi-first doc text VVV', More.Sequence(2, 31, 4, 'VVV'));
        Observer.Observe('document pi-first doc comment VVV', More.Sequence(2, 31, 5, 'VVV'));
        Observer.Observe('document pi-first doc cdata VVV', More.Sequence(2, 31, 6, 'VVV'));
        Observer.Observe('document pi-first doc pi VVV', More.Sequence(2, 31, 7, 'VVV'));
        Observer.Observe('document pi-first doc attribute VVV', More.Sequence(2, 31, 8, 'VVV'));
        Observer.Observe('document pi-first doc utf8 doc VVV', More.Sequence(2, 31, 15, 'VVV'));
        Observer.Observe('document pi-first doc latin1 doc VVV', More.Sequence(2, 31, 16, 'VVV'));
        Observer.Observe('document pi-first doc pi-first doc VVV', More.Sequence(2, 31, 31, 'VVV'));
        Observer.Expect('document pi-first doc element VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc document VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc text VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF7369786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc comment VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc cdata VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc pi VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc attribute VVV', 'ok=79 ok=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc utf8 doc VVV', 'ok=79 ok=79 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc latin1 doc VVV', 'ok=79 ok=79 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E0A20203C633E6F6E653C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc pi-first doc VVV', 'ok=79 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Element_Then_Each()
    begin
        Observer.Observe('text element element VVV', More.Sequence(4, 1, 1, 'VVV'));
        Observer.Observe('text element document VVV', More.Sequence(4, 1, 2, 'VVV'));
        Observer.Observe('text element text VVV', More.Sequence(4, 1, 4, 'VVV'));
        Observer.Observe('text element comment VVV', More.Sequence(4, 1, 5, 'VVV'));
        Observer.Observe('text element cdata VVV', More.Sequence(4, 1, 6, 'VVV'));
        Observer.Observe('text element pi VVV', More.Sequence(4, 1, 7, 'VVV'));
        Observer.Observe('text element attribute VVV', More.Sequence(4, 1, 8, 'VVV'));
        Observer.Observe('text element utf8 doc VVV', More.Sequence(4, 1, 15, 'VVV'));
        Observer.Observe('text element latin1 doc VVV', More.Sequence(4, 1, 16, 'VVV'));
        Observer.Observe('text element pi-first doc VVV', More.Sequence(4, 1, 31, 'VVV'));
        Observer.Expect('text element element VVV', 'ok=6 ok=39 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text element document VVV', 'ok=6 ok=39 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text element text VVV', 'ok=6 ok=39 ok=39 z=39 7ABBBF7369780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text element comment VVV', 'ok=6 ok=39 ok=39 z=39 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text element cdata VVV', 'ok=6 ok=39 ok=39 z=39 7ABBBF3C215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text element pi VVV', 'ok=6 ok=39 ok=39 z=39 7ABBBF3C3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text element attribute VVV', 'ok=6 ok=39 ok=39 z=39 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text element utf8 doc VVV', 'ok=6 ok=39 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text element latin1 doc VVV', 'ok=6 ok=39 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text element pi-first doc VVV', 'ok=6 ok=39 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Document_Then_Each()
    begin
        Observer.Observe('text document element VVV', More.Sequence(4, 2, 1, 'VVV'));
        Observer.Observe('text document document VVV', More.Sequence(4, 2, 2, 'VVV'));
        Observer.Observe('text document text VVV', More.Sequence(4, 2, 4, 'VVV'));
        Observer.Observe('text document comment VVV', More.Sequence(4, 2, 5, 'VVV'));
        Observer.Observe('text document cdata VVV', More.Sequence(4, 2, 6, 'VVV'));
        Observer.Observe('text document pi VVV', More.Sequence(4, 2, 7, 'VVV'));
        Observer.Observe('text document attribute VVV', More.Sequence(4, 2, 8, 'VVV'));
        Observer.Observe('text document utf8 doc VVV', More.Sequence(4, 2, 15, 'VVV'));
        Observer.Observe('text document latin1 doc VVV', More.Sequence(4, 2, 16, 'VVV'));
        Observer.Observe('text document pi-first doc VVV', More.Sequence(4, 2, 31, 'VVV'));
        Observer.Expect('text document element VVV', 'ok=6 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text document document VVV', 'ok=6 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text document text VVV', 'ok=6 ok=79 ok=79 z=79 7ABBBF7369786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text document comment VVV', 'ok=6 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text document cdata VVV', 'ok=6 ok=79 ok=79 z=79 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text document pi VVV', 'ok=6 ok=79 ok=79 z=79 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text document attribute VVV', 'ok=6 ok=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text document utf8 doc VVV', 'ok=6 ok=79 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text document latin1 doc VVV', 'ok=6 ok=79 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text document pi-first doc VVV', 'ok=6 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Text_Then_Each()
    begin
        Observer.Observe('text text element VVV', More.Sequence(4, 4, 1, 'VVV'));
        Observer.Observe('text text document VVV', More.Sequence(4, 4, 2, 'VVV'));
        Observer.Observe('text text text VVV', More.Sequence(4, 4, 4, 'VVV'));
        Observer.Observe('text text comment VVV', More.Sequence(4, 4, 5, 'VVV'));
        Observer.Observe('text text cdata VVV', More.Sequence(4, 4, 6, 'VVV'));
        Observer.Observe('text text pi VVV', More.Sequence(4, 4, 7, 'VVV'));
        Observer.Observe('text text attribute VVV', More.Sequence(4, 4, 8, 'VVV'));
        Observer.Observe('text text utf8 doc VVV', More.Sequence(4, 4, 15, 'VVV'));
        Observer.Observe('text text latin1 doc VVV', More.Sequence(4, 4, 16, 'VVV'));
        Observer.Observe('text text pi-first doc VVV', More.Sequence(4, 4, 31, 'VVV'));
        Observer.Expect('text text element VVV', 'ok=6 ok=6 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text text document VVV', 'ok=6 ok=6 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text text text VVV', 'ok=6 ok=6 ok=6 z=6 7ABBBF736978');
        Observer.Expect('text text comment VVV', 'ok=6 ok=6 ok=13 z=13 7ABBBF3C212D2D7369782D2D3E');
        Observer.Expect('text text cdata VVV', 'ok=6 ok=6 ok=18 z=18 7ABBBF3C215B43444154415B7369785D5D3E');
        Observer.Expect('text text pi VVV', 'ok=6 ok=6 ok=13 z=13 7ABBBF3C3F7069207369783F3E');
        Observer.Expect('text text attribute VVV', 'ok=6 ok=6 ok=7 z=8 783D22736978227A');
        Observer.Expect('text text utf8 doc VVV', 'ok=6 ok=6 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text text latin1 doc VVV', 'ok=6 ok=6 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text text pi-first doc VVV', 'ok=6 ok=6 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Comment_Then_Each()
    begin
        Observer.Observe('text comment element VVV', More.Sequence(4, 5, 1, 'VVV'));
        Observer.Observe('text comment document VVV', More.Sequence(4, 5, 2, 'VVV'));
        Observer.Observe('text comment text VVV', More.Sequence(4, 5, 4, 'VVV'));
        Observer.Observe('text comment comment VVV', More.Sequence(4, 5, 5, 'VVV'));
        Observer.Observe('text comment cdata VVV', More.Sequence(4, 5, 6, 'VVV'));
        Observer.Observe('text comment pi VVV', More.Sequence(4, 5, 7, 'VVV'));
        Observer.Observe('text comment attribute VVV', More.Sequence(4, 5, 8, 'VVV'));
        Observer.Observe('text comment utf8 doc VVV', More.Sequence(4, 5, 15, 'VVV'));
        Observer.Observe('text comment latin1 doc VVV', More.Sequence(4, 5, 16, 'VVV'));
        Observer.Observe('text comment pi-first doc VVV', More.Sequence(4, 5, 31, 'VVV'));
        Observer.Expect('text comment element VVV', 'ok=6 ok=13 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text comment document VVV', 'ok=6 ok=13 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text comment text VVV', 'ok=6 ok=13 ok=13 z=13 7ABBBF7369782D74776F2D2D3E');
        Observer.Expect('text comment comment VVV', 'ok=6 ok=13 ok=13 z=13 7ABBBF3C212D2D7369782D2D3E');
        Observer.Expect('text comment cdata VVV', 'ok=6 ok=13 ok=18 z=18 7ABBBF3C215B43444154415B7369785D5D3E');
        Observer.Expect('text comment pi VVV', 'ok=6 ok=13 ok=13 z=13 7ABBBF3C3F7069207369783F3E');
        Observer.Expect('text comment attribute VVV', 'ok=6 ok=13 ok=13 z=13 783D22736978227A776F2D2D3E');
        Observer.Expect('text comment utf8 doc VVV', 'ok=6 ok=13 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text comment latin1 doc VVV', 'ok=6 ok=13 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text comment pi-first doc VVV', 'ok=6 ok=13 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Text_CData_Then_Each()
    begin
        Observer.Observe('text cdata element VVV', More.Sequence(4, 6, 1, 'VVV'));
        Observer.Observe('text cdata document VVV', More.Sequence(4, 6, 2, 'VVV'));
        Observer.Observe('text cdata text VVV', More.Sequence(4, 6, 4, 'VVV'));
        Observer.Observe('text cdata comment VVV', More.Sequence(4, 6, 5, 'VVV'));
        Observer.Observe('text cdata cdata VVV', More.Sequence(4, 6, 6, 'VVV'));
        Observer.Observe('text cdata pi VVV', More.Sequence(4, 6, 7, 'VVV'));
        Observer.Observe('text cdata attribute VVV', More.Sequence(4, 6, 8, 'VVV'));
        Observer.Observe('text cdata utf8 doc VVV', More.Sequence(4, 6, 15, 'VVV'));
        Observer.Observe('text cdata latin1 doc VVV', More.Sequence(4, 6, 16, 'VVV'));
        Observer.Observe('text cdata pi-first doc VVV', More.Sequence(4, 6, 31, 'VVV'));
        Observer.Expect('text cdata element VVV', 'ok=6 ok=18 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text cdata document VVV', 'ok=6 ok=18 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text cdata text VVV', 'ok=6 ok=18 ok=18 z=18 7ABBBF73697843444154415B74776F5D5D3E');
        Observer.Expect('text cdata comment VVV', 'ok=6 ok=18 ok=18 z=18 7ABBBF3C212D2D7369782D2D3E776F5D5D3E');
        Observer.Expect('text cdata cdata VVV', 'ok=6 ok=18 ok=18 z=18 7ABBBF3C215B43444154415B7369785D5D3E');
        Observer.Expect('text cdata pi VVV', 'ok=6 ok=18 ok=18 z=18 7ABBBF3C3F7069207369783F3E776F5D5D3E');
        Observer.Expect('text cdata attribute VVV', 'ok=6 ok=18 ok=18 z=18 783D22736978227A4154415B74776F5D5D3E');
        Observer.Expect('text cdata utf8 doc VVV', 'ok=6 ok=18 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text cdata latin1 doc VVV', 'ok=6 ok=18 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text cdata pi-first doc VVV', 'ok=6 ok=18 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Text_PI_Then_Each()
    begin
        Observer.Observe('text pi element VVV', More.Sequence(4, 7, 1, 'VVV'));
        Observer.Observe('text pi document VVV', More.Sequence(4, 7, 2, 'VVV'));
        Observer.Observe('text pi text VVV', More.Sequence(4, 7, 4, 'VVV'));
        Observer.Observe('text pi comment VVV', More.Sequence(4, 7, 5, 'VVV'));
        Observer.Observe('text pi cdata VVV', More.Sequence(4, 7, 6, 'VVV'));
        Observer.Observe('text pi pi VVV', More.Sequence(4, 7, 7, 'VVV'));
        Observer.Observe('text pi attribute VVV', More.Sequence(4, 7, 8, 'VVV'));
        Observer.Observe('text pi utf8 doc VVV', More.Sequence(4, 7, 15, 'VVV'));
        Observer.Observe('text pi latin1 doc VVV', More.Sequence(4, 7, 16, 'VVV'));
        Observer.Observe('text pi pi-first doc VVV', More.Sequence(4, 7, 31, 'VVV'));
        Observer.Expect('text pi element VVV', 'ok=6 ok=13 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text pi document VVV', 'ok=6 ok=13 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text pi text VVV', 'ok=6 ok=13 ok=13 z=13 7ABBBF736978692074776F3F3E');
        Observer.Expect('text pi comment VVV', 'ok=6 ok=13 ok=13 z=13 7ABBBF3C212D2D7369782D2D3E');
        Observer.Expect('text pi cdata VVV', 'ok=6 ok=13 ok=18 z=18 7ABBBF3C215B43444154415B7369785D5D3E');
        Observer.Expect('text pi pi VVV', 'ok=6 ok=13 ok=13 z=13 7ABBBF3C3F7069207369783F3E');
        Observer.Expect('text pi attribute VVV', 'ok=6 ok=13 ok=13 z=13 783D22736978227A74776F3F3E');
        Observer.Expect('text pi utf8 doc VVV', 'ok=6 ok=13 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text pi latin1 doc VVV', 'ok=6 ok=13 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text pi pi-first doc VVV', 'ok=6 ok=13 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Attribute_Then_Each()
    begin
        Observer.Observe('text attribute element VVV', More.Sequence(4, 8, 1, 'VVV'));
        Observer.Observe('text attribute document VVV', More.Sequence(4, 8, 2, 'VVV'));
        Observer.Observe('text attribute text VVV', More.Sequence(4, 8, 4, 'VVV'));
        Observer.Observe('text attribute comment VVV', More.Sequence(4, 8, 5, 'VVV'));
        Observer.Observe('text attribute cdata VVV', More.Sequence(4, 8, 6, 'VVV'));
        Observer.Observe('text attribute pi VVV', More.Sequence(4, 8, 7, 'VVV'));
        Observer.Observe('text attribute attribute VVV', More.Sequence(4, 8, 8, 'VVV'));
        Observer.Observe('text attribute utf8 doc VVV', More.Sequence(4, 8, 15, 'VVV'));
        Observer.Observe('text attribute latin1 doc VVV', More.Sequence(4, 8, 16, 'VVV'));
        Observer.Observe('text attribute pi-first doc VVV', More.Sequence(4, 8, 31, 'VVV'));
        Observer.Expect('text attribute element VVV', 'ok=6 ok=7 ok=43 z=43 783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text attribute document VVV', 'ok=6 ok=7 ok=83 z=83 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text attribute text VVV', 'ok=6 ok=7 ok=10 z=10 783D2274776F227A6978');
        Observer.Expect('text attribute comment VVV', 'ok=6 ok=7 ok=17 z=17 783D2274776F227A212D2D7369782D2D3E');
        Observer.Expect('text attribute cdata VVV', 'ok=6 ok=7 ok=22 z=22 783D2274776F227A215B43444154415B7369785D5D3E');
        Observer.Expect('text attribute pi VVV', 'ok=6 ok=7 ok=17 z=17 783D2274776F227A3F7069207369783F3E');
        Observer.Expect('text attribute attribute VVV', 'ok=6 ok=7 ok=14 z=15 783D2274776F22783D22736978227A');
        Observer.Expect('text attribute utf8 doc VVV', 'ok=6 ok=7 ok=97 z=97 783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text attribute latin1 doc VVV', 'ok=6 ok=7 ok=102 z=102 783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text attribute pi-first doc VVV', 'ok=6 ok=7 ok=64 z=64 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Utf8Doc_Then_Each()
    begin
        Observer.Observe('text utf8 doc element VVV', More.Sequence(4, 15, 1, 'VVV'));
        Observer.Observe('text utf8 doc document VVV', More.Sequence(4, 15, 2, 'VVV'));
        Observer.Observe('text utf8 doc text VVV', More.Sequence(4, 15, 4, 'VVV'));
        Observer.Observe('text utf8 doc comment VVV', More.Sequence(4, 15, 5, 'VVV'));
        Observer.Observe('text utf8 doc cdata VVV', More.Sequence(4, 15, 6, 'VVV'));
        Observer.Observe('text utf8 doc pi VVV', More.Sequence(4, 15, 7, 'VVV'));
        Observer.Observe('text utf8 doc attribute VVV', More.Sequence(4, 15, 8, 'VVV'));
        Observer.Observe('text utf8 doc utf8 doc VVV', More.Sequence(4, 15, 15, 'VVV'));
        Observer.Observe('text utf8 doc latin1 doc VVV', More.Sequence(4, 15, 16, 'VVV'));
        Observer.Observe('text utf8 doc pi-first doc VVV', More.Sequence(4, 15, 31, 'VVV'));
        Observer.Expect('text utf8 doc element VVV', 'ok=6 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text utf8 doc document VVV', 'ok=6 ok=93 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text utf8 doc text VVV', 'ok=6 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text utf8 doc comment VVV', 'ok=6 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text utf8 doc cdata VVV', 'ok=6 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text utf8 doc pi VVV', 'ok=6 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text utf8 doc attribute VVV', 'ok=6 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text utf8 doc utf8 doc VVV', 'ok=6 ok=93 ok=147 z=147 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text utf8 doc latin1 doc VVV', 'ok=6 ok=93 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text utf8 doc pi-first doc VVV', 'ok=6 ok=93 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Text_Latin1Doc_Then_Each()
    begin
        Observer.Observe('text latin1 doc element VVV', More.Sequence(4, 16, 1, 'VVV'));
        Observer.Observe('text latin1 doc document VVV', More.Sequence(4, 16, 2, 'VVV'));
        Observer.Observe('text latin1 doc text VVV', More.Sequence(4, 16, 4, 'VVV'));
        Observer.Observe('text latin1 doc comment VVV', More.Sequence(4, 16, 5, 'VVV'));
        Observer.Observe('text latin1 doc cdata VVV', More.Sequence(4, 16, 6, 'VVV'));
        Observer.Observe('text latin1 doc pi VVV', More.Sequence(4, 16, 7, 'VVV'));
        Observer.Observe('text latin1 doc attribute VVV', More.Sequence(4, 16, 8, 'VVV'));
        Observer.Observe('text latin1 doc utf8 doc VVV', More.Sequence(4, 16, 15, 'VVV'));
        Observer.Observe('text latin1 doc latin1 doc VVV', More.Sequence(4, 16, 16, 'VVV'));
        Observer.Observe('text latin1 doc pi-first doc VVV', More.Sequence(4, 16, 31, 'VVV'));
        Observer.Expect('text latin1 doc element VVV', 'ok=6 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text latin1 doc document VVV', 'ok=6 ok=95 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text latin1 doc text VVV', 'ok=6 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text latin1 doc comment VVV', 'ok=6 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text latin1 doc cdata VVV', 'ok=6 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text latin1 doc pi VVV', 'ok=6 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text latin1 doc attribute VVV', 'ok=6 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('text latin1 doc utf8 doc VVV', 'ok=6 ok=95 ok=149 z=149 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text latin1 doc latin1 doc VVV', 'ok=6 ok=95 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text latin1 doc pi-first doc VVV', 'ok=6 ok=95 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Text_PiFirstDoc_Then_Each()
    begin
        Observer.Observe('text pi-first doc element VVV', More.Sequence(4, 31, 1, 'VVV'));
        Observer.Observe('text pi-first doc document VVV', More.Sequence(4, 31, 2, 'VVV'));
        Observer.Observe('text pi-first doc text VVV', More.Sequence(4, 31, 4, 'VVV'));
        Observer.Observe('text pi-first doc comment VVV', More.Sequence(4, 31, 5, 'VVV'));
        Observer.Observe('text pi-first doc cdata VVV', More.Sequence(4, 31, 6, 'VVV'));
        Observer.Observe('text pi-first doc pi VVV', More.Sequence(4, 31, 7, 'VVV'));
        Observer.Observe('text pi-first doc attribute VVV', More.Sequence(4, 31, 8, 'VVV'));
        Observer.Observe('text pi-first doc utf8 doc VVV', More.Sequence(4, 31, 15, 'VVV'));
        Observer.Observe('text pi-first doc latin1 doc VVV', More.Sequence(4, 31, 16, 'VVV'));
        Observer.Observe('text pi-first doc pi-first doc VVV', More.Sequence(4, 31, 31, 'VVV'));
        Observer.Expect('text pi-first doc element VVV', 'ok=6 ok=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('text pi-first doc document VVV', 'ok=6 ok=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text pi-first doc text VVV', 'ok=6 ok=60 ok=60 z=60 7ABBBF7369786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('text pi-first doc comment VVV', 'ok=6 ok=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('text pi-first doc cdata VVV', 'ok=6 ok=60 ok=60 z=60 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('text pi-first doc pi VVV', 'ok=6 ok=60 ok=60 z=60 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('text pi-first doc attribute VVV', 'ok=6 ok=60 ok=60 z=60 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('text pi-first doc utf8 doc VVV', 'ok=6 ok=60 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text pi-first doc latin1 doc VVV', 'ok=6 ok=60 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('text pi-first doc pi-first doc VVV', 'ok=6 ok=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_Element_Then_Each()
    begin
        Observer.Observe('comment element element VVV', More.Sequence(5, 1, 1, 'VVV'));
        Observer.Observe('comment element document VVV', More.Sequence(5, 1, 2, 'VVV'));
        Observer.Observe('comment element text VVV', More.Sequence(5, 1, 4, 'VVV'));
        Observer.Observe('comment element comment VVV', More.Sequence(5, 1, 5, 'VVV'));
        Observer.Observe('comment element cdata VVV', More.Sequence(5, 1, 6, 'VVV'));
        Observer.Observe('comment element pi VVV', More.Sequence(5, 1, 7, 'VVV'));
        Observer.Observe('comment element attribute VVV', More.Sequence(5, 1, 8, 'VVV'));
        Observer.Observe('comment element utf8 doc VVV', More.Sequence(5, 1, 15, 'VVV'));
        Observer.Observe('comment element latin1 doc VVV', More.Sequence(5, 1, 16, 'VVV'));
        Observer.Observe('comment element pi-first doc VVV', More.Sequence(5, 1, 31, 'VVV'));
        Observer.Expect('comment element element VVV', 'ok=13 ok=39 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment element document VVV', 'ok=13 ok=39 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment element text VVV', 'ok=13 ok=39 ok=39 z=39 7ABBBF7369780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment element comment VVV', 'ok=13 ok=39 ok=39 z=39 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment element cdata VVV', 'ok=13 ok=39 ok=39 z=39 7ABBBF3C215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment element pi VVV', 'ok=13 ok=39 ok=39 z=39 7ABBBF3C3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment element attribute VVV', 'ok=13 ok=39 ok=39 z=39 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment element utf8 doc VVV', 'ok=13 ok=39 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment element latin1 doc VVV', 'ok=13 ok=39 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment element pi-first doc VVV', 'ok=13 ok=39 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_Document_Then_Each()
    begin
        Observer.Observe('comment document element VVV', More.Sequence(5, 2, 1, 'VVV'));
        Observer.Observe('comment document document VVV', More.Sequence(5, 2, 2, 'VVV'));
        Observer.Observe('comment document text VVV', More.Sequence(5, 2, 4, 'VVV'));
        Observer.Observe('comment document comment VVV', More.Sequence(5, 2, 5, 'VVV'));
        Observer.Observe('comment document cdata VVV', More.Sequence(5, 2, 6, 'VVV'));
        Observer.Observe('comment document pi VVV', More.Sequence(5, 2, 7, 'VVV'));
        Observer.Observe('comment document attribute VVV', More.Sequence(5, 2, 8, 'VVV'));
        Observer.Observe('comment document utf8 doc VVV', More.Sequence(5, 2, 15, 'VVV'));
        Observer.Observe('comment document latin1 doc VVV', More.Sequence(5, 2, 16, 'VVV'));
        Observer.Observe('comment document pi-first doc VVV', More.Sequence(5, 2, 31, 'VVV'));
        Observer.Expect('comment document element VVV', 'ok=13 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment document document VVV', 'ok=13 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment document text VVV', 'ok=13 ok=79 ok=79 z=79 7ABBBF7369786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment document comment VVV', 'ok=13 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment document cdata VVV', 'ok=13 ok=79 ok=79 z=79 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment document pi VVV', 'ok=13 ok=79 ok=79 z=79 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment document attribute VVV', 'ok=13 ok=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment document utf8 doc VVV', 'ok=13 ok=79 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment document latin1 doc VVV', 'ok=13 ok=79 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment document pi-first doc VVV', 'ok=13 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_Text_Then_Each()
    begin
        Observer.Observe('comment text element VVV', More.Sequence(5, 4, 1, 'VVV'));
        Observer.Observe('comment text document VVV', More.Sequence(5, 4, 2, 'VVV'));
        Observer.Observe('comment text text VVV', More.Sequence(5, 4, 4, 'VVV'));
        Observer.Observe('comment text comment VVV', More.Sequence(5, 4, 5, 'VVV'));
        Observer.Observe('comment text cdata VVV', More.Sequence(5, 4, 6, 'VVV'));
        Observer.Observe('comment text pi VVV', More.Sequence(5, 4, 7, 'VVV'));
        Observer.Observe('comment text attribute VVV', More.Sequence(5, 4, 8, 'VVV'));
        Observer.Observe('comment text utf8 doc VVV', More.Sequence(5, 4, 15, 'VVV'));
        Observer.Observe('comment text latin1 doc VVV', More.Sequence(5, 4, 16, 'VVV'));
        Observer.Observe('comment text pi-first doc VVV', More.Sequence(5, 4, 31, 'VVV'));
        Observer.Expect('comment text element VVV', 'ok=13 ok=13 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment text document VVV', 'ok=13 ok=13 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment text text VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF7369782D6F6E652D2D3E');
        Observer.Expect('comment text comment VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF3C212D2D7369782D2D3E');
        Observer.Expect('comment text cdata VVV', 'ok=13 ok=13 ok=18 z=18 7ABBBF3C215B43444154415B7369785D5D3E');
        Observer.Expect('comment text pi VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF3C3F7069207369783F3E');
        Observer.Expect('comment text attribute VVV', 'ok=13 ok=13 ok=13 z=13 783D22736978227A6E652D2D3E');
        Observer.Expect('comment text utf8 doc VVV', 'ok=13 ok=13 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment text latin1 doc VVV', 'ok=13 ok=13 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment text pi-first doc VVV', 'ok=13 ok=13 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_Comment_Then_Each()
    begin
        Observer.Observe('comment comment element VVV', More.Sequence(5, 5, 1, 'VVV'));
        Observer.Observe('comment comment document VVV', More.Sequence(5, 5, 2, 'VVV'));
        Observer.Observe('comment comment text VVV', More.Sequence(5, 5, 4, 'VVV'));
        Observer.Observe('comment comment comment VVV', More.Sequence(5, 5, 5, 'VVV'));
        Observer.Observe('comment comment cdata VVV', More.Sequence(5, 5, 6, 'VVV'));
        Observer.Observe('comment comment pi VVV', More.Sequence(5, 5, 7, 'VVV'));
        Observer.Observe('comment comment attribute VVV', More.Sequence(5, 5, 8, 'VVV'));
        Observer.Observe('comment comment utf8 doc VVV', More.Sequence(5, 5, 15, 'VVV'));
        Observer.Observe('comment comment latin1 doc VVV', More.Sequence(5, 5, 16, 'VVV'));
        Observer.Observe('comment comment pi-first doc VVV', More.Sequence(5, 5, 31, 'VVV'));
        Observer.Expect('comment comment element VVV', 'ok=13 ok=13 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment comment document VVV', 'ok=13 ok=13 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment comment text VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF7369782D74776F2D2D3E');
        Observer.Expect('comment comment comment VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF3C212D2D7369782D2D3E');
        Observer.Expect('comment comment cdata VVV', 'ok=13 ok=13 ok=18 z=18 7ABBBF3C215B43444154415B7369785D5D3E');
        Observer.Expect('comment comment pi VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF3C3F7069207369783F3E');
        Observer.Expect('comment comment attribute VVV', 'ok=13 ok=13 ok=13 z=13 783D22736978227A776F2D2D3E');
        Observer.Expect('comment comment utf8 doc VVV', 'ok=13 ok=13 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment comment latin1 doc VVV', 'ok=13 ok=13 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment comment pi-first doc VVV', 'ok=13 ok=13 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_CData_Then_Each()
    begin
        Observer.Observe('comment cdata element VVV', More.Sequence(5, 6, 1, 'VVV'));
        Observer.Observe('comment cdata document VVV', More.Sequence(5, 6, 2, 'VVV'));
        Observer.Observe('comment cdata text VVV', More.Sequence(5, 6, 4, 'VVV'));
        Observer.Observe('comment cdata comment VVV', More.Sequence(5, 6, 5, 'VVV'));
        Observer.Observe('comment cdata cdata VVV', More.Sequence(5, 6, 6, 'VVV'));
        Observer.Observe('comment cdata pi VVV', More.Sequence(5, 6, 7, 'VVV'));
        Observer.Observe('comment cdata attribute VVV', More.Sequence(5, 6, 8, 'VVV'));
        Observer.Observe('comment cdata utf8 doc VVV', More.Sequence(5, 6, 15, 'VVV'));
        Observer.Observe('comment cdata latin1 doc VVV', More.Sequence(5, 6, 16, 'VVV'));
        Observer.Observe('comment cdata pi-first doc VVV', More.Sequence(5, 6, 31, 'VVV'));
        Observer.Expect('comment cdata element VVV', 'ok=13 ok=18 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment cdata document VVV', 'ok=13 ok=18 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment cdata text VVV', 'ok=13 ok=18 ok=18 z=18 7ABBBF73697843444154415B74776F5D5D3E');
        Observer.Expect('comment cdata comment VVV', 'ok=13 ok=18 ok=18 z=18 7ABBBF3C212D2D7369782D2D3E776F5D5D3E');
        Observer.Expect('comment cdata cdata VVV', 'ok=13 ok=18 ok=18 z=18 7ABBBF3C215B43444154415B7369785D5D3E');
        Observer.Expect('comment cdata pi VVV', 'ok=13 ok=18 ok=18 z=18 7ABBBF3C3F7069207369783F3E776F5D5D3E');
        Observer.Expect('comment cdata attribute VVV', 'ok=13 ok=18 ok=18 z=18 783D22736978227A4154415B74776F5D5D3E');
        Observer.Expect('comment cdata utf8 doc VVV', 'ok=13 ok=18 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment cdata latin1 doc VVV', 'ok=13 ok=18 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment cdata pi-first doc VVV', 'ok=13 ok=18 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_PI_Then_Each()
    begin
        Observer.Observe('comment pi element VVV', More.Sequence(5, 7, 1, 'VVV'));
        Observer.Observe('comment pi document VVV', More.Sequence(5, 7, 2, 'VVV'));
        Observer.Observe('comment pi text VVV', More.Sequence(5, 7, 4, 'VVV'));
        Observer.Observe('comment pi comment VVV', More.Sequence(5, 7, 5, 'VVV'));
        Observer.Observe('comment pi cdata VVV', More.Sequence(5, 7, 6, 'VVV'));
        Observer.Observe('comment pi pi VVV', More.Sequence(5, 7, 7, 'VVV'));
        Observer.Observe('comment pi attribute VVV', More.Sequence(5, 7, 8, 'VVV'));
        Observer.Observe('comment pi utf8 doc VVV', More.Sequence(5, 7, 15, 'VVV'));
        Observer.Observe('comment pi latin1 doc VVV', More.Sequence(5, 7, 16, 'VVV'));
        Observer.Observe('comment pi pi-first doc VVV', More.Sequence(5, 7, 31, 'VVV'));
        Observer.Expect('comment pi element VVV', 'ok=13 ok=13 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment pi document VVV', 'ok=13 ok=13 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment pi text VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF736978692074776F3F3E');
        Observer.Expect('comment pi comment VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF3C212D2D7369782D2D3E');
        Observer.Expect('comment pi cdata VVV', 'ok=13 ok=13 ok=18 z=18 7ABBBF3C215B43444154415B7369785D5D3E');
        Observer.Expect('comment pi pi VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF3C3F7069207369783F3E');
        Observer.Expect('comment pi attribute VVV', 'ok=13 ok=13 ok=13 z=13 783D22736978227A74776F3F3E');
        Observer.Expect('comment pi utf8 doc VVV', 'ok=13 ok=13 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment pi latin1 doc VVV', 'ok=13 ok=13 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment pi pi-first doc VVV', 'ok=13 ok=13 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_Attribute_Then_Each()
    begin
        Observer.Observe('comment attribute element VVV', More.Sequence(5, 8, 1, 'VVV'));
        Observer.Observe('comment attribute document VVV', More.Sequence(5, 8, 2, 'VVV'));
        Observer.Observe('comment attribute text VVV', More.Sequence(5, 8, 4, 'VVV'));
        Observer.Observe('comment attribute comment VVV', More.Sequence(5, 8, 5, 'VVV'));
        Observer.Observe('comment attribute cdata VVV', More.Sequence(5, 8, 6, 'VVV'));
        Observer.Observe('comment attribute pi VVV', More.Sequence(5, 8, 7, 'VVV'));
        Observer.Observe('comment attribute attribute VVV', More.Sequence(5, 8, 8, 'VVV'));
        Observer.Observe('comment attribute utf8 doc VVV', More.Sequence(5, 8, 15, 'VVV'));
        Observer.Observe('comment attribute latin1 doc VVV', More.Sequence(5, 8, 16, 'VVV'));
        Observer.Observe('comment attribute pi-first doc VVV', More.Sequence(5, 8, 31, 'VVV'));
        Observer.Expect('comment attribute element VVV', 'ok=13 ok=13 ok=43 z=43 783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment attribute document VVV', 'ok=13 ok=13 ok=83 z=83 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment attribute text VVV', 'ok=13 ok=13 ok=13 z=13 783D2274776F227A69782D2D3E');
        Observer.Expect('comment attribute comment VVV', 'ok=13 ok=13 ok=17 z=17 783D2274776F227A212D2D7369782D2D3E');
        Observer.Expect('comment attribute cdata VVV', 'ok=13 ok=13 ok=22 z=22 783D2274776F227A215B43444154415B7369785D5D3E');
        Observer.Expect('comment attribute pi VVV', 'ok=13 ok=13 ok=17 z=17 783D2274776F227A3F7069207369783F3E');
        Observer.Expect('comment attribute attribute VVV', 'ok=13 ok=13 ok=14 z=15 783D2274776F22783D22736978227A');
        Observer.Expect('comment attribute utf8 doc VVV', 'ok=13 ok=13 ok=97 z=97 783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment attribute latin1 doc VVV', 'ok=13 ok=13 ok=102 z=102 783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment attribute pi-first doc VVV', 'ok=13 ok=13 ok=64 z=64 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_Utf8Doc_Then_Each()
    begin
        Observer.Observe('comment utf8 doc element VVV', More.Sequence(5, 15, 1, 'VVV'));
        Observer.Observe('comment utf8 doc document VVV', More.Sequence(5, 15, 2, 'VVV'));
        Observer.Observe('comment utf8 doc text VVV', More.Sequence(5, 15, 4, 'VVV'));
        Observer.Observe('comment utf8 doc comment VVV', More.Sequence(5, 15, 5, 'VVV'));
        Observer.Observe('comment utf8 doc cdata VVV', More.Sequence(5, 15, 6, 'VVV'));
        Observer.Observe('comment utf8 doc pi VVV', More.Sequence(5, 15, 7, 'VVV'));
        Observer.Observe('comment utf8 doc attribute VVV', More.Sequence(5, 15, 8, 'VVV'));
        Observer.Observe('comment utf8 doc utf8 doc VVV', More.Sequence(5, 15, 15, 'VVV'));
        Observer.Observe('comment utf8 doc latin1 doc VVV', More.Sequence(5, 15, 16, 'VVV'));
        Observer.Observe('comment utf8 doc pi-first doc VVV', More.Sequence(5, 15, 31, 'VVV'));
        Observer.Expect('comment utf8 doc element VVV', 'ok=13 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment utf8 doc document VVV', 'ok=13 ok=93 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment utf8 doc text VVV', 'ok=13 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment utf8 doc comment VVV', 'ok=13 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment utf8 doc cdata VVV', 'ok=13 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment utf8 doc pi VVV', 'ok=13 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment utf8 doc attribute VVV', 'ok=13 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment utf8 doc utf8 doc VVV', 'ok=13 ok=93 ok=147 z=147 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment utf8 doc latin1 doc VVV', 'ok=13 ok=93 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment utf8 doc pi-first doc VVV', 'ok=13 ok=93 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_Latin1Doc_Then_Each()
    begin
        Observer.Observe('comment latin1 doc element VVV', More.Sequence(5, 16, 1, 'VVV'));
        Observer.Observe('comment latin1 doc document VVV', More.Sequence(5, 16, 2, 'VVV'));
        Observer.Observe('comment latin1 doc text VVV', More.Sequence(5, 16, 4, 'VVV'));
        Observer.Observe('comment latin1 doc comment VVV', More.Sequence(5, 16, 5, 'VVV'));
        Observer.Observe('comment latin1 doc cdata VVV', More.Sequence(5, 16, 6, 'VVV'));
        Observer.Observe('comment latin1 doc pi VVV', More.Sequence(5, 16, 7, 'VVV'));
        Observer.Observe('comment latin1 doc attribute VVV', More.Sequence(5, 16, 8, 'VVV'));
        Observer.Observe('comment latin1 doc utf8 doc VVV', More.Sequence(5, 16, 15, 'VVV'));
        Observer.Observe('comment latin1 doc latin1 doc VVV', More.Sequence(5, 16, 16, 'VVV'));
        Observer.Observe('comment latin1 doc pi-first doc VVV', More.Sequence(5, 16, 31, 'VVV'));
        Observer.Expect('comment latin1 doc element VVV', 'ok=13 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment latin1 doc document VVV', 'ok=13 ok=95 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment latin1 doc text VVV', 'ok=13 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment latin1 doc comment VVV', 'ok=13 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment latin1 doc cdata VVV', 'ok=13 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment latin1 doc pi VVV', 'ok=13 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment latin1 doc attribute VVV', 'ok=13 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment latin1 doc utf8 doc VVV', 'ok=13 ok=95 ok=149 z=149 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment latin1 doc latin1 doc VVV', 'ok=13 ok=95 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment latin1 doc pi-first doc VVV', 'ok=13 ok=95 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_PiFirstDoc_Then_Each()
    begin
        Observer.Observe('comment pi-first doc element VVV', More.Sequence(5, 31, 1, 'VVV'));
        Observer.Observe('comment pi-first doc document VVV', More.Sequence(5, 31, 2, 'VVV'));
        Observer.Observe('comment pi-first doc text VVV', More.Sequence(5, 31, 4, 'VVV'));
        Observer.Observe('comment pi-first doc comment VVV', More.Sequence(5, 31, 5, 'VVV'));
        Observer.Observe('comment pi-first doc cdata VVV', More.Sequence(5, 31, 6, 'VVV'));
        Observer.Observe('comment pi-first doc pi VVV', More.Sequence(5, 31, 7, 'VVV'));
        Observer.Observe('comment pi-first doc attribute VVV', More.Sequence(5, 31, 8, 'VVV'));
        Observer.Observe('comment pi-first doc utf8 doc VVV', More.Sequence(5, 31, 15, 'VVV'));
        Observer.Observe('comment pi-first doc latin1 doc VVV', More.Sequence(5, 31, 16, 'VVV'));
        Observer.Observe('comment pi-first doc pi-first doc VVV', More.Sequence(5, 31, 31, 'VVV'));
        Observer.Expect('comment pi-first doc element VVV', 'ok=13 ok=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('comment pi-first doc document VVV', 'ok=13 ok=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment pi-first doc text VVV', 'ok=13 ok=60 ok=60 z=60 7ABBBF7369786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('comment pi-first doc comment VVV', 'ok=13 ok=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('comment pi-first doc cdata VVV', 'ok=13 ok=60 ok=60 z=60 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('comment pi-first doc pi VVV', 'ok=13 ok=60 ok=60 z=60 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('comment pi-first doc attribute VVV', 'ok=13 ok=60 ok=60 z=60 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('comment pi-first doc utf8 doc VVV', 'ok=13 ok=60 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment pi-first doc latin1 doc VVV', 'ok=13 ok=60 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment pi-first doc pi-first doc VVV', 'ok=13 ok=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure CData_Element_Then_Each()
    begin
        Observer.Observe('cdata element element VVV', More.Sequence(6, 1, 1, 'VVV'));
        Observer.Observe('cdata element document VVV', More.Sequence(6, 1, 2, 'VVV'));
        Observer.Observe('cdata element text VVV', More.Sequence(6, 1, 4, 'VVV'));
        Observer.Observe('cdata element comment VVV', More.Sequence(6, 1, 5, 'VVV'));
        Observer.Observe('cdata element cdata VVV', More.Sequence(6, 1, 6, 'VVV'));
        Observer.Observe('cdata element pi VVV', More.Sequence(6, 1, 7, 'VVV'));
        Observer.Observe('cdata element attribute VVV', More.Sequence(6, 1, 8, 'VVV'));
        Observer.Observe('cdata element utf8 doc VVV', More.Sequence(6, 1, 15, 'VVV'));
        Observer.Observe('cdata element latin1 doc VVV', More.Sequence(6, 1, 16, 'VVV'));
        Observer.Observe('cdata element pi-first doc VVV', More.Sequence(6, 1, 31, 'VVV'));
        Observer.Expect('cdata element element VVV', 'ok=18 ok=39 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata element document VVV', 'ok=18 ok=39 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata element text VVV', 'ok=18 ok=39 ok=39 z=39 7ABBBF7369780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata element comment VVV', 'ok=18 ok=39 ok=39 z=39 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata element cdata VVV', 'ok=18 ok=39 ok=39 z=39 7ABBBF3C215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata element pi VVV', 'ok=18 ok=39 ok=39 z=39 7ABBBF3C3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata element attribute VVV', 'ok=18 ok=39 ok=39 z=39 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata element utf8 doc VVV', 'ok=18 ok=39 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata element latin1 doc VVV', 'ok=18 ok=39 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata element pi-first doc VVV', 'ok=18 ok=39 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure CData_Document_Then_Each()
    begin
        Observer.Observe('cdata document element VVV', More.Sequence(6, 2, 1, 'VVV'));
        Observer.Observe('cdata document document VVV', More.Sequence(6, 2, 2, 'VVV'));
        Observer.Observe('cdata document text VVV', More.Sequence(6, 2, 4, 'VVV'));
        Observer.Observe('cdata document comment VVV', More.Sequence(6, 2, 5, 'VVV'));
        Observer.Observe('cdata document cdata VVV', More.Sequence(6, 2, 6, 'VVV'));
        Observer.Observe('cdata document pi VVV', More.Sequence(6, 2, 7, 'VVV'));
        Observer.Observe('cdata document attribute VVV', More.Sequence(6, 2, 8, 'VVV'));
        Observer.Observe('cdata document utf8 doc VVV', More.Sequence(6, 2, 15, 'VVV'));
        Observer.Observe('cdata document latin1 doc VVV', More.Sequence(6, 2, 16, 'VVV'));
        Observer.Observe('cdata document pi-first doc VVV', More.Sequence(6, 2, 31, 'VVV'));
        Observer.Expect('cdata document element VVV', 'ok=18 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata document document VVV', 'ok=18 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata document text VVV', 'ok=18 ok=79 ok=79 z=79 7ABBBF7369786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata document comment VVV', 'ok=18 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata document cdata VVV', 'ok=18 ok=79 ok=79 z=79 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata document pi VVV', 'ok=18 ok=79 ok=79 z=79 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata document attribute VVV', 'ok=18 ok=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata document utf8 doc VVV', 'ok=18 ok=79 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata document latin1 doc VVV', 'ok=18 ok=79 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata document pi-first doc VVV', 'ok=18 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure CData_Text_Then_Each()
    begin
        Observer.Observe('cdata text element VVV', More.Sequence(6, 4, 1, 'VVV'));
        Observer.Observe('cdata text document VVV', More.Sequence(6, 4, 2, 'VVV'));
        Observer.Observe('cdata text text VVV', More.Sequence(6, 4, 4, 'VVV'));
        Observer.Observe('cdata text comment VVV', More.Sequence(6, 4, 5, 'VVV'));
        Observer.Observe('cdata text cdata VVV', More.Sequence(6, 4, 6, 'VVV'));
        Observer.Observe('cdata text pi VVV', More.Sequence(6, 4, 7, 'VVV'));
        Observer.Observe('cdata text attribute VVV', More.Sequence(6, 4, 8, 'VVV'));
        Observer.Observe('cdata text utf8 doc VVV', More.Sequence(6, 4, 15, 'VVV'));
        Observer.Observe('cdata text latin1 doc VVV', More.Sequence(6, 4, 16, 'VVV'));
        Observer.Observe('cdata text pi-first doc VVV', More.Sequence(6, 4, 31, 'VVV'));
        Observer.Expect('cdata text element VVV', 'ok=18 ok=18 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata text document VVV', 'ok=18 ok=18 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata text text VVV', 'ok=18 ok=18 ok=18 z=18 7ABBBF73697843444154415B6F6E655D5D3E');
        Observer.Expect('cdata text comment VVV', 'ok=18 ok=18 ok=18 z=18 7ABBBF3C212D2D7369782D2D3E6E655D5D3E');
        Observer.Expect('cdata text cdata VVV', 'ok=18 ok=18 ok=18 z=18 7ABBBF3C215B43444154415B7369785D5D3E');
        Observer.Expect('cdata text pi VVV', 'ok=18 ok=18 ok=18 z=18 7ABBBF3C3F7069207369783F3E6E655D5D3E');
        Observer.Expect('cdata text attribute VVV', 'ok=18 ok=18 ok=18 z=18 783D22736978227A4154415B6F6E655D5D3E');
        Observer.Expect('cdata text utf8 doc VVV', 'ok=18 ok=18 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata text latin1 doc VVV', 'ok=18 ok=18 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata text pi-first doc VVV', 'ok=18 ok=18 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure CData_Comment_Then_Each()
    begin
        Observer.Observe('cdata comment element VVV', More.Sequence(6, 5, 1, 'VVV'));
        Observer.Observe('cdata comment document VVV', More.Sequence(6, 5, 2, 'VVV'));
        Observer.Observe('cdata comment text VVV', More.Sequence(6, 5, 4, 'VVV'));
        Observer.Observe('cdata comment comment VVV', More.Sequence(6, 5, 5, 'VVV'));
        Observer.Observe('cdata comment cdata VVV', More.Sequence(6, 5, 6, 'VVV'));
        Observer.Observe('cdata comment pi VVV', More.Sequence(6, 5, 7, 'VVV'));
        Observer.Observe('cdata comment attribute VVV', More.Sequence(6, 5, 8, 'VVV'));
        Observer.Observe('cdata comment utf8 doc VVV', More.Sequence(6, 5, 15, 'VVV'));
        Observer.Observe('cdata comment latin1 doc VVV', More.Sequence(6, 5, 16, 'VVV'));
        Observer.Observe('cdata comment pi-first doc VVV', More.Sequence(6, 5, 31, 'VVV'));
        Observer.Expect('cdata comment element VVV', 'ok=18 ok=18 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata comment document VVV', 'ok=18 ok=18 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata comment text VVV', 'ok=18 ok=18 ok=18 z=18 7ABBBF7369782D74776F2D2D3E6E655D5D3E');
        Observer.Expect('cdata comment comment VVV', 'ok=18 ok=18 ok=18 z=18 7ABBBF3C212D2D7369782D2D3E6E655D5D3E');
        Observer.Expect('cdata comment cdata VVV', 'ok=18 ok=18 ok=18 z=18 7ABBBF3C215B43444154415B7369785D5D3E');
        Observer.Expect('cdata comment pi VVV', 'ok=18 ok=18 ok=18 z=18 7ABBBF3C3F7069207369783F3E6E655D5D3E');
        Observer.Expect('cdata comment attribute VVV', 'ok=18 ok=18 ok=18 z=18 783D22736978227A776F2D2D3E6E655D5D3E');
        Observer.Expect('cdata comment utf8 doc VVV', 'ok=18 ok=18 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata comment latin1 doc VVV', 'ok=18 ok=18 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata comment pi-first doc VVV', 'ok=18 ok=18 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure CData_CData_Then_Each()
    begin
        Observer.Observe('cdata cdata element VVV', More.Sequence(6, 6, 1, 'VVV'));
        Observer.Observe('cdata cdata document VVV', More.Sequence(6, 6, 2, 'VVV'));
        Observer.Observe('cdata cdata text VVV', More.Sequence(6, 6, 4, 'VVV'));
        Observer.Observe('cdata cdata comment VVV', More.Sequence(6, 6, 5, 'VVV'));
        Observer.Observe('cdata cdata cdata VVV', More.Sequence(6, 6, 6, 'VVV'));
        Observer.Observe('cdata cdata pi VVV', More.Sequence(6, 6, 7, 'VVV'));
        Observer.Observe('cdata cdata attribute VVV', More.Sequence(6, 6, 8, 'VVV'));
        Observer.Observe('cdata cdata utf8 doc VVV', More.Sequence(6, 6, 15, 'VVV'));
        Observer.Observe('cdata cdata latin1 doc VVV', More.Sequence(6, 6, 16, 'VVV'));
        Observer.Observe('cdata cdata pi-first doc VVV', More.Sequence(6, 6, 31, 'VVV'));
        Observer.Expect('cdata cdata element VVV', 'ok=18 ok=18 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata cdata document VVV', 'ok=18 ok=18 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata cdata text VVV', 'ok=18 ok=18 ok=18 z=18 7ABBBF73697843444154415B74776F5D5D3E');
        Observer.Expect('cdata cdata comment VVV', 'ok=18 ok=18 ok=18 z=18 7ABBBF3C212D2D7369782D2D3E776F5D5D3E');
        Observer.Expect('cdata cdata cdata VVV', 'ok=18 ok=18 ok=18 z=18 7ABBBF3C215B43444154415B7369785D5D3E');
        Observer.Expect('cdata cdata pi VVV', 'ok=18 ok=18 ok=18 z=18 7ABBBF3C3F7069207369783F3E776F5D5D3E');
        Observer.Expect('cdata cdata attribute VVV', 'ok=18 ok=18 ok=18 z=18 783D22736978227A4154415B74776F5D5D3E');
        Observer.Expect('cdata cdata utf8 doc VVV', 'ok=18 ok=18 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata cdata latin1 doc VVV', 'ok=18 ok=18 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata cdata pi-first doc VVV', 'ok=18 ok=18 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure CData_PI_Then_Each()
    begin
        Observer.Observe('cdata pi element VVV', More.Sequence(6, 7, 1, 'VVV'));
        Observer.Observe('cdata pi document VVV', More.Sequence(6, 7, 2, 'VVV'));
        Observer.Observe('cdata pi text VVV', More.Sequence(6, 7, 4, 'VVV'));
        Observer.Observe('cdata pi comment VVV', More.Sequence(6, 7, 5, 'VVV'));
        Observer.Observe('cdata pi cdata VVV', More.Sequence(6, 7, 6, 'VVV'));
        Observer.Observe('cdata pi pi VVV', More.Sequence(6, 7, 7, 'VVV'));
        Observer.Observe('cdata pi attribute VVV', More.Sequence(6, 7, 8, 'VVV'));
        Observer.Observe('cdata pi utf8 doc VVV', More.Sequence(6, 7, 15, 'VVV'));
        Observer.Observe('cdata pi latin1 doc VVV', More.Sequence(6, 7, 16, 'VVV'));
        Observer.Observe('cdata pi pi-first doc VVV', More.Sequence(6, 7, 31, 'VVV'));
        Observer.Expect('cdata pi element VVV', 'ok=18 ok=18 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata pi document VVV', 'ok=18 ok=18 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata pi text VVV', 'ok=18 ok=18 ok=18 z=18 7ABBBF736978692074776F3F3E6E655D5D3E');
        Observer.Expect('cdata pi comment VVV', 'ok=18 ok=18 ok=18 z=18 7ABBBF3C212D2D7369782D2D3E6E655D5D3E');
        Observer.Expect('cdata pi cdata VVV', 'ok=18 ok=18 ok=18 z=18 7ABBBF3C215B43444154415B7369785D5D3E');
        Observer.Expect('cdata pi pi VVV', 'ok=18 ok=18 ok=18 z=18 7ABBBF3C3F7069207369783F3E6E655D5D3E');
        Observer.Expect('cdata pi attribute VVV', 'ok=18 ok=18 ok=18 z=18 783D22736978227A74776F3F3E6E655D5D3E');
        Observer.Expect('cdata pi utf8 doc VVV', 'ok=18 ok=18 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata pi latin1 doc VVV', 'ok=18 ok=18 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata pi pi-first doc VVV', 'ok=18 ok=18 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure CData_Attribute_Then_Each()
    begin
        Observer.Observe('cdata attribute element VVV', More.Sequence(6, 8, 1, 'VVV'));
        Observer.Observe('cdata attribute document VVV', More.Sequence(6, 8, 2, 'VVV'));
        Observer.Observe('cdata attribute text VVV', More.Sequence(6, 8, 4, 'VVV'));
        Observer.Observe('cdata attribute comment VVV', More.Sequence(6, 8, 5, 'VVV'));
        Observer.Observe('cdata attribute cdata VVV', More.Sequence(6, 8, 6, 'VVV'));
        Observer.Observe('cdata attribute pi VVV', More.Sequence(6, 8, 7, 'VVV'));
        Observer.Observe('cdata attribute attribute VVV', More.Sequence(6, 8, 8, 'VVV'));
        Observer.Observe('cdata attribute utf8 doc VVV', More.Sequence(6, 8, 15, 'VVV'));
        Observer.Observe('cdata attribute latin1 doc VVV', More.Sequence(6, 8, 16, 'VVV'));
        Observer.Observe('cdata attribute pi-first doc VVV', More.Sequence(6, 8, 31, 'VVV'));
        Observer.Expect('cdata attribute element VVV', 'ok=18 ok=18 ok=43 z=43 783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata attribute document VVV', 'ok=18 ok=18 ok=83 z=83 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata attribute text VVV', 'ok=18 ok=18 ok=18 z=18 783D2274776F227A6978415B6F6E655D5D3E');
        Observer.Expect('cdata attribute comment VVV', 'ok=18 ok=18 ok=18 z=18 783D2274776F227A212D2D7369782D2D3E3E');
        Observer.Expect('cdata attribute cdata VVV', 'ok=18 ok=18 ok=22 z=22 783D2274776F227A215B43444154415B7369785D5D3E');
        Observer.Expect('cdata attribute pi VVV', 'ok=18 ok=18 ok=18 z=18 783D2274776F227A3F7069207369783F3E3E');
        Observer.Expect('cdata attribute attribute VVV', 'ok=18 ok=18 ok=18 z=18 783D2274776F22783D22736978227A5D5D3E');
        Observer.Expect('cdata attribute utf8 doc VVV', 'ok=18 ok=18 ok=97 z=97 783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata attribute latin1 doc VVV', 'ok=18 ok=18 ok=102 z=102 783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata attribute pi-first doc VVV', 'ok=18 ok=18 ok=64 z=64 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure CData_Utf8Doc_Then_Each()
    begin
        Observer.Observe('cdata utf8 doc element VVV', More.Sequence(6, 15, 1, 'VVV'));
        Observer.Observe('cdata utf8 doc document VVV', More.Sequence(6, 15, 2, 'VVV'));
        Observer.Observe('cdata utf8 doc text VVV', More.Sequence(6, 15, 4, 'VVV'));
        Observer.Observe('cdata utf8 doc comment VVV', More.Sequence(6, 15, 5, 'VVV'));
        Observer.Observe('cdata utf8 doc cdata VVV', More.Sequence(6, 15, 6, 'VVV'));
        Observer.Observe('cdata utf8 doc pi VVV', More.Sequence(6, 15, 7, 'VVV'));
        Observer.Observe('cdata utf8 doc attribute VVV', More.Sequence(6, 15, 8, 'VVV'));
        Observer.Observe('cdata utf8 doc utf8 doc VVV', More.Sequence(6, 15, 15, 'VVV'));
        Observer.Observe('cdata utf8 doc latin1 doc VVV', More.Sequence(6, 15, 16, 'VVV'));
        Observer.Observe('cdata utf8 doc pi-first doc VVV', More.Sequence(6, 15, 31, 'VVV'));
        Observer.Expect('cdata utf8 doc element VVV', 'ok=18 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata utf8 doc document VVV', 'ok=18 ok=93 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata utf8 doc text VVV', 'ok=18 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata utf8 doc comment VVV', 'ok=18 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata utf8 doc cdata VVV', 'ok=18 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata utf8 doc pi VVV', 'ok=18 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata utf8 doc attribute VVV', 'ok=18 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata utf8 doc utf8 doc VVV', 'ok=18 ok=93 ok=147 z=147 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata utf8 doc latin1 doc VVV', 'ok=18 ok=93 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata utf8 doc pi-first doc VVV', 'ok=18 ok=93 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure CData_Latin1Doc_Then_Each()
    begin
        Observer.Observe('cdata latin1 doc element VVV', More.Sequence(6, 16, 1, 'VVV'));
        Observer.Observe('cdata latin1 doc document VVV', More.Sequence(6, 16, 2, 'VVV'));
        Observer.Observe('cdata latin1 doc text VVV', More.Sequence(6, 16, 4, 'VVV'));
        Observer.Observe('cdata latin1 doc comment VVV', More.Sequence(6, 16, 5, 'VVV'));
        Observer.Observe('cdata latin1 doc cdata VVV', More.Sequence(6, 16, 6, 'VVV'));
        Observer.Observe('cdata latin1 doc pi VVV', More.Sequence(6, 16, 7, 'VVV'));
        Observer.Observe('cdata latin1 doc attribute VVV', More.Sequence(6, 16, 8, 'VVV'));
        Observer.Observe('cdata latin1 doc utf8 doc VVV', More.Sequence(6, 16, 15, 'VVV'));
        Observer.Observe('cdata latin1 doc latin1 doc VVV', More.Sequence(6, 16, 16, 'VVV'));
        Observer.Observe('cdata latin1 doc pi-first doc VVV', More.Sequence(6, 16, 31, 'VVV'));
        Observer.Expect('cdata latin1 doc element VVV', 'ok=18 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata latin1 doc document VVV', 'ok=18 ok=95 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata latin1 doc text VVV', 'ok=18 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata latin1 doc comment VVV', 'ok=18 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata latin1 doc cdata VVV', 'ok=18 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata latin1 doc pi VVV', 'ok=18 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata latin1 doc attribute VVV', 'ok=18 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('cdata latin1 doc utf8 doc VVV', 'ok=18 ok=95 ok=149 z=149 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata latin1 doc latin1 doc VVV', 'ok=18 ok=95 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata latin1 doc pi-first doc VVV', 'ok=18 ok=95 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure CData_PiFirstDoc_Then_Each()
    begin
        Observer.Observe('cdata pi-first doc element VVV', More.Sequence(6, 31, 1, 'VVV'));
        Observer.Observe('cdata pi-first doc document VVV', More.Sequence(6, 31, 2, 'VVV'));
        Observer.Observe('cdata pi-first doc text VVV', More.Sequence(6, 31, 4, 'VVV'));
        Observer.Observe('cdata pi-first doc comment VVV', More.Sequence(6, 31, 5, 'VVV'));
        Observer.Observe('cdata pi-first doc cdata VVV', More.Sequence(6, 31, 6, 'VVV'));
        Observer.Observe('cdata pi-first doc pi VVV', More.Sequence(6, 31, 7, 'VVV'));
        Observer.Observe('cdata pi-first doc attribute VVV', More.Sequence(6, 31, 8, 'VVV'));
        Observer.Observe('cdata pi-first doc utf8 doc VVV', More.Sequence(6, 31, 15, 'VVV'));
        Observer.Observe('cdata pi-first doc latin1 doc VVV', More.Sequence(6, 31, 16, 'VVV'));
        Observer.Observe('cdata pi-first doc pi-first doc VVV', More.Sequence(6, 31, 31, 'VVV'));
        Observer.Expect('cdata pi-first doc element VVV', 'ok=18 ok=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('cdata pi-first doc document VVV', 'ok=18 ok=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata pi-first doc text VVV', 'ok=18 ok=60 ok=60 z=60 7ABBBF7369786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('cdata pi-first doc comment VVV', 'ok=18 ok=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('cdata pi-first doc cdata VVV', 'ok=18 ok=60 ok=60 z=60 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('cdata pi-first doc pi VVV', 'ok=18 ok=60 ok=60 z=60 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('cdata pi-first doc attribute VVV', 'ok=18 ok=60 ok=60 z=60 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('cdata pi-first doc utf8 doc VVV', 'ok=18 ok=60 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata pi-first doc latin1 doc VVV', 'ok=18 ok=60 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('cdata pi-first doc pi-first doc VVV', 'ok=18 ok=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PI_Element_Then_Each()
    begin
        Observer.Observe('pi element element VVV', More.Sequence(7, 1, 1, 'VVV'));
        Observer.Observe('pi element document VVV', More.Sequence(7, 1, 2, 'VVV'));
        Observer.Observe('pi element text VVV', More.Sequence(7, 1, 4, 'VVV'));
        Observer.Observe('pi element comment VVV', More.Sequence(7, 1, 5, 'VVV'));
        Observer.Observe('pi element cdata VVV', More.Sequence(7, 1, 6, 'VVV'));
        Observer.Observe('pi element pi VVV', More.Sequence(7, 1, 7, 'VVV'));
        Observer.Observe('pi element attribute VVV', More.Sequence(7, 1, 8, 'VVV'));
        Observer.Observe('pi element utf8 doc VVV', More.Sequence(7, 1, 15, 'VVV'));
        Observer.Observe('pi element latin1 doc VVV', More.Sequence(7, 1, 16, 'VVV'));
        Observer.Observe('pi element pi-first doc VVV', More.Sequence(7, 1, 31, 'VVV'));
        Observer.Expect('pi element element VVV', 'ok=13 ok=39 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi element document VVV', 'ok=13 ok=39 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi element text VVV', 'ok=13 ok=39 ok=39 z=39 7ABBBF7369780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi element comment VVV', 'ok=13 ok=39 ok=39 z=39 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi element cdata VVV', 'ok=13 ok=39 ok=39 z=39 7ABBBF3C215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi element pi VVV', 'ok=13 ok=39 ok=39 z=39 7ABBBF3C3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi element attribute VVV', 'ok=13 ok=39 ok=39 z=39 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi element utf8 doc VVV', 'ok=13 ok=39 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi element latin1 doc VVV', 'ok=13 ok=39 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi element pi-first doc VVV', 'ok=13 ok=39 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PI_Document_Then_Each()
    begin
        Observer.Observe('pi document element VVV', More.Sequence(7, 2, 1, 'VVV'));
        Observer.Observe('pi document document VVV', More.Sequence(7, 2, 2, 'VVV'));
        Observer.Observe('pi document text VVV', More.Sequence(7, 2, 4, 'VVV'));
        Observer.Observe('pi document comment VVV', More.Sequence(7, 2, 5, 'VVV'));
        Observer.Observe('pi document cdata VVV', More.Sequence(7, 2, 6, 'VVV'));
        Observer.Observe('pi document pi VVV', More.Sequence(7, 2, 7, 'VVV'));
        Observer.Observe('pi document attribute VVV', More.Sequence(7, 2, 8, 'VVV'));
        Observer.Observe('pi document utf8 doc VVV', More.Sequence(7, 2, 15, 'VVV'));
        Observer.Observe('pi document latin1 doc VVV', More.Sequence(7, 2, 16, 'VVV'));
        Observer.Observe('pi document pi-first doc VVV', More.Sequence(7, 2, 31, 'VVV'));
        Observer.Expect('pi document element VVV', 'ok=13 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi document document VVV', 'ok=13 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi document text VVV', 'ok=13 ok=79 ok=79 z=79 7ABBBF7369786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi document comment VVV', 'ok=13 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi document cdata VVV', 'ok=13 ok=79 ok=79 z=79 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi document pi VVV', 'ok=13 ok=79 ok=79 z=79 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi document attribute VVV', 'ok=13 ok=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi document utf8 doc VVV', 'ok=13 ok=79 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi document latin1 doc VVV', 'ok=13 ok=79 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi document pi-first doc VVV', 'ok=13 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure PI_Text_Then_Each()
    begin
        Observer.Observe('pi text element VVV', More.Sequence(7, 4, 1, 'VVV'));
        Observer.Observe('pi text document VVV', More.Sequence(7, 4, 2, 'VVV'));
        Observer.Observe('pi text text VVV', More.Sequence(7, 4, 4, 'VVV'));
        Observer.Observe('pi text comment VVV', More.Sequence(7, 4, 5, 'VVV'));
        Observer.Observe('pi text cdata VVV', More.Sequence(7, 4, 6, 'VVV'));
        Observer.Observe('pi text pi VVV', More.Sequence(7, 4, 7, 'VVV'));
        Observer.Observe('pi text attribute VVV', More.Sequence(7, 4, 8, 'VVV'));
        Observer.Observe('pi text utf8 doc VVV', More.Sequence(7, 4, 15, 'VVV'));
        Observer.Observe('pi text latin1 doc VVV', More.Sequence(7, 4, 16, 'VVV'));
        Observer.Observe('pi text pi-first doc VVV', More.Sequence(7, 4, 31, 'VVV'));
        Observer.Expect('pi text element VVV', 'ok=13 ok=13 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi text document VVV', 'ok=13 ok=13 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi text text VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF73697869206F6E653F3E');
        Observer.Expect('pi text comment VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF3C212D2D7369782D2D3E');
        Observer.Expect('pi text cdata VVV', 'ok=13 ok=13 ok=18 z=18 7ABBBF3C215B43444154415B7369785D5D3E');
        Observer.Expect('pi text pi VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF3C3F7069207369783F3E');
        Observer.Expect('pi text attribute VVV', 'ok=13 ok=13 ok=13 z=13 783D22736978227A6F6E653F3E');
        Observer.Expect('pi text utf8 doc VVV', 'ok=13 ok=13 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi text latin1 doc VVV', 'ok=13 ok=13 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi text pi-first doc VVV', 'ok=13 ok=13 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PI_Comment_Then_Each()
    begin
        Observer.Observe('pi comment element VVV', More.Sequence(7, 5, 1, 'VVV'));
        Observer.Observe('pi comment document VVV', More.Sequence(7, 5, 2, 'VVV'));
        Observer.Observe('pi comment text VVV', More.Sequence(7, 5, 4, 'VVV'));
        Observer.Observe('pi comment comment VVV', More.Sequence(7, 5, 5, 'VVV'));
        Observer.Observe('pi comment cdata VVV', More.Sequence(7, 5, 6, 'VVV'));
        Observer.Observe('pi comment pi VVV', More.Sequence(7, 5, 7, 'VVV'));
        Observer.Observe('pi comment attribute VVV', More.Sequence(7, 5, 8, 'VVV'));
        Observer.Observe('pi comment utf8 doc VVV', More.Sequence(7, 5, 15, 'VVV'));
        Observer.Observe('pi comment latin1 doc VVV', More.Sequence(7, 5, 16, 'VVV'));
        Observer.Observe('pi comment pi-first doc VVV', More.Sequence(7, 5, 31, 'VVV'));
        Observer.Expect('pi comment element VVV', 'ok=13 ok=13 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi comment document VVV', 'ok=13 ok=13 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi comment text VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF7369782D74776F2D2D3E');
        Observer.Expect('pi comment comment VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF3C212D2D7369782D2D3E');
        Observer.Expect('pi comment cdata VVV', 'ok=13 ok=13 ok=18 z=18 7ABBBF3C215B43444154415B7369785D5D3E');
        Observer.Expect('pi comment pi VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF3C3F7069207369783F3E');
        Observer.Expect('pi comment attribute VVV', 'ok=13 ok=13 ok=13 z=13 783D22736978227A776F2D2D3E');
        Observer.Expect('pi comment utf8 doc VVV', 'ok=13 ok=13 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi comment latin1 doc VVV', 'ok=13 ok=13 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi comment pi-first doc VVV', 'ok=13 ok=13 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PI_CData_Then_Each()
    begin
        Observer.Observe('pi cdata element VVV', More.Sequence(7, 6, 1, 'VVV'));
        Observer.Observe('pi cdata document VVV', More.Sequence(7, 6, 2, 'VVV'));
        Observer.Observe('pi cdata text VVV', More.Sequence(7, 6, 4, 'VVV'));
        Observer.Observe('pi cdata comment VVV', More.Sequence(7, 6, 5, 'VVV'));
        Observer.Observe('pi cdata cdata VVV', More.Sequence(7, 6, 6, 'VVV'));
        Observer.Observe('pi cdata pi VVV', More.Sequence(7, 6, 7, 'VVV'));
        Observer.Observe('pi cdata attribute VVV', More.Sequence(7, 6, 8, 'VVV'));
        Observer.Observe('pi cdata utf8 doc VVV', More.Sequence(7, 6, 15, 'VVV'));
        Observer.Observe('pi cdata latin1 doc VVV', More.Sequence(7, 6, 16, 'VVV'));
        Observer.Observe('pi cdata pi-first doc VVV', More.Sequence(7, 6, 31, 'VVV'));
        Observer.Expect('pi cdata element VVV', 'ok=13 ok=18 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi cdata document VVV', 'ok=13 ok=18 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi cdata text VVV', 'ok=13 ok=18 ok=18 z=18 7ABBBF73697843444154415B74776F5D5D3E');
        Observer.Expect('pi cdata comment VVV', 'ok=13 ok=18 ok=18 z=18 7ABBBF3C212D2D7369782D2D3E776F5D5D3E');
        Observer.Expect('pi cdata cdata VVV', 'ok=13 ok=18 ok=18 z=18 7ABBBF3C215B43444154415B7369785D5D3E');
        Observer.Expect('pi cdata pi VVV', 'ok=13 ok=18 ok=18 z=18 7ABBBF3C3F7069207369783F3E776F5D5D3E');
        Observer.Expect('pi cdata attribute VVV', 'ok=13 ok=18 ok=18 z=18 783D22736978227A4154415B74776F5D5D3E');
        Observer.Expect('pi cdata utf8 doc VVV', 'ok=13 ok=18 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi cdata latin1 doc VVV', 'ok=13 ok=18 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi cdata pi-first doc VVV', 'ok=13 ok=18 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PI_PI_Then_Each()
    begin
        Observer.Observe('pi pi element VVV', More.Sequence(7, 7, 1, 'VVV'));
        Observer.Observe('pi pi document VVV', More.Sequence(7, 7, 2, 'VVV'));
        Observer.Observe('pi pi text VVV', More.Sequence(7, 7, 4, 'VVV'));
        Observer.Observe('pi pi comment VVV', More.Sequence(7, 7, 5, 'VVV'));
        Observer.Observe('pi pi cdata VVV', More.Sequence(7, 7, 6, 'VVV'));
        Observer.Observe('pi pi pi VVV', More.Sequence(7, 7, 7, 'VVV'));
        Observer.Observe('pi pi attribute VVV', More.Sequence(7, 7, 8, 'VVV'));
        Observer.Observe('pi pi utf8 doc VVV', More.Sequence(7, 7, 15, 'VVV'));
        Observer.Observe('pi pi latin1 doc VVV', More.Sequence(7, 7, 16, 'VVV'));
        Observer.Observe('pi pi pi-first doc VVV', More.Sequence(7, 7, 31, 'VVV'));
        Observer.Expect('pi pi element VVV', 'ok=13 ok=13 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi pi document VVV', 'ok=13 ok=13 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi pi text VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF736978692074776F3F3E');
        Observer.Expect('pi pi comment VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF3C212D2D7369782D2D3E');
        Observer.Expect('pi pi cdata VVV', 'ok=13 ok=13 ok=18 z=18 7ABBBF3C215B43444154415B7369785D5D3E');
        Observer.Expect('pi pi pi VVV', 'ok=13 ok=13 ok=13 z=13 7ABBBF3C3F7069207369783F3E');
        Observer.Expect('pi pi attribute VVV', 'ok=13 ok=13 ok=13 z=13 783D22736978227A74776F3F3E');
        Observer.Expect('pi pi utf8 doc VVV', 'ok=13 ok=13 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi pi latin1 doc VVV', 'ok=13 ok=13 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi pi pi-first doc VVV', 'ok=13 ok=13 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PI_Attribute_Then_Each()
    begin
        Observer.Observe('pi attribute element VVV', More.Sequence(7, 8, 1, 'VVV'));
        Observer.Observe('pi attribute document VVV', More.Sequence(7, 8, 2, 'VVV'));
        Observer.Observe('pi attribute text VVV', More.Sequence(7, 8, 4, 'VVV'));
        Observer.Observe('pi attribute comment VVV', More.Sequence(7, 8, 5, 'VVV'));
        Observer.Observe('pi attribute cdata VVV', More.Sequence(7, 8, 6, 'VVV'));
        Observer.Observe('pi attribute pi VVV', More.Sequence(7, 8, 7, 'VVV'));
        Observer.Observe('pi attribute attribute VVV', More.Sequence(7, 8, 8, 'VVV'));
        Observer.Observe('pi attribute utf8 doc VVV', More.Sequence(7, 8, 15, 'VVV'));
        Observer.Observe('pi attribute latin1 doc VVV', More.Sequence(7, 8, 16, 'VVV'));
        Observer.Observe('pi attribute pi-first doc VVV', More.Sequence(7, 8, 31, 'VVV'));
        Observer.Expect('pi attribute element VVV', 'ok=13 ok=13 ok=43 z=43 783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi attribute document VVV', 'ok=13 ok=13 ok=83 z=83 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi attribute text VVV', 'ok=13 ok=13 ok=13 z=13 783D2274776F227A6978653F3E');
        Observer.Expect('pi attribute comment VVV', 'ok=13 ok=13 ok=17 z=17 783D2274776F227A212D2D7369782D2D3E');
        Observer.Expect('pi attribute cdata VVV', 'ok=13 ok=13 ok=22 z=22 783D2274776F227A215B43444154415B7369785D5D3E');
        Observer.Expect('pi attribute pi VVV', 'ok=13 ok=13 ok=17 z=17 783D2274776F227A3F7069207369783F3E');
        Observer.Expect('pi attribute attribute VVV', 'ok=13 ok=13 ok=14 z=15 783D2274776F22783D22736978227A');
        Observer.Expect('pi attribute utf8 doc VVV', 'ok=13 ok=13 ok=97 z=97 783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi attribute latin1 doc VVV', 'ok=13 ok=13 ok=102 z=102 783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi attribute pi-first doc VVV', 'ok=13 ok=13 ok=64 z=64 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PI_Utf8Doc_Then_Each()
    begin
        Observer.Observe('pi utf8 doc element VVV', More.Sequence(7, 15, 1, 'VVV'));
        Observer.Observe('pi utf8 doc document VVV', More.Sequence(7, 15, 2, 'VVV'));
        Observer.Observe('pi utf8 doc text VVV', More.Sequence(7, 15, 4, 'VVV'));
        Observer.Observe('pi utf8 doc comment VVV', More.Sequence(7, 15, 5, 'VVV'));
        Observer.Observe('pi utf8 doc cdata VVV', More.Sequence(7, 15, 6, 'VVV'));
        Observer.Observe('pi utf8 doc pi VVV', More.Sequence(7, 15, 7, 'VVV'));
        Observer.Observe('pi utf8 doc attribute VVV', More.Sequence(7, 15, 8, 'VVV'));
        Observer.Observe('pi utf8 doc utf8 doc VVV', More.Sequence(7, 15, 15, 'VVV'));
        Observer.Observe('pi utf8 doc latin1 doc VVV', More.Sequence(7, 15, 16, 'VVV'));
        Observer.Observe('pi utf8 doc pi-first doc VVV', More.Sequence(7, 15, 31, 'VVV'));
        Observer.Expect('pi utf8 doc element VVV', 'ok=13 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi utf8 doc document VVV', 'ok=13 ok=93 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi utf8 doc text VVV', 'ok=13 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi utf8 doc comment VVV', 'ok=13 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi utf8 doc cdata VVV', 'ok=13 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi utf8 doc pi VVV', 'ok=13 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi utf8 doc attribute VVV', 'ok=13 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi utf8 doc utf8 doc VVV', 'ok=13 ok=93 ok=147 z=147 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi utf8 doc latin1 doc VVV', 'ok=13 ok=93 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi utf8 doc pi-first doc VVV', 'ok=13 ok=93 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PI_Latin1Doc_Then_Each()
    begin
        Observer.Observe('pi latin1 doc element VVV', More.Sequence(7, 16, 1, 'VVV'));
        Observer.Observe('pi latin1 doc document VVV', More.Sequence(7, 16, 2, 'VVV'));
        Observer.Observe('pi latin1 doc text VVV', More.Sequence(7, 16, 4, 'VVV'));
        Observer.Observe('pi latin1 doc comment VVV', More.Sequence(7, 16, 5, 'VVV'));
        Observer.Observe('pi latin1 doc cdata VVV', More.Sequence(7, 16, 6, 'VVV'));
        Observer.Observe('pi latin1 doc pi VVV', More.Sequence(7, 16, 7, 'VVV'));
        Observer.Observe('pi latin1 doc attribute VVV', More.Sequence(7, 16, 8, 'VVV'));
        Observer.Observe('pi latin1 doc utf8 doc VVV', More.Sequence(7, 16, 15, 'VVV'));
        Observer.Observe('pi latin1 doc latin1 doc VVV', More.Sequence(7, 16, 16, 'VVV'));
        Observer.Observe('pi latin1 doc pi-first doc VVV', More.Sequence(7, 16, 31, 'VVV'));
        Observer.Expect('pi latin1 doc element VVV', 'ok=13 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi latin1 doc document VVV', 'ok=13 ok=95 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi latin1 doc text VVV', 'ok=13 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi latin1 doc comment VVV', 'ok=13 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi latin1 doc cdata VVV', 'ok=13 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi latin1 doc pi VVV', 'ok=13 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi latin1 doc attribute VVV', 'ok=13 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi latin1 doc utf8 doc VVV', 'ok=13 ok=95 ok=149 z=149 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi latin1 doc latin1 doc VVV', 'ok=13 ok=95 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi latin1 doc pi-first doc VVV', 'ok=13 ok=95 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PI_PiFirstDoc_Then_Each()
    begin
        Observer.Observe('pi pi-first doc element VVV', More.Sequence(7, 31, 1, 'VVV'));
        Observer.Observe('pi pi-first doc document VVV', More.Sequence(7, 31, 2, 'VVV'));
        Observer.Observe('pi pi-first doc text VVV', More.Sequence(7, 31, 4, 'VVV'));
        Observer.Observe('pi pi-first doc comment VVV', More.Sequence(7, 31, 5, 'VVV'));
        Observer.Observe('pi pi-first doc cdata VVV', More.Sequence(7, 31, 6, 'VVV'));
        Observer.Observe('pi pi-first doc pi VVV', More.Sequence(7, 31, 7, 'VVV'));
        Observer.Observe('pi pi-first doc attribute VVV', More.Sequence(7, 31, 8, 'VVV'));
        Observer.Observe('pi pi-first doc utf8 doc VVV', More.Sequence(7, 31, 15, 'VVV'));
        Observer.Observe('pi pi-first doc latin1 doc VVV', More.Sequence(7, 31, 16, 'VVV'));
        Observer.Observe('pi pi-first doc pi-first doc VVV', More.Sequence(7, 31, 31, 'VVV'));
        Observer.Expect('pi pi-first doc element VVV', 'ok=13 ok=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi pi-first doc document VVV', 'ok=13 ok=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi pi-first doc text VVV', 'ok=13 ok=60 ok=60 z=60 7ABBBF7369786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi pi-first doc comment VVV', 'ok=13 ok=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi pi-first doc cdata VVV', 'ok=13 ok=60 ok=60 z=60 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi pi-first doc pi VVV', 'ok=13 ok=60 ok=60 z=60 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi pi-first doc attribute VVV', 'ok=13 ok=60 ok=60 z=60 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi pi-first doc utf8 doc VVV', 'ok=13 ok=60 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi pi-first doc latin1 doc VVV', 'ok=13 ok=60 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi pi-first doc pi-first doc VVV', 'ok=13 ok=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Element_Then_Each()
    begin
        Observer.Observe('attribute element element VVV', More.Sequence(8, 1, 1, 'VVV'));
        Observer.Observe('attribute element document VVV', More.Sequence(8, 1, 2, 'VVV'));
        Observer.Observe('attribute element text VVV', More.Sequence(8, 1, 4, 'VVV'));
        Observer.Observe('attribute element comment VVV', More.Sequence(8, 1, 5, 'VVV'));
        Observer.Observe('attribute element cdata VVV', More.Sequence(8, 1, 6, 'VVV'));
        Observer.Observe('attribute element pi VVV', More.Sequence(8, 1, 7, 'VVV'));
        Observer.Observe('attribute element attribute VVV', More.Sequence(8, 1, 8, 'VVV'));
        Observer.Observe('attribute element utf8 doc VVV', More.Sequence(8, 1, 15, 'VVV'));
        Observer.Observe('attribute element latin1 doc VVV', More.Sequence(8, 1, 16, 'VVV'));
        Observer.Observe('attribute element pi-first doc VVV', More.Sequence(8, 1, 31, 'VVV'));
        Observer.Expect('attribute element element VVV', 'ok=7 ok=43 ok=43 z=43 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element document VVV', 'ok=7 ok=43 ok=83 z=83 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element text VVV', 'ok=7 ok=43 ok=43 z=43 783D226F6E65227A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element comment VVV', 'ok=7 ok=43 ok=43 z=43 783D226F6E65227A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element cdata VVV', 'ok=7 ok=43 ok=43 z=43 783D226F6E65227A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element pi VVV', 'ok=7 ok=43 ok=43 z=43 783D226F6E65227A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element attribute VVV', 'ok=7 ok=43 ok=43 z=43 783D226F6E6522783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element utf8 doc VVV', 'ok=7 ok=43 ok=97 z=97 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element latin1 doc VVV', 'ok=7 ok=43 ok=102 z=102 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element pi-first doc VVV', 'ok=7 ok=43 ok=64 z=64 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Document_Then_Each()
    begin
        Observer.Observe('attribute document element VVV', More.Sequence(8, 2, 1, 'VVV'));
        Observer.Observe('attribute document document VVV', More.Sequence(8, 2, 2, 'VVV'));
        Observer.Observe('attribute document text VVV', More.Sequence(8, 2, 4, 'VVV'));
        Observer.Observe('attribute document comment VVV', More.Sequence(8, 2, 5, 'VVV'));
        Observer.Observe('attribute document cdata VVV', More.Sequence(8, 2, 6, 'VVV'));
        Observer.Observe('attribute document pi VVV', More.Sequence(8, 2, 7, 'VVV'));
        Observer.Observe('attribute document attribute VVV', More.Sequence(8, 2, 8, 'VVV'));
        Observer.Observe('attribute document utf8 doc VVV', More.Sequence(8, 2, 15, 'VVV'));
        Observer.Observe('attribute document latin1 doc VVV', More.Sequence(8, 2, 16, 'VVV'));
        Observer.Observe('attribute document pi-first doc VVV', More.Sequence(8, 2, 31, 'VVV'));
        Observer.Expect('attribute document element VVV', 'ok=7 ok=83 ok=83 z=83 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document document VVV', 'ok=7 ok=83 ok=83 z=83 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document text VVV', 'ok=7 ok=83 ok=83 z=83 783D226F6E65227A69786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document comment VVV', 'ok=7 ok=83 ok=83 z=83 783D226F6E65227A212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document cdata VVV', 'ok=7 ok=83 ok=83 z=83 783D226F6E65227A215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document pi VVV', 'ok=7 ok=83 ok=83 z=83 783D226F6E65227A3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document attribute VVV', 'ok=7 ok=83 ok=83 z=83 783D226F6E6522783D22736978227A7273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document utf8 doc VVV', 'ok=7 ok=83 ok=119 z=119 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document latin1 doc VVV', 'ok=7 ok=83 ok=119 z=119 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document pi-first doc VVV', 'ok=7 ok=83 ok=83 z=83 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Text_Then_Each()
    begin
        Observer.Observe('attribute text element VVV', More.Sequence(8, 4, 1, 'VVV'));
        Observer.Observe('attribute text document VVV', More.Sequence(8, 4, 2, 'VVV'));
        Observer.Observe('attribute text text VVV', More.Sequence(8, 4, 4, 'VVV'));
        Observer.Observe('attribute text comment VVV', More.Sequence(8, 4, 5, 'VVV'));
        Observer.Observe('attribute text cdata VVV', More.Sequence(8, 4, 6, 'VVV'));
        Observer.Observe('attribute text pi VVV', More.Sequence(8, 4, 7, 'VVV'));
        Observer.Observe('attribute text attribute VVV', More.Sequence(8, 4, 8, 'VVV'));
        Observer.Observe('attribute text utf8 doc VVV', More.Sequence(8, 4, 15, 'VVV'));
        Observer.Observe('attribute text latin1 doc VVV', More.Sequence(8, 4, 16, 'VVV'));
        Observer.Observe('attribute text pi-first doc VVV', More.Sequence(8, 4, 31, 'VVV'));
        Observer.Expect('attribute text element VVV', 'ok=7 ok=10 ok=43 z=43 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute text document VVV', 'ok=7 ok=10 ok=83 z=83 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute text text VVV', 'ok=7 ok=10 ok=10 z=10 783D226F6E65227A6978');
        Observer.Expect('attribute text comment VVV', 'ok=7 ok=10 ok=17 z=17 783D226F6E65227A212D2D7369782D2D3E');
        Observer.Expect('attribute text cdata VVV', 'ok=7 ok=10 ok=22 z=22 783D226F6E65227A215B43444154415B7369785D5D3E');
        Observer.Expect('attribute text pi VVV', 'ok=7 ok=10 ok=17 z=17 783D226F6E65227A3F7069207369783F3E');
        Observer.Expect('attribute text attribute VVV', 'ok=7 ok=10 ok=14 z=15 783D226F6E6522783D22736978227A');
        Observer.Expect('attribute text utf8 doc VVV', 'ok=7 ok=10 ok=97 z=97 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute text latin1 doc VVV', 'ok=7 ok=10 ok=102 z=102 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute text pi-first doc VVV', 'ok=7 ok=10 ok=64 z=64 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Comment_Then_Each()
    begin
        Observer.Observe('attribute comment element VVV', More.Sequence(8, 5, 1, 'VVV'));
        Observer.Observe('attribute comment document VVV', More.Sequence(8, 5, 2, 'VVV'));
        Observer.Observe('attribute comment text VVV', More.Sequence(8, 5, 4, 'VVV'));
        Observer.Observe('attribute comment comment VVV', More.Sequence(8, 5, 5, 'VVV'));
        Observer.Observe('attribute comment cdata VVV', More.Sequence(8, 5, 6, 'VVV'));
        Observer.Observe('attribute comment pi VVV', More.Sequence(8, 5, 7, 'VVV'));
        Observer.Observe('attribute comment attribute VVV', More.Sequence(8, 5, 8, 'VVV'));
        Observer.Observe('attribute comment utf8 doc VVV', More.Sequence(8, 5, 15, 'VVV'));
        Observer.Observe('attribute comment latin1 doc VVV', More.Sequence(8, 5, 16, 'VVV'));
        Observer.Observe('attribute comment pi-first doc VVV', More.Sequence(8, 5, 31, 'VVV'));
        Observer.Expect('attribute comment element VVV', 'ok=7 ok=17 ok=43 z=43 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute comment document VVV', 'ok=7 ok=17 ok=83 z=83 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute comment text VVV', 'ok=7 ok=17 ok=17 z=17 783D226F6E65227A69782D74776F2D2D3E');
        Observer.Expect('attribute comment comment VVV', 'ok=7 ok=17 ok=17 z=17 783D226F6E65227A212D2D7369782D2D3E');
        Observer.Expect('attribute comment cdata VVV', 'ok=7 ok=17 ok=22 z=22 783D226F6E65227A215B43444154415B7369785D5D3E');
        Observer.Expect('attribute comment pi VVV', 'ok=7 ok=17 ok=17 z=17 783D226F6E65227A3F7069207369783F3E');
        Observer.Expect('attribute comment attribute VVV', 'ok=7 ok=17 ok=17 z=17 783D226F6E6522783D22736978227A2D3E');
        Observer.Expect('attribute comment utf8 doc VVV', 'ok=7 ok=17 ok=97 z=97 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute comment latin1 doc VVV', 'ok=7 ok=17 ok=102 z=102 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute comment pi-first doc VVV', 'ok=7 ok=17 ok=64 z=64 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_CData_Then_Each()
    begin
        Observer.Observe('attribute cdata element VVV', More.Sequence(8, 6, 1, 'VVV'));
        Observer.Observe('attribute cdata document VVV', More.Sequence(8, 6, 2, 'VVV'));
        Observer.Observe('attribute cdata text VVV', More.Sequence(8, 6, 4, 'VVV'));
        Observer.Observe('attribute cdata comment VVV', More.Sequence(8, 6, 5, 'VVV'));
        Observer.Observe('attribute cdata cdata VVV', More.Sequence(8, 6, 6, 'VVV'));
        Observer.Observe('attribute cdata pi VVV', More.Sequence(8, 6, 7, 'VVV'));
        Observer.Observe('attribute cdata attribute VVV', More.Sequence(8, 6, 8, 'VVV'));
        Observer.Observe('attribute cdata utf8 doc VVV', More.Sequence(8, 6, 15, 'VVV'));
        Observer.Observe('attribute cdata latin1 doc VVV', More.Sequence(8, 6, 16, 'VVV'));
        Observer.Observe('attribute cdata pi-first doc VVV', More.Sequence(8, 6, 31, 'VVV'));
        Observer.Expect('attribute cdata element VVV', 'ok=7 ok=22 ok=43 z=43 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute cdata document VVV', 'ok=7 ok=22 ok=83 z=83 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute cdata text VVV', 'ok=7 ok=22 ok=22 z=22 783D226F6E65227A697843444154415B74776F5D5D3E');
        Observer.Expect('attribute cdata comment VVV', 'ok=7 ok=22 ok=22 z=22 783D226F6E65227A212D2D7369782D2D3E776F5D5D3E');
        Observer.Expect('attribute cdata cdata VVV', 'ok=7 ok=22 ok=22 z=22 783D226F6E65227A215B43444154415B7369785D5D3E');
        Observer.Expect('attribute cdata pi VVV', 'ok=7 ok=22 ok=22 z=22 783D226F6E65227A3F7069207369783F3E776F5D5D3E');
        Observer.Expect('attribute cdata attribute VVV', 'ok=7 ok=22 ok=22 z=22 783D226F6E6522783D22736978227A5B74776F5D5D3E');
        Observer.Expect('attribute cdata utf8 doc VVV', 'ok=7 ok=22 ok=97 z=97 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute cdata latin1 doc VVV', 'ok=7 ok=22 ok=102 z=102 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute cdata pi-first doc VVV', 'ok=7 ok=22 ok=64 z=64 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_PI_Then_Each()
    begin
        Observer.Observe('attribute pi element VVV', More.Sequence(8, 7, 1, 'VVV'));
        Observer.Observe('attribute pi document VVV', More.Sequence(8, 7, 2, 'VVV'));
        Observer.Observe('attribute pi text VVV', More.Sequence(8, 7, 4, 'VVV'));
        Observer.Observe('attribute pi comment VVV', More.Sequence(8, 7, 5, 'VVV'));
        Observer.Observe('attribute pi cdata VVV', More.Sequence(8, 7, 6, 'VVV'));
        Observer.Observe('attribute pi pi VVV', More.Sequence(8, 7, 7, 'VVV'));
        Observer.Observe('attribute pi attribute VVV', More.Sequence(8, 7, 8, 'VVV'));
        Observer.Observe('attribute pi utf8 doc VVV', More.Sequence(8, 7, 15, 'VVV'));
        Observer.Observe('attribute pi latin1 doc VVV', More.Sequence(8, 7, 16, 'VVV'));
        Observer.Observe('attribute pi pi-first doc VVV', More.Sequence(8, 7, 31, 'VVV'));
        Observer.Expect('attribute pi element VVV', 'ok=7 ok=17 ok=43 z=43 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute pi document VVV', 'ok=7 ok=17 ok=83 z=83 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute pi text VVV', 'ok=7 ok=17 ok=17 z=17 783D226F6E65227A6978692074776F3F3E');
        Observer.Expect('attribute pi comment VVV', 'ok=7 ok=17 ok=17 z=17 783D226F6E65227A212D2D7369782D2D3E');
        Observer.Expect('attribute pi cdata VVV', 'ok=7 ok=17 ok=22 z=22 783D226F6E65227A215B43444154415B7369785D5D3E');
        Observer.Expect('attribute pi pi VVV', 'ok=7 ok=17 ok=17 z=17 783D226F6E65227A3F7069207369783F3E');
        Observer.Expect('attribute pi attribute VVV', 'ok=7 ok=17 ok=17 z=17 783D226F6E6522783D22736978227A3F3E');
        Observer.Expect('attribute pi utf8 doc VVV', 'ok=7 ok=17 ok=97 z=97 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute pi latin1 doc VVV', 'ok=7 ok=17 ok=102 z=102 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute pi pi-first doc VVV', 'ok=7 ok=17 ok=64 z=64 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Attribute_Then_Each()
    begin
        Observer.Observe('attribute attribute element VVV', More.Sequence(8, 8, 1, 'VVV'));
        Observer.Observe('attribute attribute document VVV', More.Sequence(8, 8, 2, 'VVV'));
        Observer.Observe('attribute attribute text VVV', More.Sequence(8, 8, 4, 'VVV'));
        Observer.Observe('attribute attribute comment VVV', More.Sequence(8, 8, 5, 'VVV'));
        Observer.Observe('attribute attribute cdata VVV', More.Sequence(8, 8, 6, 'VVV'));
        Observer.Observe('attribute attribute pi VVV', More.Sequence(8, 8, 7, 'VVV'));
        Observer.Observe('attribute attribute attribute VVV', More.Sequence(8, 8, 8, 'VVV'));
        Observer.Observe('attribute attribute utf8 doc VVV', More.Sequence(8, 8, 15, 'VVV'));
        Observer.Observe('attribute attribute latin1 doc VVV', More.Sequence(8, 8, 16, 'VVV'));
        Observer.Observe('attribute attribute pi-first doc VVV', More.Sequence(8, 8, 31, 'VVV'));
        Observer.Expect('attribute attribute element VVV', 'ok=7 ok=14 ok=50 z=50 783D226F6E6522783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute attribute document VVV', 'ok=7 ok=14 ok=90 z=90 783D226F6E6522783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute attribute text VVV', 'ok=7 ok=14 ok=17 z=17 783D226F6E6522783D2274776F227A6978');
        Observer.Expect('attribute attribute comment VVV', 'ok=7 ok=14 ok=24 z=24 783D226F6E6522783D2274776F227A212D2D7369782D2D3E');
        Observer.Expect('attribute attribute cdata VVV', 'ok=7 ok=14 ok=29 z=29 783D226F6E6522783D2274776F227A215B43444154415B7369785D5D3E');
        Observer.Expect('attribute attribute pi VVV', 'ok=7 ok=14 ok=24 z=24 783D226F6E6522783D2274776F227A3F7069207369783F3E');
        Observer.Expect('attribute attribute attribute VVV', 'ok=7 ok=14 ok=21 z=22 783D226F6E6522783D2274776F22783D22736978227A');
        Observer.Expect('attribute attribute utf8 doc VVV', 'ok=7 ok=14 ok=104 z=104 783D226F6E6522783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute attribute latin1 doc VVV', 'ok=7 ok=14 ok=109 z=109 783D226F6E6522783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute attribute pi-first doc VVV', 'ok=7 ok=14 ok=71 z=71 783D226F6E6522783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Utf8Doc_Then_Each()
    begin
        Observer.Observe('attribute utf8 doc element VVV', More.Sequence(8, 15, 1, 'VVV'));
        Observer.Observe('attribute utf8 doc document VVV', More.Sequence(8, 15, 2, 'VVV'));
        Observer.Observe('attribute utf8 doc text VVV', More.Sequence(8, 15, 4, 'VVV'));
        Observer.Observe('attribute utf8 doc comment VVV', More.Sequence(8, 15, 5, 'VVV'));
        Observer.Observe('attribute utf8 doc cdata VVV', More.Sequence(8, 15, 6, 'VVV'));
        Observer.Observe('attribute utf8 doc pi VVV', More.Sequence(8, 15, 7, 'VVV'));
        Observer.Observe('attribute utf8 doc attribute VVV', More.Sequence(8, 15, 8, 'VVV'));
        Observer.Observe('attribute utf8 doc utf8 doc VVV', More.Sequence(8, 15, 15, 'VVV'));
        Observer.Observe('attribute utf8 doc latin1 doc VVV', More.Sequence(8, 15, 16, 'VVV'));
        Observer.Observe('attribute utf8 doc pi-first doc VVV', More.Sequence(8, 15, 31, 'VVV'));
        Observer.Expect('attribute utf8 doc element VVV', 'ok=7 ok=97 ok=97 z=97 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute utf8 doc document VVV', 'ok=7 ok=97 ok=137 z=137 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute utf8 doc text VVV', 'ok=7 ok=97 ok=97 z=97 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute utf8 doc comment VVV', 'ok=7 ok=97 ok=97 z=97 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute utf8 doc cdata VVV', 'ok=7 ok=97 ok=97 z=97 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute utf8 doc pi VVV', 'ok=7 ok=97 ok=97 z=97 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute utf8 doc attribute VVV', 'ok=7 ok=97 ok=97 z=97 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute utf8 doc utf8 doc VVV', 'ok=7 ok=97 ok=151 z=151 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute utf8 doc latin1 doc VVV', 'ok=7 ok=97 ok=156 z=156 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute utf8 doc pi-first doc VVV', 'ok=7 ok=97 ok=118 z=118 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Latin1Doc_Then_Each()
    begin
        Observer.Observe('attribute latin1 doc element VVV', More.Sequence(8, 16, 1, 'VVV'));
        Observer.Observe('attribute latin1 doc document VVV', More.Sequence(8, 16, 2, 'VVV'));
        Observer.Observe('attribute latin1 doc text VVV', More.Sequence(8, 16, 4, 'VVV'));
        Observer.Observe('attribute latin1 doc comment VVV', More.Sequence(8, 16, 5, 'VVV'));
        Observer.Observe('attribute latin1 doc cdata VVV', More.Sequence(8, 16, 6, 'VVV'));
        Observer.Observe('attribute latin1 doc pi VVV', More.Sequence(8, 16, 7, 'VVV'));
        Observer.Observe('attribute latin1 doc attribute VVV', More.Sequence(8, 16, 8, 'VVV'));
        Observer.Observe('attribute latin1 doc utf8 doc VVV', More.Sequence(8, 16, 15, 'VVV'));
        Observer.Observe('attribute latin1 doc latin1 doc VVV', More.Sequence(8, 16, 16, 'VVV'));
        Observer.Observe('attribute latin1 doc pi-first doc VVV', More.Sequence(8, 16, 31, 'VVV'));
        Observer.Expect('attribute latin1 doc element VVV', 'ok=7 ok=102 ok=102 z=102 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute latin1 doc document VVV', 'ok=7 ok=102 ok=142 z=142 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute latin1 doc text VVV', 'ok=7 ok=102 ok=102 z=102 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute latin1 doc comment VVV', 'ok=7 ok=102 ok=102 z=102 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute latin1 doc cdata VVV', 'ok=7 ok=102 ok=102 z=102 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute latin1 doc pi VVV', 'ok=7 ok=102 ok=102 z=102 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute latin1 doc attribute VVV', 'ok=7 ok=102 ok=102 z=102 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute latin1 doc utf8 doc VVV', 'ok=7 ok=102 ok=156 z=156 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute latin1 doc latin1 doc VVV', 'ok=7 ok=102 ok=161 z=161 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute latin1 doc pi-first doc VVV', 'ok=7 ok=102 ok=123 z=123 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_PiFirstDoc_Then_Each()
    begin
        Observer.Observe('attribute pi-first doc element VVV', More.Sequence(8, 31, 1, 'VVV'));
        Observer.Observe('attribute pi-first doc document VVV', More.Sequence(8, 31, 2, 'VVV'));
        Observer.Observe('attribute pi-first doc text VVV', More.Sequence(8, 31, 4, 'VVV'));
        Observer.Observe('attribute pi-first doc comment VVV', More.Sequence(8, 31, 5, 'VVV'));
        Observer.Observe('attribute pi-first doc cdata VVV', More.Sequence(8, 31, 6, 'VVV'));
        Observer.Observe('attribute pi-first doc pi VVV', More.Sequence(8, 31, 7, 'VVV'));
        Observer.Observe('attribute pi-first doc attribute VVV', More.Sequence(8, 31, 8, 'VVV'));
        Observer.Observe('attribute pi-first doc utf8 doc VVV', More.Sequence(8, 31, 15, 'VVV'));
        Observer.Observe('attribute pi-first doc latin1 doc VVV', More.Sequence(8, 31, 16, 'VVV'));
        Observer.Observe('attribute pi-first doc pi-first doc VVV', More.Sequence(8, 31, 31, 'VVV'));
        Observer.Expect('attribute pi-first doc element VVV', 'ok=7 ok=64 ok=64 z=64 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('attribute pi-first doc document VVV', 'ok=7 ok=64 ok=83 z=83 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute pi-first doc text VVV', 'ok=7 ok=64 ok=64 z=64 783D226F6E65227A69786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('attribute pi-first doc comment VVV', 'ok=7 ok=64 ok=64 z=64 783D226F6E65227A212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('attribute pi-first doc cdata VVV', 'ok=7 ok=64 ok=64 z=64 783D226F6E65227A215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('attribute pi-first doc pi VVV', 'ok=7 ok=64 ok=64 z=64 783D226F6E65227A3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('attribute pi-first doc attribute VVV', 'ok=7 ok=64 ok=64 z=64 783D226F6E6522783D22736978227A7273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('attribute pi-first doc utf8 doc VVV', 'ok=7 ok=64 ok=100 z=100 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute pi-first doc latin1 doc VVV', 'ok=7 ok=64 ok=102 z=102 783D226F6E65223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute pi-first doc pi-first doc VVV', 'ok=7 ok=64 ok=64 z=64 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8Doc_Element_Then_Each()
    begin
        Observer.Observe('utf8 doc element element VVV', More.Sequence(15, 1, 1, 'VVV'));
        Observer.Observe('utf8 doc element document VVV', More.Sequence(15, 1, 2, 'VVV'));
        Observer.Observe('utf8 doc element text VVV', More.Sequence(15, 1, 4, 'VVV'));
        Observer.Observe('utf8 doc element comment VVV', More.Sequence(15, 1, 5, 'VVV'));
        Observer.Observe('utf8 doc element cdata VVV', More.Sequence(15, 1, 6, 'VVV'));
        Observer.Observe('utf8 doc element pi VVV', More.Sequence(15, 1, 7, 'VVV'));
        Observer.Observe('utf8 doc element attribute VVV', More.Sequence(15, 1, 8, 'VVV'));
        Observer.Observe('utf8 doc element utf8 doc VVV', More.Sequence(15, 1, 15, 'VVV'));
        Observer.Observe('utf8 doc element latin1 doc VVV', More.Sequence(15, 1, 16, 'VVV'));
        Observer.Observe('utf8 doc element pi-first doc VVV', More.Sequence(15, 1, 31, 'VVV'));
        Observer.Expect('utf8 doc element element VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc element document VVV', 'ok=93 ok=93 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc element text VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc element comment VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc element cdata VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc element pi VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc element attribute VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc element utf8 doc VVV', 'ok=93 ok=93 ok=147 z=147 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc element latin1 doc VVV', 'ok=93 ok=93 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc element pi-first doc VVV', 'ok=93 ok=93 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8Doc_Document_Then_Each()
    begin
        Observer.Observe('utf8 doc document element VVV', More.Sequence(15, 2, 1, 'VVV'));
        Observer.Observe('utf8 doc document document VVV', More.Sequence(15, 2, 2, 'VVV'));
        Observer.Observe('utf8 doc document text VVV', More.Sequence(15, 2, 4, 'VVV'));
        Observer.Observe('utf8 doc document comment VVV', More.Sequence(15, 2, 5, 'VVV'));
        Observer.Observe('utf8 doc document cdata VVV', More.Sequence(15, 2, 6, 'VVV'));
        Observer.Observe('utf8 doc document pi VVV', More.Sequence(15, 2, 7, 'VVV'));
        Observer.Observe('utf8 doc document attribute VVV', More.Sequence(15, 2, 8, 'VVV'));
        Observer.Observe('utf8 doc document utf8 doc VVV', More.Sequence(15, 2, 15, 'VVV'));
        Observer.Observe('utf8 doc document latin1 doc VVV', More.Sequence(15, 2, 16, 'VVV'));
        Observer.Observe('utf8 doc document pi-first doc VVV', More.Sequence(15, 2, 31, 'VVV'));
        Observer.Expect('utf8 doc document element VVV', 'ok=93 ok=133 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc document document VVV', 'ok=93 ok=133 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc document text VVV', 'ok=93 ok=133 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A69786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc document comment VVV', 'ok=93 ok=133 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc document cdata VVV', 'ok=93 ok=133 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc document pi VVV', 'ok=93 ok=133 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc document attribute VVV', 'ok=93 ok=133 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D22736978227A7273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc document utf8 doc VVV', 'ok=93 ok=133 ok=169 z=169 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc document latin1 doc VVV', 'ok=93 ok=133 ok=169 z=169 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc document pi-first doc VVV', 'ok=93 ok=133 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8Doc_Text_Then_Each()
    begin
        Observer.Observe('utf8 doc text element VVV', More.Sequence(15, 4, 1, 'VVV'));
        Observer.Observe('utf8 doc text document VVV', More.Sequence(15, 4, 2, 'VVV'));
        Observer.Observe('utf8 doc text text VVV', More.Sequence(15, 4, 4, 'VVV'));
        Observer.Observe('utf8 doc text comment VVV', More.Sequence(15, 4, 5, 'VVV'));
        Observer.Observe('utf8 doc text cdata VVV', More.Sequence(15, 4, 6, 'VVV'));
        Observer.Observe('utf8 doc text pi VVV', More.Sequence(15, 4, 7, 'VVV'));
        Observer.Observe('utf8 doc text attribute VVV', More.Sequence(15, 4, 8, 'VVV'));
        Observer.Observe('utf8 doc text utf8 doc VVV', More.Sequence(15, 4, 15, 'VVV'));
        Observer.Observe('utf8 doc text latin1 doc VVV', More.Sequence(15, 4, 16, 'VVV'));
        Observer.Observe('utf8 doc text pi-first doc VVV', More.Sequence(15, 4, 31, 'VVV'));
        Observer.Expect('utf8 doc text element VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc text document VVV', 'ok=93 ok=93 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc text text VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc text comment VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc text cdata VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc text pi VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc text attribute VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc text utf8 doc VVV', 'ok=93 ok=93 ok=147 z=147 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc text latin1 doc VVV', 'ok=93 ok=93 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc text pi-first doc VVV', 'ok=93 ok=93 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8Doc_Comment_Then_Each()
    begin
        Observer.Observe('utf8 doc comment element VVV', More.Sequence(15, 5, 1, 'VVV'));
        Observer.Observe('utf8 doc comment document VVV', More.Sequence(15, 5, 2, 'VVV'));
        Observer.Observe('utf8 doc comment text VVV', More.Sequence(15, 5, 4, 'VVV'));
        Observer.Observe('utf8 doc comment comment VVV', More.Sequence(15, 5, 5, 'VVV'));
        Observer.Observe('utf8 doc comment cdata VVV', More.Sequence(15, 5, 6, 'VVV'));
        Observer.Observe('utf8 doc comment pi VVV', More.Sequence(15, 5, 7, 'VVV'));
        Observer.Observe('utf8 doc comment attribute VVV', More.Sequence(15, 5, 8, 'VVV'));
        Observer.Observe('utf8 doc comment utf8 doc VVV', More.Sequence(15, 5, 15, 'VVV'));
        Observer.Observe('utf8 doc comment latin1 doc VVV', More.Sequence(15, 5, 16, 'VVV'));
        Observer.Observe('utf8 doc comment pi-first doc VVV', More.Sequence(15, 5, 31, 'VVV'));
        Observer.Expect('utf8 doc comment element VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc comment document VVV', 'ok=93 ok=93 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc comment text VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A69782D74776F2D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc comment comment VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc comment cdata VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc comment pi VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc comment attribute VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D22736978227A2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc comment utf8 doc VVV', 'ok=93 ok=93 ok=147 z=147 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc comment latin1 doc VVV', 'ok=93 ok=93 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc comment pi-first doc VVV', 'ok=93 ok=93 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8Doc_CData_Then_Each()
    begin
        Observer.Observe('utf8 doc cdata element VVV', More.Sequence(15, 6, 1, 'VVV'));
        Observer.Observe('utf8 doc cdata document VVV', More.Sequence(15, 6, 2, 'VVV'));
        Observer.Observe('utf8 doc cdata text VVV', More.Sequence(15, 6, 4, 'VVV'));
        Observer.Observe('utf8 doc cdata comment VVV', More.Sequence(15, 6, 5, 'VVV'));
        Observer.Observe('utf8 doc cdata cdata VVV', More.Sequence(15, 6, 6, 'VVV'));
        Observer.Observe('utf8 doc cdata pi VVV', More.Sequence(15, 6, 7, 'VVV'));
        Observer.Observe('utf8 doc cdata attribute VVV', More.Sequence(15, 6, 8, 'VVV'));
        Observer.Observe('utf8 doc cdata utf8 doc VVV', More.Sequence(15, 6, 15, 'VVV'));
        Observer.Observe('utf8 doc cdata latin1 doc VVV', More.Sequence(15, 6, 16, 'VVV'));
        Observer.Observe('utf8 doc cdata pi-first doc VVV', More.Sequence(15, 6, 31, 'VVV'));
        Observer.Expect('utf8 doc cdata element VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc cdata document VVV', 'ok=93 ok=93 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc cdata text VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A697843444154415B74776F5D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc cdata comment VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E776F5D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc cdata cdata VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc cdata pi VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E776F5D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc cdata attribute VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D22736978227A5B74776F5D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc cdata utf8 doc VVV', 'ok=93 ok=93 ok=147 z=147 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc cdata latin1 doc VVV', 'ok=93 ok=93 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc cdata pi-first doc VVV', 'ok=93 ok=93 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8Doc_PI_Then_Each()
    begin
        Observer.Observe('utf8 doc pi element VVV', More.Sequence(15, 7, 1, 'VVV'));
        Observer.Observe('utf8 doc pi document VVV', More.Sequence(15, 7, 2, 'VVV'));
        Observer.Observe('utf8 doc pi text VVV', More.Sequence(15, 7, 4, 'VVV'));
        Observer.Observe('utf8 doc pi comment VVV', More.Sequence(15, 7, 5, 'VVV'));
        Observer.Observe('utf8 doc pi cdata VVV', More.Sequence(15, 7, 6, 'VVV'));
        Observer.Observe('utf8 doc pi pi VVV', More.Sequence(15, 7, 7, 'VVV'));
        Observer.Observe('utf8 doc pi attribute VVV', More.Sequence(15, 7, 8, 'VVV'));
        Observer.Observe('utf8 doc pi utf8 doc VVV', More.Sequence(15, 7, 15, 'VVV'));
        Observer.Observe('utf8 doc pi latin1 doc VVV', More.Sequence(15, 7, 16, 'VVV'));
        Observer.Observe('utf8 doc pi pi-first doc VVV', More.Sequence(15, 7, 31, 'VVV'));
        Observer.Expect('utf8 doc pi element VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc pi document VVV', 'ok=93 ok=93 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc pi text VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A6978692074776F3F3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc pi comment VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc pi cdata VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc pi pi VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc pi attribute VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D22736978227A3F3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc pi utf8 doc VVV', 'ok=93 ok=93 ok=147 z=147 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc pi latin1 doc VVV', 'ok=93 ok=93 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc pi pi-first doc VVV', 'ok=93 ok=93 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8Doc_Attribute_Then_Each()
    begin
        Observer.Observe('utf8 doc attribute element VVV', More.Sequence(15, 8, 1, 'VVV'));
        Observer.Observe('utf8 doc attribute document VVV', More.Sequence(15, 8, 2, 'VVV'));
        Observer.Observe('utf8 doc attribute text VVV', More.Sequence(15, 8, 4, 'VVV'));
        Observer.Observe('utf8 doc attribute comment VVV', More.Sequence(15, 8, 5, 'VVV'));
        Observer.Observe('utf8 doc attribute cdata VVV', More.Sequence(15, 8, 6, 'VVV'));
        Observer.Observe('utf8 doc attribute pi VVV', More.Sequence(15, 8, 7, 'VVV'));
        Observer.Observe('utf8 doc attribute attribute VVV', More.Sequence(15, 8, 8, 'VVV'));
        Observer.Observe('utf8 doc attribute utf8 doc VVV', More.Sequence(15, 8, 15, 'VVV'));
        Observer.Observe('utf8 doc attribute latin1 doc VVV', More.Sequence(15, 8, 16, 'VVV'));
        Observer.Observe('utf8 doc attribute pi-first doc VVV', More.Sequence(15, 8, 31, 'VVV'));
        Observer.Expect('utf8 doc attribute element VVV', 'ok=93 ok=93 ok=100 z=100 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc attribute document VVV', 'ok=93 ok=93 ok=140 z=140 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc attribute text VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D2274776F227A69786F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc attribute comment VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D2274776F227A212D2D7369782D2D3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc attribute cdata VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D2274776F227A215B43444154415B7369785D5D3E3E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc attribute pi VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D2274776F227A3F7069207369783F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc attribute attribute VVV', 'ok=93 ok=93 ok=93 z=93 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D2274776F22783D22736978227A3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc attribute utf8 doc VVV', 'ok=93 ok=93 ok=154 z=154 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc attribute latin1 doc VVV', 'ok=93 ok=93 ok=159 z=159 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc attribute pi-first doc VVV', 'ok=93 ok=93 ok=121 z=121 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8Doc_Utf8Doc_Then_Each()
    begin
        Observer.Observe('utf8 doc utf8 doc element VVV', More.Sequence(15, 15, 1, 'VVV'));
        Observer.Observe('utf8 doc utf8 doc document VVV', More.Sequence(15, 15, 2, 'VVV'));
        Observer.Observe('utf8 doc utf8 doc text VVV', More.Sequence(15, 15, 4, 'VVV'));
        Observer.Observe('utf8 doc utf8 doc comment VVV', More.Sequence(15, 15, 5, 'VVV'));
        Observer.Observe('utf8 doc utf8 doc cdata VVV', More.Sequence(15, 15, 6, 'VVV'));
        Observer.Observe('utf8 doc utf8 doc pi VVV', More.Sequence(15, 15, 7, 'VVV'));
        Observer.Observe('utf8 doc utf8 doc attribute VVV', More.Sequence(15, 15, 8, 'VVV'));
        Observer.Observe('utf8 doc utf8 doc utf8 doc VVV', More.Sequence(15, 15, 15, 'VVV'));
        Observer.Observe('utf8 doc utf8 doc latin1 doc VVV', More.Sequence(15, 15, 16, 'VVV'));
        Observer.Observe('utf8 doc utf8 doc pi-first doc VVV', More.Sequence(15, 15, 31, 'VVV'));
        Observer.Expect('utf8 doc utf8 doc element VVV', 'ok=93 ok=147 ok=147 z=147 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc utf8 doc document VVV', 'ok=93 ok=147 ok=187 z=187 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc utf8 doc text VVV', 'ok=93 ok=147 ok=147 z=147 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc utf8 doc comment VVV', 'ok=93 ok=147 ok=147 z=147 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc utf8 doc cdata VVV', 'ok=93 ok=147 ok=147 z=147 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc utf8 doc pi VVV', 'ok=93 ok=147 ok=147 z=147 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc utf8 doc attribute VVV', 'ok=93 ok=147 ok=147 z=147 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc utf8 doc utf8 doc VVV', 'ok=93 ok=147 ok=201 z=201 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc utf8 doc latin1 doc VVV', 'ok=93 ok=147 ok=206 z=206 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc utf8 doc pi-first doc VVV', 'ok=93 ok=147 ok=168 z=168 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8Doc_Latin1Doc_Then_Each()
    begin
        Observer.Observe('utf8 doc latin1 doc element VVV', More.Sequence(15, 16, 1, 'VVV'));
        Observer.Observe('utf8 doc latin1 doc document VVV', More.Sequence(15, 16, 2, 'VVV'));
        Observer.Observe('utf8 doc latin1 doc text VVV', More.Sequence(15, 16, 4, 'VVV'));
        Observer.Observe('utf8 doc latin1 doc comment VVV', More.Sequence(15, 16, 5, 'VVV'));
        Observer.Observe('utf8 doc latin1 doc cdata VVV', More.Sequence(15, 16, 6, 'VVV'));
        Observer.Observe('utf8 doc latin1 doc pi VVV', More.Sequence(15, 16, 7, 'VVV'));
        Observer.Observe('utf8 doc latin1 doc attribute VVV', More.Sequence(15, 16, 8, 'VVV'));
        Observer.Observe('utf8 doc latin1 doc utf8 doc VVV', More.Sequence(15, 16, 15, 'VVV'));
        Observer.Observe('utf8 doc latin1 doc latin1 doc VVV', More.Sequence(15, 16, 16, 'VVV'));
        Observer.Observe('utf8 doc latin1 doc pi-first doc VVV', More.Sequence(15, 16, 31, 'VVV'));
        Observer.Expect('utf8 doc latin1 doc element VVV', 'ok=93 ok=152 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc latin1 doc document VVV', 'ok=93 ok=152 ok=192 z=192 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc latin1 doc text VVV', 'ok=93 ok=152 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc latin1 doc comment VVV', 'ok=93 ok=152 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc latin1 doc cdata VVV', 'ok=93 ok=152 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc latin1 doc pi VVV', 'ok=93 ok=152 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc latin1 doc attribute VVV', 'ok=93 ok=152 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc latin1 doc utf8 doc VVV', 'ok=93 ok=152 ok=206 z=206 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc latin1 doc latin1 doc VVV', 'ok=93 ok=152 ok=211 z=211 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc latin1 doc pi-first doc VVV', 'ok=93 ok=152 ok=173 z=173 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Utf8Doc_PiFirstDoc_Then_Each()
    begin
        Observer.Observe('utf8 doc pi-first doc element VVV', More.Sequence(15, 31, 1, 'VVV'));
        Observer.Observe('utf8 doc pi-first doc document VVV', More.Sequence(15, 31, 2, 'VVV'));
        Observer.Observe('utf8 doc pi-first doc text VVV', More.Sequence(15, 31, 4, 'VVV'));
        Observer.Observe('utf8 doc pi-first doc comment VVV', More.Sequence(15, 31, 5, 'VVV'));
        Observer.Observe('utf8 doc pi-first doc cdata VVV', More.Sequence(15, 31, 6, 'VVV'));
        Observer.Observe('utf8 doc pi-first doc pi VVV', More.Sequence(15, 31, 7, 'VVV'));
        Observer.Observe('utf8 doc pi-first doc attribute VVV', More.Sequence(15, 31, 8, 'VVV'));
        Observer.Observe('utf8 doc pi-first doc utf8 doc VVV', More.Sequence(15, 31, 15, 'VVV'));
        Observer.Observe('utf8 doc pi-first doc latin1 doc VVV', More.Sequence(15, 31, 16, 'VVV'));
        Observer.Observe('utf8 doc pi-first doc pi-first doc VVV', More.Sequence(15, 31, 31, 'VVV'));
        Observer.Expect('utf8 doc pi-first doc element VVV', 'ok=93 ok=114 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('utf8 doc pi-first doc document VVV', 'ok=93 ok=114 ok=133 z=133 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc pi-first doc text VVV', 'ok=93 ok=114 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A69786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('utf8 doc pi-first doc comment VVV', 'ok=93 ok=114 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('utf8 doc pi-first doc cdata VVV', 'ok=93 ok=114 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('utf8 doc pi-first doc pi VVV', 'ok=93 ok=114 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('utf8 doc pi-first doc attribute VVV', 'ok=93 ok=114 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D22736978227A7273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('utf8 doc pi-first doc utf8 doc VVV', 'ok=93 ok=114 ok=150 z=150 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc pi-first doc latin1 doc VVV', 'ok=93 ok=114 ok=152 z=152 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('utf8 doc pi-first doc pi-first doc VVV', 'ok=93 ok=114 ok=114 z=114 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Latin1Doc_Element_Then_Each()
    begin
        Observer.Observe('latin1 doc element element VVV', More.Sequence(16, 1, 1, 'VVV'));
        Observer.Observe('latin1 doc element document VVV', More.Sequence(16, 1, 2, 'VVV'));
        Observer.Observe('latin1 doc element text VVV', More.Sequence(16, 1, 4, 'VVV'));
        Observer.Observe('latin1 doc element comment VVV', More.Sequence(16, 1, 5, 'VVV'));
        Observer.Observe('latin1 doc element cdata VVV', More.Sequence(16, 1, 6, 'VVV'));
        Observer.Observe('latin1 doc element pi VVV', More.Sequence(16, 1, 7, 'VVV'));
        Observer.Observe('latin1 doc element attribute VVV', More.Sequence(16, 1, 8, 'VVV'));
        Observer.Observe('latin1 doc element utf8 doc VVV', More.Sequence(16, 1, 15, 'VVV'));
        Observer.Observe('latin1 doc element latin1 doc VVV', More.Sequence(16, 1, 16, 'VVV'));
        Observer.Observe('latin1 doc element pi-first doc VVV', More.Sequence(16, 1, 31, 'VVV'));
        Observer.Expect('latin1 doc element element VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc element document VVV', 'ok=95 ok=95 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc element text VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc element comment VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc element cdata VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc element pi VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc element attribute VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc element utf8 doc VVV', 'ok=95 ok=95 ok=149 z=149 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc element latin1 doc VVV', 'ok=95 ok=95 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc element pi-first doc VVV', 'ok=95 ok=95 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Latin1Doc_Document_Then_Each()
    begin
        Observer.Observe('latin1 doc document element VVV', More.Sequence(16, 2, 1, 'VVV'));
        Observer.Observe('latin1 doc document document VVV', More.Sequence(16, 2, 2, 'VVV'));
        Observer.Observe('latin1 doc document text VVV', More.Sequence(16, 2, 4, 'VVV'));
        Observer.Observe('latin1 doc document comment VVV', More.Sequence(16, 2, 5, 'VVV'));
        Observer.Observe('latin1 doc document cdata VVV', More.Sequence(16, 2, 6, 'VVV'));
        Observer.Observe('latin1 doc document pi VVV', More.Sequence(16, 2, 7, 'VVV'));
        Observer.Observe('latin1 doc document attribute VVV', More.Sequence(16, 2, 8, 'VVV'));
        Observer.Observe('latin1 doc document utf8 doc VVV', More.Sequence(16, 2, 15, 'VVV'));
        Observer.Observe('latin1 doc document latin1 doc VVV', More.Sequence(16, 2, 16, 'VVV'));
        Observer.Observe('latin1 doc document pi-first doc VVV', More.Sequence(16, 2, 31, 'VVV'));
        Observer.Expect('latin1 doc document element VVV', 'ok=95 ok=135 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc document document VVV', 'ok=95 ok=135 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc document text VVV', 'ok=95 ok=135 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A69786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc document comment VVV', 'ok=95 ok=135 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc document cdata VVV', 'ok=95 ok=135 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc document pi VVV', 'ok=95 ok=135 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc document attribute VVV', 'ok=95 ok=135 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D22736978227A7273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc document utf8 doc VVV', 'ok=95 ok=135 ok=171 z=171 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc document latin1 doc VVV', 'ok=95 ok=135 ok=171 z=171 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc document pi-first doc VVV', 'ok=95 ok=135 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Latin1Doc_Text_Then_Each()
    begin
        Observer.Observe('latin1 doc text element VVV', More.Sequence(16, 4, 1, 'VVV'));
        Observer.Observe('latin1 doc text document VVV', More.Sequence(16, 4, 2, 'VVV'));
        Observer.Observe('latin1 doc text text VVV', More.Sequence(16, 4, 4, 'VVV'));
        Observer.Observe('latin1 doc text comment VVV', More.Sequence(16, 4, 5, 'VVV'));
        Observer.Observe('latin1 doc text cdata VVV', More.Sequence(16, 4, 6, 'VVV'));
        Observer.Observe('latin1 doc text pi VVV', More.Sequence(16, 4, 7, 'VVV'));
        Observer.Observe('latin1 doc text attribute VVV', More.Sequence(16, 4, 8, 'VVV'));
        Observer.Observe('latin1 doc text utf8 doc VVV', More.Sequence(16, 4, 15, 'VVV'));
        Observer.Observe('latin1 doc text latin1 doc VVV', More.Sequence(16, 4, 16, 'VVV'));
        Observer.Observe('latin1 doc text pi-first doc VVV', More.Sequence(16, 4, 31, 'VVV'));
        Observer.Expect('latin1 doc text element VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc text document VVV', 'ok=95 ok=95 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc text text VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc text comment VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc text cdata VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc text pi VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc text attribute VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc text utf8 doc VVV', 'ok=95 ok=95 ok=149 z=149 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc text latin1 doc VVV', 'ok=95 ok=95 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc text pi-first doc VVV', 'ok=95 ok=95 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Latin1Doc_Comment_Then_Each()
    begin
        Observer.Observe('latin1 doc comment element VVV', More.Sequence(16, 5, 1, 'VVV'));
        Observer.Observe('latin1 doc comment document VVV', More.Sequence(16, 5, 2, 'VVV'));
        Observer.Observe('latin1 doc comment text VVV', More.Sequence(16, 5, 4, 'VVV'));
        Observer.Observe('latin1 doc comment comment VVV', More.Sequence(16, 5, 5, 'VVV'));
        Observer.Observe('latin1 doc comment cdata VVV', More.Sequence(16, 5, 6, 'VVV'));
        Observer.Observe('latin1 doc comment pi VVV', More.Sequence(16, 5, 7, 'VVV'));
        Observer.Observe('latin1 doc comment attribute VVV', More.Sequence(16, 5, 8, 'VVV'));
        Observer.Observe('latin1 doc comment utf8 doc VVV', More.Sequence(16, 5, 15, 'VVV'));
        Observer.Observe('latin1 doc comment latin1 doc VVV', More.Sequence(16, 5, 16, 'VVV'));
        Observer.Observe('latin1 doc comment pi-first doc VVV', More.Sequence(16, 5, 31, 'VVV'));
        Observer.Expect('latin1 doc comment element VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc comment document VVV', 'ok=95 ok=95 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc comment text VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A69782D74776F2D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc comment comment VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc comment cdata VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc comment pi VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc comment attribute VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D22736978227A2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc comment utf8 doc VVV', 'ok=95 ok=95 ok=149 z=149 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc comment latin1 doc VVV', 'ok=95 ok=95 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc comment pi-first doc VVV', 'ok=95 ok=95 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Latin1Doc_CData_Then_Each()
    begin
        Observer.Observe('latin1 doc cdata element VVV', More.Sequence(16, 6, 1, 'VVV'));
        Observer.Observe('latin1 doc cdata document VVV', More.Sequence(16, 6, 2, 'VVV'));
        Observer.Observe('latin1 doc cdata text VVV', More.Sequence(16, 6, 4, 'VVV'));
        Observer.Observe('latin1 doc cdata comment VVV', More.Sequence(16, 6, 5, 'VVV'));
        Observer.Observe('latin1 doc cdata cdata VVV', More.Sequence(16, 6, 6, 'VVV'));
        Observer.Observe('latin1 doc cdata pi VVV', More.Sequence(16, 6, 7, 'VVV'));
        Observer.Observe('latin1 doc cdata attribute VVV', More.Sequence(16, 6, 8, 'VVV'));
        Observer.Observe('latin1 doc cdata utf8 doc VVV', More.Sequence(16, 6, 15, 'VVV'));
        Observer.Observe('latin1 doc cdata latin1 doc VVV', More.Sequence(16, 6, 16, 'VVV'));
        Observer.Observe('latin1 doc cdata pi-first doc VVV', More.Sequence(16, 6, 31, 'VVV'));
        Observer.Expect('latin1 doc cdata element VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc cdata document VVV', 'ok=95 ok=95 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc cdata text VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A697843444154415B74776F5D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc cdata comment VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E776F5D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc cdata cdata VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc cdata pi VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E776F5D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc cdata attribute VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D22736978227A5B74776F5D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc cdata utf8 doc VVV', 'ok=95 ok=95 ok=149 z=149 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc cdata latin1 doc VVV', 'ok=95 ok=95 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc cdata pi-first doc VVV', 'ok=95 ok=95 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Latin1Doc_PI_Then_Each()
    begin
        Observer.Observe('latin1 doc pi element VVV', More.Sequence(16, 7, 1, 'VVV'));
        Observer.Observe('latin1 doc pi document VVV', More.Sequence(16, 7, 2, 'VVV'));
        Observer.Observe('latin1 doc pi text VVV', More.Sequence(16, 7, 4, 'VVV'));
        Observer.Observe('latin1 doc pi comment VVV', More.Sequence(16, 7, 5, 'VVV'));
        Observer.Observe('latin1 doc pi cdata VVV', More.Sequence(16, 7, 6, 'VVV'));
        Observer.Observe('latin1 doc pi pi VVV', More.Sequence(16, 7, 7, 'VVV'));
        Observer.Observe('latin1 doc pi attribute VVV', More.Sequence(16, 7, 8, 'VVV'));
        Observer.Observe('latin1 doc pi utf8 doc VVV', More.Sequence(16, 7, 15, 'VVV'));
        Observer.Observe('latin1 doc pi latin1 doc VVV', More.Sequence(16, 7, 16, 'VVV'));
        Observer.Observe('latin1 doc pi pi-first doc VVV', More.Sequence(16, 7, 31, 'VVV'));
        Observer.Expect('latin1 doc pi element VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc pi document VVV', 'ok=95 ok=95 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc pi text VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A6978692074776F3F3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc pi comment VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc pi cdata VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc pi pi VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc pi attribute VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D22736978227A3F3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc pi utf8 doc VVV', 'ok=95 ok=95 ok=149 z=149 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc pi latin1 doc VVV', 'ok=95 ok=95 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc pi pi-first doc VVV', 'ok=95 ok=95 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Latin1Doc_Attribute_Then_Each()
    begin
        Observer.Observe('latin1 doc attribute element VVV', More.Sequence(16, 8, 1, 'VVV'));
        Observer.Observe('latin1 doc attribute document VVV', More.Sequence(16, 8, 2, 'VVV'));
        Observer.Observe('latin1 doc attribute text VVV', More.Sequence(16, 8, 4, 'VVV'));
        Observer.Observe('latin1 doc attribute comment VVV', More.Sequence(16, 8, 5, 'VVV'));
        Observer.Observe('latin1 doc attribute cdata VVV', More.Sequence(16, 8, 6, 'VVV'));
        Observer.Observe('latin1 doc attribute pi VVV', More.Sequence(16, 8, 7, 'VVV'));
        Observer.Observe('latin1 doc attribute attribute VVV', More.Sequence(16, 8, 8, 'VVV'));
        Observer.Observe('latin1 doc attribute utf8 doc VVV', More.Sequence(16, 8, 15, 'VVV'));
        Observer.Observe('latin1 doc attribute latin1 doc VVV', More.Sequence(16, 8, 16, 'VVV'));
        Observer.Observe('latin1 doc attribute pi-first doc VVV', More.Sequence(16, 8, 31, 'VVV'));
        Observer.Expect('latin1 doc attribute element VVV', 'ok=95 ok=95 ok=102 z=102 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc attribute document VVV', 'ok=95 ok=95 ok=142 z=142 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc attribute text VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D2274776F227A69786F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc attribute comment VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D2274776F227A212D2D7369782D2D3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc attribute cdata VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D2274776F227A215B43444154415B7369785D5D3E3E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc attribute pi VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D2274776F227A3F7069207369783F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc attribute attribute VVV', 'ok=95 ok=95 ok=95 z=95 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D2274776F22783D22736978227A3E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc attribute utf8 doc VVV', 'ok=95 ok=95 ok=156 z=156 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc attribute latin1 doc VVV', 'ok=95 ok=95 ok=161 z=161 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc attribute pi-first doc VVV', 'ok=95 ok=95 ok=123 z=123 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Latin1Doc_Utf8Doc_Then_Each()
    begin
        Observer.Observe('latin1 doc utf8 doc element VVV', More.Sequence(16, 15, 1, 'VVV'));
        Observer.Observe('latin1 doc utf8 doc document VVV', More.Sequence(16, 15, 2, 'VVV'));
        Observer.Observe('latin1 doc utf8 doc text VVV', More.Sequence(16, 15, 4, 'VVV'));
        Observer.Observe('latin1 doc utf8 doc comment VVV', More.Sequence(16, 15, 5, 'VVV'));
        Observer.Observe('latin1 doc utf8 doc cdata VVV', More.Sequence(16, 15, 6, 'VVV'));
        Observer.Observe('latin1 doc utf8 doc pi VVV', More.Sequence(16, 15, 7, 'VVV'));
        Observer.Observe('latin1 doc utf8 doc attribute VVV', More.Sequence(16, 15, 8, 'VVV'));
        Observer.Observe('latin1 doc utf8 doc utf8 doc VVV', More.Sequence(16, 15, 15, 'VVV'));
        Observer.Observe('latin1 doc utf8 doc latin1 doc VVV', More.Sequence(16, 15, 16, 'VVV'));
        Observer.Observe('latin1 doc utf8 doc pi-first doc VVV', More.Sequence(16, 15, 31, 'VVV'));
        Observer.Expect('latin1 doc utf8 doc element VVV', 'ok=95 ok=149 ok=149 z=149 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc utf8 doc document VVV', 'ok=95 ok=149 ok=189 z=189 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc utf8 doc text VVV', 'ok=95 ok=149 ok=149 z=149 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc utf8 doc comment VVV', 'ok=95 ok=149 ok=149 z=149 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc utf8 doc cdata VVV', 'ok=95 ok=149 ok=149 z=149 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc utf8 doc pi VVV', 'ok=95 ok=149 ok=149 z=149 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc utf8 doc attribute VVV', 'ok=95 ok=149 ok=149 z=149 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc utf8 doc utf8 doc VVV', 'ok=95 ok=149 ok=203 z=203 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc utf8 doc latin1 doc VVV', 'ok=95 ok=149 ok=208 z=208 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc utf8 doc pi-first doc VVV', 'ok=95 ok=149 ok=170 z=170 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Latin1Doc_Latin1Doc_Then_Each()
    begin
        Observer.Observe('latin1 doc latin1 doc element VVV', More.Sequence(16, 16, 1, 'VVV'));
        Observer.Observe('latin1 doc latin1 doc document VVV', More.Sequence(16, 16, 2, 'VVV'));
        Observer.Observe('latin1 doc latin1 doc text VVV', More.Sequence(16, 16, 4, 'VVV'));
        Observer.Observe('latin1 doc latin1 doc comment VVV', More.Sequence(16, 16, 5, 'VVV'));
        Observer.Observe('latin1 doc latin1 doc cdata VVV', More.Sequence(16, 16, 6, 'VVV'));
        Observer.Observe('latin1 doc latin1 doc pi VVV', More.Sequence(16, 16, 7, 'VVV'));
        Observer.Observe('latin1 doc latin1 doc attribute VVV', More.Sequence(16, 16, 8, 'VVV'));
        Observer.Observe('latin1 doc latin1 doc utf8 doc VVV', More.Sequence(16, 16, 15, 'VVV'));
        Observer.Observe('latin1 doc latin1 doc latin1 doc VVV', More.Sequence(16, 16, 16, 'VVV'));
        Observer.Observe('latin1 doc latin1 doc pi-first doc VVV', More.Sequence(16, 16, 31, 'VVV'));
        Observer.Expect('latin1 doc latin1 doc element VVV', 'ok=95 ok=154 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc latin1 doc document VVV', 'ok=95 ok=154 ok=194 z=194 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc latin1 doc text VVV', 'ok=95 ok=154 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc latin1 doc comment VVV', 'ok=95 ok=154 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc latin1 doc cdata VVV', 'ok=95 ok=154 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc latin1 doc pi VVV', 'ok=95 ok=154 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc latin1 doc attribute VVV', 'ok=95 ok=154 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc latin1 doc utf8 doc VVV', 'ok=95 ok=154 ok=208 z=208 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc latin1 doc latin1 doc VVV', 'ok=95 ok=154 ok=213 z=213 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc latin1 doc pi-first doc VVV', 'ok=95 ok=154 ok=175 z=175 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Latin1Doc_PiFirstDoc_Then_Each()
    begin
        Observer.Observe('latin1 doc pi-first doc element VVV', More.Sequence(16, 31, 1, 'VVV'));
        Observer.Observe('latin1 doc pi-first doc document VVV', More.Sequence(16, 31, 2, 'VVV'));
        Observer.Observe('latin1 doc pi-first doc text VVV', More.Sequence(16, 31, 4, 'VVV'));
        Observer.Observe('latin1 doc pi-first doc comment VVV', More.Sequence(16, 31, 5, 'VVV'));
        Observer.Observe('latin1 doc pi-first doc cdata VVV', More.Sequence(16, 31, 6, 'VVV'));
        Observer.Observe('latin1 doc pi-first doc pi VVV', More.Sequence(16, 31, 7, 'VVV'));
        Observer.Observe('latin1 doc pi-first doc attribute VVV', More.Sequence(16, 31, 8, 'VVV'));
        Observer.Observe('latin1 doc pi-first doc utf8 doc VVV', More.Sequence(16, 31, 15, 'VVV'));
        Observer.Observe('latin1 doc pi-first doc latin1 doc VVV', More.Sequence(16, 31, 16, 'VVV'));
        Observer.Observe('latin1 doc pi-first doc pi-first doc VVV', More.Sequence(16, 31, 31, 'VVV'));
        Observer.Expect('latin1 doc pi-first doc element VVV', 'ok=95 ok=116 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('latin1 doc pi-first doc document VVV', 'ok=95 ok=116 ok=135 z=135 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc pi-first doc text VVV', 'ok=95 ok=116 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A69786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('latin1 doc pi-first doc comment VVV', 'ok=95 ok=116 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('latin1 doc pi-first doc cdata VVV', 'ok=95 ok=116 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('latin1 doc pi-first doc pi VVV', 'ok=95 ok=116 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('latin1 doc pi-first doc attribute VVV', 'ok=95 ok=116 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A783D22736978227A7273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('latin1 doc pi-first doc utf8 doc VVV', 'ok=95 ok=116 ok=152 z=152 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc pi-first doc latin1 doc VVV', 'ok=95 ok=116 ok=154 z=154 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('latin1 doc pi-first doc pi-first doc VVV', 'ok=95 ok=116 ok=116 z=116 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_Element_Then_Each()
    begin
        Observer.Observe('pi-first doc element element VVV', More.Sequence(31, 1, 1, 'VVV'));
        Observer.Observe('pi-first doc element document VVV', More.Sequence(31, 1, 2, 'VVV'));
        Observer.Observe('pi-first doc element text VVV', More.Sequence(31, 1, 4, 'VVV'));
        Observer.Observe('pi-first doc element comment VVV', More.Sequence(31, 1, 5, 'VVV'));
        Observer.Observe('pi-first doc element cdata VVV', More.Sequence(31, 1, 6, 'VVV'));
        Observer.Observe('pi-first doc element pi VVV', More.Sequence(31, 1, 7, 'VVV'));
        Observer.Observe('pi-first doc element attribute VVV', More.Sequence(31, 1, 8, 'VVV'));
        Observer.Observe('pi-first doc element utf8 doc VVV', More.Sequence(31, 1, 15, 'VVV'));
        Observer.Observe('pi-first doc element latin1 doc VVV', More.Sequence(31, 1, 16, 'VVV'));
        Observer.Observe('pi-first doc element pi-first doc VVV', More.Sequence(31, 1, 31, 'VVV'));
        Observer.Expect('pi-first doc element element VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc element document VVV', 'ok=60 ok=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc element text VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF7369780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc element comment VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc element cdata VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc element pi VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc element attribute VVV', 'ok=60 ok=60 ok=60 z=60 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc element utf8 doc VVV', 'ok=60 ok=60 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc element latin1 doc VVV', 'ok=60 ok=60 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc element pi-first doc VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_Document_Then_Each()
    begin
        Observer.Observe('pi-first doc document element VVV', More.Sequence(31, 2, 1, 'VVV'));
        Observer.Observe('pi-first doc document document VVV', More.Sequence(31, 2, 2, 'VVV'));
        Observer.Observe('pi-first doc document text VVV', More.Sequence(31, 2, 4, 'VVV'));
        Observer.Observe('pi-first doc document comment VVV', More.Sequence(31, 2, 5, 'VVV'));
        Observer.Observe('pi-first doc document cdata VVV', More.Sequence(31, 2, 6, 'VVV'));
        Observer.Observe('pi-first doc document pi VVV', More.Sequence(31, 2, 7, 'VVV'));
        Observer.Observe('pi-first doc document attribute VVV', More.Sequence(31, 2, 8, 'VVV'));
        Observer.Observe('pi-first doc document utf8 doc VVV', More.Sequence(31, 2, 15, 'VVV'));
        Observer.Observe('pi-first doc document latin1 doc VVV', More.Sequence(31, 2, 16, 'VVV'));
        Observer.Observe('pi-first doc document pi-first doc VVV', More.Sequence(31, 2, 31, 'VVV'));
        Observer.Expect('pi-first doc document element VVV', 'ok=60 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document document VVV', 'ok=60 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document text VVV', 'ok=60 ok=79 ok=79 z=79 7ABBBF7369786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document comment VVV', 'ok=60 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document cdata VVV', 'ok=60 ok=79 ok=79 z=79 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document pi VVV', 'ok=60 ok=79 ok=79 z=79 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document attribute VVV', 'ok=60 ok=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document utf8 doc VVV', 'ok=60 ok=79 ok=115 z=115 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document latin1 doc VVV', 'ok=60 ok=79 ok=115 z=115 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A0D0A20203C633E74776F3C2F633E0D0A3C2F613E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document pi-first doc VVV', 'ok=60 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_Text_Then_Each()
    begin
        Observer.Observe('pi-first doc text element VVV', More.Sequence(31, 4, 1, 'VVV'));
        Observer.Observe('pi-first doc text document VVV', More.Sequence(31, 4, 2, 'VVV'));
        Observer.Observe('pi-first doc text text VVV', More.Sequence(31, 4, 4, 'VVV'));
        Observer.Observe('pi-first doc text comment VVV', More.Sequence(31, 4, 5, 'VVV'));
        Observer.Observe('pi-first doc text cdata VVV', More.Sequence(31, 4, 6, 'VVV'));
        Observer.Observe('pi-first doc text pi VVV', More.Sequence(31, 4, 7, 'VVV'));
        Observer.Observe('pi-first doc text attribute VVV', More.Sequence(31, 4, 8, 'VVV'));
        Observer.Observe('pi-first doc text utf8 doc VVV', More.Sequence(31, 4, 15, 'VVV'));
        Observer.Observe('pi-first doc text latin1 doc VVV', More.Sequence(31, 4, 16, 'VVV'));
        Observer.Observe('pi-first doc text pi-first doc VVV', More.Sequence(31, 4, 31, 'VVV'));
        Observer.Expect('pi-first doc text element VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc text document VVV', 'ok=60 ok=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc text text VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF7369786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc text comment VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc text cdata VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc text pi VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc text attribute VVV', 'ok=60 ok=60 ok=60 z=60 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc text utf8 doc VVV', 'ok=60 ok=60 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc text latin1 doc VVV', 'ok=60 ok=60 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc text pi-first doc VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_Comment_Then_Each()
    begin
        Observer.Observe('pi-first doc comment element VVV', More.Sequence(31, 5, 1, 'VVV'));
        Observer.Observe('pi-first doc comment document VVV', More.Sequence(31, 5, 2, 'VVV'));
        Observer.Observe('pi-first doc comment text VVV', More.Sequence(31, 5, 4, 'VVV'));
        Observer.Observe('pi-first doc comment comment VVV', More.Sequence(31, 5, 5, 'VVV'));
        Observer.Observe('pi-first doc comment cdata VVV', More.Sequence(31, 5, 6, 'VVV'));
        Observer.Observe('pi-first doc comment pi VVV', More.Sequence(31, 5, 7, 'VVV'));
        Observer.Observe('pi-first doc comment attribute VVV', More.Sequence(31, 5, 8, 'VVV'));
        Observer.Observe('pi-first doc comment utf8 doc VVV', More.Sequence(31, 5, 15, 'VVV'));
        Observer.Observe('pi-first doc comment latin1 doc VVV', More.Sequence(31, 5, 16, 'VVV'));
        Observer.Observe('pi-first doc comment pi-first doc VVV', More.Sequence(31, 5, 31, 'VVV'));
        Observer.Expect('pi-first doc comment element VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc comment document VVV', 'ok=60 ok=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc comment text VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF7369782D74776F2D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc comment comment VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc comment cdata VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc comment pi VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc comment attribute VVV', 'ok=60 ok=60 ok=60 z=60 783D22736978227A776F2D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc comment utf8 doc VVV', 'ok=60 ok=60 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc comment latin1 doc VVV', 'ok=60 ok=60 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc comment pi-first doc VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_CData_Then_Each()
    begin
        Observer.Observe('pi-first doc cdata element VVV', More.Sequence(31, 6, 1, 'VVV'));
        Observer.Observe('pi-first doc cdata document VVV', More.Sequence(31, 6, 2, 'VVV'));
        Observer.Observe('pi-first doc cdata text VVV', More.Sequence(31, 6, 4, 'VVV'));
        Observer.Observe('pi-first doc cdata comment VVV', More.Sequence(31, 6, 5, 'VVV'));
        Observer.Observe('pi-first doc cdata cdata VVV', More.Sequence(31, 6, 6, 'VVV'));
        Observer.Observe('pi-first doc cdata pi VVV', More.Sequence(31, 6, 7, 'VVV'));
        Observer.Observe('pi-first doc cdata attribute VVV', More.Sequence(31, 6, 8, 'VVV'));
        Observer.Observe('pi-first doc cdata utf8 doc VVV', More.Sequence(31, 6, 15, 'VVV'));
        Observer.Observe('pi-first doc cdata latin1 doc VVV', More.Sequence(31, 6, 16, 'VVV'));
        Observer.Observe('pi-first doc cdata pi-first doc VVV', More.Sequence(31, 6, 31, 'VVV'));
        Observer.Expect('pi-first doc cdata element VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc cdata document VVV', 'ok=60 ok=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc cdata text VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF73697843444154415B74776F5D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc cdata comment VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E776F5D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc cdata cdata VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc cdata pi VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C3F7069207369783F3E776F5D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc cdata attribute VVV', 'ok=60 ok=60 ok=60 z=60 783D22736978227A4154415B74776F5D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc cdata utf8 doc VVV', 'ok=60 ok=60 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc cdata latin1 doc VVV', 'ok=60 ok=60 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc cdata pi-first doc VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_PI_Then_Each()
    begin
        Observer.Observe('pi-first doc pi element VVV', More.Sequence(31, 7, 1, 'VVV'));
        Observer.Observe('pi-first doc pi document VVV', More.Sequence(31, 7, 2, 'VVV'));
        Observer.Observe('pi-first doc pi text VVV', More.Sequence(31, 7, 4, 'VVV'));
        Observer.Observe('pi-first doc pi comment VVV', More.Sequence(31, 7, 5, 'VVV'));
        Observer.Observe('pi-first doc pi cdata VVV', More.Sequence(31, 7, 6, 'VVV'));
        Observer.Observe('pi-first doc pi pi VVV', More.Sequence(31, 7, 7, 'VVV'));
        Observer.Observe('pi-first doc pi attribute VVV', More.Sequence(31, 7, 8, 'VVV'));
        Observer.Observe('pi-first doc pi utf8 doc VVV', More.Sequence(31, 7, 15, 'VVV'));
        Observer.Observe('pi-first doc pi latin1 doc VVV', More.Sequence(31, 7, 16, 'VVV'));
        Observer.Observe('pi-first doc pi pi-first doc VVV', More.Sequence(31, 7, 31, 'VVV'));
        Observer.Expect('pi-first doc pi element VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi document VVV', 'ok=60 ok=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc pi text VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF736978692074776F3F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi comment VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi cdata VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi pi VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi attribute VVV', 'ok=60 ok=60 ok=60 z=60 783D22736978227A74776F3F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi utf8 doc VVV', 'ok=60 ok=60 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc pi latin1 doc VVV', 'ok=60 ok=60 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc pi pi-first doc VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_Attribute_Then_Each()
    begin
        Observer.Observe('pi-first doc attribute element VVV', More.Sequence(31, 8, 1, 'VVV'));
        Observer.Observe('pi-first doc attribute document VVV', More.Sequence(31, 8, 2, 'VVV'));
        Observer.Observe('pi-first doc attribute text VVV', More.Sequence(31, 8, 4, 'VVV'));
        Observer.Observe('pi-first doc attribute comment VVV', More.Sequence(31, 8, 5, 'VVV'));
        Observer.Observe('pi-first doc attribute cdata VVV', More.Sequence(31, 8, 6, 'VVV'));
        Observer.Observe('pi-first doc attribute pi VVV', More.Sequence(31, 8, 7, 'VVV'));
        Observer.Observe('pi-first doc attribute attribute VVV', More.Sequence(31, 8, 8, 'VVV'));
        Observer.Observe('pi-first doc attribute utf8 doc VVV', More.Sequence(31, 8, 15, 'VVV'));
        Observer.Observe('pi-first doc attribute latin1 doc VVV', More.Sequence(31, 8, 16, 'VVV'));
        Observer.Observe('pi-first doc attribute pi-first doc VVV', More.Sequence(31, 8, 31, 'VVV'));
        Observer.Expect('pi-first doc attribute element VVV', 'ok=60 ok=60 ok=60 z=60 783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc attribute document VVV', 'ok=60 ok=60 ok=83 z=83 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc attribute text VVV', 'ok=60 ok=60 ok=60 z=60 783D2274776F227A6978657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc attribute comment VVV', 'ok=60 ok=60 ok=60 z=60 783D2274776F227A212D2D7369782D2D3E22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc attribute cdata VVV', 'ok=60 ok=60 ok=60 z=60 783D2274776F227A215B43444154415B7369785D5D3E20656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc attribute pi VVV', 'ok=60 ok=60 ok=60 z=60 783D2274776F227A3F7069207369783F3E22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc attribute attribute VVV', 'ok=60 ok=60 ok=60 z=60 783D2274776F22783D22736978227A6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc attribute utf8 doc VVV', 'ok=60 ok=60 ok=97 z=97 783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc attribute latin1 doc VVV', 'ok=60 ok=60 ok=102 z=102 783D2274776F223C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc attribute pi-first doc VVV', 'ok=60 ok=60 ok=64 z=64 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_Utf8Doc_Then_Each()
    begin
        Observer.Observe('pi-first doc utf8 doc element VVV', More.Sequence(31, 15, 1, 'VVV'));
        Observer.Observe('pi-first doc utf8 doc document VVV', More.Sequence(31, 15, 2, 'VVV'));
        Observer.Observe('pi-first doc utf8 doc text VVV', More.Sequence(31, 15, 4, 'VVV'));
        Observer.Observe('pi-first doc utf8 doc comment VVV', More.Sequence(31, 15, 5, 'VVV'));
        Observer.Observe('pi-first doc utf8 doc cdata VVV', More.Sequence(31, 15, 6, 'VVV'));
        Observer.Observe('pi-first doc utf8 doc pi VVV', More.Sequence(31, 15, 7, 'VVV'));
        Observer.Observe('pi-first doc utf8 doc attribute VVV', More.Sequence(31, 15, 8, 'VVV'));
        Observer.Observe('pi-first doc utf8 doc utf8 doc VVV', More.Sequence(31, 15, 15, 'VVV'));
        Observer.Observe('pi-first doc utf8 doc latin1 doc VVV', More.Sequence(31, 15, 16, 'VVV'));
        Observer.Observe('pi-first doc utf8 doc pi-first doc VVV', More.Sequence(31, 15, 31, 'VVV'));
        Observer.Expect('pi-first doc utf8 doc element VVV', 'ok=60 ok=96 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc utf8 doc document VVV', 'ok=60 ok=96 ok=136 z=136 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc utf8 doc text VVV', 'ok=60 ok=96 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc utf8 doc comment VVV', 'ok=60 ok=96 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc utf8 doc cdata VVV', 'ok=60 ok=96 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc utf8 doc pi VVV', 'ok=60 ok=96 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc utf8 doc attribute VVV', 'ok=60 ok=96 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc utf8 doc utf8 doc VVV', 'ok=60 ok=96 ok=150 z=150 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc utf8 doc latin1 doc VVV', 'ok=60 ok=96 ok=155 z=155 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc utf8 doc pi-first doc VVV', 'ok=60 ok=96 ok=117 z=117 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_Latin1Doc_Then_Each()
    begin
        Observer.Observe('pi-first doc latin1 doc element VVV', More.Sequence(31, 16, 1, 'VVV'));
        Observer.Observe('pi-first doc latin1 doc document VVV', More.Sequence(31, 16, 2, 'VVV'));
        Observer.Observe('pi-first doc latin1 doc text VVV', More.Sequence(31, 16, 4, 'VVV'));
        Observer.Observe('pi-first doc latin1 doc comment VVV', More.Sequence(31, 16, 5, 'VVV'));
        Observer.Observe('pi-first doc latin1 doc cdata VVV', More.Sequence(31, 16, 6, 'VVV'));
        Observer.Observe('pi-first doc latin1 doc pi VVV', More.Sequence(31, 16, 7, 'VVV'));
        Observer.Observe('pi-first doc latin1 doc attribute VVV', More.Sequence(31, 16, 8, 'VVV'));
        Observer.Observe('pi-first doc latin1 doc utf8 doc VVV', More.Sequence(31, 16, 15, 'VVV'));
        Observer.Observe('pi-first doc latin1 doc latin1 doc VVV', More.Sequence(31, 16, 16, 'VVV'));
        Observer.Observe('pi-first doc latin1 doc pi-first doc VVV', More.Sequence(31, 16, 31, 'VVV'));
        Observer.Expect('pi-first doc latin1 doc element VVV', 'ok=60 ok=96 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc latin1 doc document VVV', 'ok=60 ok=96 ok=136 z=136 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc latin1 doc text VVV', 'ok=60 ok=96 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A69780D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc latin1 doc comment VVV', 'ok=60 ok=96 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc latin1 doc cdata VVV', 'ok=60 ok=96 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A215B43444154415B7369785D5D3E3E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc latin1 doc pi VVV', 'ok=60 ok=96 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A3F7069207369783F3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc latin1 doc attribute VVV', 'ok=60 ok=96 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E783D22736978227A623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc latin1 doc utf8 doc VVV', 'ok=60 ok=96 ok=150 z=150 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc latin1 doc latin1 doc VVV', 'ok=60 ok=96 ok=155 z=155 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc latin1 doc pi-first doc VVV', 'ok=60 ok=96 ok=117 z=117 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_PiFirstDoc_Then_Each()
    begin
        Observer.Observe('pi-first doc pi-first doc element VVV', More.Sequence(31, 31, 1, 'VVV'));
        Observer.Observe('pi-first doc pi-first doc document VVV', More.Sequence(31, 31, 2, 'VVV'));
        Observer.Observe('pi-first doc pi-first doc text VVV', More.Sequence(31, 31, 4, 'VVV'));
        Observer.Observe('pi-first doc pi-first doc comment VVV', More.Sequence(31, 31, 5, 'VVV'));
        Observer.Observe('pi-first doc pi-first doc cdata VVV', More.Sequence(31, 31, 6, 'VVV'));
        Observer.Observe('pi-first doc pi-first doc pi VVV', More.Sequence(31, 31, 7, 'VVV'));
        Observer.Observe('pi-first doc pi-first doc attribute VVV', More.Sequence(31, 31, 8, 'VVV'));
        Observer.Observe('pi-first doc pi-first doc utf8 doc VVV', More.Sequence(31, 31, 15, 'VVV'));
        Observer.Observe('pi-first doc pi-first doc latin1 doc VVV', More.Sequence(31, 31, 16, 'VVV'));
        Observer.Observe('pi-first doc pi-first doc pi-first doc VVV', More.Sequence(31, 31, 31, 'VVV'));
        Observer.Expect('pi-first doc pi-first doc element VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc document VVV', 'ok=60 ok=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc pi-first doc text VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF7369786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc comment VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc cdata VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C215B43444154415B7369785D5D3E312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc pi VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C3F7069207369783F3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc attribute VVV', 'ok=60 ok=60 ok=60 z=60 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc utf8 doc VVV', 'ok=60 ok=60 ok=96 z=96 EFBBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D3822207374616E64616C6F6E653D22223F3E0D0A202F3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc pi-first doc latin1 doc VVV', 'ok=60 ok=60 ok=96 z=96 3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D2269736F2D383835392D3122207374616E64616C6F6E653D22223F3E0D0A3E7A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc pi-first doc pi-first doc VVV', 'ok=60 ok=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;
}

codeunit 77598 "XML WriteTo Triples Stopped"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        More: Codeunit "XML StreamState Kinds More";

    [Test]
    procedure Element_Then_Pairs_SVV()
    begin
        Observer.Observe('element element element SVV', More.Sequence(1, 1, 1, 'SVV'));
        Observer.Observe('element element document SVV', More.Sequence(1, 1, 2, 'SVV'));
        Observer.Observe('element element comment SVV', More.Sequence(1, 1, 5, 'SVV'));
        Observer.Observe('element element attribute SVV', More.Sequence(1, 1, 8, 'SVV'));
        Observer.Observe('element element pi-first doc SVV', More.Sequence(1, 1, 31, 'SVV'));
        Observer.Observe('element document element SVV', More.Sequence(1, 2, 1, 'SVV'));
        Observer.Observe('element document document SVV', More.Sequence(1, 2, 2, 'SVV'));
        Observer.Observe('element document comment SVV', More.Sequence(1, 2, 5, 'SVV'));
        Observer.Observe('element document attribute SVV', More.Sequence(1, 2, 8, 'SVV'));
        Observer.Observe('element document pi-first doc SVV', More.Sequence(1, 2, 31, 'SVV'));
        Observer.Observe('element comment element SVV', More.Sequence(1, 5, 1, 'SVV'));
        Observer.Observe('element comment document SVV', More.Sequence(1, 5, 2, 'SVV'));
        Observer.Observe('element comment comment SVV', More.Sequence(1, 5, 5, 'SVV'));
        Observer.Observe('element comment attribute SVV', More.Sequence(1, 5, 8, 'SVV'));
        Observer.Observe('element comment pi-first doc SVV', More.Sequence(1, 5, 31, 'SVV'));
        Observer.Observe('element attribute element SVV', More.Sequence(1, 8, 1, 'SVV'));
        Observer.Observe('element attribute document SVV', More.Sequence(1, 8, 2, 'SVV'));
        Observer.Observe('element attribute comment SVV', More.Sequence(1, 8, 5, 'SVV'));
        Observer.Observe('element attribute attribute SVV', More.Sequence(1, 8, 8, 'SVV'));
        Observer.Observe('element attribute pi-first doc SVV', More.Sequence(1, 8, 31, 'SVV'));
        Observer.Observe('element pi-first doc element SVV', More.Sequence(1, 31, 1, 'SVV'));
        Observer.Observe('element pi-first doc document SVV', More.Sequence(1, 31, 2, 'SVV'));
        Observer.Observe('element pi-first doc comment SVV', More.Sequence(1, 31, 5, 'SVV'));
        Observer.Observe('element pi-first doc attribute SVV', More.Sequence(1, 31, 8, 'SVV'));
        Observer.Observe('element pi-first doc pi-first doc SVV', More.Sequence(1, 31, 31, 'SVV'));
        Observer.Expect('element element element SVV', 'E[Argument]=26 ok=39 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element element document SVV', 'E[Argument]=26 ok=39 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element element comment SVV', 'E[Argument]=26 ok=39 ok=39 z=39 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element element attribute SVV', 'E[Argument]=26 ok=39 ok=39 z=39 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element element pi-first doc SVV', 'E[Argument]=26 ok=39 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('element document element SVV', 'E[Argument]=26 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element document document SVV', 'E[Argument]=26 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element document comment SVV', 'E[Argument]=26 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element document attribute SVV', 'E[Argument]=26 ok=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element document pi-first doc SVV', 'E[Argument]=26 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element comment element SVV', 'E[Argument]=26 ok=26 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element comment document SVV', 'E[Argument]=26 ok=26 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element comment comment SVV', 'E[Argument]=26 ok=26 ok=26 z=26 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element comment attribute SVV', 'E[Argument]=26 ok=26 ok=26 z=26 783D22736978227A776F2D2D3E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element comment pi-first doc SVV', 'E[Argument]=26 ok=26 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('element attribute element SVV', 'E[Argument]=26 ok=26 ok=43 z=43 783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute document SVV', 'E[Argument]=26 ok=26 ok=83 z=83 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute comment SVV', 'E[Argument]=26 ok=26 ok=26 z=26 783D2274776F227A212D2D7369782D2D3E623E0D0A20203C633E');
        Observer.Expect('element attribute attribute SVV', 'E[Argument]=26 ok=26 ok=26 z=26 783D2274776F22783D22736978227A3C2F623E0D0A20203C633E');
        Observer.Expect('element attribute pi-first doc SVV', 'E[Argument]=26 ok=26 ok=64 z=64 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('element pi-first doc element SVV', 'E[Argument]=26 ok=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('element pi-first doc document SVV', 'E[Argument]=26 ok=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element pi-first doc comment SVV', 'E[Argument]=26 ok=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('element pi-first doc attribute SVV', 'E[Argument]=26 ok=60 ok=60 z=60 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('element pi-first doc pi-first doc SVV', 'E[Argument]=26 ok=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Then_Pairs_SVV()
    begin
        Observer.Observe('document element element SVV', More.Sequence(2, 1, 1, 'SVV'));
        Observer.Observe('document element document SVV', More.Sequence(2, 1, 2, 'SVV'));
        Observer.Observe('document element comment SVV', More.Sequence(2, 1, 5, 'SVV'));
        Observer.Observe('document element attribute SVV', More.Sequence(2, 1, 8, 'SVV'));
        Observer.Observe('document element pi-first doc SVV', More.Sequence(2, 1, 31, 'SVV'));
        Observer.Observe('document document element SVV', More.Sequence(2, 2, 1, 'SVV'));
        Observer.Observe('document document document SVV', More.Sequence(2, 2, 2, 'SVV'));
        Observer.Observe('document document comment SVV', More.Sequence(2, 2, 5, 'SVV'));
        Observer.Observe('document document attribute SVV', More.Sequence(2, 2, 8, 'SVV'));
        Observer.Observe('document document pi-first doc SVV', More.Sequence(2, 2, 31, 'SVV'));
        Observer.Observe('document comment element SVV', More.Sequence(2, 5, 1, 'SVV'));
        Observer.Observe('document comment document SVV', More.Sequence(2, 5, 2, 'SVV'));
        Observer.Observe('document comment comment SVV', More.Sequence(2, 5, 5, 'SVV'));
        Observer.Observe('document comment attribute SVV', More.Sequence(2, 5, 8, 'SVV'));
        Observer.Observe('document comment pi-first doc SVV', More.Sequence(2, 5, 31, 'SVV'));
        Observer.Observe('document attribute element SVV', More.Sequence(2, 8, 1, 'SVV'));
        Observer.Observe('document attribute document SVV', More.Sequence(2, 8, 2, 'SVV'));
        Observer.Observe('document attribute comment SVV', More.Sequence(2, 8, 5, 'SVV'));
        Observer.Observe('document attribute attribute SVV', More.Sequence(2, 8, 8, 'SVV'));
        Observer.Observe('document attribute pi-first doc SVV', More.Sequence(2, 8, 31, 'SVV'));
        Observer.Observe('document pi-first doc element SVV', More.Sequence(2, 31, 1, 'SVV'));
        Observer.Observe('document pi-first doc document SVV', More.Sequence(2, 31, 2, 'SVV'));
        Observer.Observe('document pi-first doc comment SVV', More.Sequence(2, 31, 5, 'SVV'));
        Observer.Observe('document pi-first doc attribute SVV', More.Sequence(2, 31, 8, 'SVV'));
        Observer.Observe('document pi-first doc pi-first doc SVV', More.Sequence(2, 31, 31, 'SVV'));
        Observer.Expect('document element element SVV', 'E[Argument]=66 ok=66 ok=66 z=66 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document element document SVV', 'E[Argument]=66 ok=66 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document element comment SVV', 'E[Argument]=66 ok=66 ok=66 z=66 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document element attribute SVV', 'E[Argument]=66 ok=66 ok=66 z=66 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document element pi-first doc SVV', 'E[Argument]=66 ok=66 ok=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E');
        Observer.Expect('document document element SVV', 'E[Argument]=66 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document document document SVV', 'E[Argument]=66 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document document comment SVV', 'E[Argument]=66 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document document attribute SVV', 'E[Argument]=66 ok=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document document pi-first doc SVV', 'E[Argument]=66 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document comment element SVV', 'E[Argument]=66 ok=66 ok=66 z=66 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document comment document SVV', 'E[Argument]=66 ok=66 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document comment comment SVV', 'E[Argument]=66 ok=66 ok=66 z=66 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document comment attribute SVV', 'E[Argument]=66 ok=66 ok=66 z=66 783D22736978227A776F2D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document comment pi-first doc SVV', 'E[Argument]=66 ok=66 ok=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E');
        Observer.Expect('document attribute element SVV', 'E[Argument]=66 ok=66 ok=66 z=66 783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document attribute document SVV', 'E[Argument]=66 ok=66 ok=83 z=83 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute comment SVV', 'E[Argument]=66 ok=66 ok=66 z=66 783D2274776F227A212D2D7369782D2D3E22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document attribute attribute SVV', 'E[Argument]=66 ok=66 ok=66 z=66 783D2274776F22783D22736978227A6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document attribute pi-first doc SVV', 'E[Argument]=66 ok=66 ok=66 z=66 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E633E');
        Observer.Expect('document pi-first doc element SVV', 'E[Argument]=66 ok=66 ok=66 z=66 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E0A20203C633E');
        Observer.Expect('document pi-first doc document SVV', 'E[Argument]=66 ok=66 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc comment SVV', 'E[Argument]=66 ok=66 ok=66 z=66 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E0A20203C633E');
        Observer.Expect('document pi-first doc attribute SVV', 'E[Argument]=66 ok=66 ok=66 z=66 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E0A20203C633E');
        Observer.Expect('document pi-first doc pi-first doc SVV', 'E[Argument]=66 ok=66 ok=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_Then_Pairs_SVV()
    begin
        Observer.Observe('comment element element SVV', More.Sequence(5, 1, 1, 'SVV'));
        Observer.Observe('comment element document SVV', More.Sequence(5, 1, 2, 'SVV'));
        Observer.Observe('comment element comment SVV', More.Sequence(5, 1, 5, 'SVV'));
        Observer.Observe('comment element attribute SVV', More.Sequence(5, 1, 8, 'SVV'));
        Observer.Observe('comment element pi-first doc SVV', More.Sequence(5, 1, 31, 'SVV'));
        Observer.Observe('comment document element SVV', More.Sequence(5, 2, 1, 'SVV'));
        Observer.Observe('comment document document SVV', More.Sequence(5, 2, 2, 'SVV'));
        Observer.Observe('comment document comment SVV', More.Sequence(5, 2, 5, 'SVV'));
        Observer.Observe('comment document attribute SVV', More.Sequence(5, 2, 8, 'SVV'));
        Observer.Observe('comment document pi-first doc SVV', More.Sequence(5, 2, 31, 'SVV'));
        Observer.Observe('comment comment element SVV', More.Sequence(5, 5, 1, 'SVV'));
        Observer.Observe('comment comment document SVV', More.Sequence(5, 5, 2, 'SVV'));
        Observer.Observe('comment comment comment SVV', More.Sequence(5, 5, 5, 'SVV'));
        Observer.Observe('comment comment attribute SVV', More.Sequence(5, 5, 8, 'SVV'));
        Observer.Observe('comment comment pi-first doc SVV', More.Sequence(5, 5, 31, 'SVV'));
        Observer.Observe('comment attribute element SVV', More.Sequence(5, 8, 1, 'SVV'));
        Observer.Observe('comment attribute document SVV', More.Sequence(5, 8, 2, 'SVV'));
        Observer.Observe('comment attribute comment SVV', More.Sequence(5, 8, 5, 'SVV'));
        Observer.Observe('comment attribute attribute SVV', More.Sequence(5, 8, 8, 'SVV'));
        Observer.Observe('comment attribute pi-first doc SVV', More.Sequence(5, 8, 31, 'SVV'));
        Observer.Observe('comment pi-first doc element SVV', More.Sequence(5, 31, 1, 'SVV'));
        Observer.Observe('comment pi-first doc document SVV', More.Sequence(5, 31, 2, 'SVV'));
        Observer.Observe('comment pi-first doc comment SVV', More.Sequence(5, 31, 5, 'SVV'));
        Observer.Observe('comment pi-first doc attribute SVV', More.Sequence(5, 31, 8, 'SVV'));
        Observer.Observe('comment pi-first doc pi-first doc SVV', More.Sequence(5, 31, 31, 'SVV'));
        Observer.Expect('comment element element SVV', 'E[Argument]=7 ok=39 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment element document SVV', 'E[Argument]=7 ok=39 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment element comment SVV', 'E[Argument]=7 ok=39 ok=39 z=39 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment element attribute SVV', 'E[Argument]=7 ok=39 ok=39 z=39 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment element pi-first doc SVV', 'E[Argument]=7 ok=39 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('comment document element SVV', 'E[Argument]=7 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment document document SVV', 'E[Argument]=7 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment document comment SVV', 'E[Argument]=7 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment document attribute SVV', 'E[Argument]=7 ok=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment document pi-first doc SVV', 'E[Argument]=7 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment comment element SVV', 'E[Argument]=7 ok=13 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment comment document SVV', 'E[Argument]=7 ok=13 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment comment comment SVV', 'E[Argument]=7 ok=13 ok=13 z=13 7ABBBF3C212D2D7369782D2D3E');
        Observer.Expect('comment comment attribute SVV', 'E[Argument]=7 ok=13 ok=13 z=13 783D22736978227A776F2D2D3E');
        Observer.Expect('comment comment pi-first doc SVV', 'E[Argument]=7 ok=13 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('comment attribute element SVV', 'E[Argument]=7 ok=7 ok=43 z=43 783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment attribute document SVV', 'E[Argument]=7 ok=7 ok=83 z=83 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment attribute comment SVV', 'E[Argument]=7 ok=7 ok=17 z=17 783D2274776F227A212D2D7369782D2D3E');
        Observer.Expect('comment attribute attribute SVV', 'E[Argument]=7 ok=7 ok=14 z=15 783D2274776F22783D22736978227A');
        Observer.Expect('comment attribute pi-first doc SVV', 'E[Argument]=7 ok=7 ok=64 z=64 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('comment pi-first doc element SVV', 'E[Argument]=7 ok=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('comment pi-first doc document SVV', 'E[Argument]=7 ok=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment pi-first doc comment SVV', 'E[Argument]=7 ok=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('comment pi-first doc attribute SVV', 'E[Argument]=7 ok=60 ok=60 z=60 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('comment pi-first doc pi-first doc SVV', 'E[Argument]=7 ok=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Then_Pairs_SVV()
    begin
        Observer.Observe('attribute element element SVV', More.Sequence(8, 1, 1, 'SVV'));
        Observer.Observe('attribute element document SVV', More.Sequence(8, 1, 2, 'SVV'));
        Observer.Observe('attribute element comment SVV', More.Sequence(8, 1, 5, 'SVV'));
        Observer.Observe('attribute element attribute SVV', More.Sequence(8, 1, 8, 'SVV'));
        Observer.Observe('attribute element pi-first doc SVV', More.Sequence(8, 1, 31, 'SVV'));
        Observer.Observe('attribute document element SVV', More.Sequence(8, 2, 1, 'SVV'));
        Observer.Observe('attribute document document SVV', More.Sequence(8, 2, 2, 'SVV'));
        Observer.Observe('attribute document comment SVV', More.Sequence(8, 2, 5, 'SVV'));
        Observer.Observe('attribute document attribute SVV', More.Sequence(8, 2, 8, 'SVV'));
        Observer.Observe('attribute document pi-first doc SVV', More.Sequence(8, 2, 31, 'SVV'));
        Observer.Observe('attribute comment element SVV', More.Sequence(8, 5, 1, 'SVV'));
        Observer.Observe('attribute comment document SVV', More.Sequence(8, 5, 2, 'SVV'));
        Observer.Observe('attribute comment comment SVV', More.Sequence(8, 5, 5, 'SVV'));
        Observer.Observe('attribute comment attribute SVV', More.Sequence(8, 5, 8, 'SVV'));
        Observer.Observe('attribute comment pi-first doc SVV', More.Sequence(8, 5, 31, 'SVV'));
        Observer.Observe('attribute attribute element SVV', More.Sequence(8, 8, 1, 'SVV'));
        Observer.Observe('attribute attribute document SVV', More.Sequence(8, 8, 2, 'SVV'));
        Observer.Observe('attribute attribute comment SVV', More.Sequence(8, 8, 5, 'SVV'));
        Observer.Observe('attribute attribute attribute SVV', More.Sequence(8, 8, 8, 'SVV'));
        Observer.Observe('attribute attribute pi-first doc SVV', More.Sequence(8, 8, 31, 'SVV'));
        Observer.Observe('attribute pi-first doc element SVV', More.Sequence(8, 31, 1, 'SVV'));
        Observer.Observe('attribute pi-first doc document SVV', More.Sequence(8, 31, 2, 'SVV'));
        Observer.Observe('attribute pi-first doc comment SVV', More.Sequence(8, 31, 5, 'SVV'));
        Observer.Observe('attribute pi-first doc attribute SVV', More.Sequence(8, 31, 8, 'SVV'));
        Observer.Observe('attribute pi-first doc pi-first doc SVV', More.Sequence(8, 31, 31, 'SVV'));
        Observer.Expect('attribute element element SVV', 'E[Argument]=0 ok=39 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element document SVV', 'E[Argument]=0 ok=39 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element comment SVV', 'E[Argument]=0 ok=39 ok=39 z=39 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element attribute SVV', 'E[Argument]=0 ok=39 ok=39 z=39 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element pi-first doc SVV', 'E[Argument]=0 ok=39 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('attribute document element SVV', 'E[Argument]=0 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document document SVV', 'E[Argument]=0 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document comment SVV', 'E[Argument]=0 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document attribute SVV', 'E[Argument]=0 ok=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document pi-first doc SVV', 'E[Argument]=0 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute comment element SVV', 'E[Argument]=0 ok=13 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute comment document SVV', 'E[Argument]=0 ok=13 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute comment comment SVV', 'E[Argument]=0 ok=13 ok=13 z=13 7ABBBF3C212D2D7369782D2D3E');
        Observer.Expect('attribute comment attribute SVV', 'E[Argument]=0 ok=13 ok=13 z=13 783D22736978227A776F2D2D3E');
        Observer.Expect('attribute comment pi-first doc SVV', 'E[Argument]=0 ok=13 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('attribute attribute element SVV', 'E[Argument]=0 ok=7 ok=43 z=43 783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute attribute document SVV', 'E[Argument]=0 ok=7 ok=83 z=83 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute attribute comment SVV', 'E[Argument]=0 ok=7 ok=17 z=17 783D2274776F227A212D2D7369782D2D3E');
        Observer.Expect('attribute attribute attribute SVV', 'E[Argument]=0 ok=7 ok=14 z=15 783D2274776F22783D22736978227A');
        Observer.Expect('attribute attribute pi-first doc SVV', 'E[Argument]=0 ok=7 ok=64 z=64 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('attribute pi-first doc element SVV', 'E[Argument]=0 ok=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('attribute pi-first doc document SVV', 'E[Argument]=0 ok=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute pi-first doc comment SVV', 'E[Argument]=0 ok=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('attribute pi-first doc attribute SVV', 'E[Argument]=0 ok=60 ok=60 z=60 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('attribute pi-first doc pi-first doc SVV', 'E[Argument]=0 ok=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_Then_Pairs_SVV()
    begin
        Observer.Observe('pi-first doc element element SVV', More.Sequence(31, 1, 1, 'SVV'));
        Observer.Observe('pi-first doc element document SVV', More.Sequence(31, 1, 2, 'SVV'));
        Observer.Observe('pi-first doc element comment SVV', More.Sequence(31, 1, 5, 'SVV'));
        Observer.Observe('pi-first doc element attribute SVV', More.Sequence(31, 1, 8, 'SVV'));
        Observer.Observe('pi-first doc element pi-first doc SVV', More.Sequence(31, 1, 31, 'SVV'));
        Observer.Observe('pi-first doc document element SVV', More.Sequence(31, 2, 1, 'SVV'));
        Observer.Observe('pi-first doc document document SVV', More.Sequence(31, 2, 2, 'SVV'));
        Observer.Observe('pi-first doc document comment SVV', More.Sequence(31, 2, 5, 'SVV'));
        Observer.Observe('pi-first doc document attribute SVV', More.Sequence(31, 2, 8, 'SVV'));
        Observer.Observe('pi-first doc document pi-first doc SVV', More.Sequence(31, 2, 31, 'SVV'));
        Observer.Observe('pi-first doc comment element SVV', More.Sequence(31, 5, 1, 'SVV'));
        Observer.Observe('pi-first doc comment document SVV', More.Sequence(31, 5, 2, 'SVV'));
        Observer.Observe('pi-first doc comment comment SVV', More.Sequence(31, 5, 5, 'SVV'));
        Observer.Observe('pi-first doc comment attribute SVV', More.Sequence(31, 5, 8, 'SVV'));
        Observer.Observe('pi-first doc comment pi-first doc SVV', More.Sequence(31, 5, 31, 'SVV'));
        Observer.Observe('pi-first doc attribute element SVV', More.Sequence(31, 8, 1, 'SVV'));
        Observer.Observe('pi-first doc attribute document SVV', More.Sequence(31, 8, 2, 'SVV'));
        Observer.Observe('pi-first doc attribute comment SVV', More.Sequence(31, 8, 5, 'SVV'));
        Observer.Observe('pi-first doc attribute attribute SVV', More.Sequence(31, 8, 8, 'SVV'));
        Observer.Observe('pi-first doc attribute pi-first doc SVV', More.Sequence(31, 8, 31, 'SVV'));
        Observer.Observe('pi-first doc pi-first doc element SVV', More.Sequence(31, 31, 1, 'SVV'));
        Observer.Observe('pi-first doc pi-first doc document SVV', More.Sequence(31, 31, 2, 'SVV'));
        Observer.Observe('pi-first doc pi-first doc comment SVV', More.Sequence(31, 31, 5, 'SVV'));
        Observer.Observe('pi-first doc pi-first doc attribute SVV', More.Sequence(31, 31, 8, 'SVV'));
        Observer.Observe('pi-first doc pi-first doc pi-first doc SVV', More.Sequence(31, 31, 31, 'SVV'));
        Observer.Expect('pi-first doc element element SVV', 'E[Argument]=48 ok=48 ok=48 z=48 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc element document SVV', 'E[Argument]=48 ok=48 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc element comment SVV', 'E[Argument]=48 ok=48 ok=48 z=48 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc element attribute SVV', 'E[Argument]=48 ok=48 ok=48 z=48 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc element pi-first doc SVV', 'E[Argument]=48 ok=48 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc document element SVV', 'E[Argument]=48 ok=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document document SVV', 'E[Argument]=48 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document comment SVV', 'E[Argument]=48 ok=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document attribute SVV', 'E[Argument]=48 ok=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document pi-first doc SVV', 'E[Argument]=48 ok=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc comment element SVV', 'E[Argument]=48 ok=48 ok=48 z=48 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc comment document SVV', 'E[Argument]=48 ok=48 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc comment comment SVV', 'E[Argument]=48 ok=48 ok=48 z=48 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc comment attribute SVV', 'E[Argument]=48 ok=48 ok=48 z=48 783D22736978227A776F2D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc comment pi-first doc SVV', 'E[Argument]=48 ok=48 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc attribute element SVV', 'E[Argument]=48 ok=48 ok=48 z=48 783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3C3F706920');
        Observer.Expect('pi-first doc attribute document SVV', 'E[Argument]=48 ok=48 ok=83 z=83 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc attribute comment SVV', 'E[Argument]=48 ok=48 ok=48 z=48 783D2274776F227A212D2D7369782D2D3E22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc attribute attribute SVV', 'E[Argument]=48 ok=48 ok=48 z=48 783D2274776F22783D22736978227A6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc attribute pi-first doc SVV', 'E[Argument]=48 ok=48 ok=64 z=64 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc element SVV', 'E[Argument]=48 ok=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc document SVV', 'E[Argument]=48 ok=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc pi-first doc comment SVV', 'E[Argument]=48 ok=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc attribute SVV', 'E[Argument]=48 ok=60 ok=60 z=60 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc pi-first doc SVV', 'E[Argument]=48 ok=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Then_Pairs_VSV()
    begin
        Observer.Observe('element element element VSV', More.Sequence(1, 1, 1, 'VSV'));
        Observer.Observe('element element document VSV', More.Sequence(1, 1, 2, 'VSV'));
        Observer.Observe('element element comment VSV', More.Sequence(1, 1, 5, 'VSV'));
        Observer.Observe('element element attribute VSV', More.Sequence(1, 1, 8, 'VSV'));
        Observer.Observe('element element pi-first doc VSV', More.Sequence(1, 1, 31, 'VSV'));
        Observer.Observe('element document element VSV', More.Sequence(1, 2, 1, 'VSV'));
        Observer.Observe('element document document VSV', More.Sequence(1, 2, 2, 'VSV'));
        Observer.Observe('element document comment VSV', More.Sequence(1, 2, 5, 'VSV'));
        Observer.Observe('element document attribute VSV', More.Sequence(1, 2, 8, 'VSV'));
        Observer.Observe('element document pi-first doc VSV', More.Sequence(1, 2, 31, 'VSV'));
        Observer.Observe('element comment element VSV', More.Sequence(1, 5, 1, 'VSV'));
        Observer.Observe('element comment document VSV', More.Sequence(1, 5, 2, 'VSV'));
        Observer.Observe('element comment comment VSV', More.Sequence(1, 5, 5, 'VSV'));
        Observer.Observe('element comment attribute VSV', More.Sequence(1, 5, 8, 'VSV'));
        Observer.Observe('element comment pi-first doc VSV', More.Sequence(1, 5, 31, 'VSV'));
        Observer.Observe('element attribute element VSV', More.Sequence(1, 8, 1, 'VSV'));
        Observer.Observe('element attribute document VSV', More.Sequence(1, 8, 2, 'VSV'));
        Observer.Observe('element attribute comment VSV', More.Sequence(1, 8, 5, 'VSV'));
        Observer.Observe('element attribute attribute VSV', More.Sequence(1, 8, 8, 'VSV'));
        Observer.Observe('element attribute pi-first doc VSV', More.Sequence(1, 8, 31, 'VSV'));
        Observer.Observe('element pi-first doc element VSV', More.Sequence(1, 31, 1, 'VSV'));
        Observer.Observe('element pi-first doc document VSV', More.Sequence(1, 31, 2, 'VSV'));
        Observer.Observe('element pi-first doc comment VSV', More.Sequence(1, 31, 5, 'VSV'));
        Observer.Observe('element pi-first doc attribute VSV', More.Sequence(1, 31, 8, 'VSV'));
        Observer.Observe('element pi-first doc pi-first doc VSV', More.Sequence(1, 31, 31, 'VSV'));
        Observer.Expect('element element element VSV', 'ok=39 E[Argument]=39 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element element document VSV', 'ok=39 E[Argument]=39 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element element comment VSV', 'ok=39 E[Argument]=39 ok=39 z=39 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element element attribute VSV', 'ok=39 E[Argument]=39 ok=39 z=39 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element element pi-first doc VSV', 'ok=39 E[Argument]=39 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('element document element VSV', 'ok=39 E[Argument]=66 ok=66 z=66 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element document document VSV', 'ok=39 E[Argument]=66 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element document comment VSV', 'ok=39 E[Argument]=66 ok=66 z=66 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element document attribute VSV', 'ok=39 E[Argument]=66 ok=66 z=66 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element document pi-first doc VSV', 'ok=39 E[Argument]=66 ok=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E');
        Observer.Expect('element comment element VSV', 'ok=39 E[Argument]=39 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element comment document VSV', 'ok=39 E[Argument]=39 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element comment comment VSV', 'ok=39 E[Argument]=39 ok=39 z=39 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element comment attribute VSV', 'ok=39 E[Argument]=39 ok=39 z=39 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element comment pi-first doc VSV', 'ok=39 E[Argument]=39 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('element attribute element VSV', 'ok=39 E[Argument]=39 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute document VSV', 'ok=39 E[Argument]=39 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute comment VSV', 'ok=39 E[Argument]=39 ok=39 z=39 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute attribute VSV', 'ok=39 E[Argument]=39 ok=39 z=39 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute pi-first doc VSV', 'ok=39 E[Argument]=39 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('element pi-first doc element VSV', 'ok=39 E[Argument]=48 ok=48 z=48 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F706920');
        Observer.Expect('element pi-first doc document VSV', 'ok=39 E[Argument]=48 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('element pi-first doc comment VSV', 'ok=39 E[Argument]=48 ok=48 z=48 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('element pi-first doc attribute VSV', 'ok=39 E[Argument]=48 ok=48 z=48 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('element pi-first doc pi-first doc VSV', 'ok=39 E[Argument]=48 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Then_Pairs_VSV()
    begin
        Observer.Observe('document element element VSV', More.Sequence(2, 1, 1, 'VSV'));
        Observer.Observe('document element document VSV', More.Sequence(2, 1, 2, 'VSV'));
        Observer.Observe('document element comment VSV', More.Sequence(2, 1, 5, 'VSV'));
        Observer.Observe('document element attribute VSV', More.Sequence(2, 1, 8, 'VSV'));
        Observer.Observe('document element pi-first doc VSV', More.Sequence(2, 1, 31, 'VSV'));
        Observer.Observe('document document element VSV', More.Sequence(2, 2, 1, 'VSV'));
        Observer.Observe('document document document VSV', More.Sequence(2, 2, 2, 'VSV'));
        Observer.Observe('document document comment VSV', More.Sequence(2, 2, 5, 'VSV'));
        Observer.Observe('document document attribute VSV', More.Sequence(2, 2, 8, 'VSV'));
        Observer.Observe('document document pi-first doc VSV', More.Sequence(2, 2, 31, 'VSV'));
        Observer.Observe('document comment element VSV', More.Sequence(2, 5, 1, 'VSV'));
        Observer.Observe('document comment document VSV', More.Sequence(2, 5, 2, 'VSV'));
        Observer.Observe('document comment comment VSV', More.Sequence(2, 5, 5, 'VSV'));
        Observer.Observe('document comment attribute VSV', More.Sequence(2, 5, 8, 'VSV'));
        Observer.Observe('document comment pi-first doc VSV', More.Sequence(2, 5, 31, 'VSV'));
        Observer.Observe('document attribute element VSV', More.Sequence(2, 8, 1, 'VSV'));
        Observer.Observe('document attribute document VSV', More.Sequence(2, 8, 2, 'VSV'));
        Observer.Observe('document attribute comment VSV', More.Sequence(2, 8, 5, 'VSV'));
        Observer.Observe('document attribute attribute VSV', More.Sequence(2, 8, 8, 'VSV'));
        Observer.Observe('document attribute pi-first doc VSV', More.Sequence(2, 8, 31, 'VSV'));
        Observer.Observe('document pi-first doc element VSV', More.Sequence(2, 31, 1, 'VSV'));
        Observer.Observe('document pi-first doc document VSV', More.Sequence(2, 31, 2, 'VSV'));
        Observer.Observe('document pi-first doc comment VSV', More.Sequence(2, 31, 5, 'VSV'));
        Observer.Observe('document pi-first doc attribute VSV', More.Sequence(2, 31, 8, 'VSV'));
        Observer.Observe('document pi-first doc pi-first doc VSV', More.Sequence(2, 31, 31, 'VSV'));
        Observer.Expect('document element element VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document element document VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document element comment VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document element attribute VSV', 'ok=79 E[Argument]=79 ok=79 z=79 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document element pi-first doc VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document document element VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document document document VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document document comment VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document document attribute VSV', 'ok=79 E[Argument]=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document document pi-first doc VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document comment element VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document comment document VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document comment comment VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document comment attribute VSV', 'ok=79 E[Argument]=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document comment pi-first doc VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute element VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute document VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute comment VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute attribute VSV', 'ok=79 E[Argument]=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute pi-first doc VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc element VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc document VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc comment VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc attribute VSV', 'ok=79 E[Argument]=79 ok=79 z=79 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc pi-first doc VSV', 'ok=79 E[Argument]=79 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_Then_Pairs_VSV()
    begin
        Observer.Observe('comment element element VSV', More.Sequence(5, 1, 1, 'VSV'));
        Observer.Observe('comment element document VSV', More.Sequence(5, 1, 2, 'VSV'));
        Observer.Observe('comment element comment VSV', More.Sequence(5, 1, 5, 'VSV'));
        Observer.Observe('comment element attribute VSV', More.Sequence(5, 1, 8, 'VSV'));
        Observer.Observe('comment element pi-first doc VSV', More.Sequence(5, 1, 31, 'VSV'));
        Observer.Observe('comment document element VSV', More.Sequence(5, 2, 1, 'VSV'));
        Observer.Observe('comment document document VSV', More.Sequence(5, 2, 2, 'VSV'));
        Observer.Observe('comment document comment VSV', More.Sequence(5, 2, 5, 'VSV'));
        Observer.Observe('comment document attribute VSV', More.Sequence(5, 2, 8, 'VSV'));
        Observer.Observe('comment document pi-first doc VSV', More.Sequence(5, 2, 31, 'VSV'));
        Observer.Observe('comment comment element VSV', More.Sequence(5, 5, 1, 'VSV'));
        Observer.Observe('comment comment document VSV', More.Sequence(5, 5, 2, 'VSV'));
        Observer.Observe('comment comment comment VSV', More.Sequence(5, 5, 5, 'VSV'));
        Observer.Observe('comment comment attribute VSV', More.Sequence(5, 5, 8, 'VSV'));
        Observer.Observe('comment comment pi-first doc VSV', More.Sequence(5, 5, 31, 'VSV'));
        Observer.Observe('comment attribute element VSV', More.Sequence(5, 8, 1, 'VSV'));
        Observer.Observe('comment attribute document VSV', More.Sequence(5, 8, 2, 'VSV'));
        Observer.Observe('comment attribute comment VSV', More.Sequence(5, 8, 5, 'VSV'));
        Observer.Observe('comment attribute attribute VSV', More.Sequence(5, 8, 8, 'VSV'));
        Observer.Observe('comment attribute pi-first doc VSV', More.Sequence(5, 8, 31, 'VSV'));
        Observer.Observe('comment pi-first doc element VSV', More.Sequence(5, 31, 1, 'VSV'));
        Observer.Observe('comment pi-first doc document VSV', More.Sequence(5, 31, 2, 'VSV'));
        Observer.Observe('comment pi-first doc comment VSV', More.Sequence(5, 31, 5, 'VSV'));
        Observer.Observe('comment pi-first doc attribute VSV', More.Sequence(5, 31, 8, 'VSV'));
        Observer.Observe('comment pi-first doc pi-first doc VSV', More.Sequence(5, 31, 31, 'VSV'));
        Observer.Expect('comment element element VSV', 'ok=13 E[Argument]=26 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment element document VSV', 'ok=13 E[Argument]=26 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment element comment VSV', 'ok=13 E[Argument]=26 ok=26 z=26 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment element attribute VSV', 'ok=13 E[Argument]=26 ok=26 z=26 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment element pi-first doc VSV', 'ok=13 E[Argument]=26 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('comment document element VSV', 'ok=13 E[Argument]=66 ok=66 z=66 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment document document VSV', 'ok=13 E[Argument]=66 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment document comment VSV', 'ok=13 E[Argument]=66 ok=66 z=66 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment document attribute VSV', 'ok=13 E[Argument]=66 ok=66 z=66 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment document pi-first doc VSV', 'ok=13 E[Argument]=66 ok=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E');
        Observer.Expect('comment comment element VSV', 'ok=13 E[Argument]=13 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment comment document VSV', 'ok=13 E[Argument]=13 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment comment comment VSV', 'ok=13 E[Argument]=13 ok=13 z=13 7ABBBF3C212D2D7369782D2D3E');
        Observer.Expect('comment comment attribute VSV', 'ok=13 E[Argument]=13 ok=13 z=13 783D22736978227A6E652D2D3E');
        Observer.Expect('comment comment pi-first doc VSV', 'ok=13 E[Argument]=13 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('comment attribute element VSV', 'ok=13 E[Argument]=13 ok=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment attribute document VSV', 'ok=13 E[Argument]=13 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment attribute comment VSV', 'ok=13 E[Argument]=13 ok=13 z=13 7ABBBF3C212D2D7369782D2D3E');
        Observer.Expect('comment attribute attribute VSV', 'ok=13 E[Argument]=13 ok=13 z=13 783D22736978227A6E652D2D3E');
        Observer.Expect('comment attribute pi-first doc VSV', 'ok=13 E[Argument]=13 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('comment pi-first doc element VSV', 'ok=13 E[Argument]=48 ok=48 z=48 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F706920');
        Observer.Expect('comment pi-first doc document VSV', 'ok=13 E[Argument]=48 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('comment pi-first doc comment VSV', 'ok=13 E[Argument]=48 ok=48 z=48 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('comment pi-first doc attribute VSV', 'ok=13 E[Argument]=48 ok=48 z=48 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('comment pi-first doc pi-first doc VSV', 'ok=13 E[Argument]=48 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Then_Pairs_VSV()
    begin
        Observer.Observe('attribute element element VSV', More.Sequence(8, 1, 1, 'VSV'));
        Observer.Observe('attribute element document VSV', More.Sequence(8, 1, 2, 'VSV'));
        Observer.Observe('attribute element comment VSV', More.Sequence(8, 1, 5, 'VSV'));
        Observer.Observe('attribute element attribute VSV', More.Sequence(8, 1, 8, 'VSV'));
        Observer.Observe('attribute element pi-first doc VSV', More.Sequence(8, 1, 31, 'VSV'));
        Observer.Observe('attribute document element VSV', More.Sequence(8, 2, 1, 'VSV'));
        Observer.Observe('attribute document document VSV', More.Sequence(8, 2, 2, 'VSV'));
        Observer.Observe('attribute document comment VSV', More.Sequence(8, 2, 5, 'VSV'));
        Observer.Observe('attribute document attribute VSV', More.Sequence(8, 2, 8, 'VSV'));
        Observer.Observe('attribute document pi-first doc VSV', More.Sequence(8, 2, 31, 'VSV'));
        Observer.Observe('attribute comment element VSV', More.Sequence(8, 5, 1, 'VSV'));
        Observer.Observe('attribute comment document VSV', More.Sequence(8, 5, 2, 'VSV'));
        Observer.Observe('attribute comment comment VSV', More.Sequence(8, 5, 5, 'VSV'));
        Observer.Observe('attribute comment attribute VSV', More.Sequence(8, 5, 8, 'VSV'));
        Observer.Observe('attribute comment pi-first doc VSV', More.Sequence(8, 5, 31, 'VSV'));
        Observer.Observe('attribute attribute element VSV', More.Sequence(8, 8, 1, 'VSV'));
        Observer.Observe('attribute attribute document VSV', More.Sequence(8, 8, 2, 'VSV'));
        Observer.Observe('attribute attribute comment VSV', More.Sequence(8, 8, 5, 'VSV'));
        Observer.Observe('attribute attribute attribute VSV', More.Sequence(8, 8, 8, 'VSV'));
        Observer.Observe('attribute attribute pi-first doc VSV', More.Sequence(8, 8, 31, 'VSV'));
        Observer.Observe('attribute pi-first doc element VSV', More.Sequence(8, 31, 1, 'VSV'));
        Observer.Observe('attribute pi-first doc document VSV', More.Sequence(8, 31, 2, 'VSV'));
        Observer.Observe('attribute pi-first doc comment VSV', More.Sequence(8, 31, 5, 'VSV'));
        Observer.Observe('attribute pi-first doc attribute VSV', More.Sequence(8, 31, 8, 'VSV'));
        Observer.Observe('attribute pi-first doc pi-first doc VSV', More.Sequence(8, 31, 31, 'VSV'));
        Observer.Expect('attribute element element VSV', 'ok=7 E[Argument]=30 ok=43 z=43 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element document VSV', 'ok=7 E[Argument]=30 ok=83 z=83 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element comment VSV', 'ok=7 E[Argument]=30 ok=30 z=30 783D226F6E65227A212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute element attribute VSV', 'ok=7 E[Argument]=30 ok=30 z=30 783D226F6E6522783D22736978227A623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute element pi-first doc VSV', 'ok=7 E[Argument]=30 ok=64 z=64 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('attribute document element VSV', 'ok=7 E[Argument]=70 ok=70 z=70 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute document document VSV', 'ok=7 E[Argument]=70 ok=83 z=83 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document comment VSV', 'ok=7 E[Argument]=70 ok=70 z=70 783D226F6E65227A212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute document attribute VSV', 'ok=7 E[Argument]=70 ok=70 z=70 783D226F6E6522783D22736978227A7273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute document pi-first doc VSV', 'ok=7 E[Argument]=70 ok=70 z=70 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E');
        Observer.Expect('attribute comment element VSV', 'ok=7 E[Argument]=11 ok=43 z=43 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute comment document VSV', 'ok=7 E[Argument]=11 ok=83 z=83 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute comment comment VSV', 'ok=7 E[Argument]=11 ok=17 z=17 783D226F6E65227A212D2D7369782D2D3E');
        Observer.Expect('attribute comment attribute VSV', 'ok=7 E[Argument]=11 ok=14 z=15 783D226F6E6522783D22736978227A');
        Observer.Expect('attribute comment pi-first doc VSV', 'ok=7 E[Argument]=11 ok=64 z=64 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('attribute attribute element VSV', 'ok=7 E[Argument]=7 ok=43 z=43 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute attribute document VSV', 'ok=7 E[Argument]=7 ok=83 z=83 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute attribute comment VSV', 'ok=7 E[Argument]=7 ok=17 z=17 783D226F6E65227A212D2D7369782D2D3E');
        Observer.Expect('attribute attribute attribute VSV', 'ok=7 E[Argument]=7 ok=14 z=15 783D226F6E6522783D22736978227A');
        Observer.Expect('attribute attribute pi-first doc VSV', 'ok=7 E[Argument]=7 ok=64 z=64 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('attribute pi-first doc element VSV', 'ok=7 E[Argument]=52 ok=52 z=52 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F706920');
        Observer.Expect('attribute pi-first doc document VSV', 'ok=7 E[Argument]=52 ok=83 z=83 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('attribute pi-first doc comment VSV', 'ok=7 E[Argument]=52 ok=52 z=52 783D226F6E65227A212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('attribute pi-first doc attribute VSV', 'ok=7 E[Argument]=52 ok=52 z=52 783D226F6E6522783D22736978227A7273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('attribute pi-first doc pi-first doc VSV', 'ok=7 E[Argument]=52 ok=64 z=64 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_Then_Pairs_VSV()
    begin
        Observer.Observe('pi-first doc element element VSV', More.Sequence(31, 1, 1, 'VSV'));
        Observer.Observe('pi-first doc element document VSV', More.Sequence(31, 1, 2, 'VSV'));
        Observer.Observe('pi-first doc element comment VSV', More.Sequence(31, 1, 5, 'VSV'));
        Observer.Observe('pi-first doc element attribute VSV', More.Sequence(31, 1, 8, 'VSV'));
        Observer.Observe('pi-first doc element pi-first doc VSV', More.Sequence(31, 1, 31, 'VSV'));
        Observer.Observe('pi-first doc document element VSV', More.Sequence(31, 2, 1, 'VSV'));
        Observer.Observe('pi-first doc document document VSV', More.Sequence(31, 2, 2, 'VSV'));
        Observer.Observe('pi-first doc document comment VSV', More.Sequence(31, 2, 5, 'VSV'));
        Observer.Observe('pi-first doc document attribute VSV', More.Sequence(31, 2, 8, 'VSV'));
        Observer.Observe('pi-first doc document pi-first doc VSV', More.Sequence(31, 2, 31, 'VSV'));
        Observer.Observe('pi-first doc comment element VSV', More.Sequence(31, 5, 1, 'VSV'));
        Observer.Observe('pi-first doc comment document VSV', More.Sequence(31, 5, 2, 'VSV'));
        Observer.Observe('pi-first doc comment comment VSV', More.Sequence(31, 5, 5, 'VSV'));
        Observer.Observe('pi-first doc comment attribute VSV', More.Sequence(31, 5, 8, 'VSV'));
        Observer.Observe('pi-first doc comment pi-first doc VSV', More.Sequence(31, 5, 31, 'VSV'));
        Observer.Observe('pi-first doc attribute element VSV', More.Sequence(31, 8, 1, 'VSV'));
        Observer.Observe('pi-first doc attribute document VSV', More.Sequence(31, 8, 2, 'VSV'));
        Observer.Observe('pi-first doc attribute comment VSV', More.Sequence(31, 8, 5, 'VSV'));
        Observer.Observe('pi-first doc attribute attribute VSV', More.Sequence(31, 8, 8, 'VSV'));
        Observer.Observe('pi-first doc attribute pi-first doc VSV', More.Sequence(31, 8, 31, 'VSV'));
        Observer.Observe('pi-first doc pi-first doc element VSV', More.Sequence(31, 31, 1, 'VSV'));
        Observer.Observe('pi-first doc pi-first doc document VSV', More.Sequence(31, 31, 2, 'VSV'));
        Observer.Observe('pi-first doc pi-first doc comment VSV', More.Sequence(31, 31, 5, 'VSV'));
        Observer.Observe('pi-first doc pi-first doc attribute VSV', More.Sequence(31, 31, 8, 'VSV'));
        Observer.Observe('pi-first doc pi-first doc pi-first doc VSV', More.Sequence(31, 31, 31, 'VSV'));
        Observer.Expect('pi-first doc element element VSV', 'ok=60 E[Argument]=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc element document VSV', 'ok=60 E[Argument]=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc element comment VSV', 'ok=60 E[Argument]=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc element attribute VSV', 'ok=60 E[Argument]=60 ok=60 z=60 783D22736978227A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc element pi-first doc VSV', 'ok=60 E[Argument]=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc document element VSV', 'ok=60 E[Argument]=66 ok=66 z=66 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pi-first doc document document VSV', 'ok=60 E[Argument]=66 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document comment VSV', 'ok=60 E[Argument]=66 ok=66 z=66 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pi-first doc document attribute VSV', 'ok=60 E[Argument]=66 ok=66 z=66 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pi-first doc document pi-first doc VSV', 'ok=60 E[Argument]=66 ok=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E0A20203C633E');
        Observer.Expect('pi-first doc comment element VSV', 'ok=60 E[Argument]=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc comment document VSV', 'ok=60 E[Argument]=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc comment comment VSV', 'ok=60 E[Argument]=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc comment attribute VSV', 'ok=60 E[Argument]=60 ok=60 z=60 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc comment pi-first doc VSV', 'ok=60 E[Argument]=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc attribute element VSV', 'ok=60 E[Argument]=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc attribute document VSV', 'ok=60 E[Argument]=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc attribute comment VSV', 'ok=60 E[Argument]=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc attribute attribute VSV', 'ok=60 E[Argument]=60 ok=60 z=60 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc attribute pi-first doc VSV', 'ok=60 E[Argument]=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc element VSV', 'ok=60 E[Argument]=60 ok=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc document VSV', 'ok=60 E[Argument]=60 ok=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E7369783C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc pi-first doc comment VSV', 'ok=60 E[Argument]=60 ok=60 z=60 7ABBBF3C212D2D7369782D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc attribute VSV', 'ok=60 E[Argument]=60 ok=60 z=60 783D22736978227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc pi-first doc VSV', 'ok=60 E[Argument]=60 ok=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069207369783F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Then_Pairs_VVS()
    begin
        Observer.Observe('element element element VVS', More.Sequence(1, 1, 1, 'VVS'));
        Observer.Observe('element element document VVS', More.Sequence(1, 1, 2, 'VVS'));
        Observer.Observe('element element comment VVS', More.Sequence(1, 1, 5, 'VVS'));
        Observer.Observe('element element attribute VVS', More.Sequence(1, 1, 8, 'VVS'));
        Observer.Observe('element element pi-first doc VVS', More.Sequence(1, 1, 31, 'VVS'));
        Observer.Observe('element document element VVS', More.Sequence(1, 2, 1, 'VVS'));
        Observer.Observe('element document document VVS', More.Sequence(1, 2, 2, 'VVS'));
        Observer.Observe('element document comment VVS', More.Sequence(1, 2, 5, 'VVS'));
        Observer.Observe('element document attribute VVS', More.Sequence(1, 2, 8, 'VVS'));
        Observer.Observe('element document pi-first doc VVS', More.Sequence(1, 2, 31, 'VVS'));
        Observer.Observe('element comment element VVS', More.Sequence(1, 5, 1, 'VVS'));
        Observer.Observe('element comment document VVS', More.Sequence(1, 5, 2, 'VVS'));
        Observer.Observe('element comment comment VVS', More.Sequence(1, 5, 5, 'VVS'));
        Observer.Observe('element comment attribute VVS', More.Sequence(1, 5, 8, 'VVS'));
        Observer.Observe('element comment pi-first doc VVS', More.Sequence(1, 5, 31, 'VVS'));
        Observer.Observe('element attribute element VVS', More.Sequence(1, 8, 1, 'VVS'));
        Observer.Observe('element attribute document VVS', More.Sequence(1, 8, 2, 'VVS'));
        Observer.Observe('element attribute comment VVS', More.Sequence(1, 8, 5, 'VVS'));
        Observer.Observe('element attribute attribute VVS', More.Sequence(1, 8, 8, 'VVS'));
        Observer.Observe('element attribute pi-first doc VVS', More.Sequence(1, 8, 31, 'VVS'));
        Observer.Observe('element pi-first doc element VVS', More.Sequence(1, 31, 1, 'VVS'));
        Observer.Observe('element pi-first doc document VVS', More.Sequence(1, 31, 2, 'VVS'));
        Observer.Observe('element pi-first doc comment VVS', More.Sequence(1, 31, 5, 'VVS'));
        Observer.Observe('element pi-first doc attribute VVS', More.Sequence(1, 31, 8, 'VVS'));
        Observer.Observe('element pi-first doc pi-first doc VVS', More.Sequence(1, 31, 31, 'VVS'));
        Observer.Expect('element element element VVS', 'ok=39 ok=39 E[Argument]=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element element document VVS', 'ok=39 ok=39 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element element comment VVS', 'ok=39 ok=39 E[Argument]=39 z=39 7ABBBF3C212D2D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element element attribute VVS', 'ok=39 ok=39 E[Argument]=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element element pi-first doc VVS', 'ok=39 ok=39 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('element document element VVS', 'ok=39 ok=79 E[Argument]=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element document document VVS', 'ok=39 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element document comment VVS', 'ok=39 ok=79 E[Argument]=79 z=79 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element document attribute VVS', 'ok=39 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element document pi-first doc VVS', 'ok=39 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('element comment element VVS', 'ok=39 ok=39 E[Argument]=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element comment document VVS', 'ok=39 ok=39 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element comment comment VVS', 'ok=39 ok=39 E[Argument]=39 z=39 7ABBBF3C212D2D74776F2D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element comment attribute VVS', 'ok=39 ok=39 E[Argument]=39 z=39 7ABBBF3C212D2D74776F2D2D3E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element comment pi-first doc VVS', 'ok=39 ok=39 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('element attribute element VVS', 'ok=39 ok=39 E[Argument]=39 z=39 783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E2F633E0D0A3C2F613E');
        Observer.Expect('element attribute document VVS', 'ok=39 ok=39 E[Argument]=70 z=70 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element attribute comment VVS', 'ok=39 ok=39 E[Argument]=39 z=39 783D2274776F227A212D2D623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute attribute VVS', 'ok=39 ok=39 E[Argument]=39 z=39 783D2274776F227A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('element attribute pi-first doc VVS', 'ok=39 ok=39 E[Argument]=52 z=52 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('element pi-first doc element VVS', 'ok=39 ok=60 E[Argument]=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('element pi-first doc document VVS', 'ok=39 ok=60 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element pi-first doc comment VVS', 'ok=39 ok=60 E[Argument]=60 z=60 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('element pi-first doc attribute VVS', 'ok=39 ok=60 E[Argument]=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('element pi-first doc pi-first doc VVS', 'ok=39 ok=60 E[Argument]=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Then_Pairs_VVS()
    begin
        Observer.Observe('document element element VVS', More.Sequence(2, 1, 1, 'VVS'));
        Observer.Observe('document element document VVS', More.Sequence(2, 1, 2, 'VVS'));
        Observer.Observe('document element comment VVS', More.Sequence(2, 1, 5, 'VVS'));
        Observer.Observe('document element attribute VVS', More.Sequence(2, 1, 8, 'VVS'));
        Observer.Observe('document element pi-first doc VVS', More.Sequence(2, 1, 31, 'VVS'));
        Observer.Observe('document document element VVS', More.Sequence(2, 2, 1, 'VVS'));
        Observer.Observe('document document document VVS', More.Sequence(2, 2, 2, 'VVS'));
        Observer.Observe('document document comment VVS', More.Sequence(2, 2, 5, 'VVS'));
        Observer.Observe('document document attribute VVS', More.Sequence(2, 2, 8, 'VVS'));
        Observer.Observe('document document pi-first doc VVS', More.Sequence(2, 2, 31, 'VVS'));
        Observer.Observe('document comment element VVS', More.Sequence(2, 5, 1, 'VVS'));
        Observer.Observe('document comment document VVS', More.Sequence(2, 5, 2, 'VVS'));
        Observer.Observe('document comment comment VVS', More.Sequence(2, 5, 5, 'VVS'));
        Observer.Observe('document comment attribute VVS', More.Sequence(2, 5, 8, 'VVS'));
        Observer.Observe('document comment pi-first doc VVS', More.Sequence(2, 5, 31, 'VVS'));
        Observer.Observe('document attribute element VVS', More.Sequence(2, 8, 1, 'VVS'));
        Observer.Observe('document attribute document VVS', More.Sequence(2, 8, 2, 'VVS'));
        Observer.Observe('document attribute comment VVS', More.Sequence(2, 8, 5, 'VVS'));
        Observer.Observe('document attribute attribute VVS', More.Sequence(2, 8, 8, 'VVS'));
        Observer.Observe('document attribute pi-first doc VVS', More.Sequence(2, 8, 31, 'VVS'));
        Observer.Observe('document pi-first doc element VVS', More.Sequence(2, 31, 1, 'VVS'));
        Observer.Observe('document pi-first doc document VVS', More.Sequence(2, 31, 2, 'VVS'));
        Observer.Observe('document pi-first doc comment VVS', More.Sequence(2, 31, 5, 'VVS'));
        Observer.Observe('document pi-first doc attribute VVS', More.Sequence(2, 31, 8, 'VVS'));
        Observer.Observe('document pi-first doc pi-first doc VVS', More.Sequence(2, 31, 31, 'VVS'));
        Observer.Expect('document element element VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document element document VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document element comment VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C212D2D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document element attribute VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document element pi-first doc VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document document element VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document document document VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document document comment VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document document attribute VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document document pi-first doc VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('document comment element VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document comment document VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document comment comment VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C212D2D74776F2D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document comment attribute VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C212D2D74776F2D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document comment pi-first doc VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute element VVS', 'ok=79 ok=79 E[Argument]=79 z=79 783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute document VVS', 'ok=79 ok=79 E[Argument]=79 z=79 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E2F633E0D0A3C2F613E');
        Observer.Expect('document attribute comment VVS', 'ok=79 ok=79 E[Argument]=79 z=79 783D2274776F227A212D2D7273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute attribute VVS', 'ok=79 ok=79 E[Argument]=79 z=79 783D2274776F227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document attribute pi-first doc VVS', 'ok=79 ok=79 E[Argument]=79 z=79 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069203E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc element VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc document VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc comment VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc attribute VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Expect('document pi-first doc pi-first doc VVS', 'ok=79 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E0A20203C633E6F6E653C2F633E0D0A3C2F613E');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_Then_Pairs_VVS()
    begin
        Observer.Observe('comment element element VVS', More.Sequence(5, 1, 1, 'VVS'));
        Observer.Observe('comment element document VVS', More.Sequence(5, 1, 2, 'VVS'));
        Observer.Observe('comment element comment VVS', More.Sequence(5, 1, 5, 'VVS'));
        Observer.Observe('comment element attribute VVS', More.Sequence(5, 1, 8, 'VVS'));
        Observer.Observe('comment element pi-first doc VVS', More.Sequence(5, 1, 31, 'VVS'));
        Observer.Observe('comment document element VVS', More.Sequence(5, 2, 1, 'VVS'));
        Observer.Observe('comment document document VVS', More.Sequence(5, 2, 2, 'VVS'));
        Observer.Observe('comment document comment VVS', More.Sequence(5, 2, 5, 'VVS'));
        Observer.Observe('comment document attribute VVS', More.Sequence(5, 2, 8, 'VVS'));
        Observer.Observe('comment document pi-first doc VVS', More.Sequence(5, 2, 31, 'VVS'));
        Observer.Observe('comment comment element VVS', More.Sequence(5, 5, 1, 'VVS'));
        Observer.Observe('comment comment document VVS', More.Sequence(5, 5, 2, 'VVS'));
        Observer.Observe('comment comment comment VVS', More.Sequence(5, 5, 5, 'VVS'));
        Observer.Observe('comment comment attribute VVS', More.Sequence(5, 5, 8, 'VVS'));
        Observer.Observe('comment comment pi-first doc VVS', More.Sequence(5, 5, 31, 'VVS'));
        Observer.Observe('comment attribute element VVS', More.Sequence(5, 8, 1, 'VVS'));
        Observer.Observe('comment attribute document VVS', More.Sequence(5, 8, 2, 'VVS'));
        Observer.Observe('comment attribute comment VVS', More.Sequence(5, 8, 5, 'VVS'));
        Observer.Observe('comment attribute attribute VVS', More.Sequence(5, 8, 8, 'VVS'));
        Observer.Observe('comment attribute pi-first doc VVS', More.Sequence(5, 8, 31, 'VVS'));
        Observer.Observe('comment pi-first doc element VVS', More.Sequence(5, 31, 1, 'VVS'));
        Observer.Observe('comment pi-first doc document VVS', More.Sequence(5, 31, 2, 'VVS'));
        Observer.Observe('comment pi-first doc comment VVS', More.Sequence(5, 31, 5, 'VVS'));
        Observer.Observe('comment pi-first doc attribute VVS', More.Sequence(5, 31, 8, 'VVS'));
        Observer.Observe('comment pi-first doc pi-first doc VVS', More.Sequence(5, 31, 31, 'VVS'));
        Observer.Expect('comment element element VVS', 'ok=13 ok=39 E[Argument]=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment element document VVS', 'ok=13 ok=39 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment element comment VVS', 'ok=13 ok=39 E[Argument]=39 z=39 7ABBBF3C212D2D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment element attribute VVS', 'ok=13 ok=39 E[Argument]=39 z=39 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment element pi-first doc VVS', 'ok=13 ok=39 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('comment document element VVS', 'ok=13 ok=79 E[Argument]=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment document document VVS', 'ok=13 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment document comment VVS', 'ok=13 ok=79 E[Argument]=79 z=79 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment document attribute VVS', 'ok=13 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment document pi-first doc VVS', 'ok=13 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('comment comment element VVS', 'ok=13 ok=13 E[Argument]=26 z=26 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment comment document VVS', 'ok=13 ok=13 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment comment comment VVS', 'ok=13 ok=13 E[Argument]=13 z=13 7ABBBF3C212D2D74776F2D2D3E');
        Observer.Expect('comment comment attribute VVS', 'ok=13 ok=13 E[Argument]=13 z=13 7ABBBF3C212D2D74776F2D2D3E');
        Observer.Expect('comment comment pi-first doc VVS', 'ok=13 ok=13 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('comment attribute element VVS', 'ok=13 ok=13 E[Argument]=30 z=30 783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment attribute document VVS', 'ok=13 ok=13 E[Argument]=70 z=70 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment attribute comment VVS', 'ok=13 ok=13 E[Argument]=13 z=13 783D2274776F227A212D2D2D3E');
        Observer.Expect('comment attribute attribute VVS', 'ok=13 ok=13 E[Argument]=13 z=13 783D2274776F227A6E652D2D3E');
        Observer.Expect('comment attribute pi-first doc VVS', 'ok=13 ok=13 E[Argument]=52 z=52 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('comment pi-first doc element VVS', 'ok=13 ok=60 E[Argument]=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('comment pi-first doc document VVS', 'ok=13 ok=60 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment pi-first doc comment VVS', 'ok=13 ok=60 E[Argument]=60 z=60 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('comment pi-first doc attribute VVS', 'ok=13 ok=60 E[Argument]=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('comment pi-first doc pi-first doc VVS', 'ok=13 ok=60 E[Argument]=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Then_Pairs_VVS()
    begin
        Observer.Observe('attribute element element VVS', More.Sequence(8, 1, 1, 'VVS'));
        Observer.Observe('attribute element document VVS', More.Sequence(8, 1, 2, 'VVS'));
        Observer.Observe('attribute element comment VVS', More.Sequence(8, 1, 5, 'VVS'));
        Observer.Observe('attribute element attribute VVS', More.Sequence(8, 1, 8, 'VVS'));
        Observer.Observe('attribute element pi-first doc VVS', More.Sequence(8, 1, 31, 'VVS'));
        Observer.Observe('attribute document element VVS', More.Sequence(8, 2, 1, 'VVS'));
        Observer.Observe('attribute document document VVS', More.Sequence(8, 2, 2, 'VVS'));
        Observer.Observe('attribute document comment VVS', More.Sequence(8, 2, 5, 'VVS'));
        Observer.Observe('attribute document attribute VVS', More.Sequence(8, 2, 8, 'VVS'));
        Observer.Observe('attribute document pi-first doc VVS', More.Sequence(8, 2, 31, 'VVS'));
        Observer.Observe('attribute comment element VVS', More.Sequence(8, 5, 1, 'VVS'));
        Observer.Observe('attribute comment document VVS', More.Sequence(8, 5, 2, 'VVS'));
        Observer.Observe('attribute comment comment VVS', More.Sequence(8, 5, 5, 'VVS'));
        Observer.Observe('attribute comment attribute VVS', More.Sequence(8, 5, 8, 'VVS'));
        Observer.Observe('attribute comment pi-first doc VVS', More.Sequence(8, 5, 31, 'VVS'));
        Observer.Observe('attribute attribute element VVS', More.Sequence(8, 8, 1, 'VVS'));
        Observer.Observe('attribute attribute document VVS', More.Sequence(8, 8, 2, 'VVS'));
        Observer.Observe('attribute attribute comment VVS', More.Sequence(8, 8, 5, 'VVS'));
        Observer.Observe('attribute attribute attribute VVS', More.Sequence(8, 8, 8, 'VVS'));
        Observer.Observe('attribute attribute pi-first doc VVS', More.Sequence(8, 8, 31, 'VVS'));
        Observer.Observe('attribute pi-first doc element VVS', More.Sequence(8, 31, 1, 'VVS'));
        Observer.Observe('attribute pi-first doc document VVS', More.Sequence(8, 31, 2, 'VVS'));
        Observer.Observe('attribute pi-first doc comment VVS', More.Sequence(8, 31, 5, 'VVS'));
        Observer.Observe('attribute pi-first doc attribute VVS', More.Sequence(8, 31, 8, 'VVS'));
        Observer.Observe('attribute pi-first doc pi-first doc VVS', More.Sequence(8, 31, 31, 'VVS'));
        Observer.Expect('attribute element element VVS', 'ok=7 ok=43 E[Argument]=43 z=43 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element document VVS', 'ok=7 ok=43 E[Argument]=70 z=70 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute element comment VVS', 'ok=7 ok=43 E[Argument]=43 z=43 783D226F6E65227A212D2D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element attribute VVS', 'ok=7 ok=43 E[Argument]=43 z=43 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute element pi-first doc VVS', 'ok=7 ok=43 E[Argument]=52 z=52 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('attribute document element VVS', 'ok=7 ok=83 E[Argument]=83 z=83 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document document VVS', 'ok=7 ok=83 E[Argument]=83 z=83 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document comment VVS', 'ok=7 ok=83 E[Argument]=83 z=83 783D226F6E65227A212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document attribute VVS', 'ok=7 ok=83 E[Argument]=83 z=83 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute document pi-first doc VVS', 'ok=7 ok=83 E[Argument]=83 z=83 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('attribute comment element VVS', 'ok=7 ok=17 E[Argument]=30 z=30 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute comment document VVS', 'ok=7 ok=17 E[Argument]=70 z=70 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute comment comment VVS', 'ok=7 ok=17 E[Argument]=17 z=17 783D226F6E65227A212D2D74776F2D2D3E');
        Observer.Expect('attribute comment attribute VVS', 'ok=7 ok=17 E[Argument]=17 z=17 783D226F6E65227A212D2D74776F2D2D3E');
        Observer.Expect('attribute comment pi-first doc VVS', 'ok=7 ok=17 E[Argument]=52 z=52 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('attribute attribute element VVS', 'ok=7 ok=14 E[Argument]=37 z=37 783D226F6E6522783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute attribute document VVS', 'ok=7 ok=14 E[Argument]=77 z=77 783D226F6E6522783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute attribute comment VVS', 'ok=7 ok=14 E[Argument]=18 z=18 783D226F6E6522783D2274776F227A212D2D');
        Observer.Expect('attribute attribute attribute VVS', 'ok=7 ok=14 E[Argument]=14 z=15 783D226F6E6522783D2274776F227A');
        Observer.Expect('attribute attribute pi-first doc VVS', 'ok=7 ok=14 E[Argument]=59 z=59 783D226F6E6522783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('attribute pi-first doc element VVS', 'ok=7 ok=64 E[Argument]=64 z=64 783D226F6E65227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('attribute pi-first doc document VVS', 'ok=7 ok=64 E[Argument]=70 z=70 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute pi-first doc comment VVS', 'ok=7 ok=64 E[Argument]=64 z=64 783D226F6E65227A212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('attribute pi-first doc attribute VVS', 'ok=7 ok=64 E[Argument]=64 z=64 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('attribute pi-first doc pi-first doc VVS', 'ok=7 ok=64 E[Argument]=64 z=64 783D226F6E65227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_Then_Pairs_VVS()
    begin
        Observer.Observe('pi-first doc element element VVS', More.Sequence(31, 1, 1, 'VVS'));
        Observer.Observe('pi-first doc element document VVS', More.Sequence(31, 1, 2, 'VVS'));
        Observer.Observe('pi-first doc element comment VVS', More.Sequence(31, 1, 5, 'VVS'));
        Observer.Observe('pi-first doc element attribute VVS', More.Sequence(31, 1, 8, 'VVS'));
        Observer.Observe('pi-first doc element pi-first doc VVS', More.Sequence(31, 1, 31, 'VVS'));
        Observer.Observe('pi-first doc document element VVS', More.Sequence(31, 2, 1, 'VVS'));
        Observer.Observe('pi-first doc document document VVS', More.Sequence(31, 2, 2, 'VVS'));
        Observer.Observe('pi-first doc document comment VVS', More.Sequence(31, 2, 5, 'VVS'));
        Observer.Observe('pi-first doc document attribute VVS', More.Sequence(31, 2, 8, 'VVS'));
        Observer.Observe('pi-first doc document pi-first doc VVS', More.Sequence(31, 2, 31, 'VVS'));
        Observer.Observe('pi-first doc comment element VVS', More.Sequence(31, 5, 1, 'VVS'));
        Observer.Observe('pi-first doc comment document VVS', More.Sequence(31, 5, 2, 'VVS'));
        Observer.Observe('pi-first doc comment comment VVS', More.Sequence(31, 5, 5, 'VVS'));
        Observer.Observe('pi-first doc comment attribute VVS', More.Sequence(31, 5, 8, 'VVS'));
        Observer.Observe('pi-first doc comment pi-first doc VVS', More.Sequence(31, 5, 31, 'VVS'));
        Observer.Observe('pi-first doc attribute element VVS', More.Sequence(31, 8, 1, 'VVS'));
        Observer.Observe('pi-first doc attribute document VVS', More.Sequence(31, 8, 2, 'VVS'));
        Observer.Observe('pi-first doc attribute comment VVS', More.Sequence(31, 8, 5, 'VVS'));
        Observer.Observe('pi-first doc attribute attribute VVS', More.Sequence(31, 8, 8, 'VVS'));
        Observer.Observe('pi-first doc attribute pi-first doc VVS', More.Sequence(31, 8, 31, 'VVS'));
        Observer.Observe('pi-first doc pi-first doc element VVS', More.Sequence(31, 31, 1, 'VVS'));
        Observer.Observe('pi-first doc pi-first doc document VVS', More.Sequence(31, 31, 2, 'VVS'));
        Observer.Observe('pi-first doc pi-first doc comment VVS', More.Sequence(31, 31, 5, 'VVS'));
        Observer.Observe('pi-first doc pi-first doc attribute VVS', More.Sequence(31, 31, 8, 'VVS'));
        Observer.Observe('pi-first doc pi-first doc pi-first doc VVS', More.Sequence(31, 31, 31, 'VVS'));
        Observer.Expect('pi-first doc element element VVS', 'ok=60 ok=60 E[Argument]=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc element document VVS', 'ok=60 ok=60 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pi-first doc element comment VVS', 'ok=60 ok=60 E[Argument]=60 z=60 7ABBBF3C212D2D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc element attribute VVS', 'ok=60 ok=60 E[Argument]=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E3F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc element pi-first doc VVS', 'ok=60 ok=60 E[Argument]=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc document element VVS', 'ok=60 ok=79 E[Argument]=79 z=79 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document document VVS', 'ok=60 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document comment VVS', 'ok=60 ok=79 E[Argument]=79 z=79 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document attribute VVS', 'ok=60 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc document pi-first doc VVS', 'ok=60 ok=79 E[Argument]=79 z=79 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E74776F3C2F633E0D0A3C2F613E');
        Observer.Expect('pi-first doc comment element VVS', 'ok=60 ok=60 E[Argument]=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc comment document VVS', 'ok=60 ok=60 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pi-first doc comment comment VVS', 'ok=60 ok=60 E[Argument]=60 z=60 7ABBBF3C212D2D74776F2D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc comment attribute VVS', 'ok=60 ok=60 E[Argument]=60 z=60 7ABBBF3C212D2D74776F2D2D3E696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc comment pi-first doc VVS', 'ok=60 ok=60 E[Argument]=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc attribute element VVS', 'ok=60 ok=60 E[Argument]=60 z=60 783D2274776F227A613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc attribute document VVS', 'ok=60 ok=60 E[Argument]=70 z=70 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pi-first doc attribute comment VVS', 'ok=60 ok=60 E[Argument]=60 z=60 783D2274776F227A212D2D7273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc attribute attribute VVS', 'ok=60 ok=60 E[Argument]=60 z=60 783D2274776F227A2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069206F6E653F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc attribute pi-first doc VVS', 'ok=60 ok=60 E[Argument]=60 z=60 783D2274776F227A3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F7069203E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc element VVS', 'ok=60 ok=60 E[Argument]=60 z=60 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc document VVS', 'ok=60 ok=60 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pi-first doc pi-first doc comment VVS', 'ok=60 ok=60 E[Argument]=60 z=60 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc attribute VVS', 'ok=60 ok=60 E[Argument]=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Expect('pi-first doc pi-first doc pi-first doc VVS', 'ok=60 ok=60 E[Argument]=60 z=60 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692074776F3F3E0D0A3C61202F3E');
        Observer.Verify();
    end;

    [Test]
    procedure Element_Then_Pairs_SSS()
    begin
        Observer.Observe('element element element SSS', More.Sequence(1, 1, 1, 'SSS'));
        Observer.Observe('element element document SSS', More.Sequence(1, 1, 2, 'SSS'));
        Observer.Observe('element element comment SSS', More.Sequence(1, 1, 5, 'SSS'));
        Observer.Observe('element element attribute SSS', More.Sequence(1, 1, 8, 'SSS'));
        Observer.Observe('element element pi-first doc SSS', More.Sequence(1, 1, 31, 'SSS'));
        Observer.Observe('element document element SSS', More.Sequence(1, 2, 1, 'SSS'));
        Observer.Observe('element document document SSS', More.Sequence(1, 2, 2, 'SSS'));
        Observer.Observe('element document comment SSS', More.Sequence(1, 2, 5, 'SSS'));
        Observer.Observe('element document attribute SSS', More.Sequence(1, 2, 8, 'SSS'));
        Observer.Observe('element document pi-first doc SSS', More.Sequence(1, 2, 31, 'SSS'));
        Observer.Observe('element comment element SSS', More.Sequence(1, 5, 1, 'SSS'));
        Observer.Observe('element comment document SSS', More.Sequence(1, 5, 2, 'SSS'));
        Observer.Observe('element comment comment SSS', More.Sequence(1, 5, 5, 'SSS'));
        Observer.Observe('element comment attribute SSS', More.Sequence(1, 5, 8, 'SSS'));
        Observer.Observe('element comment pi-first doc SSS', More.Sequence(1, 5, 31, 'SSS'));
        Observer.Observe('element attribute element SSS', More.Sequence(1, 8, 1, 'SSS'));
        Observer.Observe('element attribute document SSS', More.Sequence(1, 8, 2, 'SSS'));
        Observer.Observe('element attribute comment SSS', More.Sequence(1, 8, 5, 'SSS'));
        Observer.Observe('element attribute attribute SSS', More.Sequence(1, 8, 8, 'SSS'));
        Observer.Observe('element attribute pi-first doc SSS', More.Sequence(1, 8, 31, 'SSS'));
        Observer.Observe('element pi-first doc element SSS', More.Sequence(1, 31, 1, 'SSS'));
        Observer.Observe('element pi-first doc document SSS', More.Sequence(1, 31, 2, 'SSS'));
        Observer.Observe('element pi-first doc comment SSS', More.Sequence(1, 31, 5, 'SSS'));
        Observer.Observe('element pi-first doc attribute SSS', More.Sequence(1, 31, 8, 'SSS'));
        Observer.Observe('element pi-first doc pi-first doc SSS', More.Sequence(1, 31, 31, 'SSS'));
        Observer.Expect('element element element SSS', 'E[Argument]=26 E[Argument]=26 E[Argument]=26 z=26 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element element document SSS', 'E[Argument]=26 E[Argument]=26 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element element comment SSS', 'E[Argument]=26 E[Argument]=26 E[Argument]=26 z=26 7ABBBF3C212D2D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element element attribute SSS', 'E[Argument]=26 E[Argument]=26 E[Argument]=26 z=26 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element element pi-first doc SSS', 'E[Argument]=26 E[Argument]=26 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('element document element SSS', 'E[Argument]=26 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element document document SSS', 'E[Argument]=26 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element document comment SSS', 'E[Argument]=26 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element document attribute SSS', 'E[Argument]=26 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element document pi-first doc SSS', 'E[Argument]=26 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element comment element SSS', 'E[Argument]=26 E[Argument]=26 E[Argument]=26 z=26 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element comment document SSS', 'E[Argument]=26 E[Argument]=26 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element comment comment SSS', 'E[Argument]=26 E[Argument]=26 E[Argument]=26 z=26 7ABBBF3C212D2D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element comment attribute SSS', 'E[Argument]=26 E[Argument]=26 E[Argument]=26 z=26 7ABBBF3C212D2D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element comment pi-first doc SSS', 'E[Argument]=26 E[Argument]=26 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('element attribute element SSS', 'E[Argument]=26 E[Argument]=26 E[Argument]=26 z=26 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element attribute document SSS', 'E[Argument]=26 E[Argument]=26 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element attribute comment SSS', 'E[Argument]=26 E[Argument]=26 E[Argument]=26 z=26 7ABBBF3C212D2D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element attribute attribute SSS', 'E[Argument]=26 E[Argument]=26 E[Argument]=26 z=26 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element attribute pi-first doc SSS', 'E[Argument]=26 E[Argument]=26 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('element pi-first doc element SSS', 'E[Argument]=26 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('element pi-first doc document SSS', 'E[Argument]=26 E[Argument]=48 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('element pi-first doc comment SSS', 'E[Argument]=26 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('element pi-first doc attribute SSS', 'E[Argument]=26 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('element pi-first doc pi-first doc SSS', 'E[Argument]=26 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Then_Pairs_SSS()
    begin
        Observer.Observe('document element element SSS', More.Sequence(2, 1, 1, 'SSS'));
        Observer.Observe('document element document SSS', More.Sequence(2, 1, 2, 'SSS'));
        Observer.Observe('document element comment SSS', More.Sequence(2, 1, 5, 'SSS'));
        Observer.Observe('document element attribute SSS', More.Sequence(2, 1, 8, 'SSS'));
        Observer.Observe('document element pi-first doc SSS', More.Sequence(2, 1, 31, 'SSS'));
        Observer.Observe('document document element SSS', More.Sequence(2, 2, 1, 'SSS'));
        Observer.Observe('document document document SSS', More.Sequence(2, 2, 2, 'SSS'));
        Observer.Observe('document document comment SSS', More.Sequence(2, 2, 5, 'SSS'));
        Observer.Observe('document document attribute SSS', More.Sequence(2, 2, 8, 'SSS'));
        Observer.Observe('document document pi-first doc SSS', More.Sequence(2, 2, 31, 'SSS'));
        Observer.Observe('document comment element SSS', More.Sequence(2, 5, 1, 'SSS'));
        Observer.Observe('document comment document SSS', More.Sequence(2, 5, 2, 'SSS'));
        Observer.Observe('document comment comment SSS', More.Sequence(2, 5, 5, 'SSS'));
        Observer.Observe('document comment attribute SSS', More.Sequence(2, 5, 8, 'SSS'));
        Observer.Observe('document comment pi-first doc SSS', More.Sequence(2, 5, 31, 'SSS'));
        Observer.Observe('document attribute element SSS', More.Sequence(2, 8, 1, 'SSS'));
        Observer.Observe('document attribute document SSS', More.Sequence(2, 8, 2, 'SSS'));
        Observer.Observe('document attribute comment SSS', More.Sequence(2, 8, 5, 'SSS'));
        Observer.Observe('document attribute attribute SSS', More.Sequence(2, 8, 8, 'SSS'));
        Observer.Observe('document attribute pi-first doc SSS', More.Sequence(2, 8, 31, 'SSS'));
        Observer.Observe('document pi-first doc element SSS', More.Sequence(2, 31, 1, 'SSS'));
        Observer.Observe('document pi-first doc document SSS', More.Sequence(2, 31, 2, 'SSS'));
        Observer.Observe('document pi-first doc comment SSS', More.Sequence(2, 31, 5, 'SSS'));
        Observer.Observe('document pi-first doc attribute SSS', More.Sequence(2, 31, 8, 'SSS'));
        Observer.Observe('document pi-first doc pi-first doc SSS', More.Sequence(2, 31, 31, 'SSS'));
        Observer.Expect('document element element SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document element document SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document element comment SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C212D2D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document element attribute SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document element pi-first doc SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document document element SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document document document SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document document comment SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document document attribute SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document document pi-first doc SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document comment element SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document comment document SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document comment comment SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document comment attribute SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document comment pi-first doc SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document attribute element SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document attribute document SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document attribute comment SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document attribute attribute SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document attribute pi-first doc SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document pi-first doc element SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document pi-first doc document SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document pi-first doc comment SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document pi-first doc attribute SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('document pi-first doc pi-first doc SSS', 'E[Argument]=66 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Verify();
    end;

    [Test]
    procedure Comment_Then_Pairs_SSS()
    begin
        Observer.Observe('comment element element SSS', More.Sequence(5, 1, 1, 'SSS'));
        Observer.Observe('comment element document SSS', More.Sequence(5, 1, 2, 'SSS'));
        Observer.Observe('comment element comment SSS', More.Sequence(5, 1, 5, 'SSS'));
        Observer.Observe('comment element attribute SSS', More.Sequence(5, 1, 8, 'SSS'));
        Observer.Observe('comment element pi-first doc SSS', More.Sequence(5, 1, 31, 'SSS'));
        Observer.Observe('comment document element SSS', More.Sequence(5, 2, 1, 'SSS'));
        Observer.Observe('comment document document SSS', More.Sequence(5, 2, 2, 'SSS'));
        Observer.Observe('comment document comment SSS', More.Sequence(5, 2, 5, 'SSS'));
        Observer.Observe('comment document attribute SSS', More.Sequence(5, 2, 8, 'SSS'));
        Observer.Observe('comment document pi-first doc SSS', More.Sequence(5, 2, 31, 'SSS'));
        Observer.Observe('comment comment element SSS', More.Sequence(5, 5, 1, 'SSS'));
        Observer.Observe('comment comment document SSS', More.Sequence(5, 5, 2, 'SSS'));
        Observer.Observe('comment comment comment SSS', More.Sequence(5, 5, 5, 'SSS'));
        Observer.Observe('comment comment attribute SSS', More.Sequence(5, 5, 8, 'SSS'));
        Observer.Observe('comment comment pi-first doc SSS', More.Sequence(5, 5, 31, 'SSS'));
        Observer.Observe('comment attribute element SSS', More.Sequence(5, 8, 1, 'SSS'));
        Observer.Observe('comment attribute document SSS', More.Sequence(5, 8, 2, 'SSS'));
        Observer.Observe('comment attribute comment SSS', More.Sequence(5, 8, 5, 'SSS'));
        Observer.Observe('comment attribute attribute SSS', More.Sequence(5, 8, 8, 'SSS'));
        Observer.Observe('comment attribute pi-first doc SSS', More.Sequence(5, 8, 31, 'SSS'));
        Observer.Observe('comment pi-first doc element SSS', More.Sequence(5, 31, 1, 'SSS'));
        Observer.Observe('comment pi-first doc document SSS', More.Sequence(5, 31, 2, 'SSS'));
        Observer.Observe('comment pi-first doc comment SSS', More.Sequence(5, 31, 5, 'SSS'));
        Observer.Observe('comment pi-first doc attribute SSS', More.Sequence(5, 31, 8, 'SSS'));
        Observer.Observe('comment pi-first doc pi-first doc SSS', More.Sequence(5, 31, 31, 'SSS'));
        Observer.Expect('comment element element SSS', 'E[Argument]=7 E[Argument]=26 E[Argument]=26 z=26 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment element document SSS', 'E[Argument]=7 E[Argument]=26 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment element comment SSS', 'E[Argument]=7 E[Argument]=26 E[Argument]=26 z=26 7ABBBF3C212D2D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment element attribute SSS', 'E[Argument]=7 E[Argument]=26 E[Argument]=26 z=26 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment element pi-first doc SSS', 'E[Argument]=7 E[Argument]=26 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('comment document element SSS', 'E[Argument]=7 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment document document SSS', 'E[Argument]=7 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment document comment SSS', 'E[Argument]=7 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment document attribute SSS', 'E[Argument]=7 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment document pi-first doc SSS', 'E[Argument]=7 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment comment element SSS', 'E[Argument]=7 E[Argument]=7 E[Argument]=26 z=26 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment comment document SSS', 'E[Argument]=7 E[Argument]=7 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment comment comment SSS', 'E[Argument]=7 E[Argument]=7 E[Argument]=7 z=7 7ABBBF3C212D2D');
        Observer.Expect('comment comment attribute SSS', 'E[Argument]=7 E[Argument]=7 E[Argument]=7 z=7 7ABBBF3C212D2D');
        Observer.Expect('comment comment pi-first doc SSS', 'E[Argument]=7 E[Argument]=7 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('comment attribute element SSS', 'E[Argument]=7 E[Argument]=7 E[Argument]=26 z=26 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment attribute document SSS', 'E[Argument]=7 E[Argument]=7 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment attribute comment SSS', 'E[Argument]=7 E[Argument]=7 E[Argument]=7 z=7 7ABBBF3C212D2D');
        Observer.Expect('comment attribute attribute SSS', 'E[Argument]=7 E[Argument]=7 E[Argument]=7 z=7 7ABBBF3C212D2D');
        Observer.Expect('comment attribute pi-first doc SSS', 'E[Argument]=7 E[Argument]=7 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('comment pi-first doc element SSS', 'E[Argument]=7 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('comment pi-first doc document SSS', 'E[Argument]=7 E[Argument]=48 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('comment pi-first doc comment SSS', 'E[Argument]=7 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('comment pi-first doc attribute SSS', 'E[Argument]=7 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('comment pi-first doc pi-first doc SSS', 'E[Argument]=7 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Verify();
    end;

    [Test]
    procedure Attribute_Then_Pairs_SSS()
    begin
        Observer.Observe('attribute element element SSS', More.Sequence(8, 1, 1, 'SSS'));
        Observer.Observe('attribute element document SSS', More.Sequence(8, 1, 2, 'SSS'));
        Observer.Observe('attribute element comment SSS', More.Sequence(8, 1, 5, 'SSS'));
        Observer.Observe('attribute element attribute SSS', More.Sequence(8, 1, 8, 'SSS'));
        Observer.Observe('attribute element pi-first doc SSS', More.Sequence(8, 1, 31, 'SSS'));
        Observer.Observe('attribute document element SSS', More.Sequence(8, 2, 1, 'SSS'));
        Observer.Observe('attribute document document SSS', More.Sequence(8, 2, 2, 'SSS'));
        Observer.Observe('attribute document comment SSS', More.Sequence(8, 2, 5, 'SSS'));
        Observer.Observe('attribute document attribute SSS', More.Sequence(8, 2, 8, 'SSS'));
        Observer.Observe('attribute document pi-first doc SSS', More.Sequence(8, 2, 31, 'SSS'));
        Observer.Observe('attribute comment element SSS', More.Sequence(8, 5, 1, 'SSS'));
        Observer.Observe('attribute comment document SSS', More.Sequence(8, 5, 2, 'SSS'));
        Observer.Observe('attribute comment comment SSS', More.Sequence(8, 5, 5, 'SSS'));
        Observer.Observe('attribute comment attribute SSS', More.Sequence(8, 5, 8, 'SSS'));
        Observer.Observe('attribute comment pi-first doc SSS', More.Sequence(8, 5, 31, 'SSS'));
        Observer.Observe('attribute attribute element SSS', More.Sequence(8, 8, 1, 'SSS'));
        Observer.Observe('attribute attribute document SSS', More.Sequence(8, 8, 2, 'SSS'));
        Observer.Observe('attribute attribute comment SSS', More.Sequence(8, 8, 5, 'SSS'));
        Observer.Observe('attribute attribute attribute SSS', More.Sequence(8, 8, 8, 'SSS'));
        Observer.Observe('attribute attribute pi-first doc SSS', More.Sequence(8, 8, 31, 'SSS'));
        Observer.Observe('attribute pi-first doc element SSS', More.Sequence(8, 31, 1, 'SSS'));
        Observer.Observe('attribute pi-first doc document SSS', More.Sequence(8, 31, 2, 'SSS'));
        Observer.Observe('attribute pi-first doc comment SSS', More.Sequence(8, 31, 5, 'SSS'));
        Observer.Observe('attribute pi-first doc attribute SSS', More.Sequence(8, 31, 8, 'SSS'));
        Observer.Observe('attribute pi-first doc pi-first doc SSS', More.Sequence(8, 31, 31, 'SSS'));
        Observer.Expect('attribute element element SSS', 'E[Argument]=0 E[Argument]=26 E[Argument]=26 z=26 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute element document SSS', 'E[Argument]=0 E[Argument]=26 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute element comment SSS', 'E[Argument]=0 E[Argument]=26 E[Argument]=26 z=26 7ABBBF3C212D2D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute element attribute SSS', 'E[Argument]=0 E[Argument]=26 E[Argument]=26 z=26 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute element pi-first doc SSS', 'E[Argument]=0 E[Argument]=26 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('attribute document element SSS', 'E[Argument]=0 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute document document SSS', 'E[Argument]=0 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute document comment SSS', 'E[Argument]=0 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute document attribute SSS', 'E[Argument]=0 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute document pi-first doc SSS', 'E[Argument]=0 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute comment element SSS', 'E[Argument]=0 E[Argument]=7 E[Argument]=26 z=26 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute comment document SSS', 'E[Argument]=0 E[Argument]=7 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute comment comment SSS', 'E[Argument]=0 E[Argument]=7 E[Argument]=7 z=7 7ABBBF3C212D2D');
        Observer.Expect('attribute comment attribute SSS', 'E[Argument]=0 E[Argument]=7 E[Argument]=7 z=7 7ABBBF3C212D2D');
        Observer.Expect('attribute comment pi-first doc SSS', 'E[Argument]=0 E[Argument]=7 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('attribute attribute element SSS', 'E[Argument]=0 E[Argument]=0 E[Argument]=26 z=26 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute attribute document SSS', 'E[Argument]=0 E[Argument]=0 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute attribute comment SSS', 'E[Argument]=0 E[Argument]=0 E[Argument]=7 z=7 7ABBBF3C212D2D');
        Observer.Expect('attribute attribute attribute SSS', 'E[Argument]=0 E[Argument]=0 E[Argument]=0 z=1 7A');
        Observer.Expect('attribute attribute pi-first doc SSS', 'E[Argument]=0 E[Argument]=0 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('attribute pi-first doc element SSS', 'E[Argument]=0 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('attribute pi-first doc document SSS', 'E[Argument]=0 E[Argument]=48 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('attribute pi-first doc comment SSS', 'E[Argument]=0 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('attribute pi-first doc attribute SSS', 'E[Argument]=0 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('attribute pi-first doc pi-first doc SSS', 'E[Argument]=0 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Verify();
    end;

    [Test]
    procedure PiFirstDoc_Then_Pairs_SSS()
    begin
        Observer.Observe('pi-first doc element element SSS', More.Sequence(31, 1, 1, 'SSS'));
        Observer.Observe('pi-first doc element document SSS', More.Sequence(31, 1, 2, 'SSS'));
        Observer.Observe('pi-first doc element comment SSS', More.Sequence(31, 1, 5, 'SSS'));
        Observer.Observe('pi-first doc element attribute SSS', More.Sequence(31, 1, 8, 'SSS'));
        Observer.Observe('pi-first doc element pi-first doc SSS', More.Sequence(31, 1, 31, 'SSS'));
        Observer.Observe('pi-first doc document element SSS', More.Sequence(31, 2, 1, 'SSS'));
        Observer.Observe('pi-first doc document document SSS', More.Sequence(31, 2, 2, 'SSS'));
        Observer.Observe('pi-first doc document comment SSS', More.Sequence(31, 2, 5, 'SSS'));
        Observer.Observe('pi-first doc document attribute SSS', More.Sequence(31, 2, 8, 'SSS'));
        Observer.Observe('pi-first doc document pi-first doc SSS', More.Sequence(31, 2, 31, 'SSS'));
        Observer.Observe('pi-first doc comment element SSS', More.Sequence(31, 5, 1, 'SSS'));
        Observer.Observe('pi-first doc comment document SSS', More.Sequence(31, 5, 2, 'SSS'));
        Observer.Observe('pi-first doc comment comment SSS', More.Sequence(31, 5, 5, 'SSS'));
        Observer.Observe('pi-first doc comment attribute SSS', More.Sequence(31, 5, 8, 'SSS'));
        Observer.Observe('pi-first doc comment pi-first doc SSS', More.Sequence(31, 5, 31, 'SSS'));
        Observer.Observe('pi-first doc attribute element SSS', More.Sequence(31, 8, 1, 'SSS'));
        Observer.Observe('pi-first doc attribute document SSS', More.Sequence(31, 8, 2, 'SSS'));
        Observer.Observe('pi-first doc attribute comment SSS', More.Sequence(31, 8, 5, 'SSS'));
        Observer.Observe('pi-first doc attribute attribute SSS', More.Sequence(31, 8, 8, 'SSS'));
        Observer.Observe('pi-first doc attribute pi-first doc SSS', More.Sequence(31, 8, 31, 'SSS'));
        Observer.Observe('pi-first doc pi-first doc element SSS', More.Sequence(31, 31, 1, 'SSS'));
        Observer.Observe('pi-first doc pi-first doc document SSS', More.Sequence(31, 31, 2, 'SSS'));
        Observer.Observe('pi-first doc pi-first doc comment SSS', More.Sequence(31, 31, 5, 'SSS'));
        Observer.Observe('pi-first doc pi-first doc attribute SSS', More.Sequence(31, 31, 8, 'SSS'));
        Observer.Observe('pi-first doc pi-first doc pi-first doc SSS', More.Sequence(31, 31, 31, 'SSS'));
        Observer.Expect('pi-first doc element element SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc element document SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pi-first doc element comment SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C212D2D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc element attribute SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc element pi-first doc SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc document element SSS', 'E[Argument]=48 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pi-first doc document document SSS', 'E[Argument]=48 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pi-first doc document comment SSS', 'E[Argument]=48 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pi-first doc document attribute SSS', 'E[Argument]=48 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pi-first doc document pi-first doc SSS', 'E[Argument]=48 E[Argument]=66 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F70692020203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pi-first doc comment element SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc comment document SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pi-first doc comment comment SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc comment attribute SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc comment pi-first doc SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc attribute element SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc attribute document SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pi-first doc attribute comment SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc attribute attribute SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc attribute pi-first doc SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc pi-first doc element SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E6F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc pi-first doc document SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=66 z=66 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C613E0D0A20203C623E6F6B3C2F623E0D0A20203C633E');
        Observer.Expect('pi-first doc pi-first doc comment SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C212D2D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc pi-first doc attribute SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Expect('pi-first doc pi-first doc pi-first doc SSS', 'E[Argument]=48 E[Argument]=48 E[Argument]=48 z=48 7ABBBF3C3F786D6C2076657273696F6E3D22312E302220656E636F64696E673D227574662D38223F3E0D0A3C3F706920');
        Observer.Verify();
    end;
}
