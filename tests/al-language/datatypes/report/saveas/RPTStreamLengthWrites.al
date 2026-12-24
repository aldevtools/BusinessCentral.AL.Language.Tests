// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/instream/instream-length-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-importstream-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "Temp Blob" (System Application); report 79251 "LT AM Word Rpt" (AMReports.al); own table 51516,
//   test codeunit 51517
// Area: a stream on the document Report.SaveAs writes into a Blob (Pdf of a Word layout), beyond RPTStreamLength.Codeunit.al:
//   1. InStream.Length of a stream made on the saved Blob, then three characters written to the same Blob: through a new OutStream and
//      through the OutStream the save used, on a Temp Blob, a temporary record and a committed record, with and without CalcFields after it;
//   2. Media.ImportStream of a stream on the saved report, then on the same stream: Position, EOS, Length, CopyStream into another Blob and
//      a second ImportStream;
//   3. Media.ExportStream into the Blob the save wrote (the same document and other content), then CreateInStream and Length.
// No byte count of a rendered document is asserted. A length reads as its relation to the Blob's length right after the save: zero, saved,
//   saved+3 (the three written characters), saved*2, written (3), other. 'head' is the first three characters of a new stream on the Blob.
// Leans on: RPTStreamLength.Codeunit.al (a saved Blob has a length, the stream's equals it; Media.ImportStream takes the stream);
//   streams/blob-tempblob/InStreamBeforeBlobWrite.al (a reader made before a write sees it; a new OutStream overwrites from the start and
//   does not truncate; an OutStream made earlier appends at its position).
// Measured by corpus CI, the same on BC 27.5, 28.5 and 29.0 (every test, and of the eleven that differed from the guess as of commit
//   204b0fc14 the first differing reading):
//   - through the OutStream the save used, a write (WriteText, or Media.ExportStream) leaves the length of the stream made before it at saved;
//   - after Media.ImportStream of the stream, CopyStream of the same stream copies the whole document, and a second ImportStream gives a value.
// Not measured, derived from the readings above:
//   - in the five *ThroughTheSavesOutStream tests without CalcFields, 'blob' and 'head' after 'stream';
//   - in *_ImportStream_ThenCopyStream, 'copy HasValue' (as the control *_CopyStream_WithoutImport measured it);
//   - both *_ImportStream_ThenState tests whole: 'before' and 'after' the import (their expectations were in the wrong order).
// BC versions: 27.5, 28.5, 29.0

// local object: the tests commit, and the row needs a Blob field and a Media field
table 51516 "REP StreamWrite Row"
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

