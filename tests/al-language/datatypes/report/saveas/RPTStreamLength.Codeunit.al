// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/instream/instream-length-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "Temp Blob" (System Application); reports 79251 "LT AM Word Rpt" and 79252 "LT AM Excel Rpt"
//   (AMReports.al) and 79256 "LT AM Rdlc Text Rpt" (LTAMRdlcLog.Codeunit.al); own table 93517 and codeunit 93518
// Area: InStream.Length of the document Report.SaveAs writes, as Base Application table 1173 "Document Attachment" (ImportFromStream)
//   asks it before it imports the stream into a Media field. Outputs: Pdf of an RDLC layout, Pdf, Word and Html of a Word layout, Excel
//   of an Excel layout. Holders of the Blob: "Temp Blob", a Blob field of a temporary record and of a committed database record. The
//   stream asked directly, after a ReadText, inside another codeunit (by value and by var) and before Media.ImportStream.
// Only relations are asserted, never a byte count (the bytes of a rendered document are not stable).
//   A length against 0 and two lengths against each other are asserted in separate tests.
// Leans on: a saved document with output for each layout and format (LTAMReportOutputTests.Codeunit.al: WordLayout_SaveAsPdf,
//   WordLayout_SaveAsWord, WordLayout_SaveAsHtml, ExcelLayout_SaveAsExcel; LTAMRdlcLog.Codeunit.al: TextRdlc_SaveAsPdf); InStream.Length
//   is the whole length of the stream after a partial read (datatypes/jsonobject/data-type/ProbeJsonAndInStreamBytes.al, 'positionAfter').
// The RDLC Pdf cell is left out on BC 29, like TextRdlc_SaveAsPdf.
// Values: not observed on a local BC. The corpus CI run of this file is the measurement.
// BC versions: 27.5, 28.5, 29.0

// local object: the test commits, and the row needs a Blob field and a Media field
table 93517 "REP StreamLen Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
        field(3; Doc; Media) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: the stream is handed to a procedure of another codeunit
codeunit 93518 "REP StreamLen Receiver"
{
    procedure ByValue(InS: InStream): Text
    begin
        exit(Facts(InS));
    end;

    procedure ByVar(var InS: InStream): Text
    begin
        exit(Facts(InS));
    end;

    procedure SameByValue(InS: InStream; BlobLength: Integer): Boolean
    begin
        exit(InS.Length() = BlobLength);
    end;

    procedure SameByVar(var InS: InStream; BlobLength: Integer): Boolean
    begin
        exit(InS.Length() = BlobLength);
    end;

    local procedure Facts(var InS: InStream): Text
    begin
        exit(Format(InS.Length() = 0) + '|' + Format(InS.Length() > 0) + '|' + Format(InS.Length() <> 0));
    end;
}

codeunit 93519 "REP StreamLen Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        Row: Record "REP StreamLen Row";
    begin
        Row.DeleteAll();
        Commit();
    end;

    local procedure SaveToTempBlob(ReportId: Integer; Fmt: ReportFormat; var TempBlob: Codeunit "Temp Blob"): Boolean
    var
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        exit(Report.SaveAs(ReportId, '', Fmt, OutS));
    end;

    local procedure ObserveLength(var Observer: Codeunit "Probe Observer"; Prefix: Text; var InS: InStream)
    begin
        Observer.Observe(Prefix + 'Length = 0', Format(InS.Length() = 0));
        Observer.Observe(Prefix + 'Length > 0', Format(InS.Length() > 0));
        Observer.Observe(Prefix + 'Length <> 0', Format(InS.Length() <> 0));
    end;

    local procedure ExpectLength(var Observer: Codeunit "Probe Observer"; Prefix: Text)
    begin
        Observer.Expect(Prefix + 'Length = 0', 'No');
        Observer.Expect(Prefix + 'Length > 0', 'Yes');
        Observer.Expect(Prefix + 'Length <> 0', 'Yes');
    end;

    local procedure SaveAsAndAskLength(ReportId: Integer; Fmt: ReportFormat)
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        Observer.Observe('saved', Format(SaveToTempBlob(ReportId, Fmt, TempBlob)));
        TempBlob.CreateInStream(InS);
        ObserveLength(Observer, '', InS);
        Observer.Expect('saved', 'Yes');
        ExpectLength(Observer, '');
        Observer.Verify();
    end;

    local procedure ReadPdfHeadAndAskLength(ReportId: Integer)
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Head: Text;
    begin
        Observer.Observe('saved', Format(SaveToTempBlob(ReportId, ReportFormat::Pdf, TempBlob)));
        TempBlob.CreateInStream(InS, TextEncoding::Windows);
        InS.ReadText(Head, 5);
        Observer.Observe('head', Head);
        ObserveLength(Observer, 'after ReadText: ', InS);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('head', '%PDF-');
        ExpectLength(Observer, 'after ReadText: ');
        Observer.Verify();
    end;

