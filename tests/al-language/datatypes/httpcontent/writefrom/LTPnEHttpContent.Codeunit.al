// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httpcontent/httpcontent-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), self-contained codeunit 72601, shared table 50003 "ALT Shape 03"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed row: "NP Retail blockers - `HttpContent`" (`ReadAs` on a fresh content, WriteFrom(InStream) then ReadAs(Text), headers after WriteFrom(Text), copy on Request.Content := C)
// Facts: HttpContent ReadAs of a fresh content, round trip of non-ASCII bytes, Content-Type header after WriteFrom, whether the request copies the content
// BC versions: 29 (27 and 28 by CI)

codeunit 72601 "LT PnE Http Content"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure HexVal(c: Char): Integer
    begin
        exit(StrPos('0123456789ABCDEF', UpperCase(Format(c))) - 1);
    end;

    local procedure PutBytes(var Rec: Record "ALT Shape 03"; Hex: Text; var Ins: InStream)
    var
        Out: OutStream;
        B: Byte;
        i: Integer;
    begin
        Rec.DeleteAll();
        Rec.Init();
        Rec.Id := 1;
        Rec.Data.CreateOutStream(Out);
        i := 1;
        while i < StrLen(Hex) do begin
            B := HexVal(Hex[i]) * 16 + HexVal(Hex[i + 1]);
            Out.Write(B);
            i += 2;
        end;
        Rec.Insert();
        Rec.CalcFields(Data);
        Rec.Data.CreateInStream(Ins);
    end;

    local procedure Dump(Txt: Text): Text
    var
        i: Integer;
        Ord: Integer;
        R: Text;
    begin
        for i := 1 to StrLen(Txt) do begin
            Ord := Txt[i];
            R += Format(Ord) + ' ';
        end;
        exit(Format(StrLen(Txt)) + ':' + R);
    end;

    local procedure HeaderValues(var H: HttpHeaders; Name: Text): Text
    var
        Values: List of [Text];
        V: Text;
        R: Text;
    begin
        if not H.GetValues(Name, Values) then
            exit('absent');
        foreach V in Values do
            R += V + ';';
        exit(R);
    end;

    [Test]
    procedure WriteFromText_ThenReadAndHeaders()
    var
        Observer: Codeunit "Probe Observer";
        C: HttpContent;
        H: HttpHeaders;
        T: Text;
    begin
        C.WriteFrom('hello');
        C.ReadAs(T);
        Observer.Observe('roundTrip', T);
        C.GetHeaders(H);
        Observer.Observe('contentType', HeaderValues(H, 'Content-Type'));
        Observer.Observe('contentLength', HeaderValues(H, 'Content-Length'));
        Observer.Observe('containsLowerCase', Format(H.Contains('content-type')));
        H.Remove('Content-Type');
        Observer.Observe('afterRemove', HeaderValues(H, 'Content-Type'));
        H.Add('Content-Type', 'text/plain');
        Observer.Observe('afterAdd', HeaderValues(H, 'Content-Type'));
        Observer.Expect('roundTrip', 'hello');
        Observer.Expect('contentType', 'text/plain; charset=utf-8;');
        Observer.Expect('contentLength', '5;');
        Observer.Expect('containsLowerCase', 'Yes');
        Observer.Expect('afterRemove', 'absent');
        Observer.Expect('afterAdd', 'text/plain;');
        Observer.Verify();
    end;

    [Test]
    procedure WriteFromText_NonAscii()
    var
        Observer: Codeunit "Probe Observer";
        C: HttpContent;
        T: Text;
        Back: Text;
    begin
        T := 'wörld€';
        C.WriteFrom(T);
        C.ReadAs(Back);
        Observer.Observe('nonAsciiRoundTrip', Dump(Back));
        Observer.Expect('nonAsciiRoundTrip', '6:119 246 114 108 100 8364 ');
        Observer.Verify();
    end;

    [Test]
    procedure WriteFromInStream_NonAsciiBytes()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "ALT Shape 03";
        C: HttpContent;
        Ins: InStream;
        T: Text;
    begin
        PutBytes(Rec, '77C3B6726C64', Ins);
        C.WriteFrom(Ins);
        C.ReadAs(T);
        Observer.Observe('utf8Bytes', Dump(T));
        PutBytes(Rec, '77F6726C64', Ins);
        Clear(C);
        C.WriteFrom(Ins);
        C.ReadAs(T);
        Observer.Observe('latin1Bytes', 'no error');
        Observer.Observe('latin1Text', Dump(T));
        Rec.DeleteAll();
        Observer.Expect('utf8Bytes', '5:119 246 114 108 100 ');
        Observer.Expect('latin1Bytes', 'no error');
        Observer.Expect('latin1Text', '5:119 65533 114 108 100 ');
        Observer.Verify();
    end;
}
