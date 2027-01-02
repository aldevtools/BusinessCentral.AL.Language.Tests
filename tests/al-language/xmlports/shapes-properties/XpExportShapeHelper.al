// Shared helper of XpTableRootWhiteSpace.al and XpTextFormatExport.al.
// The observed text of an export: the Base64 of the exported bytes; after a failed export
// 'FAILED <error text> | ' stands before it.
codeunit 77600 "XTW Helper"
{
    procedure Result(Ok: Boolean; var TempBlob: Codeunit "Temp Blob"): Text
    var
        Base64Convert: Codeunit "Base64 Convert";
        InStr: InStream;
        Bytes: Text;
    begin
        if TempBlob.HasValue() then begin
            TempBlob.CreateInStream(InStr);
            Bytes := Base64Convert.ToBase64(InStr);
        end;
        if Ok then
            exit(Bytes);
        exit('FAILED ' + GetLastErrorText() + ' | ' + Bytes);
    end;

    procedure Export(Id: Integer): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        Ok: Boolean;
    begin
        ClearLastError();
        TempBlob.CreateOutStream(OutStr);
        Ok := Xmlport.Export(Id, OutStr);
        exit(Result(Ok, TempBlob));
    end;

    // Two exports: 'SAME <text>' when both wrote the same, else 'A <text> B <text>'.
    procedure Pair(First: Text; Second: Text): Text
    begin
        if First = Second then
            exit('SAME ' + First);
        exit('A ' + First + ' B ' + Second);
    end;

    procedure Check(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('OBSERVED[%1]', Actual);
    end;

    procedure Cr(): Text
    var
        C: Char;
    begin
        C := 13;
        exit(Format(C));
    end;

    procedure Lf(): Text
    var
        C: Char;
    begin
        C := 10;
        exit(Format(C));
    end;

    procedure Tab(): Text
    var
        C: Char;
    begin
        C := 9;
        exit(Format(C));
    end;
}
