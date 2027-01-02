// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/instream/instream-eos-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "Temp Blob" (System Application); reports 79251 "LT AM Word Rpt" and 79252 "LT AM Excel Rpt"
//   (AMReports.al)
// Area: InStream.EOS of the document Report.SaveAs writes, before anything is read, as Base Application table 9500 "Email Item"
//   (AddAttachment) asks it before it copies the stream. Outputs: Pdf, Word and Html of a Word layout, Excel of an Excel layout,
//   Xml of the dataset. Holders: the stream on the saved Blob (asked once, twice, a second stream), a CopyStream copy of it, a copy
//   of that copy, a stream handed to a procedure by value, and (Html) a Blob field of a temporary record.
// Only relations are asserted, never a byte count (the bytes of a rendered document are not stable).
// Values: observed on a local BC 28.5 with a standalone app of the same shapes. The corpus CI run of this file is the measurement.
// BC versions: 27.5, 28.5, 29.0

// local object: the case needs a Blob field of a temporary record
table 93520 "REP StreamEos Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 93520 "REP StreamEos Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Pdf_EosAtStartAndOfCopy()
    begin
        SaveAsAndAskEos(79251, ReportFormat::Pdf);
    end;

    [Test]
    procedure Word_EosAtStartAndOfCopy()
    begin
        SaveAsAndAskEos(79251, ReportFormat::Word);
    end;

    [Test]
    procedure Excel_EosAtStartAndOfCopy()
    begin
        SaveAsAndAskEos(79252, ReportFormat::Excel);
    end;

    [Test]
    procedure Html_EosAtStartAndOfCopy()
    begin
        SaveAsAndAskEos(79251, ReportFormat::Html);
    end;

    [Test]
    procedure Xml_EosAtStartAndOfCopy()
    begin
        SaveAsAndAskEos(79251, ReportFormat::Xml);
    end;

    [Test]
    procedure Html_EosOnATemporaryRecordBlob()
    var
        Observer: Codeunit "Probe Observer";
        TempRow: Record "REP StreamEos Row" temporary;
        OutS: OutStream;
        InS: InStream;
    begin
        TempRow.Data.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(79251, '', ReportFormat::Html, OutS)));
        TempRow.Data.CreateInStream(InS);
        Observer.Observe('eos', Format(InS.EOS()));
        Observer.Expect('saved', 'Yes');
        Observer.Expect('eos', 'No');
        Observer.Verify();
    end;

    local procedure SaveAsAndAskEos(ReportId: Integer; Fmt: ReportFormat)
    var
        Observer: Codeunit "Probe Observer";
        Saved: Codeunit "Temp Blob";
        Copy1: Codeunit "Temp Blob";
        Copy2: Codeunit "Temp Blob";
        SavedOut: OutStream;
        CopyOut: OutStream;
        InS: InStream;
        SecondInS: InStream;
        CopyInS: InStream;
    begin
        Saved.CreateOutStream(SavedOut);
        Observer.Observe('saved', Format(Report.SaveAs(ReportId, '', Fmt, SavedOut)));
        Saved.CreateInStream(InS);
        Observer.Observe('eos', Format(InS.EOS()));
        Observer.Observe('eos again', Format(InS.EOS()));
        Saved.CreateInStream(SecondInS);
        Observer.Observe('second stream eos', Format(SecondInS.EOS()));
        Copy1.CreateOutStream(CopyOut);
        Observer.Observe('copied', Format(CopyStream(CopyOut, InS)));
        Observer.Observe('copy HasValue', Format(Copy1.HasValue()));
        Observer.Observe('copy Length > 0', Format(Copy1.Length() > 0));
        Copy1.CreateInStream(CopyInS);
        Observer.Observe('copy eos', Format(CopyInS.EOS()));
        Observer.Observe('copy eos again', Format(CopyInS.EOS()));
        Copy2.CreateOutStream(CopyOut);
        CopyStream(CopyOut, CopyInS);
        Observer.Observe('copy of the copy Length > 0', Format(Copy2.Length() > 0));
        Observer.Observe('attach by value', Attach(SecondInS));

        Observer.Expect('saved', 'Yes');
        Observer.Expect('eos', 'No');
        Observer.Expect('eos again', 'No');
        Observer.Expect('second stream eos', 'No');
        Observer.Expect('copied', 'Yes');
        Observer.Expect('copy HasValue', 'Yes');
        Observer.Expect('copy Length > 0', 'Yes');
        Observer.Expect('copy eos', 'No');
        Observer.Expect('copy eos again', 'No');
        Observer.Expect('copy of the copy Length > 0', 'Yes');
        Observer.Expect('attach by value', 'Yes|Yes');
        Observer.Verify();
    end;

    local procedure Attach(AttachmentStream: InStream): Text
    var
        Holder: Codeunit "Temp Blob";
        HolderOut: OutStream;
    begin
        if AttachmentStream.EOS() then
            exit('eos');
        Holder.CreateOutStream(HolderOut);
        CopyStream(HolderOut, AttachmentStream);
        exit(Format(Holder.HasValue()) + '|' + Format(Holder.Length() > 0));
    end;
}
