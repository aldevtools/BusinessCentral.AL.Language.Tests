// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-importstream-instream-text-text-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-importfile-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-integer-integer-string-table-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner issues 10993 and 10987): what Business Central keeps of the media a background session (Session.StartSession)
// imported when the session then fails with an error. It follows cells Q01 and Q02 of BgSessionMatrix.al, which measure
// Media.ImportStream into a stored row. It is in the OnPrem app because ImportFile and File need Target = OnPrem.
// Harness and the BC28PLUS guards as in BgSessionMatrix.al: on BC 27 StartSession inside a test is refused.
//
// Cell code, four letters: field type (M Media, P MediaSet), import method (S ImportStream, F ImportFile), destination
// (N new row, Insert; G committed row, Modify; U committed row, not written; V new variable, not written; T temporary record,
// Insert; W temporary record, not written; R filled Media field, Modify; Q filled Media field, not written; X new row, two
// imports), end (E Error, C clean end). The C cells are the controls: each shows that the import did store a row.
table 98995 "SES BgMd Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[30]) { }
        field(2; Pic; Media) { }
        field(3; Pics; MediaSet) { }
    }
    keys { key(PK; "Key") { Clustered = true; } }
}

table 98996 "SES BgMd Blob"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; PK) { Clustered = true; } }
}

codeunit 98995 "SES BgMd Worker"
{
    TableNo = "SES BgMd Row";

    trigger OnRun()
    var
        Row: Record "SES BgMd Row";
        Temp: Record "SES BgMd Row" temporary;
        C: Code[30];
        T: Text;
        M: Text;
        D: Text;
    begin
        C := Rec."Key";
        T := CopyStr(C, 1, 1);
        M := CopyStr(C, 2, 1);
        D := CopyStr(C, 3, 1);
        case D of
            'N':
                begin
                    Row."Key" := C;
                    Import(Row, T, M, C);
                    Row.Insert();
                end;
            'X':
                begin
                    Row."Key" := C;
                    Import(Row, T, M, C);
                    Import(Row, T, M, C);
                    Row.Insert();
                end;
            'G', 'R':
                begin
                    Row.Get(C);
                    Import(Row, T, M, C);
                    Row.Modify();
                end;
            'U', 'Q':
                begin
                    Row.Get(C);
                    Import(Row, T, M, C);
                end;
            'V':
                begin
                    Row."Key" := C;
                    Import(Row, T, M, C);
                end;
            'T':
                begin
                    Temp."Key" := C;
                    Import(Temp, T, M, C);
                    Temp.Insert();
                end;
            'W':
                begin
                    Temp."Key" := C;
                    Import(Temp, T, M, C);
                end;
        end;
        if CopyStr(C, 4, 1) = 'E' then
            Error('the session fails on purpose');
    end;

    local procedure Import(var Row: Record "SES BgMd Row"; T: Text; M: Text; Desc: Text)
    var
        Tmp: Record "SES BgMd Blob" temporary;
        OutS: OutStream;
        InS: InStream;
        F: File;
        Base64: Codeunit "Base64 Convert";
        Path: Text;
    begin
        if M = 'S' then begin
            Tmp.Data.CreateOutStream(OutS);
            OutS.WriteText('media ' + Desc);
            Tmp.Insert();
            Tmp.CalcFields(Data);
            Tmp.Data.CreateInStream(InS);
            if T = 'M' then
                Row.Pic.ImportStream(InS, Desc)
            else
                Row.Pics.ImportStream(InS, Desc);
        end else begin
            Path := TemporaryPath() + 'sesbgmd' + Desc + '.jpg';
            if Exists(Path) then
                Erase(Path);
            F.Create(Path);
            F.CreateOutStream(OutS);
            Base64.FromBase64(QxJpegBase64(), OutS);
            F.Close();
            if T = 'M' then
                Row.Pic.ImportFile(Path, Desc)
            else
                Row.Pics.ImportFile(Path, Desc);
        end;
    end;

    local procedure QxJpegBase64(): Text
    begin
        exit('/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDABALDA4MChAODQ4SERATGCgaGBYWGDEjJR0oOjM9PDkzODdASFxOQERXRTc4UG1RV19iZ2hnPk1xeXBkeFxlZ2P/2wBDARESEhgVGC8aGi9jQjhCY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2Nj' +
            'Y2NjY2NjY2P/wAARCAACAAMDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVW' +
            'V1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAEC' +
            'AxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq' +
            '8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDAooorgPrT/9k=');
    end;
}

