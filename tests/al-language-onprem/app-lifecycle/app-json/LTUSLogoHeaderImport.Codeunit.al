// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-importstream-instream-text-method
// Scope: in-scope (OnPrem app: the Content of Tenant Media is read)
// Fixtures used: Probe Observer (codeunit 69160); own table 98820 (LT Logo Header Row)
// Question: which JPEG headers does Media.ImportStream rewrite in the stored Tenant Media Content? Companion of
//   LTUSAppLogoJpegSizes, whose icon bytes differ from the logo file in 3 bytes of the JFIF header.
// Each test builds one 16 x 8 JPEG from the header bytes in the test and a fixed rest, imports it and reads the stored row.
// Observed line: mime|width|height|sent length|stored length|stored equals sent|first bytes of the stored content.
// What BC did (BC on Linux 28.5 and 29.0, one standalone app, 2026-12-31):
//   - On 28 one header is rewritten: a JFIF APP0 first in the file with density units 0 and density 1 x 1 is stored with
//     units 1 and density 0 x 0 (bytes 14, 16 and 18). On 29 it is stored unchanged.
//   - Unchanged on both versions: units 1 with density 72, 96 or 300; JFIF 1.02; a JFIF header with a thumbnail; an Exif
//     APP1 before the JFIF APP0, with units 0 and with units 1.
//   - Mime Type image/jpeg, Width 16, Height 8, same length in every case.
// Not asserted: the stored bytes of the units-0 header on 29. BC on Windows 29 rewrites them in the logo icons of
//   LTUSAppLogoJpegSizes, BC on Linux 29 does not.
// Not measured: Windows with these headers; units 0 with another density than 1 x 1; units 2; a JPEG with no JFIF APP0;
//   PNG, GIF or BMP; other image sizes; ImportFile.
// BC versions: 27, 28, 29
table 98820 "LT Logo Header Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Integer) { }
        field(2; Pic; Media) { }
    }

    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

codeunit 98821 "LT US Logo Header Import"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure JfifUnits0_Density1x1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, '255 216 255 224 0 16 74 70 73 70 0 1 1 0 0 1 0 1 0 0');
        Observer.Expect('sent length', '645');
#if BC29PLUS
        // Host dependent on 29 (see the header): the bytes are not asserted.
        Observer.Ignore('stored equals sent');
        Observer.Ignore('stored head');
#else
        Observer.Expect('stored equals sent', 'No');
        Observer.Expect('stored head', '255 216 255 224 0 16 74 70 73 70 0 1 1 1 0 0 0 0 0 0');
