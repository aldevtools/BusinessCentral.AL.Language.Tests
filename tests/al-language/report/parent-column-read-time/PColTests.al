// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: Base64 Convert (System Application), Assert (codeunit 60021); objects of PColObjects.al.
// Probe: observed values (al-runner issue 12675); every literal asserted below is what a BC 28.5 container produced.
// Facts, Report.SaveAs with ReportFormat::Xml: the columns of a data item record are read once, when its DataItem element
// is written. That is when the first record below it is written; if its first child data item finds no records, after that
// child's OnPreDataItem; if that child found records and wrote none (Skip, Break), after its OnPostDataItem. Sibling data
// items that run later do not change the values. A column that calls a function calls it once per record, at that moment.
// Blob := Blob between two record variables copies the calculated content; the copy and the source are then independent.
// Not measured: a child data item without columns, Skip and Break in the parent after its children, report extensions,
// RDL, Word and Excel output, and the request page SaveAsXml file.
// BC versions: 27-29

codeunit 94176"PCol Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        PColLog: Codeunit "PCol Log";

    [Test]
    procedure T01ParentReadAtFirstGrandchildEndOfFirstChild()
    begin
        CheckTree(1, 2, 0, 0, 0, 0, 0, false,
            'P{cInt=5;cText=GPre;cOwn=GPre;cFn=1@GPre;C{cNo=1;cAtC=GPre;}C{cNo=2;cAtC=GPre;}}',
            'PPre P1 CPre C1 GPre [fn1@GPre] GPost C2 GPre GPost CPost SPre SPost PPost ');
    end;

    [Test]
    procedure T02ChildWithoutRecordsReadsParentAfterItsOnPreDataItem()
    begin
        CheckTree(1, 0, 0, 0, 0, 0, 0, false,
            'P{cInt=3;cText=CPre;cOwn=CPre;cFn=1@CPre;}',
            'PPre P1 CPre [fn1@CPre] CPost SPre SPost PPost ');
    end;

    [Test]
    procedure T03OneChildRow()
    begin
        CheckTree(1, 1, 0, 0, 0, 0, 0, false,
            'P{cInt=5;cText=GPre;cOwn=GPre;cFn=1@GPre;C{cNo=1;cAtC=GPre;}}',
            'PPre P1 CPre C1 GPre [fn1@GPre] GPost CPost SPre SPost PPost ');
    end;

    [Test]
    procedure T04FirstChildRowSkipped()
    begin
        CheckTree(1, 2, 0, 0, 1, 1, 0, false,
            'P{cInt=6;cText=GPre;cOwn=GPre;cFn=1@GPre;C{cNo=2;cAtC=GPre;}}',
            'PPre P1 CPre C1 C2 GPre [fn1@GPre] GPost CPost SPre SPost PPost ');
    end;

    [Test]
    procedure T05AllChildRowsSkippedReadsParentAfterChildOnPostDataItem()
    begin
        CheckTree(1, 2, 0, 0, 1, 2, 0, false,
            'P{cInt=6;cText=CPost;cOwn=CPost;cFn=1@CPost;}',
            'PPre P1 CPre C1 C2 CPost [fn1@CPost] SPre SPost PPost ');
    end;

    [Test]
    procedure T06BreakAtFirstChildRow()
    begin
        CheckTree(1, 2, 0, 0, 0, 0, 1, false,
            'P{cInt=5;cText=CPost;cOwn=CPost;cFn=1@CPost;}',
            'PPre P1 CPre C1 CPost [fn1@CPost] SPre SPost PPost ');
    end;

    [Test]
    procedure T07BreakInChildOnPreDataItem()
    begin
        CheckTree(1, 2, 0, 0, 0, 0, 0, true,
            'P{cInt=4;cText=CPost;cOwn=CPost;cFn=1@CPost;}',
            'PPre P1 CPre CPost [fn1@CPost] SPre SPost PPost ');
    end;

    [Test]
    procedure T08GrandchildRowsReadParentAndChildAtFirstGrandchild()
    begin
        CheckTree(1, 2, 2, 0, 0, 0, 0, false,
            'P{cInt=6;cText=G1;cOwn=G1;cFn=1@G1;C{cNo=1;cAtC=G1;G{gNo=1;}G{gNo=2;}}C{cNo=2;cAtC=G1;G{gNo=1;}G{gNo=2;}}}',
            'PPre P1 CPre C1 GPre G1 [fn1@G1] G2 GPost C2 GPre G1 G2 GPost CPost SPre SPost PPost ');
    end;

    [Test]
    procedure T09LaterSiblingDoesNotChangeParent()
    begin
        CheckTree(1, 2, 0, 2, 0, 0, 0, false,
            'P{cInt=5;cText=GPre;cOwn=GPre;cFn=1@GPre;C{cNo=1;cAtC=GPre;}C{cNo=2;cAtC=GPre;}S{sNo=1;}S{sNo=2;}}',
            'PPre P1 CPre C1 GPre [fn1@GPre] GPost C2 GPre GPost CPost SPre S1 S2 SPost PPost ');
    end;

    [Test]
    procedure T10OnlySecondSiblingHasRecords()
    begin
        CheckTree(1, 0, 0, 2, 0, 0, 0, false,
            'P{cInt=3;cText=CPre;cOwn=CPre;cFn=1@CPre;S{sNo=1;}S{sNo=2;}}',
            'PPre P1 CPre [fn1@CPre] CPost SPre S1 S2 SPost PPost ');
    end;

    [Test]
    procedure T11TwoParentsCallColumnFunctionOncePerParent()
    begin
        CheckTree(2, 2, 0, 0, 0, 0, 0, false,
            'P{cInt=5;cText=GPre;cOwn=GPre;cFn=1@GPre;C{cNo=1;cAtC=GPre;}C{cNo=2;cAtC=GPre;}}P{cInt=16;cText=GPre;cOwn=GPre;cFn=2@GPre;C{cNo=1;cAtC=GPre;}C{cNo=2;cAtC=GPre;}}',
            'PPre P1 CPre C1 GPre [fn1@GPre] GPost C2 GPre GPost CPost SPre SPost P2 CPre C1 GPre [fn2@GPre] GPost C2 GPre GPost CPost SPre SPost PPost ');
    end;

    [Test]
    procedure T12AllChildRowsSkippedThenSibling()
    begin
        CheckTree(1, 2, 0, 1, 1, 2, 0, false,
            'P{cInt=6;cText=CPost;cOwn=CPost;cFn=1@CPost;S{sNo=1;}}',
            'PPre P1 CPre C1 C2 CPost [fn1@CPost] SPre S1 SPost PPost ');
    end;

    [Test]
    procedure T13SecondChildRowSkipped()
    begin
        CheckTree(1, 2, 0, 0, 2, 2, 0, false,
            'P{cInt=5;cText=GPre;cOwn=GPre;cFn=1@GPre;C{cNo=1;cAtC=GPre;}}',
            'PPre P1 CPre C1 GPre [fn1@GPre] GPost C2 CPost SPre SPost PPost ');
    end;

    [Test]
    procedure T14BreakAtSecondChildRow()
    begin
        CheckTree(1, 2, 0, 0, 0, 0, 2, false,
            'P{cInt=5;cText=GPre;cOwn=GPre;cFn=1@GPre;C{cNo=1;cAtC=GPre;}}',
            'PPre P1 CPre C1 GPre [fn1@GPre] GPost C2 CPost SPre SPost PPost ');
    end;

    [Test]
    procedure T15BlobAndMediaColumnsOfParentReadAtFirstChildRow()
    begin
        CheckBlobTree(2, 'P{cBlob=GPre;cMedia=SRCB;cOwnBlob=GPre;C{cNo=1;}C{cNo=2;}}');
    end;

    [Test]
    procedure T16BlobAndMediaColumnsOfParentWithoutChildRecords()
    begin
        CheckBlobTree(0, 'P{cBlob=CPre;cMedia=SRCB;cOwnBlob=CPre;}');
    end;

    [Test]
    procedure D1PrintOnlyIfDetailReadsParentAtFirstChildRow()
    var
        Output: Record "PCol Src" temporary;
        OutS: OutStream;
    begin
        Output.B.CreateOutStream(OutS);
        Report.SaveAs(Report::"PCol Only If Detail", '', ReportFormat::Xml, OutS);
        Assert.AreEqual('P{cText=C1;cFn=1@C1;C{cNo=1;}C{cNo=2;}}', Dump(Output), 'data set');
    end;

    [Test]
    procedure R0ParentBlobColumnKeepsValueTheLinesClear()
    var
        Output: Record "PCol Src" temporary;
        OutS: OutStream;
    begin
        Seed();
        Commit();
        Output.B.CreateOutStream(OutS);
        Report.SaveAs(Report::"PCol Copied Blob", '', ReportFormat::Xml, OutS);
        Assert.AreEqual(
            'Header{CompanyPicture=SRCA;SrcDirect=SRCA;Line{LineNo=1;LinePicture=SRCA;}Line{LineNo=2;LinePicture=;}}',
            Dump(Output), 'data set');
    end;

    [Test]
    procedure B0BlobCopyOfAutoCalculatedFieldIsIndependent()
    begin
        CheckBlobCopy(0,
            'srcHas=Yes dstHas=Yes dstLen=4 dstTxt=SRCA | afterClearDst srcHas=Yes dstHas=No srcTxt=SRCA | afterClearSrc dstHas=Yes dstTxt=SRCA');
    end;

    [Test]
    procedure B1BlobCopyAfterCalcFieldsIsIndependent()
    begin
        CheckBlobCopy(1,
            'srcHas=Yes dstHas=Yes dstLen=4 dstTxt=SRCA | afterClearDst srcHas=Yes dstHas=No srcTxt=SRCA | afterClearSrc dstHas=Yes dstTxt=SRCA');
    end;

    [Test]
    procedure B2BlobCopyOfNotCalculatedFieldIsEmpty()
    begin
        CheckBlobCopy(2,
            'srcHas=Yes dstHas=No dstLen=0 dstTxt= | afterClearDst srcHas=Yes dstHas=No srcTxt= | afterClearSrc dstHas=No dstTxt=');
    end;

    local procedure CheckTree(ParRows: Integer; C: Integer; G: Integer; S: Integer; SkipFrom: Integer; SkipTo: Integer; BreakAt: Integer; BreakPre: Boolean; ExpectedData: Text; ExpectedLog: Text)
    var
        Output: Record "PCol Src" temporary;
        Tree: Report "PCol Tree";
        OutS: OutStream;
    begin
        SeedRows(ParRows);
        Commit();
        PColLog.Reset();
        Tree.Setup(C, G, S, SkipFrom, SkipTo, BreakAt, BreakPre);
        Output.B.CreateOutStream(OutS);
        Tree.SaveAs('', ReportFormat::Xml, OutS);
        Assert.AreEqual(ExpectedData, Dump(Output), 'data set');
        Assert.AreEqual(ExpectedLog, PColLog.Get(), 'trigger and column function order');
    end;

    local procedure CheckBlobTree(C: Integer; ExpectedData: Text)
    var
        Output: Record "PCol Src" temporary;
        Tree: Report "PCol Blob Tree";
        OutS: OutStream;
    begin
        Seed();
        SeedRows(1);
        Commit();
        Tree.Setup(C);
        Output.B.CreateOutStream(OutS);
        Tree.SaveAs('', ReportFormat::Xml, OutS);
        Assert.AreEqual(ExpectedData, Dump(Output), 'data set');
    end;

    local procedure CheckBlobCopy(Mode: Integer; Expected: Text)
    var
        Src: Record "PCol Src";
        Dest: Record "PCol Src";
        Actual: Text;
    begin
        Seed();
        Commit();
        if Mode = 0 then
            Src.SetAutoCalcFields(B);
        Src.Get('A');
        if Mode = 1 then
            Src.CalcFields(B);
        Dest.B := Src.B;
        Actual := 'srcHas=' + Format(Src.B.HasValue()) + ' dstHas=' + Format(Dest.B.HasValue()) + ' dstLen=' + Format(Dest.B.Length()) + ' dstTxt=' + ReadBlob(Dest);
        Clear(Dest.B);
        Actual += ' | afterClearDst srcHas=' + Format(Src.B.HasValue()) + ' dstHas=' + Format(Dest.B.HasValue()) + ' srcTxt=' + ReadBlob(Src);
        Dest.B := Src.B;
        Clear(Src.B);
        Actual += ' | afterClearSrc dstHas=' + Format(Dest.B.HasValue()) + ' dstTxt=' + ReadBlob(Dest);
        Assert.AreEqual(Expected, Actual, 'blob copy');
    end;

    local procedure ReadBlob(var Rec: Record "PCol Src") Result: Text
    var
        InS: InStream;
    begin
        Rec.B.CreateInStream(InS);
        InS.ReadText(Result);
    end;

    local procedure Seed()
    var
        Src: Record "PCol Src";
    begin
        Src.DeleteAll();
        SeedSrc('A');
        SeedSrc('B');
    end;

    local procedure SeedSrc(SrcCode: Code[10])
    var
        Src: Record "PCol Src";
        Content: Record "PCol Src" temporary;
        OutS: OutStream;
        InS: InStream;
    begin
        Src.Init();
        Src.PK := SrcCode;
        Src.B.CreateOutStream(OutS);
        OutS.WriteText('SRC' + SrcCode);
        Src.Insert();
        Content.B.CreateOutStream(OutS);
        OutS.WriteText('SRC' + SrcCode);
        Content.B.CreateInStream(InS);
        Src.M.ImportStream(InS, SrcCode, 'text/plain');
        Src.Modify();
    end;

    local procedure SeedRows(Rows: Integer)
    var
        Row: Record "PCol Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to Rows do begin
            Row.Init();
            Row.PK := i;
            Row.Own := 'db';
            Row.Insert();
        end;
    end;

    // The data set as Name{column=value;...children}. Blob and Media columns are decoded from base64.
    local procedure Dump(var Output: Record "PCol Src" temporary): Text
    var
        Document: XmlDocument;
        Root: XmlElement;
        InS: InStream;
    begin
        Output.B.CreateInStream(InS);
        XmlDocument.ReadFrom(InS, Document);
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
            if NameAttribute.Value() in ['cBlob', 'cOwnBlob', 'cMedia', 'CompanyPicture', 'SrcDirect', 'LinePicture'] then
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
