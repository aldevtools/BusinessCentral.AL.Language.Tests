// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-importstream-method
// Scope: in-scope
// Fixtures used: self-contained table 77652, codeunit 77653
// Probe: aldevtools/BusinessCentral.AL.Runner#10777. Continues MediaImportMimeValidation.al: which first bytes Media.ImportStream takes for a
//        picture under an image/* MIME type, which InStream sources are checked, and what a failed import leaves behind.
// Facts (BC 28.5): EMF, placeable WMF, PNG and BMP files load; so do "BM" followed by text and FF D8 followed by junk. A plain WMF, PCX,
//        PPM, JPEG 2000, TGA, CUR, a space before PNG, blanks or a byte order mark before text, "GIF89a" alone and "BM" alone do not. No
//        single first byte makes a picture, alone or followed by 16 "z". The check reads the bytes left in the stream, for a Blob field, an
//        HttpContent and a partly read InStream alike. A failed import keeps the media that the field or set holds and adds no Tenant Media
//        row; a temporary or uninserted record raises the same, and so does an empty description and the statement form.
//        A used result of a failed import is the null GUID, for a MediaSet with no, one and two members too. The start of a
//        longer signature, alone or followed by other bytes, raises.
// Measured: BC 28.5 (a standalone app); the corpus CI legs run BC 27, 28 and 29.
// BC 29: the cases that raise are not asserted there, for the reason given in MediaImportMimeValidation.al (Linux suspect).
// BC versions: 27, 28, 29

