// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-data-type
// Scope: in-scope
// Fixtures used: table 74200, codeunit 69160 "Probe Observer", System Application "Base64 Convert" and "Temp Blob"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 56816 "LT StT Media ImportStream"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Fresh(var Rec: Record "LT StT Rec")
    begin
        Rec.DeleteAll();
        Rec.Init();
        Rec.Id := 1;
        Rec.Insert();
    end;

    // a valid 1x1 png
    local procedure PngIn(var TempBlob: Codeunit "Temp Blob"; var Ins: InStream)
    var
        Base64: Codeunit "Base64 Convert";
        Out: OutStream;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(Out);
        Base64.FromBase64('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==', Out);
        TempBlob.CreateInStream(Ins);
    end;

    [Test]
    procedure MediaImportStreamTwoArgs()
    var
        Rec: Record "LT StT Rec";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Ins: InStream;
        Id: Guid;
    begin
        Fresh(Rec);
        PngIn(TempBlob, Ins);
        Id := Rec.Pic.ImportStream(Ins, 'desc');
        Observer.Observe('returned-null', Format(IsNullGuid(Id)));
        Observer.Observe('hasvalue-before-modify', Format(Rec.Pic.HasValue()));
        Rec.Modify();
        Observer.Observe('hasvalue-after-modify', Format(Rec.Pic.HasValue()));
        Observer.Observe('mediaid-equals-returned', Format(Rec.Pic.MediaId() = Id));
        Observer.Expect('returned-null', 'No');
        Observer.Expect('hasvalue-before-modify', 'Yes');
        Observer.Expect('hasvalue-after-modify', 'Yes');
        Observer.Expect('mediaid-equals-returned', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure MediaImportStreamThreeArgs()
    var
        Rec: Record "LT StT Rec";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Ins: InStream;
        Id: Guid;
    begin
        Fresh(Rec);
        PngIn(TempBlob, Ins);
        Id := Rec.Pic.ImportStream(Ins, 'desc', 'image/png');
        Observer.Observe('returned-null', Format(IsNullGuid(Id)));
        Rec.Modify();
        Observer.Observe('hasvalue', Format(Rec.Pic.HasValue()));
        Observer.Observe('mediaid-equals-returned', Format(Rec.Pic.MediaId() = Id));
        Observer.Expect('returned-null', 'No');
        Observer.Expect('hasvalue', 'Yes');
        Observer.Expect('mediaid-equals-returned', 'Yes');
        Observer.Verify();
    end;

    // Corpus issue 668 item 74 (writer br): Media.ImportStream with a MIME type that is not a MIME type ('foo'), an empty one and ones
    // that do not match the png bytes; HasValue and the Tenant Media "Mime Type" afterwards. ImportStream writes Tenant Media, so it is not
    // called in a TryFunction: an import that fails ends its test with the error.
    local procedure BrImportOutcome(MimeType: Text): Text
    var
        Rec: Record "LT StT Rec";
        TenantMedia: Record "Tenant Media";
        TempBlob: Codeunit "Temp Blob";
        Ins: InStream;
        Id: Guid;
        Result: Text;
    begin
        Fresh(Rec);
        PngIn(TempBlob, Ins);
        Id := Rec.Pic.ImportStream(Ins, 'desc', MimeType);
        Result := 'ok|hasvalue=' + Format(Rec.Pic.HasValue()) + '|returned=mediaid:' + Format(Id = Rec.Pic.MediaId());
        if TenantMedia.Get(Rec.Pic.MediaId()) then
            Result += '|mime=' + TenantMedia."Mime Type"
        else
            Result += '|no tenant media row';
        exit(Result);
    end;

    [Test]
    procedure MediaImportStreamMime_Foo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('foo', BrImportOutcome('foo'));
        Observer.Expect('foo', 'ok|hasvalue=Yes|returned=mediaid:Yes|mime=foo');
        Observer.Verify();
    end;

    [Test]
    procedure MediaImportStreamMime_Empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty', BrImportOutcome(''));
        Observer.Expect('empty', 'ok|hasvalue=Yes|returned=mediaid:Yes|mime=image/png');
        Observer.Verify();
    end;

    [Test]
    procedure MediaImportStreamMime_JpegForPngBytes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('image/jpeg', BrImportOutcome('image/jpeg'));
        Observer.Expect('image/jpeg', 'ok|hasvalue=Yes|returned=mediaid:Yes|mime=image/jpeg');
        Observer.Verify();
    end;

    [Test]
    procedure MediaImportStreamMime_TextPlainForPngBytes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('text/plain', BrImportOutcome('text/plain'));
        Observer.Expect('text/plain', 'ok|hasvalue=Yes|returned=mediaid:Yes|mime=text/plain');
        Observer.Verify();
    end;
}
