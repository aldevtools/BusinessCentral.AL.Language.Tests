// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: Base64 Convert (System Application), Assert (codeunit 60021); objects of PColObjects.al.
// Probe: observed values (al-runner issue 12675); every literal asserted below is what a BC 28.5 container produced.
// Facts, Report.SaveAs with ReportFormat::Xml: the columns of a data item record are read once, when its DataItem element
// is written. That is when the first record below it is written; if its first child data item finds no records, after that
// child's OnPreDataItem; if that child found records and wrote none (Skip, Break), after its OnPostDataItem. Sibling data
// items that run later do not change the values. A column that calls a function calls it once per record, at that moment.
// Blob := Blob between two record variables copies the calculated content; the copy and the source are then independent.
// The read moment is the same with a RecordRef (filtered or not), request parameters, SetTableView and static
// Report.SaveAs. SaveAsXml to a file is in the OnPrem app (PColFileTests.al). ClearAll or Clear in a child trigger before
// the parent is read changes what the parent columns show; an error in a parent column that is read late is the run's error.
// Not measured: a child data item without columns, Skip and Break in the parent after its children, report extensions,
// RDL, Word, PDF, Excel and HTML output, the request page SaveAsXml file, and ClearAll in the child's OnPostDataItem when
// the child has no records (it did not finish on BC 28.5 in 10 minutes).
// BC versions: 27-29