table 77652 "LT MIS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Pics; MediaSet) { }
        field(4; Src; Blob) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 77653 "LT MIS Signatures"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        NotAnImage: Label 'The media object could not be loaded because it is not a valid image type, such as JPEG, GIF, or PNG.', Locked = true;
        Rejected: Label 'NOT-IMAGE|ImageLoadError:Argument', Locked = true;

    // 'ok' when the call returned a media id, 'NOT-IMAGE|<code>' for the not-a-picture error, else the error.
    local procedure Import(var Row: Record "LT MIS Row"; var InS: InStream; Mime: Text; Sets: Boolean): Text
    var
        Id: Guid;
    begin
        ClearLastError();
        if Sets then
            Id := Row.Pics.ImportStream(InS, 'd', Mime)
        else
            Id := Row.Pic.ImportStream(InS, 'd', Mime);
        if not IsNullGuid(Id) then
            exit('ok');
        if GetLastErrorText() = NotAnImage then
            exit('NOT-IMAGE|' + GetLastErrorCode());
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure AssertImport(Payload: Text; PayloadName: Text; Mime: Text; Expected: Text)
    var
        Row: Record "LT MIS Row" temporary;
        TempBlob: Codeunit "Temp Blob";
        Base64: Codeunit "Base64 Convert";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Base64.FromBase64(Payload, OutS);
        TempBlob.CreateInStream(InS);
        Assert.AreEqual(Expected, Import(Row, InS, Mime, false), PayloadName + ' / ' + Mime);
    end;

    local procedure AssertNoFirstByteLoads(Mime: Text; Tail: Text)
    var
        Row: Record "LT MIS Row" temporary;
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        I: Integer;
        B: Byte;
    begin
        for I := 0 to 255 do begin
            Clear(TempBlob);
            Clear(Row);
            TempBlob.CreateOutStream(OutS);
            B := I;
            OutS.Write(B);
            if Tail <> '' then
                OutS.WriteText(Tail);
            TempBlob.CreateInStream(InS);
            Assert.AreEqual(Rejected, Import(Row, InS, Mime, false), 'first byte ' + Format(I));
        end;
    end;

    local procedure PngInto(var InS: InStream; var TempBlob: Codeunit "Temp Blob")
    var
        Base64: Codeunit "Base64 Convert";
        OutS: OutStream;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        Base64.FromBase64(Ppng, OutS);
        TempBlob.CreateInStream(InS);
    end;

    local procedure TextInto(var InS: InStream; var TempBlob: Codeunit "Temp Blob")
    var
        OutS: OutStream;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        OutS.WriteText('plain words');
        TempBlob.CreateInStream(InS);
    end;

    local procedure NewRow(var Row: Record "LT MIS Row")
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Insert();
    end;

    var
        Pemf: Label 'AQAAAFgAAAAAAAAAAAAAAAoAAAAKAAAAAAAAAAAAAAAIAQAACAEAACBFTUYAAAEAbAAAAAIAAAABAAAAAAAAAAAAAAAAAAAAAAQAAAADAABAAQAA8AAAAA4AAAAUAAAAAAAAABAAAAAUAAAA', Locked = true;
        Pwmf: Label '183GmgAAAAAAAAoACgCgBQAAAACxUgEACQAAAwwAAAAAAAMAAAAAAAMAAAAAAA==', Locked = true;
        Pwmfstd: Label 'AQAJAAADDAAAAAAAAwAAAAAAAwAAAAAA', Locked = true;
        Ppcx: Label 'CgUBCAAAAAABAAEAZABkAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP///////////////////////////////wADAgABAAIAAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADC/8IAwgDC/8IAwgA=', Locked = true;
        Pppm: Label 'UDYKMiAyCjI1NQr/AAD/AAD/AAD/AAA=', Locked = true;
        Pjp2: Label 'AAAADGpQICANCocKAAAAFGZ0eXBqcDIgAAAAAGpwMiAAAAAtanAyaAAAABZpaGRyAAAAAgAAAAIAAwcHAAAAAAAPY29scgEAAAAAABAAAACYanAyY/9P/1EALwAAAAAAAgAAAAIAAAAAAAAAAAAAAAIAAAACAAAAAAAAAAAAAwcBAQcBAQcBAf9SAAwAAAABAAEEBAAB/1wAB0BASEhQ/2QAJQABQ3JlYXRlZCBieSBPcGVuSlBFRyB2ZXJzaW9uIDIuNS40/5AACgAAAAAAHQAB/5PPtAQA34AIB9+ACAeAgID/2Q==', Locked = true;
        Ptga: Label 'AAACAAAAAAAAAAAAAgACABgAAAD/AAD/AAD/AAD/AAAAAAAAAABUUlVFVklTSU9OLVhGSUxFLgA=', Locked = true;
        Pcur: Label 'AAACAAEAAgIAAAAAIABPAAAAFgAAAIlQTkcNChoKAAAADUlIRFIAAAACAAAAAggCAAAA/dSacwAAABZJREFUeJxj/M/AwMDAwMTAwMDAwAAADR0BA2rCm+kAAAAASUVORK5CYII=', Locked = true;
        Ppng: Label 'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAIAAAD91JpzAAAAFklEQVR4nGP8z8DAwMDAxMDAwMDAAAANHQEDasKb6QAAAABJRU5ErkJggg==', Locked = true;
        Pleadpng: Label 'IIlQTkcNChoKAAAADUlIRFIAAAACAAAAAggCAAAA/dSacwAAABZJREFUeJxj/M/AwMDAwMTAwMDAwAAADR0BA2rCm+kAAAAASUVORK5CYII=', Locked = true;
        Pbmp: Label 'Qk1GAAAAAAAAADYAAAAoAAAAAgAAAAIAAAABABgAAAAAABAAAADEDgAAxA4AAAAAAAAAAAAAAAD/AAD/AAAAAP8AAP8AAA==', Locked = true;
        Pwstext: Label 'ICBoZWxsbyB3b3JsZCB0ZXh0', Locked = true;
        Pbomtext: Label '77u/aGVsbG8gd29ybGQ=', Locked = true;
        Pwsnl: Label 'DQoJaGVsbG8=', Locked = true;
        Pbmtext: Label 'Qk1XIGlzIGEgY2FyIG1ha2Vy', Locked = true;
        Pgtext: Label 'R0lGIGlzIG5vdCBoZXJl', Locked = true;
        Pitext: Label 'SUl6enp6enp6enp6eg==', Locked = true;
        Pmtext: Label 'TU16enp6enp6enp6', Locked = true;
        Pjpgjunk: Label '/9h6enp6enp6enp6eno=', Locked = true;
        Ppngjunk: Label 'iXp6enp6enp6enp6eg==', Locked = true;
        Pzeros: Label 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA==', Locked = true;
        Pffjunk: Label '/3p6enp6enp6eg==', Locked = true;
        Pgifhdr: Label 'R0lGODlh', Locked = true;
        Pbmonly: Label 'Qk0=', Locked = true;

    [Test]
    procedure ImportStream_ImageMime_SignatureFiles_Load()
    begin
        AssertImport(Pemf, 'emf', 'image/png', 'ok');
        AssertImport(Pemf, 'emf', 'image/jpeg', 'ok');
        AssertImport(Pwmf, 'wmf', 'image/png', 'ok');
        AssertImport(Pwmf, 'wmf', 'image/jpeg', 'ok');
        AssertImport(Ppng, 'png', 'image/png', 'ok');
        AssertImport(Ppng, 'png', 'image/jpeg', 'ok');
        AssertImport(Pbmp, 'bmp', 'image/png', 'ok');
        AssertImport(Pbmp, 'bmp', 'image/jpeg', 'ok');
        AssertImport(Pbmtext, 'bmtext', 'image/png', 'ok');
        AssertImport(Pbmtext, 'bmtext', 'image/jpeg', 'ok');
        AssertImport(Pjpgjunk, 'jpgjunk', 'image/png', 'ok');
        AssertImport(Pjpgjunk, 'jpgjunk', 'image/jpeg', 'ok');
    end;

    [Test]
    procedure ImportStream_PartlyReadStream_PictureRest_Loads()
    var
        Row: Record "LT MIS Row";
        TempBlob: Codeunit "Temp Blob";
        Base64: Codeunit "Base64 Convert";
        OutS: OutStream;
        InS: InStream;
        B: Byte;
    begin
        NewRow(Row);
        TempBlob.CreateOutStream(OutS);
        OutS.WriteText('xx');
        Base64.FromBase64(Ppng, OutS);
        TempBlob.CreateInStream(InS);
        InS.Read(B);
        InS.Read(B);
        Assert.AreEqual('ok', Import(Row, InS, 'image/png', false), 'partly read');
    end;