codeunit 51517 "REP StreamWrite Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        Row: Record "REP StreamWrite Row";
    begin
        Row.DeleteAll();
        Commit();
    end;

    local procedure Relation(Value: Integer; Saved: Integer): Text
    begin
        case Value of
            0:
                exit('zero');
            Saved:
                exit('saved');
            Saved + 3:
                exit('saved+3');
            Saved * 2:
                exit('saved*2');
            3:
                exit('written');
        end;
        exit('other');
    end;

    local procedure PositionOf(var InS: InStream): Text
    begin
        if InS.Position() = 1 then
            exit('start');
        if InS.Position() = InS.Length() + 1 then
            exit('end');
        exit('other');
    end;

    // control: no write after the stream is made
    [Test]
    procedure TempBlob_NoWrite()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "Temp Blob";
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Length();
        Holder.CreateInStream(InS, TextEncoding::Windows);
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Length(), SavedLength));
        Holder.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', '%PD');
        Observer.Verify();
    end;

    [Test]
    procedure TempBlob_WriteThroughNewOutStream()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "Temp Blob";
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Later: OutStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Length();
        Holder.CreateInStream(InS, TextEncoding::Windows);
        Holder.CreateOutStream(Later);
        Later.WriteText('abc');
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Length(), SavedLength));
        Holder.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', 'abc');
        Observer.Verify();
    end;

    [Test]
    procedure TempBlob_WriteThroughTheSavesOutStream()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "Temp Blob";
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Length();
        Holder.CreateInStream(InS, TextEncoding::Windows);
        OutS.WriteText('abc');
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Length(), SavedLength));
        Holder.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', '%PD');
        Observer.Verify();
    end;

    // control: no write after the stream is made
    [Test]
    procedure TemporaryRecord_NoWrite()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "REP StreamWrite Row" temporary;
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Data.Length();
        Holder.Insert();
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Data.Length(), SavedLength));
        Holder.Data.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', '%PD');
        Observer.Verify();
    end;

    [Test]
    procedure TemporaryRecord_WriteThroughNewOutStream()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "REP StreamWrite Row" temporary;
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Later: OutStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Data.Length();
        Holder.Insert();
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        Holder.Data.CreateOutStream(Later);
        Later.WriteText('abc');
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Data.Length(), SavedLength));
        Holder.Data.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', 'abc');
        Observer.Verify();
    end;

    [Test]
    procedure TemporaryRecord_WriteThroughNewOutStream_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "REP StreamWrite Row" temporary;
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Later: OutStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Data.Length();
        Holder.Insert();
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        Holder.Data.CreateOutStream(Later);
        Later.WriteText('abc');
        Holder.CalcFields(Data);
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Data.Length(), SavedLength));
        Holder.Data.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', '%PD');
        Observer.Verify();
    end;

    [Test]
    procedure TemporaryRecord_WriteThroughTheSavesOutStream()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "REP StreamWrite Row" temporary;
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Data.Length();
        Holder.Insert();
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        OutS.WriteText('abc');
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Data.Length(), SavedLength));
        Holder.Data.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', '%PD');
        Observer.Verify();
    end;

    [Test]
    procedure TemporaryRecord_WriteThroughTheSavesOutStream_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "REP StreamWrite Row" temporary;
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Data.Length();
        Holder.Insert();
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        OutS.WriteText('abc');
        Holder.CalcFields(Data);
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Data.Length(), SavedLength));
        Holder.Data.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', '%PD');
        Observer.Verify();
    end;

    // control: no write after the stream is made
    [Test]
    procedure StoredRecord_NoWrite()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "REP StreamWrite Row";
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Data.Length();
        Holder.Insert();
        Commit();
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Data.Length(), SavedLength));
        Holder.Data.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', '%PD');
        Observer.Verify();
    end;

    [Test]
    procedure StoredRecord_WriteThroughNewOutStream()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "REP StreamWrite Row";
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Later: OutStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Data.Length();
        Holder.Insert();
        Commit();
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        Holder.Data.CreateOutStream(Later);
        Later.WriteText('abc');
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Data.Length(), SavedLength));
        Holder.Data.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', 'abc');
        Observer.Verify();
    end;

    [Test]
    procedure StoredRecord_WriteThroughNewOutStream_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "REP StreamWrite Row";
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Later: OutStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Data.Length();
        Holder.Insert();
        Commit();
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        Holder.Data.CreateOutStream(Later);
        Later.WriteText('abc');
        Holder.CalcFields(Data);
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Data.Length(), SavedLength));
        Holder.Data.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', '%PD');
        Observer.Verify();
    end;

    [Test]
    procedure StoredRecord_WriteThroughTheSavesOutStream()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "REP StreamWrite Row";
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Data.Length();
        Holder.Insert();
        Commit();
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        OutS.WriteText('abc');
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Data.Length(), SavedLength));
        Holder.Data.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', '%PD');
        Observer.Verify();
    end;

    [Test]
    procedure StoredRecord_WriteThroughTheSavesOutStream_CalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "REP StreamWrite Row";
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Data.Length();
        Holder.Insert();
        Commit();
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        OutS.WriteText('abc');
        Holder.CalcFields(Data);
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Data.Length(), SavedLength));
        Holder.Data.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', '%PD');
        Observer.Verify();
    end;

    [Test]
    procedure TempBlob_ImportStream_ThenState()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "Temp Blob";
        Row: Record "REP StreamWrite Row";
        InS: InStream;
        OutS: OutStream;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Length();
        Holder.CreateInStream(InS, TextEncoding::Windows);
        Observer.Observe('before', 'position=' + PositionOf(InS) + ' eos=' + Format(InS.EOS()) + ' length=' + Relation(InS.Length(), SavedLength));
        Row.Id := 10;
        Row.Insert();
        Row.Doc.ImportStream(InS, '');
        Observer.Observe('first HasValue', Format(Row.Doc.HasValue()));
        Observer.Observe('after', 'position=' + PositionOf(InS) + ' eos=' + Format(InS.EOS()) + ' length=' + Relation(InS.Length(), SavedLength));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('before', 'position=start eos=No length=saved');
        Observer.Expect('first HasValue', 'Yes');
        Observer.Expect('after', 'position=start eos=No length=saved');
        Observer.Verify();
    end;

    [Test]
    procedure TempBlob_ImportStream_ThenCopyStream()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "Temp Blob";
        Row: Record "REP StreamWrite Row";
        Copy: Record "REP StreamWrite Row" temporary;
        CopyOut: OutStream;
        InS: InStream;
        OutS: OutStream;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Length();
        Holder.CreateInStream(InS, TextEncoding::Windows);
        Row.Id := 10;
        Row.Insert();
        Row.Doc.ImportStream(InS, '');
        Observer.Observe('first HasValue', Format(Row.Doc.HasValue()));
        Copy.Data.CreateOutStream(CopyOut);
        Observer.Observe('copied', Format(CopyStream(CopyOut, InS)));
        Observer.Observe('copy', Relation(Copy.Data.Length(), SavedLength));
        Observer.Observe('copy HasValue', Format(Copy.Data.HasValue()));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('first HasValue', 'Yes');
        Observer.Expect('copied', 'Yes');
        Observer.Expect('copy', 'saved');
        Observer.Expect('copy HasValue', 'Yes');
        Observer.Verify();
    end;

    // control: the same copy from a stream nothing consumed
    [Test]
    procedure TempBlob_CopyStream_WithoutImport()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "Temp Blob";
        Row: Record "REP StreamWrite Row";
        Copy: Record "REP StreamWrite Row" temporary;
        CopyOut: OutStream;
        InS: InStream;
        OutS: OutStream;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Length();
        Holder.CreateInStream(InS, TextEncoding::Windows);
        Copy.Data.CreateOutStream(CopyOut);
        Observer.Observe('copied', Format(CopyStream(CopyOut, InS)));
        Observer.Observe('copy', Relation(Copy.Data.Length(), SavedLength));
        Observer.Observe('copy HasValue', Format(Copy.Data.HasValue()));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('copied', 'Yes');
        Observer.Expect('copy', 'saved');
        Observer.Expect('copy HasValue', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TempBlob_ImportStream_Twice()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "Temp Blob";
        Row: Record "REP StreamWrite Row";
        Second: Record "REP StreamWrite Row";
        InS: InStream;
        OutS: OutStream;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Length();
        Holder.CreateInStream(InS, TextEncoding::Windows);
        Row.Id := 10;
        Row.Insert();
        Row.Doc.ImportStream(InS, '');
        Observer.Observe('first HasValue', Format(Row.Doc.HasValue()));
        Second.Id := 11;
        Second.Insert();
        Second.Doc.ImportStream(InS, '');
        Observer.Observe('second HasValue', Format(Second.Doc.HasValue()));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('first HasValue', 'Yes');
        Observer.Expect('second HasValue', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TemporaryRecord_ImportStream_ThenState()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "REP StreamWrite Row" temporary;
        Row: Record "REP StreamWrite Row";
        InS: InStream;
        OutS: OutStream;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Data.Length();
        Holder.Insert();
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        Observer.Observe('before', 'position=' + PositionOf(InS) + ' eos=' + Format(InS.EOS()) + ' length=' + Relation(InS.Length(), SavedLength));
        Row.Id := 10;
        Row.Insert();
        Row.Doc.ImportStream(InS, '');
        Observer.Observe('first HasValue', Format(Row.Doc.HasValue()));
        Observer.Observe('after', 'position=' + PositionOf(InS) + ' eos=' + Format(InS.EOS()) + ' length=' + Relation(InS.Length(), SavedLength));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('before', 'position=start eos=No length=saved');
        Observer.Expect('first HasValue', 'Yes');
        Observer.Expect('after', 'position=start eos=No length=saved');
        Observer.Verify();
    end;

    [Test]
    procedure TemporaryRecord_ImportStream_ThenCopyStream()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "REP StreamWrite Row" temporary;
        Row: Record "REP StreamWrite Row";
        Copy: Record "REP StreamWrite Row" temporary;
        CopyOut: OutStream;
        InS: InStream;
        OutS: OutStream;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Data.Length();
        Holder.Insert();
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        Row.Id := 10;
        Row.Insert();
        Row.Doc.ImportStream(InS, '');
        Observer.Observe('first HasValue', Format(Row.Doc.HasValue()));
        Copy.Data.CreateOutStream(CopyOut);
        Observer.Observe('copied', Format(CopyStream(CopyOut, InS)));
        Observer.Observe('copy', Relation(Copy.Data.Length(), SavedLength));
        Observer.Observe('copy HasValue', Format(Copy.Data.HasValue()));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('first HasValue', 'Yes');
        Observer.Expect('copied', 'Yes');
        Observer.Expect('copy', 'saved');
        Observer.Expect('copy HasValue', 'Yes');
        Observer.Verify();
    end;

    // control: the same copy from a stream nothing consumed
    [Test]
    procedure TemporaryRecord_CopyStream_WithoutImport()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "REP StreamWrite Row" temporary;
        Row: Record "REP StreamWrite Row";
        Copy: Record "REP StreamWrite Row" temporary;
        CopyOut: OutStream;
        InS: InStream;
        OutS: OutStream;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Data.Length();
        Holder.Insert();
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        Copy.Data.CreateOutStream(CopyOut);
        Observer.Observe('copied', Format(CopyStream(CopyOut, InS)));
        Observer.Observe('copy', Relation(Copy.Data.Length(), SavedLength));
        Observer.Observe('copy HasValue', Format(Copy.Data.HasValue()));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('copied', 'Yes');
        Observer.Expect('copy', 'saved');
        Observer.Expect('copy HasValue', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TemporaryRecord_ImportStream_Twice()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "REP StreamWrite Row" temporary;
        Row: Record "REP StreamWrite Row";
        Second: Record "REP StreamWrite Row";
        InS: InStream;
        OutS: OutStream;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Data.Length();
        Holder.Insert();
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        Row.Id := 10;
        Row.Insert();
        Row.Doc.ImportStream(InS, '');
        Observer.Observe('first HasValue', Format(Row.Doc.HasValue()));
        Second.Id := 11;
        Second.Insert();
        Second.Doc.ImportStream(InS, '');
        Observer.Observe('second HasValue', Format(Second.Doc.HasValue()));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('first HasValue', 'Yes');
        Observer.Expect('second HasValue', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TempBlob_ExportStream_SameDocument_ThroughNewOutStream()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "Temp Blob";
        Row: Record "REP StreamWrite Row";
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Later: OutStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Length();
        Row.Id := 10;
        Row.Insert();
        Holder.CreateInStream(InS, TextEncoding::Windows);
        Row.Doc.ImportStream(InS, '');
        Observer.Observe('media HasValue', Format(Row.Doc.HasValue()));
        Holder.CreateOutStream(Later);
        Row.Doc.ExportStream(Later);
        Holder.CreateInStream(InS, TextEncoding::Windows);
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Length(), SavedLength));
        Holder.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('media HasValue', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', '%PD');
        Observer.Verify();
    end;

    [Test]
    procedure TempBlob_ExportStream_SameDocument_ThroughTheSavesOutStream()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "Temp Blob";
        Row: Record "REP StreamWrite Row";
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Length();
        Row.Id := 10;
        Row.Insert();
        Holder.CreateInStream(InS, TextEncoding::Windows);
        Row.Doc.ImportStream(InS, '');
        Observer.Observe('media HasValue', Format(Row.Doc.HasValue()));
        Row.Doc.ExportStream(OutS);
        Holder.CreateInStream(InS, TextEncoding::Windows);
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Length(), SavedLength));
        Holder.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('media HasValue', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', '%PD');
        Observer.Verify();
    end;

    [Test]
    procedure TempBlob_ExportStream_OtherContent_ThroughNewOutStream()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "Temp Blob";
        Row: Record "REP StreamWrite Row";
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Later: OutStream;
        AbcBlob: Codeunit "Temp Blob";
        TextOut: OutStream;
        TextIn: InStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Length();
        Row.Id := 10;
        Row.Insert();
        AbcBlob.CreateOutStream(TextOut);
        TextOut.WriteText('abc');
        AbcBlob.CreateInStream(TextIn);
        Row.Doc.ImportStream(TextIn, '');
        Observer.Observe('media HasValue', Format(Row.Doc.HasValue()));
        Holder.CreateOutStream(Later);
        Row.Doc.ExportStream(Later);
        Holder.CreateInStream(InS, TextEncoding::Windows);
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Length(), SavedLength));
        Holder.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('media HasValue', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', 'abc');
        Observer.Verify();
    end;

    [Test]
    procedure TempBlob_ExportStream_OtherContent_ThroughTheSavesOutStream()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "Temp Blob";
        Row: Record "REP StreamWrite Row";
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        AbcBlob: Codeunit "Temp Blob";
        TextOut: OutStream;
        TextIn: InStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Length();
        Row.Id := 10;
        Row.Insert();
        AbcBlob.CreateOutStream(TextOut);
        TextOut.WriteText('abc');
        AbcBlob.CreateInStream(TextIn);
        Row.Doc.ImportStream(TextIn, '');
        Observer.Observe('media HasValue', Format(Row.Doc.HasValue()));
        Row.Doc.ExportStream(OutS);
        Holder.CreateInStream(InS, TextEncoding::Windows);
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Length(), SavedLength));
        Holder.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('media HasValue', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', '%PD');
        Observer.Verify();
    end;

    [Test]
    procedure TemporaryRecord_ExportStream_SameDocument_ThroughNewOutStream()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "REP StreamWrite Row" temporary;
        Row: Record "REP StreamWrite Row";
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Later: OutStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Data.Length();
        Holder.Insert();
        Row.Id := 10;
        Row.Insert();
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        Row.Doc.ImportStream(InS, '');
        Observer.Observe('media HasValue', Format(Row.Doc.HasValue()));
        Holder.Data.CreateOutStream(Later);
        Row.Doc.ExportStream(Later);
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Data.Length(), SavedLength));
        Holder.Data.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('media HasValue', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', '%PD');
        Observer.Verify();
    end;

    [Test]
    procedure TemporaryRecord_ExportStream_OtherContent_ThroughNewOutStream()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Record "REP StreamWrite Row" temporary;
        Row: Record "REP StreamWrite Row";
        InS: InStream;
        Fresh: InStream;
        OutS: OutStream;
        Later: OutStream;
        AbcBlob: Codeunit "Temp Blob";
        TextOut: OutStream;
        TextIn: InStream;
        Head: Text;
        SavedLength: Integer;
    begin
        Initialize();
        Holder.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT AM Word Rpt", '', ReportFormat::Pdf, OutS)));
        SavedLength := Holder.Data.Length();
        Holder.Insert();
        Row.Id := 10;
        Row.Insert();
        AbcBlob.CreateOutStream(TextOut);
        TextOut.WriteText('abc');
        AbcBlob.CreateInStream(TextIn);
        Row.Doc.ImportStream(TextIn, '');
        Observer.Observe('media HasValue', Format(Row.Doc.HasValue()));
        Holder.Data.CreateOutStream(Later);
        Row.Doc.ExportStream(Later);
        Holder.Data.CreateInStream(InS, TextEncoding::Windows);
        Observer.Observe('stream Length > 0', Format(InS.Length() > 0));
        Observer.Observe('stream', Relation(InS.Length(), SavedLength));
        Observer.Observe('blob', Relation(Holder.Data.Length(), SavedLength));
        Holder.Data.CreateInStream(Fresh, TextEncoding::Windows);
        Fresh.ReadText(Head, 3);
        Observer.Observe('head', Head);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('media HasValue', 'Yes');
        Observer.Expect('stream Length > 0', 'Yes');
        Observer.Expect('stream', 'saved');
        Observer.Expect('blob', 'saved');
        Observer.Expect('head', 'abc');
        Observer.Verify();
    end;
}