#if not BC29PLUS
    [Test]
    procedure RdlcPdf_InStreamLength()
    begin
        Initialize();
        SaveAsAndAskLength(Report::"LT AM Rdlc Text Rpt", ReportFormat::Pdf);
    end;
#endif

    [Test]
    procedure WordLayoutPdf_InStreamLength()
    begin
        Initialize();
        SaveAsAndAskLength(Report::"LT AM Word Rpt", ReportFormat::Pdf);
    end;

    [Test]
    procedure Word_InStreamLength()
    begin
        Initialize();
        SaveAsAndAskLength(Report::"LT AM Word Rpt", ReportFormat::Word);
    end;

    [Test]
    procedure Excel_InStreamLength()
    begin
        Initialize();
        SaveAsAndAskLength(Report::"LT AM Excel Rpt", ReportFormat::Excel);
    end;

    [Test]
    procedure Html_InStreamLength()
    begin
        Initialize();
        SaveAsAndAskLength(Report::"LT AM Word Rpt", ReportFormat::Html);
    end;

#if not BC29PLUS
    [Test]
    procedure RdlcPdf_InStreamLength_AfterReadText()
    begin
        Initialize();
        ReadPdfHeadAndAskLength(Report::"LT AM Rdlc Text Rpt");
    end;
#endif

    [Test]
    procedure WordLayoutPdf_InStreamLength_AfterReadText()
    begin
        Initialize();
        ReadPdfHeadAndAskLength(Report::"LT AM Word Rpt");
    end;

    [Test]
    procedure TemporaryRecordBlob_InStreamLength()
    var
        Observer: Codeunit "Probe Observer";
        TempRow: Record "REP StreamLen Row" temporary;
        InS: InStream;
        OutS: OutStream;
    begin
        Initialize();
        TempRow.Id := 1;
        TempRow.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        TempRow.Data.CreateInStream(InS);
        ObserveLength(Observer, 'before Insert: ', InS);
        TempRow.Insert();
        TempRow.Get(1);
        TempRow.CalcFields(Data);
        TempRow.Data.CreateInStream(InS);
        ObserveLength(Observer, 'after Get: ', InS);
        Observer.Expect('saved', 'Yes');
        ExpectLength(Observer, 'before Insert: ');
        ExpectLength(Observer, 'after Get: ');
        Observer.Verify();
    end;

    [Test]
    procedure DatabaseRecordBlob_InStreamLength()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REP StreamLen Row";
        InS: InStream;
        OutS: OutStream;
    begin
        Initialize();
        Row.Id := 1;
        Row.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        Row.Insert();
        Commit();
        Clear(Row);
        Row.Get(1);
        Row.CalcFields(Data);
        Row.Data.CreateInStream(InS);
        ObserveLength(Observer, '', InS);
        Observer.Expect('saved', 'Yes');
        ExpectLength(Observer, '');
        Observer.Verify();
    end;

    [Test]
    procedure HandedToOtherCodeunit_InStreamLength()
    var
        Observer: Codeunit "Probe Observer";
        Receiver: Codeunit "REP StreamLen Receiver";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        Initialize();
        Observer.Observe('saved', Format(SaveToTempBlob(Report::"LT AM Word Rpt", ReportFormat::Pdf, TempBlob)));
        TempBlob.CreateInStream(InS);
        Observer.Observe('by value (=0|>0|<>0)', Receiver.ByValue(InS));
        Observer.Observe('by var (=0|>0|<>0)', Receiver.ByVar(InS));
        ObserveLength(Observer, 'back in the caller: ', InS);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('by value (=0|>0|<>0)', 'No|Yes|Yes');
        Observer.Expect('by var (=0|>0|<>0)', 'No|Yes|Yes');
        ExpectLength(Observer, 'back in the caller: ');
        Observer.Verify();
    end;

    // The shape of "Document Attachment".ImportFromStream: the length is checked, then the same stream is imported.
    [Test]
    procedure LengthThenMediaImportStream()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REP StreamLen Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        Initialize();
        Observer.Observe('saved', Format(SaveToTempBlob(Report::"LT AM Word Rpt", ReportFormat::Pdf, TempBlob)));
        TempBlob.CreateInStream(InS);
        Observer.Observe('Length = 0', Format(InS.Length() = 0));
        Row.Id := 1;
        Row.Insert();
        Row.Doc.ImportStream(InS, '');
        Observer.Observe('HasValue', Format(Row.Doc.HasValue()));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('Length = 0', 'No');
        Observer.Expect('HasValue', 'Yes');
        Observer.Verify();
    end;

    // Two lengths of one document compared, in tests of their own: the tests above compare a length with 0 only.
    [Test]
    procedure LengthEqualsBlobLength_EveryFormat()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