codeunit 98996 "SES BgMd Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure Session_StartSession_MediaImportStreamNewRowInsertThenError()
    // CLAIM: (Cell MSNE) In the session: Media.ImportStream into a new row, imported into and then inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSNE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamNewRowInsertEndsClean()
    // CLAIM: (Cell MSNC) In the session: Media.ImportStream into a new row, imported into and then inserted, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 1 rows, HasValue Yes, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSNC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamCommittedRowModifyThenError()
    // CLAIM: (Cell MSGE) In the session: Media.ImportStream into a committed row, imported into and then modified, then Error. The starter then reads 0 Tenant Media rows of the imports, 1 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSGE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamCommittedRowModifyEndsClean()
    // CLAIM: (Cell MSGC) In the session: Media.ImportStream into a committed row, imported into and then modified, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 1 rows, HasValue Yes, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSGC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamCommittedRowNotWrittenThenError()
    // CLAIM: (Cell MSUE) In the session: Media.ImportStream into a committed row, imported into and not written, then Error. The starter then reads 0 Tenant Media rows of the imports, 1 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSUE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamCommittedRowNotWrittenEndsClean()
    // CLAIM: (Cell MSUC) In the session: Media.ImportStream into a committed row, imported into and not written, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 1 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSUC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamNewRowNotWrittenThenError()
    // CLAIM: (Cell MSVE) In the session: Media.ImportStream into a new record variable, imported into and never inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSVE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamNewRowNotWrittenEndsClean()
    // CLAIM: (Cell MSVC) In the session: Media.ImportStream into a new record variable, imported into and never inserted, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSVC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamTempRecordInsertThenError()
    // CLAIM: (Cell MSTE) In the session: Media.ImportStream into a temporary record, imported into and then inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSTE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamTempRecordInsertEndsClean()
    // CLAIM: (Cell MSTC) In the session: Media.ImportStream into a temporary record, imported into and then inserted, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSTC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamTempRecordNotWrittenThenError()
    // CLAIM: (Cell MSWE) In the session: Media.ImportStream into a temporary record, imported into and never inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSWE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamTempRecordNotWrittenEndsClean()
    // CLAIM: (Cell MSWC) In the session: Media.ImportStream into a temporary record, imported into and never inserted, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSWC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileNewRowInsertThenError()
    // CLAIM: (Cell MFNE) In the session: Media.ImportFile into a new row, imported into and then inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFNE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileNewRowInsertEndsClean()
    // CLAIM: (Cell MFNC) In the session: Media.ImportFile into a new row, imported into and then inserted, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 1 rows, HasValue Yes, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFNC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileCommittedRowModifyThenError()
    // CLAIM: (Cell MFGE) In the session: Media.ImportFile into a committed row, imported into and then modified, then Error. The starter then reads 0 Tenant Media rows of the imports, 1 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFGE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileCommittedRowModifyEndsClean()
    // CLAIM: (Cell MFGC) In the session: Media.ImportFile into a committed row, imported into and then modified, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 1 rows, HasValue Yes, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFGC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileCommittedRowNotWrittenThenError()
    // CLAIM: (Cell MFUE) In the session: Media.ImportFile into a committed row, imported into and not written, then Error. The starter then reads 0 Tenant Media rows of the imports, 1 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFUE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileCommittedRowNotWrittenEndsClean()
    // CLAIM: (Cell MFUC) In the session: Media.ImportFile into a committed row, imported into and not written, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 1 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFUC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileNewRowNotWrittenThenError()
    // CLAIM: (Cell MFVE) In the session: Media.ImportFile into a new record variable, imported into and never inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFVE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileNewRowNotWrittenEndsClean()
    // CLAIM: (Cell MFVC) In the session: Media.ImportFile into a new record variable, imported into and never inserted, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFVC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileTempRecordInsertThenError()
    // CLAIM: (Cell MFTE) In the session: Media.ImportFile into a temporary record, imported into and then inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFTE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileTempRecordInsertEndsClean()
    // CLAIM: (Cell MFTC) In the session: Media.ImportFile into a temporary record, imported into and then inserted, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFTC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileTempRecordNotWrittenThenError()
    // CLAIM: (Cell MFWE) In the session: Media.ImportFile into a temporary record, imported into and never inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFWE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileTempRecordNotWrittenEndsClean()
    // CLAIM: (Cell MFWC) In the session: Media.ImportFile into a temporary record, imported into and never inserted, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFWC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportStreamNewRowInsertThenError()
    // CLAIM: (Cell PSNE) In the session: MediaSet.ImportStream into a new row, imported into and then inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PSNE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportStreamNewRowInsertEndsClean()
    // CLAIM: (Cell PSNC) In the session: MediaSet.ImportStream into a new row, imported into and then inserted, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 1 rows, HasValue No, 1 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PSNC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '1');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportStreamCommittedRowModifyThenError()
    // CLAIM: (Cell PSGE) In the session: MediaSet.ImportStream into a committed row, imported into and then modified, then Error. The starter then reads 0 Tenant Media rows of the imports, 1 rows, HasValue No, 1 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PSGE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '1');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '1');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportStreamCommittedRowModifyEndsClean()
    // CLAIM: (Cell PSGC) In the session: MediaSet.ImportStream into a committed row, imported into and then modified, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 1 rows, HasValue No, 2 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PSGC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '1');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '2');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportStreamCommittedRowNotWrittenThenError()
    // CLAIM: (Cell PSUE) In the session: MediaSet.ImportStream into a committed row, imported into and not written, then Error. The starter then reads 0 Tenant Media rows of the imports, 1 rows, HasValue No, 1 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PSUE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '1');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '1');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportStreamCommittedRowNotWrittenEndsClean()
    // CLAIM: (Cell PSUC) In the session: MediaSet.ImportStream into a committed row, imported into and not written, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 1 rows, HasValue No, 2 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PSUC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '1');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '2');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportStreamNewRowNotWrittenThenError()
    // CLAIM: (Cell PSVE) In the session: MediaSet.ImportStream into a new record variable, imported into and never inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PSVE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportStreamNewRowNotWrittenEndsClean()
    // CLAIM: (Cell PSVC) In the session: MediaSet.ImportStream into a new record variable, imported into and never inserted, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PSVC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportStreamTempRecordInsertThenError()
    // CLAIM: (Cell PSTE) In the session: MediaSet.ImportStream into a temporary record, imported into and then inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PSTE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportStreamTempRecordInsertEndsClean()
    // CLAIM: (Cell PSTC) In the session: MediaSet.ImportStream into a temporary record, imported into and then inserted, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PSTC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportStreamTempRecordNotWrittenThenError()
    // CLAIM: (Cell PSWE) In the session: MediaSet.ImportStream into a temporary record, imported into and never inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PSWE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportStreamTempRecordNotWrittenEndsClean()
    // CLAIM: (Cell PSWC) In the session: MediaSet.ImportStream into a temporary record, imported into and never inserted, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PSWC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportFileNewRowInsertThenError()
    // CLAIM: (Cell PFNE) In the session: MediaSet.ImportFile into a new row, imported into and then inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PFNE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportFileNewRowInsertEndsClean()
    // CLAIM: (Cell PFNC) In the session: MediaSet.ImportFile into a new row, imported into and then inserted, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 1 rows, HasValue No, 1 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PFNC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '1');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportFileCommittedRowModifyThenError()
    // CLAIM: (Cell PFGE) In the session: MediaSet.ImportFile into a committed row, imported into and then modified, then Error. The starter then reads 0 Tenant Media rows of the imports, 1 rows, HasValue No, 1 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PFGE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '1');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '1');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportFileCommittedRowModifyEndsClean()
    // CLAIM: (Cell PFGC) In the session: MediaSet.ImportFile into a committed row, imported into and then modified, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 1 rows, HasValue No, 2 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PFGC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '1');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '2');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportFileCommittedRowNotWrittenThenError()
    // CLAIM: (Cell PFUE) In the session: MediaSet.ImportFile into a committed row, imported into and not written, then Error. The starter then reads 0 Tenant Media rows of the imports, 1 rows, HasValue No, 1 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PFUE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '1');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '1');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportFileCommittedRowNotWrittenEndsClean()
    // CLAIM: (Cell PFUC) In the session: MediaSet.ImportFile into a committed row, imported into and not written, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 1 rows, HasValue No, 2 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PFUC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '1');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '2');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportFileNewRowNotWrittenThenError()
    // CLAIM: (Cell PFVE) In the session: MediaSet.ImportFile into a new record variable, imported into and never inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PFVE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportFileNewRowNotWrittenEndsClean()
    // CLAIM: (Cell PFVC) In the session: MediaSet.ImportFile into a new record variable, imported into and never inserted, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PFVC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportFileTempRecordInsertThenError()
    // CLAIM: (Cell PFTE) In the session: MediaSet.ImportFile into a temporary record, imported into and then inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PFTE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportFileTempRecordInsertEndsClean()
    // CLAIM: (Cell PFTC) In the session: MediaSet.ImportFile into a temporary record, imported into and then inserted, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PFTC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportFileTempRecordNotWrittenThenError()
    // CLAIM: (Cell PFWE) In the session: MediaSet.ImportFile into a temporary record, imported into and never inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PFWE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportFileTempRecordNotWrittenEndsClean()
    // CLAIM: (Cell PFWC) In the session: MediaSet.ImportFile into a temporary record, imported into and never inserted, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PFWC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamFilledFieldModifyThenError()
    // CLAIM: (Cell MSRE) In the session: Media.ImportStream into a committed row whose field holds a media, imported into and then modified, then Error. The starter then reads 0 Tenant Media rows of the imports, 1 rows, HasValue Yes, 0 set members and 1 Tenant Media rows of the media the field held before.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSRE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '1');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamFilledFieldModifyEndsClean()
    // CLAIM: (Cell MSRC) In the session: Media.ImportStream into a committed row whose field holds a media, imported into and then modified, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 1 rows, HasValue Yes, 0 set members and 0 Tenant Media rows of the media the field held before.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSRC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamFilledFieldNotWrittenThenError()
    // CLAIM: (Cell MSQE) In the session: Media.ImportStream into a committed row whose field holds a media, imported into and not written, then Error. The starter then reads 0 Tenant Media rows of the imports, 1 rows, HasValue Yes, 0 set members and 1 Tenant Media rows of the media the field held before.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSQE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '1');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamFilledFieldNotWrittenEndsClean()
    // CLAIM: (Cell MSQC) In the session: Media.ImportStream into a committed row whose field holds a media, imported into and not written, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 1 rows, HasValue Yes, 0 set members and 1 Tenant Media rows of the media the field held before.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSQC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '1');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileFilledFieldModifyThenError()
    // CLAIM: (Cell MFRE) In the session: Media.ImportFile into a committed row whose field holds a media, imported into and then modified, then Error. The starter then reads 0 Tenant Media rows of the imports, 1 rows, HasValue Yes, 0 set members and 1 Tenant Media rows of the media the field held before.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFRE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '1');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileFilledFieldModifyEndsClean()
    // CLAIM: (Cell MFRC) In the session: Media.ImportFile into a committed row whose field holds a media, imported into and then modified, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 1 rows, HasValue Yes, 0 set members and 0 Tenant Media rows of the media the field held before.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFRC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileFilledFieldNotWrittenThenError()
    // CLAIM: (Cell MFQE) In the session: Media.ImportFile into a committed row whose field holds a media, imported into and not written, then Error. The starter then reads 0 Tenant Media rows of the imports, 1 rows, HasValue Yes, 0 set members and 1 Tenant Media rows of the media the field held before.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFQE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '1');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileFilledFieldNotWrittenEndsClean()
    // CLAIM: (Cell MFQC) In the session: Media.ImportFile into a committed row whose field holds a media, imported into and not written, and the session ends without an error. The starter then reads 1 Tenant Media rows of the imports, 1 rows, HasValue Yes, 0 set members and 1 Tenant Media rows of the media the field held before.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFQC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '1');
        Observer.Expect('media', '1');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamNewRowImportedTwiceThenError()
    // CLAIM: (Cell MSXE) In the session: Media.ImportStream into a new row, imported into twice and then inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSXE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportStreamNewRowImportedTwiceEndsClean()
    // CLAIM: (Cell MSXC) In the session: Media.ImportStream into a new row, imported into twice and then inserted, and the session ends without an error. The starter then reads 2 Tenant Media rows of the imports, 1 rows, HasValue Yes, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MSXC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '2');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileNewRowImportedTwiceThenError()
    // CLAIM: (Cell MFXE) In the session: Media.ImportFile into a new row, imported into twice and then inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFXE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaImportFileNewRowImportedTwiceEndsClean()
    // CLAIM: (Cell MFXC) In the session: Media.ImportFile into a new row, imported into twice and then inserted, and the session ends without an error. The starter then reads 2 Tenant Media rows of the imports, 1 rows, HasValue Yes, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('MFXC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '2');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportStreamNewRowImportedTwiceThenError()
    // CLAIM: (Cell PSXE) In the session: MediaSet.ImportStream into a new row, imported into twice and then inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PSXE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportStreamNewRowImportedTwiceEndsClean()
    // CLAIM: (Cell PSXC) In the session: MediaSet.ImportStream into a new row, imported into twice and then inserted, and the session ends without an error. The starter then reads 2 Tenant Media rows of the imports, 1 rows, HasValue No, 2 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PSXC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '2');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '2');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportFileNewRowImportedTwiceThenError()
    // CLAIM: (Cell PFXE) In the session: MediaSet.ImportFile into a new row, imported into twice and then inserted, then Error. The starter then reads 0 Tenant Media rows of the imports, 0 rows, HasValue No, 0 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PFXE', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '0');
        Observer.Expect('rows', '0');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '0');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Session_StartSession_MediaSetImportFileNewRowImportedTwiceEndsClean()
    // CLAIM: (Cell PFXC) In the session: MediaSet.ImportFile into a new row, imported into twice and then inserted, and the session ends without an error. The starter then reads 2 Tenant Media rows of the imports, 1 rows, HasValue No, 2 set members.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell('PFXC', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('old', '0');
        Observer.Expect('media', '2');
        Observer.Expect('rows', '1');
        Observer.Expect('hasvalue', 'No');
        Observer.Expect('setcount', '2');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    local procedure RunCell(C: Code[30]; var Observer: Codeunit "Probe Observer")
    var
        Row: Record "SES BgMd Row";
        Arg: Record "SES BgMd Row";
        Media: Record "Tenant Media";
        Old: Record "Tenant Media";
        SessionId: Integer;
        Started: Boolean;
        Tries: Integer;
        InSet: Integer;
    begin
        Row.DeleteAll();
        if CopyStr(C, 3, 1) in ['G', 'U', 'R', 'Q'] then
            InsertCommittedRow(C);
        Commit();
        Arg."Key" := C;
        ClearLastError();
        Started := TryStart(SessionId, Arg);
        Observer.Observe('start_ok', Format(Started));
        Observer.ObserveError('start');
        if not Started then
            exit;
        while Session.IsSessionActive(SessionId) and (Tries < 300) do begin
            Sleep(100);
            Tries += 1;
        end;
        Observer.Observe('session_ended', Format(not Session.IsSessionActive(SessionId)));
        SelectLatestVersion();
        Old.SetRange(Description, 'before' + C);
        Media.SetRange(Description, C);
        Observer.Observe('old', Format(Old.Count()));
        Observer.Observe('media', Format(Media.Count()));
        Observer.Observe('rows', Format(Row.Count()));
        if Row.Get(C) then
            InSet := Row.Pics.Count();
        Observer.Observe('hasvalue', Format(Row.Pic.HasValue()));
        Observer.Observe('setcount', Format(InSet));
    end;

    // The committed row of the G, U, R and Q cells: a MediaSet cell's set and an R or Q cell's Media field hold one media.
    local procedure InsertCommittedRow(C: Code[30])
    var
        Row: Record "SES BgMd Row";
        Tmp: Record "SES BgMd Blob" temporary;
        OutS: OutStream;
        InS: InStream;
    begin
        Row."Key" := C;
        Tmp.Data.CreateOutStream(OutS);
        OutS.WriteText('before ' + C);
        Tmp.Insert();
        Tmp.CalcFields(Data);
        Tmp.Data.CreateInStream(InS);
        if CopyStr(C, 3, 1) in ['R', 'Q'] then
            Row.Pic.ImportStream(InS, 'before' + C)
        else
            if CopyStr(C, 1, 1) = 'P' then
                Row.Pics.ImportStream(InS, 'before' + C);
        Row.Insert();
    end;

    [TryFunction]
    local procedure TryStart(var SessionId: Integer; var Arg: Record "SES BgMd Row")
    begin
        StartSession(SessionId, Codeunit::"SES BgMd Worker", CompanyName(), Arg);
    end;

#if BC28PLUS
    local procedure ExpectStartedAndEnded(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('start_ok', 'Yes');
        Observer.Expect('start|text', '');
        Observer.Expect('start|code', '');
        Observer.Expect('session_ended', 'Yes');
    end;
#else
    local procedure ExpectRefused(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('start_ok', 'No');
        Observer.Expect('start|text', 'Sessions can only be started in tests that are run by a TestRunner that has TestIsolation set to Disabled.');
        Observer.Expect('start|code', 'TestStartSessionNotAllowed');
    end;
#endif
}
