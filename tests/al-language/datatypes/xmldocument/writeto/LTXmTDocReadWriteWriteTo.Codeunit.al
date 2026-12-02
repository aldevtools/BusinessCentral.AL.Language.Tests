// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocument/xmldocument-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained codeunit 73400
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 57116 "LT XmT Doc ReadWrite WriteTo"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure NL(): Text
    var
        Lf: Text[1];
    begin
        Lf[1] := 10;
        exit(Lf);
    end;

    local procedure Out(Doc: XmlDocument): Text
    var
        Txt: Text;
    begin
        Doc.WriteTo(Txt);
        exit(Txt);
    end;

    [Test]
    procedure WriteTo_OutStream_RoundTrip()
    var
        Doc: XmlDocument;
        Doc2: XmlDocument;
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Txt: Text;
    begin
        XmlDocument.ReadFrom('<a x="1"><b>t</b></a>', Doc);
        TempBlob.CreateOutStream(OutS);
        Doc.WriteTo(OutS);
        TempBlob.CreateInStream(InS);
        InS.ReadText(Txt);
        Observer.Observe('text', Txt);
        TempBlob.CreateInStream(InS);
        Observer.Observe('reread', Format(XmlDocument.ReadFrom(InS, Doc2)));
        Observer.Observe('reread_out', Out(Doc2));
        Observer.Expect('text', 'Ù‹<?xml version="1.0" encoding="utf-8"?>');
        Observer.Expect('reread', 'Yes');
        Observer.Expect('reread_out', '<?xml version="1.0" encoding="utf-8"?>\r\n\r\n<a x="1">\r\n  <b>t</b>\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure WriteTo_OutStream_Unicode()
    var
        Doc: XmlDocument;
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Txt: Text;
    begin
        XmlDocument.ReadFrom('<a>äöü€</a>', Doc);
        TempBlob.CreateOutStream(OutS);
        Doc.WriteTo(OutS);
        Observer.Observe('size', Format(TempBlob.Length()));
        TempBlob.CreateInStream(InS);
        InS.ReadText(Txt);
        Observer.Observe('text', Txt);
        Observer.Expect('size', '59');
        Observer.Expect('text', 'Ù‹<?xml version="1.0" encoding="utf-8"?>');
        Observer.Verify();
    end;

    [Test]
    procedure WriteTo_Options()
    var
        Doc: XmlDocument;
        Opt: XmlWriteOptions;
        Txt: Text;
    begin
        XmlDocument.ReadFrom('<a><b>1</b><c/></a>', Doc);
        Observer.Observe('default_prefix_indent', Format(Opt.PreserveWhitespace()));
        Doc.WriteTo(Txt);
        Observer.Observe('default', Txt);
        Opt.PreserveWhitespace(true);
        Observer.Observe('set', Format(Opt.PreserveWhitespace()));
        Doc.WriteTo(Opt, Txt);
        Observer.Observe('preserve_true', Txt);
        Opt.PreserveWhitespace(false);
        Doc.WriteTo(Opt, Txt);
        Observer.Observe('preserve_false', Txt);
        Observer.Expect('default_prefix_indent', 'No');
        Observer.Expect('default', '<?xml version="1.0" encoding="utf-16"?>\r\n<a>\r\n  <b>1</b>\r\n  <c />\r\n</a>');
        Observer.Expect('set', 'Yes');
        Observer.Expect('preserve_true', '<?xml version="1.0" encoding="utf-16"?><a><b>1</b><c /></a>');
        Observer.Expect('preserve_false', '<?xml version="1.0" encoding="utf-16"?>\r\n<a>\r\n  <b>1</b>\r\n  <c />\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure WriteTo_Options_Whitespace()
    var
        Doc: XmlDocument;
        ROpt: XmlReadOptions;
        Opt: XmlWriteOptions;
        Txt: Text;
    begin
        ROpt.PreserveWhitespace(true);
        XmlDocument.ReadFrom('<a>' + NL() + '  <b/>' + NL() + '</a>', ROpt, Doc);
        Opt.PreserveWhitespace(true);
        Doc.WriteTo(Opt, Txt);
        Observer.Observe('preserve_true', Txt);
        Opt.PreserveWhitespace(false);
        Doc.WriteTo(Opt, Txt);
        Observer.Observe('preserve_false', Txt);
        Doc.WriteTo(Txt);
        Observer.Observe('plain', Txt);
        Observer.Expect('preserve_true', '<?xml version="1.0" encoding="utf-16"?><a>\r\n  <b />\r\n</a>');
        Observer.Expect('preserve_false', '<?xml version="1.0" encoding="utf-16"?>\r\n<a>\r\n  <b />\r\n</a>');
        Observer.Expect('plain', '<?xml version="1.0" encoding="utf-16"?>\r\n<a>\r\n  <b />\r\n</a>');
        Observer.Verify();
    end;

    [Test]
    procedure WriteTo_OutStream_Options()
    var
        Doc: XmlDocument;
        Opt: XmlWriteOptions;
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Txt: Text;
    begin
        XmlDocument.ReadFrom('<a><b/></a>', Doc);
        Opt.PreserveWhitespace(true);
        TempBlob.CreateOutStream(OutS);
        Doc.WriteTo(Opt, OutS);
        TempBlob.CreateInStream(InS);
        InS.ReadText(Txt);
        Observer.Observe('text', Txt);
        Observer.Expect('text', 'Ù‹<?xml version="1.0" encoding="utf-8"?><a><b /></a>');
        Observer.Verify();
    end;

    [Test]
    procedure Declaration_WriteTo()
    var
        Decl: XmlDeclaration;
        Txt: Text;
    begin
        Decl := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        Decl.WriteTo(Txt);
        Observer.Observe('out', Txt);
        Decl := XmlDeclaration.Create('1.0', '', '');
        Decl.WriteTo(Txt);
        Observer.Observe('out_min', Txt);
        Observer.Expect('out', '<?xml version="1.0" encoding="utf-8" standalone="yes"?>');
        Observer.Expect('out_min', '<?xml version="1.0" encoding="" standalone=""?>');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryWriteText(Doc: XmlDocument; var Result: Text)
    begin
        Doc.WriteTo(Result);
    end;

    [TryFunction]
    local procedure TryWriteStream(Doc: XmlDocument; var Length: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Doc.WriteTo(OutS);
        Length := TempBlob.Length();
    end;

    local procedure WriteBadChar(Name: Text; Code: Integer)
    var
        Doc: XmlDocument;
        C: Text[1];
        Txt: Text;
        Length: Integer;
    begin
        C[1] := Code;
        Doc := XmlDocument.Create();
        Doc.Add(XmlElement.Create('a', '', 'x' + C + 'y'));
        ClearLastError();
        Observer.Observe(Name + '_text_ok', Format(TryWriteText(Doc, Txt)));
        Observer.ObserveError(Name + '_text');
        Observer.Observe(Name + '_text', Txt);
        Observer.Observe(Name + '_stream_ok', Format(TryWriteStream(Doc, Length)));
        Observer.ObserveError(Name + '_stream');
        Observer.Observe(Name + '_stream_length', Format(Length));
    end;

    // Corpus issue 671 item 93 (microsoft/AL#8082): XmlDocument.WriteTo when element text holds a character XML 1.0 does not allow.
    [Test]
    procedure WriteTo_Char_Not_Allowed_In_Xml()
    begin
        WriteBadChar('char1', 1);
        WriteBadChar('char11', 11);
        WriteBadChar('lone_surrogate', 55296);
        WriteBadChar('tab_allowed', 9);
        Observer.Expect('char1_text_ok', 'No');
        Observer.Expect('char1_text|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('char1_text|code', 'Argument');
        Observer.Expect('char1_text', '');
        Observer.Expect('char1_stream_ok', 'No');
        Observer.Expect('char1_stream|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('char1_stream|code', 'Argument');
        Observer.Expect('char1_stream_length', '0');
        Observer.Expect('char11_text_ok', 'No');
        Observer.Expect('char11_text|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('char11_text|code', 'Argument');
        Observer.Expect('char11_text', '');
        Observer.Expect('char11_stream_ok', 'No');
        Observer.Expect('char11_stream|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('char11_stream|code', 'Argument');
        Observer.Expect('char11_stream_length', '0');
        Observer.Expect('lone_surrogate_text_ok', 'No');
        Observer.Expect('lone_surrogate_text|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('lone_surrogate_text|code', 'Argument');
        Observer.Expect('lone_surrogate_text', '');
        Observer.Expect('lone_surrogate_stream_ok', 'No');
        Observer.Expect('lone_surrogate_stream|text', 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLArgumentException'' was thrown.');
        Observer.Expect('lone_surrogate_stream|code', 'Argument');
        Observer.Expect('lone_surrogate_stream_length', '0');
        Observer.Expect('tab_allowed_text_ok', 'Yes');
        Observer.Expect('tab_allowed_text|text', '');
        Observer.Expect('tab_allowed_text|code', '');
        Observer.Expect('tab_allowed_text', '<?xml version="1.0" encoding="utf-16"?>\r\n<a>x\ty</a>');
        Observer.Expect('tab_allowed_stream_ok', 'Yes');
        Observer.Expect('tab_allowed_stream|text', '');
        Observer.Expect('tab_allowed_stream|code', '');
        Observer.Expect('tab_allowed_stream_length', '53');
        Observer.Verify();
    end;
}