#if not BC29PLUS
        ObserveSameLength(Observer, 'RDLC Pdf', Report::"LT AM Rdlc Text Rpt", ReportFormat::Pdf);
#endif
        ObserveSameLength(Observer, 'Word layout Pdf', Report::"LT AM Word Rpt", ReportFormat::Pdf);
        ObserveSameLength(Observer, 'Word', Report::"LT AM Word Rpt", ReportFormat::Word);
        ObserveSameLength(Observer, 'Excel', Report::"LT AM Excel Rpt", ReportFormat::Excel);
        ObserveSameLength(Observer, 'Html', Report::"LT AM Word Rpt", ReportFormat::Html);
#if not BC29PLUS
        Observer.Expect('RDLC Pdf', 'Yes|Yes');
#endif
        Observer.Expect('Word layout Pdf', 'Yes|Yes');
        Observer.Expect('Word', 'Yes|Yes');
        Observer.Expect('Excel', 'Yes|Yes');
        Observer.Expect('Html', 'Yes|Yes');
        Observer.Verify();
    end;

    // saved, and InStream.Length = the Blob's length
    local procedure ObserveSameLength(var Observer: Codeunit "Probe Observer"; What: Text; ReportId: Integer; Fmt: ReportFormat)
    var
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Saved: Boolean;
    begin
        Saved := SaveToTempBlob(ReportId, Fmt, TempBlob);
        TempBlob.CreateInStream(InS);
        Observer.Observe(What, Format(Saved) + '|' + Format(InS.Length() = TempBlob.Length()));
    end;

    [Test]
    procedure LengthEqualsBlobLength_AfterReadText()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Head: Text;
        LengthBefore: Integer;
    begin
        Initialize();
        Observer.Observe('saved', Format(SaveToTempBlob(Report::"LT AM Word Rpt", ReportFormat::Pdf, TempBlob)));
        TempBlob.CreateInStream(InS, TextEncoding::Windows);
        LengthBefore := InS.Length();
        InS.ReadText(Head, 5);
        Observer.Observe('Length unchanged', Format(InS.Length() = LengthBefore));
        Observer.Observe('Length = Blob length', Format(InS.Length() = TempBlob.Length()));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('Length unchanged', 'Yes');
        Observer.Expect('Length = Blob length', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure LengthEqualsBlobLength_TemporaryRecordBlob()
    var
        Observer: Codeunit "Probe Observer";
        TempRow: Record "REP StreamLen Row" temporary;
        InS: InStream;
        OutS: OutStream;
    begin
        Initialize();
        TempRow.Id := 1;
        TempRow.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        TempRow.Data.CreateInStream(InS);
        Observer.Observe('before Insert', Format(InS.Length() = TempRow.Data.Length()));
        TempRow.Insert();
        TempRow.Get(1);
        TempRow.CalcFields(Data);
        TempRow.Data.CreateInStream(InS);
        Observer.Observe('after Get', Format(InS.Length() = TempRow.Data.Length()));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('before Insert', 'Yes');
        Observer.Expect('after Get', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure LengthEqualsBlobLength_DatabaseRecordBlob()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REP StreamLen Row";
        InS: InStream;
        OutS: OutStream;
    begin
        Initialize();
        Row.Id := 1;
        Row.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        Row.Insert();
        Commit();
        Clear(Row);
        Row.Get(1);
        Row.CalcFields(Data);
        Row.Data.CreateInStream(InS);
        Observer.Observe('Length = Blob length', Format(InS.Length() = Row.Data.Length()));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('Length = Blob length', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure LengthEqualsBlobLength_OtherCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        Receiver: Codeunit "REP StreamLen Receiver";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        Initialize();
        Observer.Observe('saved', Format(SaveToTempBlob(Report::"LT AM Word Rpt", ReportFormat::Pdf, TempBlob)));
        TempBlob.CreateInStream(InS);
        Observer.Observe('by value', Format(Receiver.SameByValue(InS, TempBlob.Length())));
        Observer.Observe('by var', Format(Receiver.SameByVar(InS, TempBlob.Length())));
        Observer.Observe('back in the caller', Format(InS.Length() = TempBlob.Length()));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('by value', 'Yes');
        Observer.Expect('by var', 'Yes');
        Observer.Expect('back in the caller', 'Yes');
        Observer.Verify();
    end;
}
