// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveasxml-method
// Scope: in-scope, but ONLY for a Target = OnPrem app (File, TemporaryPath, Report.SaveAsXml are Scope = OnPrem)
// Fixtures used: Base64 Convert (System Application), Assert (codeunit 60021); reports "PCol Tree" and "PCol Copied Blob"
// with their tables, from tests/al-language/report/parent-column-read-time/PColObjects.al
// Probe: observed values (al-runner issue 12675); every literal asserted below is what a BC 28.5 container produced.
// Facts: SaveAsXml to a file, on a Report variable and static, reads the parent data item columns at the same moment as
// Report.SaveAs with ReportFormat::Xml to a stream. The request page SaveAsXml file is not measured here.
// BC versions: 27-29

codeunit 98997 "PCol File Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure F09SaveAsXmlToFileOnReportVariable()
    var
        Row: Record "PCol Row";
        Tree: Report "PCol Tree";
        FileName: Text;
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init();
            Row.PK := i;
            Row.Own := 'db';
            Row.Insert();
        end;
        Commit();
        Tree.Setup(2, 0, 0, 0, 0, 0, false);
        FileName := TemporaryPath() + 'pcoltree.xml';
        Tree.SaveAsXml(FileName);
        Assert.AreEqual(
            'P{cInt=5;cText=GPre;cOwn=GPre;cFn=1@GPre;C{cNo=1;cAtC=GPre;}C{cNo=2;cAtC=GPre;}}P{cInt=16;cText=GPre;cOwn=GPre;cFn=2@GPre;C{cNo=1;cAtC=GPre;}C{cNo=2;cAtC=GPre;}}',
            Dump(FileName), 'data set');
    end;

    [Test]
    procedure F10StaticSaveAsXmlToFile()
    var
        FileName: Text;
    begin
        SeedSrc('A');
        SeedSrc('B');
        Commit();
        FileName := TemporaryPath() + 'pcolblob.xml';
        Report.SaveAsXml(Report::"PCol Copied Blob", FileName);
        Assert.AreEqual(
            'Header{CompanyPicture=SRCA;SrcDirect=SRCA;Line{LineNo=1;LinePicture=SRCA;}Line{LineNo=2;LinePicture=;}}',
            Dump(FileName), 'data set');
    end;

    local procedure SeedSrc(SrcCode: Code[10])
    var
        Src: Record "PCol Src";
        OutS: OutStream;
    begin
        if Src.Get(SrcCode) then
            Src.Delete();
        Src.Init();
        Src.PK := SrcCode;
        Src.B.CreateOutStream(OutS);
        OutS.WriteText('SRC' + SrcCode);
        Src.Insert();
    end;

    // The data set as Name{column=value;...children}. Blob columns are decoded from base64.
    local procedure Dump(FileName: Text): Text
    var
        Document: XmlDocument;
        Root: XmlElement;
        SavedFile: File;
        InS: InStream;
    begin
        SavedFile.Open(FileName);
        SavedFile.CreateInStream(InS);
        XmlDocument.ReadFrom(InS, Document);
        SavedFile.Close();
        Document.GetRoot(Root);
        exit(Walk(Root));
    end;

    local procedure Walk(Element: XmlElement) Result: Text
    var
        Base64Convert: Codeunit "Base64 Convert";
        Node: XmlNode;
        NameAttribute: XmlAttribute;
        Value: Text;
    begin
        if Element.LocalName() = 'Column' then begin
            Element.Attributes().Get('name', NameAttribute);
            Value := Element.InnerText();
            if NameAttribute.Value() in ['CompanyPicture', 'SrcDirect', 'LinePicture'] then
                Value := Base64Convert.FromBase64(Value);
            exit(NameAttribute.Value() + '=' + Value + ';');
        end;
        foreach Node in Element.GetChildElements() do
            Result += Walk(Node.AsXmlElement());
        if Element.LocalName() = 'DataItem' then begin
            Element.Attributes().Get('name', NameAttribute);
            Result := NameAttribute.Value() + '{' + Result + '}';
        end;
    end;
}
