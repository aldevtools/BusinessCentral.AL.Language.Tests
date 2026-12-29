// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/outstream/outstream-write-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), LT P89 Rec (74625), LT P89 Helper (74627), LT RptMrg Report (70883), LT V Report A (69860)
// Probe (aldevtools/BusinessCentral.AL.Runner#11695): OutStream.Write(Text, Length), Write, WriteText and BigText.Write on the two streams a report hands to a
//   subscriber: DocumentStream of ReportManagement.OnCustomDocumentMergerEx (Report.SaveAs of a custom layout as Pdf) and TargetStream of
//   "Reporting Triggers".OnDocumentReady (Report.SaveAs as Xml). A result reads '<return value>/<number of bytes>:<bytes>' of what SaveAs wrote.
// Not measured: JsonObject.WriteTo and XmlDocument.WriteTo to these streams. After the first of them SaveAs ends with "Unexpected CLR exception
//   thrown", which no test can catch.
// Measured locally on 28.5.54976.60507; 27.5 and 29.0 by CI.
// BC versions: 27, 28, 29

codeunit 74323 "LT P89 Stream Events"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Checks: Codeunit "Probe Observer";
        Bytes: Codeunit "LT P89 Helper";
        Writer: Codeunit "LT P89 Event Writer";

    [Test]
    procedure OutStream_WriteTextLength_MergerStream_CutsAtLength()
    // CLAIM: the DocumentStream of OnCustomDocumentMergerEx is a stream of the default encoding: Write(Text, Length) writes the first Length characters and a zero byte.
    begin
        Initialize();
        Merged('length 0');
        Merged('length 2');
        Merged('length 5');
        Merged('length 9');
        Merged('length -1');
        Checks.Expect('length_0', 'Yes 1/1:00');
        Checks.Expect('length_2', 'Yes 3/3:616200');
        Checks.Expect('length_5', 'Yes 6/6:616263646500');
        Checks.Expect('length_9', 'Yes 6/6:616263646500');
        Checks.Expect('length_-1', 'Yes 6/6:616263646500');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_MergerStream_NonAscii_DefaultEncoding()
    // CLAIM: the DocumentStream of OnCustomDocumentMergerEx takes characters outside ASCII in the default encoding, not in UTF-8 (Write with and without a Length, WriteText, a Char, BigText.Write).
    begin
        Initialize();
        Merged('latin 2');
        Merged('latin 9');
        Merged('pair 2');
        Merged('pair 3');
        Merged('write');
        Merged('writetext');
        Merged('char');
        Merged('bigtext');
        Checks.Expect('latin_2', 'Yes 3/3:618200');
        Checks.Expect('latin_9', 'Yes 5/5:6182816200');
        Checks.Expect('pair_2', 'Yes 3/3:613F00');
        Checks.Expect('pair_3', 'Yes 4/4:613F3F00');
        Checks.Expect('write', 'Yes 5/5:61823FB100');
        Checks.Expect('writetext', 'Yes 4/4:61823FB1');
        Checks.Expect('char', 'Yes 1/1:82');
        Checks.Expect('bigtext', 'Yes 0/4:61823FB1');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_DocumentReadyStream_CutsAtLength()
    // CLAIM: the TargetStream of OnDocumentReady is a stream of the default encoding: Write(Text, Length) writes the first Length characters and a zero byte.
    begin
        Initialize();
        Ready('length 0');
        Ready('length 2');
        Ready('length 5');
        Ready('length 9');
        Ready('length -1');
        Checks.Expect('length_0', 'Yes 1/1:00');
        Checks.Expect('length_2', 'Yes 3/3:616200');
        Checks.Expect('length_5', 'Yes 6/6:616263646500');
        Checks.Expect('length_9', 'Yes 6/6:616263646500');
        Checks.Expect('length_-1', 'Yes 6/6:616263646500');
        Checks.Verify();
    end;

    [Test]
    procedure OutStream_WriteTextLength_DocumentReadyStream_NonAscii_DefaultEncoding()
    // CLAIM: the TargetStream of OnDocumentReady takes characters outside ASCII in the default encoding, not in UTF-8 (Write with and without a Length, WriteText, a Char, BigText.Write).
    begin
        Initialize();
        Ready('latin 2');
        Ready('latin 9');
        Ready('pair 2');
        Ready('pair 3');
        Ready('write');
        Ready('writetext');
        Ready('char');
        Ready('bigtext');
        Checks.Expect('latin_2', 'Yes 3/3:618200');
        Checks.Expect('latin_9', 'Yes 5/5:6182816200');
        Checks.Expect('pair_2', 'Yes 3/3:613F00');
        Checks.Expect('pair_3', 'Yes 4/4:613F3F00');
        Checks.Expect('write', 'Yes 5/5:61823FB100');
        Checks.Expect('writetext', 'Yes 4/4:61823FB1');
        Checks.Expect('char', 'Yes 1/1:82');
        Checks.Expect('bigtext', 'Yes 0/4:61823FB1');
        Checks.Verify();
    end;

    local procedure Initialize()
    var
        Rec: Record "LT P89 Rec";
        Row: Record "LT RptMrg Row";
        Parent: Record "Probe Rep Parent";
        Child: Record "Probe Rep Child";
    begin
        Rec.DeleteAll();
        Row.DeleteAll();
        Child.DeleteAll();
        Parent.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Parent.Id := 1;
        Parent.Insert();
        Commit();
        Clear(Checks);
        Clear(Writer);
    end;

    local procedure Merged(Which: Text)
    begin
        Saved(Which, Report::"LT RptMrg Report", ReportFormat::Pdf);
    end;

    local procedure Ready(Which: Text)
    begin
        Saved(Which, Report::"LT V Report A", ReportFormat::Xml);
    end;

    local procedure Saved(Which: Text; ReportId: Integer; Fmt: ReportFormat)
    var
        Rec: Record "LT P89 Rec";
        Out: OutStream;
        Done: Boolean;
    begin
        Bytes.Fresh(Rec);
        Commit();
        Rec.Data.CreateOutStream(Out);
        Writer.Choose(Which);
        BindSubscription(Writer);
        Done := Report.SaveAs(ReportId, '', Fmt, Out);
        UnbindSubscription(Writer);
        Rec.Modify();
        Checks.Observe(Which.Replace(' ', '_'), Format(Done) + ' ' + Writer.Result() + '/' + Bytes.Dump(Rec));
    end;
}
