// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldeclaration/xmldeclaration-data-type
// Scope: in-scope
// Fixtures used: none
// Probe: measured on a local BC 28.5 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: a declaration setter with '' keeps the attribute, written as ""; encoding "" writes the stream as UTF-16
// BC versions: 28 (27 and 29 by CI)

table 73007 "XWD Blob"
{
    TableType = Temporary;

    fields
    {
        field(1; K; Integer) { }
        field(2; B; Blob) { }
    }
    keys
    {
        key(PK; K) { }
    }
}

// Each test calls: c1 Doc.WriteTo(Text), c2 and c3 with PreserveWhitespace true and false, c4 Doc.WriteTo(OutStream),
// c5 and c6 with options true and false, c7 Declaration.WriteTo(Text).
codeunit 73006 "XWD Declaration"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Doc: XmlDocument;
        Decl: XmlDeclaration;
        Blob: Record "XWD Blob";
        OutS: OutStream;
        Got: Text;

    // Src: 1 read utf-8 + standalone, 2 read without encoding, 3 read utf-8 + line feed, 4 created (1.0, utf-8, yes),
    // 5 created with '' '', 6 declaration moved from a read document.
    // Setter: 0 none, 1 Encoding(''), 2 Version(''), 3 Standalone('').
    local procedure Run(Src: Integer; Setter: Integer): Text
    var
        Other: XmlDocument;
        R: Text;
        i: Integer;
    begin
        Clear(Doc);
        Clear(Decl);
        case Src of
            1:
                XmlDocument.ReadFrom('<?xml version="1.0" encoding="utf-8" standalone="yes"?><a/>', Doc);
            2:
                XmlDocument.ReadFrom('<?xml version="1.0"?><a/>', Doc);
            3:
                XmlDocument.ReadFrom('<?xml version="1.0" encoding="utf-8"?>' + Lf() + '<a/>', Doc);
            4, 5:
                begin
                    Doc := XmlDocument.Create();
                    Doc.Add(XmlElement.Create('a'));
                    if Src = 4 then
                        Doc.SetDeclaration(XmlDeclaration.Create('1.0', 'utf-8', 'yes'))
                    else
                        Doc.SetDeclaration(XmlDeclaration.Create('1.0', '', ''));
                end;
            6:
                begin
                    XmlDocument.ReadFrom('<?xml version="1.0" encoding="utf-8"?><x/>', Other);
                    Other.GetDeclaration(Decl);
                    Doc := XmlDocument.Create();
                    Doc.Add(XmlElement.Create('a'));
                    Doc.SetDeclaration(Decl);
                end;
        end;
        Doc.GetDeclaration(Decl);
        case Setter of
            1:
                Decl.Encoding('');
            2:
                Decl.Version('');
            3:
                Decl.Standalone('');
        end;
        R := 'get=[' + Decl.Version() + '|' + Decl.Encoding() + '|' + Decl.Standalone() + ']';
        for i := 1 to 7 do begin
            Got := 'KEEP';
            Clear(Blob);
            Blob.B.CreateOutStream(OutS);
            Call(i);
            if i in [4, 5, 6] then
                R += ' c' + Format(i) + '={' + BlobText() + '}'
            else
                R += ' c' + Format(i) + '=[' + Got + ']';
        end;
        exit(R);
    end;

    local procedure Call(i: Integer)
    var
        Pw: XmlWriteOptions;
        NoPw: XmlWriteOptions;
    begin
        Pw.PreserveWhitespace(true);
        NoPw.PreserveWhitespace(false);
        case i of
            1:
                Doc.WriteTo(Got);
            2:
                Doc.WriteTo(Pw, Got);
            3:
                Doc.WriteTo(NoPw, Got);
            4:
                Doc.WriteTo(OutS);
            5:
                Doc.WriteTo(Pw, OutS);
            6:
                Doc.WriteTo(NoPw, OutS);
            7:
                Decl.WriteTo(Got);
        end;
    end;

    local procedure Lf(): Text
    var
        T: Text;
    begin
        T := 'x';
        T[1] := 10;
        exit(T);
    end;

    local procedure CrLf(): Text
    var
        T: Text;
    begin
        T := 'x';
        T[1] := 13;
        exit(T + Lf());
    end;

    local procedure Hex2(Code: Integer): Text
    var
        Hex: Text;
    begin
        Hex := '0123456789ABCDEF';
        exit('~' + CopyStr(Hex, (Code div 16) + 1, 1) + CopyStr(Hex, (Code mod 16) + 1, 1));
    end;

    // The stream bytes: printable ASCII as itself, every other byte as ~HH.
    local procedure BlobText(): Text
    var
        InS: InStream;
        B: Byte;
        R: Text;
        One: Text;
    begin
        Blob.B.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.Read(B);
            if (B >= 32) and (B <= 126) then begin
                One := 'x';
                One[1] := B;
                R += One;
            end else
                R += Hex2(B);
        end;
        exit(R);
    end;

    // What BlobText gives for Value after its byte order mark, as UTF-8 or UTF-16 little endian.
    local procedure Bytes(Value: Text; Wide: Boolean): Text
    var
        R: Text;
        i: Integer;
        Code: Integer;
    begin
        if Wide then
            R := '~FF~FE'
        else
            R := '~EF~BB~BF';
        for i := 1 to StrLen(Value) do begin
            Code := Value[i];
            if (Code >= 32) and (Code <= 126) then
                R += CopyStr(Value, i, 1)
            else
                R += Hex2(Code);
            if Wide then
                R += '~00';
        end;
        exit(R);
    end;

    // TextAttrs, StreamAttrs and OwnAttrs: the declaration to Text, to a stream and written alone.
    // Gap: the extra line break a read document keeps.
    local procedure Check(Src: Integer; Setter: Integer; Values: Text; TextAttrs: Text; StreamAttrs: Text; Wide: Boolean; Gap: Boolean; OwnAttrs: Text)
    var
        TextDecl: Text;
        StreamDecl: Text;
        Extra: Text;
        Expected: Text;
        Actual: Text;
        Compact: Text;
    begin
        TextDecl := '<?xml ' + TextAttrs + '?>';
        StreamDecl := '<?xml ' + StreamAttrs + '?>';
        if Gap then
            Extra := CrLf();
        Compact := Bytes(StreamDecl + Extra + '<a />', Wide);
        Expected := 'get=[' + Values + ']';
        Expected += ' c1=[' + TextDecl + CrLf() + Extra + '<a />]';
        Expected += ' c2=[' + TextDecl + Extra + '<a />] c3=[' + TextDecl + Extra + '<a />]';
        Expected += ' c4={' + Bytes(StreamDecl + CrLf() + Extra + '<a />', Wide) + '}';
        Expected += ' c5={' + Compact + '} c6={' + Compact + '}';
        Expected += ' c7=[<?xml ' + OwnAttrs + '?>]';
        Actual := Run(Src, Setter);
        if Actual <> Expected then
            Error('got %1 expected %2', Actual, Expected);
    end;

    local procedure Same(Src: Integer; Setter: Integer; Values: Text; Attrs: Text; Wide: Boolean; Gap: Boolean)
    begin
        Check(Src, Setter, Values, Attrs, Attrs, Wide, Gap, Attrs);
    end;

    [Test]
    procedure Read_NoSetter() begin Same(1, 0, '1.0|utf-8|yes', 'version="1.0" encoding="utf-8" standalone="yes"', false, false); end;

    [Test]
    procedure Read_EmptyEncoding() begin Same(1, 1, '1.0||yes', 'version="1.0" encoding="" standalone="yes"', true, false); end;

    [Test]
    procedure Read_EmptyVersion() begin Same(1, 2, '|utf-8|yes', 'version="" encoding="utf-8" standalone="yes"', false, false); end;

    [Test]
    procedure Read_EmptyStandalone() begin Same(1, 3, '1.0|utf-8|', 'version="1.0" encoding="utf-8" standalone=""', false, false); end;

    [Test]
    procedure ReadNoEncoding_EmptyEncoding() begin Same(2, 1, '1.0||', 'version="1.0" encoding=""', true, false); end;

    [Test]
    procedure ReadNoEncoding_EmptyStandalone() begin Check(2, 3, '1.0||', 'version="1.0" encoding="utf-16"', 'version="1.0" encoding="utf-8"', false, false, 'version="1.0" standalone=""'); end;

    [Test]
    procedure ReadLineFeed_EmptyEncoding() begin Same(3, 1, '1.0||', 'version="1.0" encoding=""', true, true); end;

    [Test]
    procedure ReadLineFeed_EmptyVersion() begin Same(3, 2, '|utf-8|', 'version="" encoding="utf-8"', false, true); end;

    [Test]
    procedure ReadLineFeed_EmptyStandalone() begin Same(3, 3, '1.0|utf-8|', 'version="1.0" encoding="utf-8" standalone=""', false, true); end;

    [Test]
    procedure Created_EmptyEncoding() begin Same(4, 1, '1.0||yes', 'version="1.0" encoding="" standalone="yes"', true, false); end;

    [Test]
    procedure Created_EmptyVersion() begin Same(4, 2, '|utf-8|yes', 'version="" encoding="utf-8" standalone="yes"', false, false); end;

    [Test]
    procedure Created_EmptyStandalone() begin Same(4, 3, '1.0|utf-8|', 'version="1.0" encoding="utf-8" standalone=""', false, false); end;

    [Test]
    procedure CreatedEmpty_NoSetter() begin Same(5, 0, '1.0||', 'version="1.0" encoding="" standalone=""', true, false); end;

    [Test]
    procedure Moved_EmptyEncoding() begin Same(6, 1, '1.0||', 'version="1.0" encoding=""', true, false); end;

    [Test]
    procedure Moved_EmptyStandalone() begin Same(6, 3, '1.0|utf-8|', 'version="1.0" encoding="utf-8" standalone=""', false, false); end;
}
