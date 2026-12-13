// @expect AL0133 | Argument 1: cannot convert from 'OutStream' to 'Text'
// XmlDocument.ReadFrom with a local OutStream as the first of two arguments and a local XmlDocument as the second, the result
// assigned (al-runner issue 9586). The reporter's repro compiles the same call with an InStream on AL 18.
codeunit 53878 "MNC Xml ReadFrom OutStream"
{
    procedure P()
    var
        OutS: OutStream;
        XD: XmlDocument;
        B: Boolean;
    begin
        B := XmlDocument.ReadFrom(OutS, XD);
    end;
}
