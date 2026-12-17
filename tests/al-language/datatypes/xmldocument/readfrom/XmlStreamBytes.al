// Scope: in-scope
// Fixtures used: none. Helper of XmlReadFromStreamEncodings.al and XmlWriteToStreamWriters.al
//   (al-runner issues 10094, 10084).
// local object: byte helpers of the XML stream state probes (no test codeunit): write bytes given as hex, dump a blob as hex.
codeunit 77589 "XML StreamState Bytes"
{
    procedure WriteHex(Hex: Text; var OutS: OutStream)
    var
        Digits: Text;
        B: Byte;
        i: Integer;
    begin
        Digits := '0123456789ABCDEF';
        Hex := Hex.Replace(' ', '');
        i := 1;
        while i < StrLen(Hex) do begin
            B := (Digits.IndexOf(CopyStr(Hex, i, 1)) - 1) * 16 + (Digits.IndexOf(CopyStr(Hex, i + 1, 1)) - 1);
            OutS.Write(B);
            i += 2;
        end;
    end;

    procedure Ascii(Value: Text): Text
    var
        Digits: Text;
        Result: Text;
        Code: Integer;
        i: Integer;
    begin
        Digits := '0123456789ABCDEF';
        for i := 1 to StrLen(Value) do begin
            Code := Value[i];
            Result += CopyStr(Digits, (Code div 16) + 1, 1) + CopyStr(Digits, (Code mod 16) + 1, 1);
        end;
        exit(Result);
    end;

    procedure Dump(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InS: InStream;
        Digits: Text;
        Result: Text;
        B: Byte;
    begin
        Digits := '0123456789ABCDEF';
        TempBlob.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.Read(B);
            Result += CopyStr(Digits, (B div 16) + 1, 1) + CopyStr(Digits, (B mod 16) + 1, 1);
        end;
        exit(Result);
    end;

    procedure Codes(Value: Text): Text
    var
        Result: Text;
        i: Integer;
        Code: Integer;
    begin
        for i := 1 to StrLen(Value) do begin
            Code := Value[i];
            if Result <> '' then
                Result += ',';
            Result += Format(Code);
        end;
        exit(Result);
    end;
}