#endif
        ExpectImage(Observer, '645');
        Observer.Verify();
    end;

    [Test]
    procedure JfifUnits1_Density72()
    begin
        Unchanged('255 216 255 224 0 16 74 70 73 70 0 1 1 1 0 72 0 72 0 0', '645');
    end;

    [Test]
    procedure JfifUnits1_Density96()
    begin
        Unchanged('255 216 255 224 0 16 74 70 73 70 0 1 1 1 0 96 0 96 0 0', '645');
    end;

    [Test]
    procedure JfifUnits1_Density300()
    begin
        Unchanged('255 216 255 224 0 16 74 70 73 70 0 1 1 1 1 44 1 44 0 0', '645');
    end;

    [Test]
    procedure Jfif102_Units1_Density96()
    begin
        Unchanged('255 216 255 224 0 16 74 70 73 70 0 1 2 1 0 96 0 96 0 0', '645');
    end;

    [Test]
    procedure JfifWithThumbnail_Units1_Density72()
    begin
        Unchanged('255 216 255 224 0 19 74 70 73 70 0 1 1 1 0 72 0 72 1 1 255 0 0', '648');
    end;

    [Test]
    procedure ExifBeforeJfif_Units0()
    begin
        Unchanged('255 216 255 225 0 22 69 120 105 102 0 0 73 73 42 0 8 0 0 0 0 0 0 0 0 0 255 224 0 16 74 70 73 70 0 1 1 0 0 1 0 1 0 0', '669');
    end;

    [Test]
    procedure ExifBeforeJfif_Units1_Density72()
    begin
        Unchanged('255 216 255 225 0 22 69 120 105 102 0 0 73 73 42 0 8 0 0 0 0 0 0 0 0 0 255 224 0 16 74 70 73 70 0 1 1 1 0 72 0 72 0 0', '669');
    end;

    local procedure Unchanged(Head: Text; Length: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, Head);
        Observer.Expect('sent length', Length);
        Observer.Expect('stored equals sent', 'Yes');
        Observer.Expect('stored head', Head);
        ExpectImage(Observer, Length);
        Observer.Verify();
    end;

    local procedure ExpectImage(var Observer: Codeunit "Probe Observer"; Length: Text)
    begin
        Observer.Expect('stored length', Length);
        Observer.Expect('mime type', 'image/jpeg');
        Observer.Expect('width', '16');
        Observer.Expect('height', '8');
    end;

    local procedure ObserveImport(var Observer: Codeunit "Probe Observer"; Head: Text)
    var
        Rec: Record "LT Logo Header Row";
        TenantMedia: Record "Tenant Media";
        Base64: Codeunit "Base64 Convert";
        TempBlob: Codeunit "Temp Blob";
        Stored: Codeunit "Temp Blob";
        Parts: List of [Text];
        Part: Text;
        Sent: Text;
        StoredHead: Text;
        OutS: OutStream;
        InS: InStream;
        B: Byte;
        I: Integer;
        N: Integer;
    begin
        TempBlob.CreateOutStream(OutS);
        Parts := Head.Split(' ');
        foreach Part in Parts do begin
            Evaluate(N, Part);
            B := N;
            OutS.Write(B, 1);
        end;
        Base64.FromBase64(Body(), OutS);
        Observer.Observe('sent length', Format(TempBlob.Length()));
        TempBlob.CreateInStream(InS);
        Sent := Base64.ToBase64(InS);

        Rec.DeleteAll();
        Rec.PK := 1;
        Rec.Insert();
        TempBlob.CreateInStream(InS);
        Rec.Pic.ImportStream(InS, CreateGuid());
        Rec.Modify();
        TenantMedia.Get(Rec.Pic.MediaId());
        TenantMedia.CalcFields(Content);
        Clear(InS);
        TenantMedia.Content.CreateInStream(InS);
        Stored.CreateOutStream(OutS);
        CopyStream(OutS, InS);

        Clear(InS);
        Stored.CreateInStream(InS);
        Observer.Observe('stored equals sent', Format(Sent = Base64.ToBase64(InS)));
        Clear(InS);
        Stored.CreateInStream(InS);
        for I := 1 to Parts.Count() do begin
            InS.Read(B, 1);
            N := B;
            if I > 1 then
                StoredHead += ' ';
            StoredHead += Format(N);
        end;
        Observer.Observe('stored head', StoredHead);
        Observer.Observe('stored length', Format(Stored.Length()));
        Observer.Observe('mime type', TenantMedia."Mime Type");
        Observer.Observe('width', Format(TenantMedia.Width));
        Observer.Observe('height', Format(TenantMedia.Height));
    end;

    local procedure Body(): Text
    var
        T: Text;
    begin
        T += '/9sAQwAQCwwODAoQDg0OEhEQExgoGhgWFhgxIyUdKDozPTw5Mzg3QEhcTkBEV0U3OFBtUVdfYmdoZz5NcXlwZHhcZWdj/9sAQwEREhIYFRgvGhovY0I4QmNj';
        T += 'Y2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2Nj/8AAEQgACAAQAwEiAAIRAQMRAf/EAB8AAAEFAQEBAQEBAAAAAAAAAAAB';
        T += 'AgMEBQYHCAkKC//EALUQAAIBAwMCBAMFBQQEAAABfQECAwAEEQUSITFBBhNRYQcicRQygZGhCCNCscEVUtHwJDNicoIJChYXGBkaJSYnKCkqNDU2Nzg5OkNE';
        T += 'RUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6g4SFhoeIiYqSk5SVlpeYmZqio6Slpqeoqaqys7S1tre4ubrCw8TFxsfIycrS09TV1tfY2drh4uPk5ebn';
        T += '6Onq8fLz9PX29/j5+v/EAB8BAAMBAQEBAQEBAQEAAAAAAAABAgMEBQYHCAkKC//EALURAAIBAgQEAwQHBQQEAAECdwABAgMRBAUhMQYSQVEHYXETIjKBCBRC';
        T += 'kaGxwQkjM1LwFWJy0QoWJDThJfEXGBkaJicoKSo1Njc4OTpDREVGR0hJSlNUVVZXWFlaY2RlZmdoaWpzdHV2d3h5eoKDhIWGh4iJipKTlJWWl5iZmqKjpKWm';
        T += 'p6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uLj5OXm5+jp6vLz9PX29/j5+v/aAAwDAQACEQMRAD8Ay7bQenyVr22g9PkoorkhVkYYDF1dNT//2Q==';
        exit(T);
    end;
}