codeunit 94176"PCol Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        PColLog: Codeunit "PCol Log";
        PColTrace: Codeunit "PCol Trace";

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

    [Test]
    procedure F01RecordRefOfParentTable()
    begin
        CheckForm(1,
            'P{cInt=5;cText=GPre;cOwn=GPre;cFn=1@GPre;C{cNo=1;cAtC=GPre;}C{cNo=2;cAtC=GPre;}}P{cInt=16;cText=GPre;cOwn=GPre;cFn=2@GPre;C{cNo=1;cAtC=GPre;}C{cNo=2;cAtC=GPre;}}');
    end;

    [Test]
    procedure F02FilteredRecordRefOfParentTable()
    begin
        CheckForm(2, 'P{cInt=5;cText=GPre;cOwn=GPre;cFn=1@GPre;C{cNo=1;cAtC=GPre;}C{cNo=2;cAtC=GPre;}}');
    end;

    [Test]
    procedure F03FilteredRecordRefOfChildTable()
    begin
        CheckForm(3,
            'P{cInt=5;cText=GPre;cOwn=GPre;cFn=1@GPre;C{cNo=1;cAtC=GPre;}C{cNo=2;cAtC=GPre;}}P{cInt=16;cText=GPre;cOwn=GPre;cFn=2@GPre;C{cNo=1;cAtC=GPre;}C{cNo=2;cAtC=GPre;}}');
    end;

    [Test]
    procedure F04RequestParameters()
    begin
        CheckForm(4,
            'P{cInt=5;cText=GPre;cOwn=GPre;cFn=1@GPre;C{cNo=1;cAtC=GPre;}C{cNo=2;cAtC=GPre;}}P{cInt=16;cText=GPre;cOwn=GPre;cFn=2@GPre;C{cNo=1;cAtC=GPre;}C{cNo=2;cAtC=GPre;}}');
    end;

    [Test]
    procedure F05RequestParametersAndRecordRef()
    begin
        CheckForm(5,
            'P{cInt=5;cText=GPre;cOwn=GPre;cFn=1@GPre;C{cNo=1;cAtC=GPre;}C{cNo=2;cAtC=GPre;}}P{cInt=16;cText=GPre;cOwn=GPre;cFn=2@GPre;C{cNo=1;cAtC=GPre;}C{cNo=2;cAtC=GPre;}}');
    end;

    [Test]
    procedure F06SetTableView()
    begin
        CheckForm(6, 'P{cInt=5;cText=GPre;cOwn=GPre;cFn=1@GPre;C{cNo=1;cAtC=GPre;}C{cNo=2;cAtC=GPre;}}');
    end;

    [Test]
    procedure F07StaticSaveAsWithRecordRef()
    var
        Output: Record "PCol Src" temporary;
        RecRef: RecordRef;
        OutS: OutStream;
    begin
        SeedRows(1);
        Commit();
        RecRef.Open(Database::"PCol Row");
        Output.B.CreateOutStream(OutS);
        Report.SaveAs(Report::"PCol Tree", '', ReportFormat::Xml, OutS, RecRef);
        Assert.AreEqual('P{cInt=3;cText=CPre;cOwn=CPre;cFn=1@CPre;}', Dump(Output), 'data set');
    end;

    [Test]
    procedure F08StaticSaveAsWithRequestParameters()
    var
        Output: Record "PCol Src" temporary;
        OutS: OutStream;
    begin
        Output.B.CreateOutStream(OutS);
        Report.SaveAs(Report::"PCol Only If Detail",
            '<?xml version="1.0" standalone="yes"?><ReportParameters name="PCol Only If Detail" id="94177"><DataItems></DataItems></ReportParameters>',
            ReportFormat::Xml, OutS);
        Assert.AreEqual('P{cText=C1;cFn=1@C1;C{cNo=1;}C{cNo=2;}}', Dump(Output), 'data set');
    end;

    [Test]
    procedure E01ClearAllInChildOnPreDataItemClearsDivisor()
    begin
        CheckSaveError(1,
            'The SourceExpr for report control ''cDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
    end;

    [Test]
    procedure E02ClearAllInChildOnAfterGetRecordClearsDivisor()
    begin
        CheckSaveError(2,
            'The SourceExpr for report control ''cDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
    end;

    [Test]
    procedure E04ClearInChildOnPreDataItemShowsClearedValues()
    begin
        CheckErrorsReport(4,
            'P{cText=;cRec=;cMedia=;cArr=one;cDiv=10;cFn=fn:;C{cNo=1;}C{cNo=2;}}', 'P,CPre,C1,Fn(),C2,CPost,PPost,PostReport,');
    end;

    [Test]
    procedure E05ClearInChildOnAfterGetRecordShowsClearedValues()
    begin
        CheckErrorsReport(5,
            'P{cText=;cRec=;cMedia=;cArr=one;cDiv=10;cFn=fn:;C{cNo=1;}C{cNo=2;}}', 'P,CPre,C1,Fn(),C2,CPost,PPost,PostReport,');
    end;

    [Test]
    procedure E06ClearInChildOnPostDataItemWithoutRecordsKeepsValues()
    begin
        CheckErrorsReport(6,
            'P{cText=own;cRec=REC;cMedia=;cArr=one;cDiv=10;cFn=fn:own;}', 'P,CPre,Fn(own),CPost,PPost,PostReport,');
    end;

    [Test]
    procedure E11MediaFilledByChildIsInParentColumn()
    begin
        CheckErrorsReport(11,
            'P{cText=own;cRec=REC;cMedia=PICT;cArr=one;cDiv=10;cFn=fn:own;C{cNo=1;}C{cNo=2;}}', 'P,CPre,C1,Fn(own),C2,CPost,PPost,PostReport,');
    end;

    [Test]
    procedure E13ParentColumnIndexOutOfBoundsWhenReadLate()
    begin
        CheckSaveError(13,
            'The SourceExpr for report control ''cArr'' is not valid. The following error occurred: Index out of bounds.');
    end;

    [Test]
    procedure E14ParentColumnDivisionByZeroWhenReadLate()
    begin
        CheckSaveError(14,
            'The SourceExpr for report control ''cDiv'' is not valid. The following error occurred: Attempted to divide by zero.');
    end;

    [Test]
    procedure E21ChildErrorComesBeforeParentColumnError()
    begin
        CheckSaveError(21, 'CHILD');
        Assert.AreEqual('P,CPre,C1,', PColTrace.Get(), 'trigger and column function order');
    end;

    [Test]
    procedure E22ParentColumnErrorIsRaisedAtTheChildRow()
    begin
        CheckSaveError(22,
            'The SourceExpr for report control ''cFn'' is not valid. The following error occurred: COLUMN');
        Assert.AreEqual('P,CPre,C1,Fn(own),', PColTrace.Get(), 'trigger and column function order');
    end;

    [Test]
    procedure E23ChildErrorSoColumnCommitNeverRuns()
    var
        Row: Record "PCol Trace Row";
    begin
        Row.DeleteAll();
        CheckSaveError(23, 'CHILD');
        Assert.AreEqual('P,CPre,C1,', PColTrace.Get(), 'trigger and column function order');
        Assert.AreEqual(0, Row.Count(), 'row the column function would have committed');
    end;

    [Test]
    procedure E24UsedSaveAsResultRaisesTheColumnErrorToo()
    var
        Output: Record "PCol Src" temporary;
        OutS: OutStream;
        Ok: Boolean;
    begin
        PColTrace.Start(22);
        Commit();
        ClearLastError();
        Output.B.CreateOutStream(OutS);
        Ok := Report.SaveAs(Report::"PCol Errors", '', ReportFormat::Xml, OutS);
        Assert.AreEqual(false, Ok, 'return value');
        Assert.AreEqual(
            'The SourceExpr for report control ''cFn'' is not valid. The following error occurred: COLUMN', GetLastErrorText(), 'error');
        Assert.AreEqual('P,CPre,C1,Fn(own),', PColTrace.Get(), 'trigger and column function order');
    end;

    local procedure CheckForm(Form: Integer; ExpectedData: Text)
    var
        Output: Record "PCol Src" temporary;
        Row: Record "PCol Row";
        Tree: Report "PCol Tree";
        RecRef: RecordRef;
        OutS: OutStream;
        Parameters: Text;
    begin
        SeedRows(2);
        Commit();
        PColLog.Reset();
        Tree.Setup(2, 0, 0, 0, 0, 0, false);
        Parameters := '<?xml version="1.0" standalone="yes"?><ReportParameters name="PCol Tree" id="94175"><DataItems><DataItem name="P">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Output.B.CreateOutStream(OutS);
        case Form of
            1:
                begin
                    RecRef.Open(Database::"PCol Row");
                    Tree.SaveAs('', ReportFormat::Xml, OutS, RecRef);
                end;
            2:
                begin
                    RecRef.Open(Database::"PCol Row");
                    RecRef.Field(1).SetRange(2);
                    Tree.SaveAs('', ReportFormat::Xml, OutS, RecRef);
                end;
            3:
                begin
                    RecRef.Open(Database::Integer);
                    RecRef.Field(1).SetRange(7);
                    Tree.SaveAs('', ReportFormat::Xml, OutS, RecRef);
                end;
            4:
                Tree.SaveAs(Parameters, ReportFormat::Xml, OutS);
            5:
                begin
                    RecRef.Open(Database::"PCol Row");
                    Tree.SaveAs(Parameters, ReportFormat::Xml, OutS, RecRef);
                end;
            6:
                begin
                    Row.SetRange(PK, 2);
                    Tree.SetTableView(Row);
                    Tree.SaveAs('', ReportFormat::Xml, OutS);
                end;
        end;
        Assert.AreEqual(ExpectedData, Dump(Output), 'data set');
    end;

    local procedure CheckErrorsReport(Mode: Integer; ExpectedData: Text; ExpectedTrace: Text)
    var
        Output: Record "PCol Src" temporary;
        OutS: OutStream;
    begin
        PColTrace.Start(Mode);
        Commit();
        Output.B.CreateOutStream(OutS);
        Report.SaveAs(Report::"PCol Errors", '', ReportFormat::Xml, OutS);
        Assert.AreEqual(ExpectedData, Dump(Output), 'data set');
        Assert.AreEqual(ExpectedTrace, PColTrace.Get(), 'trigger and column function order');
    end;

    local procedure CheckSaveError(Mode: Integer; Expected: Text)
    begin
        PColTrace.Start(Mode);
        Commit();
        asserterror SaveErrorsReport();
        Assert.AreEqual(Expected, GetLastErrorText(), 'error');
    end;

    local procedure SaveErrorsReport()
    var
        Output: Record "PCol Src" temporary;
        OutS: OutStream;
    begin
        Output.B.CreateOutStream(OutS);
        Report.SaveAs(Report::"PCol Errors", '', ReportFormat::Xml, OutS);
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