#if not BC29PLUS
    [Test]
    procedure ImportStream_ImageMime_OtherFiles_Raise()
    begin
        AssertImport(Pwmfstd, 'wmfstd', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pwmfstd, 'wmfstd', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Ppcx, 'pcx', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Ppcx, 'pcx', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pppm, 'ppm', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pppm, 'ppm', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pjp2, 'jp2', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pjp2, 'jp2', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Ptga, 'tga', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Ptga, 'tga', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pcur, 'cur', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pcur, 'cur', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pleadpng, 'lead_png', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pleadpng, 'lead_png', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pwstext, 'ws_text', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pwstext, 'ws_text', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pbomtext, 'bom_text', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pbomtext, 'bom_text', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pwsnl, 'ws_nl', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pwsnl, 'ws_nl', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pgtext, 'gtext', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pgtext, 'gtext', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pitext, 'itext', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pitext, 'itext', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pmtext, 'mtext', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pmtext, 'mtext', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Ppngjunk, 'pngjunk', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Ppngjunk, 'pngjunk', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pzeros, 'zeros', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pzeros, 'zeros', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pffjunk, 'ffjunk', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pffjunk, 'ffjunk', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pgifhdr, 'gif_hdr', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pgifhdr, 'gif_hdr', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pbmonly, 'bm_only', 'image/png', 'NOT-IMAGE|ImageLoadError:Argument');
        AssertImport(Pbmonly, 'bm_only', 'image/jpeg', 'NOT-IMAGE|ImageLoadError:Argument');
    end;

    [Test]
    procedure ImportStream_ImagePng_FirstByteAndText_Raises()
    begin
        AssertNoFirstByteLoads('image/png', 'zzzzzzzzzzzzzzzz');
    end;

    [Test]
    procedure ImportStream_ImageJpeg_FirstByteAndText_Raises()
    begin
        AssertNoFirstByteLoads('image/jpeg', 'zzzzzzzzzzzzzzzz');
    end;

    [Test]
    procedure ImportStream_ImagePng_SingleByte_Raises()
    begin
        AssertNoFirstByteLoads('image/png', '');
    end;

    [Test]
    procedure ImportStream_BlobFieldAndHttpContent_Raise()
    var
        Row: Record "LT MIS Row";
        Content: HttpContent;
        OutS: OutStream;
        InS: InStream;
    begin
        NewRow(Row);
        Row.Src.CreateOutStream(OutS);
        OutS.WriteText('plain words');
        Row.Src.CreateInStream(InS);
        Assert.AreEqual(Rejected, Import(Row, InS, 'image/png', false), 'blob field');
        Row.Modify();
        Row.CalcFields(Src);
        Row.Src.CreateInStream(InS);
        Assert.AreEqual(Rejected, Import(Row, InS, 'image/png', false), 'stored blob field');
        Row.Src.CreateInStream(InS);
        Assert.AreEqual(Rejected, Import(Row, InS, 'image/png', true), 'stored blob field, set');
        Content.WriteFrom('plain words');
        Content.ReadAs(InS);
        Assert.AreEqual(Rejected, Import(Row, InS, 'image/png', false), 'HttpContent');
    end;

    [Test]
    procedure ImportStream_PartlyReadStream_JunkRest_Raises()
    var
        Row: Record "LT MIS Row";
        TempBlob: Codeunit "Temp Blob";
        Base64: Codeunit "Base64 Convert";
        OutS: OutStream;
        InS: InStream;
        B: Byte;
    begin
        NewRow(Row);
        TempBlob.CreateOutStream(OutS);
        Base64.FromBase64(Ppng, OutS);
        OutS.WriteText('tail');
        TempBlob.CreateInStream(InS);
        InS.Read(B);
        Assert.AreEqual(Rejected, Import(Row, InS, 'image/png', false), 'partly read');
    end;

    [Test]
    procedure Media_ImportStream_NotAPicture_KeepsTheHeldMedia()
    var
        Row: Record "LT MIS Row";
        TM: Record "Tenant Media";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Old: Guid;
        Before: Integer;
    begin
        NewRow(Row);
        PngInto(InS, TempBlob);
        Row.Pic.ImportStream(InS, 'd', 'image/png');
        Old := Row.Pic.MediaId();
        Before := TM.Count();
        TextInto(InS, TempBlob);
        Assert.AreEqual(Rejected, Import(Row, InS, 'image/png', false), 'outcome');
        Assert.AreEqual(Old, Row.Pic.MediaId(), 'media id');
        Assert.IsTrue(Row.Pic.HasValue(), 'has value');
        Assert.AreEqual(Before, TM.Count(), 'Tenant Media rows');
        Assert.IsTrue(TM.Get(Old), 'held row');
    end;

    [Test]
    procedure MediaSet_ImportStream_NotAPicture_KeepsTheHeldSet()
    var
        Row: Record "LT MIS Row";
        TM: Record "Tenant Media";
        TMS: Record "Tenant Media Set";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        Old: Guid;
        Before: Integer;
    begin
        NewRow(Row);
        PngInto(InS, TempBlob);
        Row.Pics.ImportStream(InS, 'd', 'image/png');
        Old := Row.Pics.MediaId();
        Before := TM.Count();
        TextInto(InS, TempBlob);
        Assert.AreEqual(Rejected, Import(Row, InS, 'image/png', true), 'outcome');
        Assert.AreEqual(Old, Row.Pics.MediaId(), 'set id');
        Assert.AreEqual(1, Row.Pics.Count(), 'media in the set');
        Assert.AreEqual(Before, TM.Count(), 'Tenant Media rows');
        TMS.SetRange(ID, Old);
        Assert.AreEqual(1, TMS.Count(), 'set rows');
    end;

    local procedure AssertFailedSetImport(Members: Integer)
    var
        Row: Record "LT MIS Row";
        TM: Record "Tenant Media";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        SetId: Guid;
        Returned: Guid;
        Before: Integer;
        I: Integer;
    begin
        NewRow(Row);
        for I := 1 to Members do begin
            PngInto(InS, TempBlob);
            Row.Pics.ImportStream(InS, 'd', 'image/png');
        end;
        SetId := Row.Pics.MediaId();
        Before := TM.Count();
        TextInto(InS, TempBlob);
        ClearLastError();
        Returned := Row.Pics.ImportStream(InS, 'd', 'image/png');
        Assert.IsTrue(IsNullGuid(Returned), 'returned');
        Assert.AreEqual(NotAnImage, GetLastErrorText(), 'text');
        Assert.AreEqual('ImageLoadError:Argument', GetLastErrorCode(), 'code');
        Assert.AreEqual(SetId, Row.Pics.MediaId(), 'set id');
        Assert.AreEqual(Members, Row.Pics.Count(), 'media in the set');
        Assert.AreEqual(Before, TM.Count(), 'Tenant Media rows');
    end;

    [Test]
    procedure MediaSet_ImportStream_NotAPicture_EmptySet_AnswersNull()
    begin
        AssertFailedSetImport(0);
    end;

    [Test]
    procedure MediaSet_ImportStream_NotAPicture_OneMember_AnswersNull()
    begin
        AssertFailedSetImport(1);
    end;

    [Test]
    procedure MediaSet_ImportStream_NotAPicture_TwoMembers_AnswersNull()
    begin
        AssertFailedSetImport(2);
    end;

    local procedure AssertStartRaises(B1: Integer; B2: Integer; B3: Integer; B4: Integer)
    var
        Row: Record "LT MIS Row" temporary;
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Bytes: List of [Integer];
        B: Byte;
        I: Integer;
        Tail: Boolean;
    begin
        Bytes := ListOf(B1, B2, B3, B4);
        for Tail := false to true do begin
            Clear(TempBlob);
            Clear(Row);
            TempBlob.CreateOutStream(OutS);
            foreach I in Bytes do begin
                B := I;
                OutS.Write(B);
            end;
            if Tail then
                OutS.WriteText('zzzzzzzzzzzzzzzz');
            TempBlob.CreateInStream(InS);
            Assert.AreEqual(Rejected, Import(Row, InS, 'image/png', false), StrSubstNo('%1 %2 %3 %4 tail=%5', B1, B2, B3, B4, Tail));
        end;
    end;

    // -1 ends the bytes.
    local procedure ListOf(B1: Integer; B2: Integer; B3: Integer; B4: Integer) Bytes: List of [Integer]
    begin
        if B1 >= 0 then
            Bytes.Add(B1);
        if B2 >= 0 then
            Bytes.Add(B2);
        if B3 >= 0 then
            Bytes.Add(B3);
        if B4 >= 0 then
            Bytes.Add(B4);
    end;

    // Starts of a longer signature, alone and followed by other bytes: PNG, GIF, both TIFF orders, placeable WMF, icon and EMF.
    [Test]
    procedure ImportStream_ImagePng_PartialSignature_Raises()
    begin
        AssertStartRaises(137, 80, -1, -1);
        AssertStartRaises(137, 80, 78, -1);
        AssertStartRaises(137, 80, 0, -1);
        AssertStartRaises(137, 80, 78, 0);
        AssertStartRaises(71, 73, -1, -1);
        AssertStartRaises(71, 73, 70, -1);
        AssertStartRaises(71, 73, 70, 57);
        AssertStartRaises(73, 73, -1, -1);
        AssertStartRaises(73, 73, 42, -1);
        AssertStartRaises(73, 73, 0, -1);
        AssertStartRaises(73, 73, 43, 0);
        AssertStartRaises(77, 77, -1, -1);
        AssertStartRaises(77, 77, 0, -1);
        AssertStartRaises(77, 77, 0, 43);
        AssertStartRaises(77, 77, 0, 0);
        AssertStartRaises(215, 205, -1, -1);
        AssertStartRaises(215, 205, 0, -1);
        AssertStartRaises(215, 205, 198, -1);
        AssertStartRaises(215, 205, 198, 0);
        AssertStartRaises(0, 0, -1, -1);
        AssertStartRaises(0, 0, 0, -1);
        AssertStartRaises(0, 0, 1, -1);
        AssertStartRaises(0, 0, 1, 1);
        AssertStartRaises(1, 0, -1, -1);
        AssertStartRaises(1, 0, 0, -1);
        AssertStartRaises(1, 0, 0, 2);
        AssertStartRaises(1, 1, 0, -1);
    end;

    [Test]
    procedure ImportStream_NotAPicture_TemporaryAndUninsertedRecord_Raise()
    var
        Temp: Record "LT MIS Row" temporary;
        New: Record "LT MIS Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        Temp.Id := 1;
        Temp.Insert();
        TextInto(InS, TempBlob);
        Assert.AreEqual(Rejected, Import(Temp, InS, 'image/png', false), 'temporary');
        Assert.IsFalse(Temp.Pic.HasValue(), 'temporary has value');
        New.Id := 44;
        TextInto(InS, TempBlob);
        Assert.AreEqual(Rejected, Import(New, InS, 'image/png', false), 'uninserted');
    end;

    [Test]
    procedure ImportStream_NotAPicture_EmptyDescription_Raises()
    var
        Row: Record "LT MIS Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        NewRow(Row);
        TextInto(InS, TempBlob);
        ClearLastError();
        Assert.IsTrue(IsNullGuid(Row.Pic.ImportStream(InS, '', 'image/png')), 'media id');
        Assert.AreEqual(NotAnImage, GetLastErrorText(), 'text');
        Assert.AreEqual('ImageLoadError:Argument', GetLastErrorCode(), 'code');
    end;

    [Test]
    procedure ImportStream_NotAPicture_StatementForm_Raises()
    var
        Row: Record "LT MIS Row";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        NewRow(Row);
        TextInto(InS, TempBlob);
        asserterror Row.Pic.ImportStream(InS, 'd', 'image/png');
        Assert.AreEqual(NotAnImage, GetLastErrorText(), 'text');
        Assert.AreEqual('ImageLoadError:Argument', GetLastErrorCode(), 'code');
    end;
#endif
}
