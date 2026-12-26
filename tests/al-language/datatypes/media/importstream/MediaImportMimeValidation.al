// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/media/media-importstream-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained table 69983, codeunits 69984 and 69985 (local objects: the import runs in a codeunit
//        of its own, Codeunit.Run, so that its error is observed and the test goes on)
// Probe: aldevtools/BusinessCentral.AL.Runner#10777 (Media.ImportStream of image/webp passes in the runner on BC 27 and 28; real BC rejects it).
//        Which MIME types and which bytes Media.ImportStream and MediaSet.ImportStream (3 arguments) accept, and what Tenant Media then holds.
// Measured: the Linux CI containers (bc-linux) BC 27.5, 28.5 and 29.0 (a standalone app, 2026-12-13), and the reporter's own repro on Windows sandbox
//        containers BC 27.0.38460, 28.0.54819 and 29.0.54011 (image/webp, valid and truncated: BC 27 and 28 report an error, BC 29 imports).
// Findings (the file asserts what bc-linux 27.5, 28.5 and 29.0 agree on with the Windows reporter and with Y48TenantMediaRows.al):
//   * BC 27 and 28: a MIME type that starts with image/ (any letter case), except image/svg+xml, makes BC load the bytes as a picture; bytes that are no
//     picture give a null media id and the last error 'The media object could not be loaded because it is not a valid image type, such as JPEG, GIF, or PNG.'
//     (ImageLoadError:Argument). Measured only for the call that consumes the return value (it traps the error); the statement form is not measured. PNG, JPEG, GIF, BMP, TIFF and icon files load; a PNG signature alone loads (TestMediaPngImport.al); the first 3 bytes of a
//     JPEG (FF D8 FF) do not. The bytes decide, not the type: PNG bytes declared as image/jpeg import (StTMedia.al MediaImportStreamMime_JpegForPngBytes).
//   * Every other MIME type (image/svg+xml, text/plain, application/octet-stream, application/pdf), the empty MIME type and the 2-argument import do not
//     look at the bytes. Tenant Media "Mime Type" is the MIME type as given.
//   * BC 29: image/webp is not validated (the reporter's Windows run and bc-linux 29.0 agree).
//   * Not asserted: an InStream of a Temp Blob that had CreateOutStream and no write raised 'Media object cannot be imported because the InStream object is empty.'
//     (EmptyMediaStream) on bc-linux 27.5, 28.5 and 29.0, while StTMedia.al MediaImportEmptyStream (an InStream made with no OutStream) raises nothing: the two stream states are a probe of their own.
// Linux suspect, NOT asserted (held for the Windows check): bc-linux 29.0 imports every non-picture bytes declared as image/png, image/jpeg, ...;
//        SaaS BC 29 raises (Y48TenantMediaRows.al Suspect_TM_RowOfOwnImport_ImageMimeOnText). The bytes the 27.5/28.5 containers reject are not asserted on 29.
// BC versions: 27, 28, 29

table 69983 "LT MV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Pics; MediaSet) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 69984 "LT MV Step"
{
    var
        Payload: Text;
        Mime: Text;
        Sets: Boolean;
        RowId: Integer;
        ResultId: Guid;

    procedure SetArgs(NewPayload: Text; NewMime: Text; NewSets: Boolean; NewRowId: Integer)
    begin
        Payload := NewPayload;
        Mime := NewMime;
        Sets := NewSets;
        RowId := NewRowId;
        Clear(ResultId);
    end;

    procedure GetResultId(): Guid
    begin
        exit(ResultId);
    end;

    trigger OnRun()
    var
        Row: Record "LT MV Row";
        TempBlob: Codeunit "Temp Blob";
        Base64: Codeunit "Base64 Convert";
        OutS: OutStream;
        InS: InStream;
    begin
        Row.Init();
        Row.Id := RowId;
        Row.Insert();
        TempBlob.CreateOutStream(OutS);
        if Payload <> '' then
            Base64.FromBase64(Payload, OutS);
        TempBlob.CreateInStream(InS);
        if Sets then
            ResultId := Row.Pics.ImportStream(InS, 'd', Mime)
        else
            ResultId := Row.Pic.ImportStream(InS, 'd', Mime);
        Row.Modify();
    end;
}

codeunit 69985 "LT MV Import Mime"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Counter: Integer;
        NotAnImage: Label 'The media object could not be loaded because it is not a valid image type, such as JPEG, GIF, or PNG.', Locked = true;

    // 'ok|mime=<Tenant Media Mime Type>' when the import made a media, 'NOT-IMAGE' for the not-a-picture error (and a null media id), 'error:<text>|<code>' for any other error.
    local procedure Outcome(Payload: Text; Mime: Text; Sets: Boolean): Text
    var
        Step: Codeunit "LT MV Step";
        TM: Record "Tenant Media";
        TMS: Record "Tenant Media Set";
        MediaId: Guid;
        Err: Text;
    begin
        Counter += 1;
        Step.SetArgs(Payload, Mime, Sets, Counter);
        ClearLastError();
        // BC may keep an error it handled inside the import in GetLastErrorText (an empty MIME type is tried as a picture first and then
        // stored as application/octet-stream), so an error counts only when the import made no media.
        Step.Run();
        Err := GetLastErrorText();
        if IsNullGuid(Step.GetResultId()) and (Err <> '') then begin
            if Err = NotAnImage then
                exit('NOT-IMAGE|' + GetLastErrorCode());
            exit('error:' + Err + '|' + GetLastErrorCode());
        end;
        if Sets then begin
            TMS.SetRange(ID, Step.GetResultId());
            if not TMS.FindFirst() then
                exit('ok|no set row');
            MediaId := TMS."Media ID".MediaId();
        end else
            MediaId := Step.GetResultId();
        if not TM.Get(MediaId) then
            exit('ok|no media row');
        exit('ok|mime=' + TM."Mime Type");
    end;

    local procedure Cell(Payload: Text; PayloadName: Text; Mime: Text; Sets: Boolean; Expected: Text; var Observer: Codeunit "Probe Observer")
    var
        Name: Text;
    begin
        Name := PayloadName + ' / ' + Mime;
        if Sets then
            Name := 'set ' + Name;
        Observer.Observe(Name, Outcome(Payload, Mime, Sets));
        Observer.Expect(Name, Expected);
    end;
    var
        Ppng: Label 'iVBORw0KGgoAAAANSUhEUgAAAAIAAAACCAIAAAD91JpzAAAAFklEQVR4nGM8IWfDwMDAxMDAwMDAAAAOTgEmR2hJIgAAAABJRU5ErkJggg==', Locked = true;
        Pjpeg: Label '/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDABALDA4MChAODQ4SERATGCgaGBYWGDEjJR0oOjM9PDkzODdASFxOQERXRTc4UG1RV19iZ2hnPk1xeXBkeFxlZ2P/2wBDARESEhgVGC8aGi9jQjhCY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2NjY2P/wAARCAACAAIDASIAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwDJooorA+nP/9k=', Locked = true;
        Pgif: Label 'R0lGODdhAgACAIEAAMgePAAAAAAAAAAAACwAAAAAAgACAAAIBgABCAQQEAA7', Locked = true;
        Pbmp: Label 'Qk1GAAAAAAAAADYAAAAoAAAAAgAAAAIAAAABABgAAAAAABAAAADEDgAAxA4AAAAAAAAAAAAAPB7IPB7IAAA8Hsg8HsgAAA==', Locked = true;
        Ptiff: Label 'SUkqAAgAAAAKAAABBAABAAAAAgAAAAEBBAABAAAAAgAAAAIBAwADAAAAhgAAAAMBAwABAAAAAQAAAAYBAwABAAAAAgAAABEBBAABAAAAjAAAABUBAwABAAAAAwAAABYBBAABAAAAAgAAABcBBAABAAAADAAAABwBAwABAAAAAQAAAAAAAAAIAAgACADIHjzIHjzIHjzIHjw=', Locked = true;
        Picon: Label 'AAABAAEAEBAAAAAAIABSAAAAFgAAAIlQTkcNChoKAAAADUlIRFIAAAAQAAAAEAgCAAAAkJFoNgAAABlJREFUeJxjPCFnw0AKYCJJ9aiGUQ1DSgMAqqUBQiClls0AAAAASUVORK5CYII=', Locked = true;
        Psvg: Label 'PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHdpZHRoPSI0IiBoZWlnaHQ9IjMiPjxyZWN0IHdpZHRoPSI0IiBoZWlnaHQ9IjMiIGZpbGw9InJlZCIvPjwvc3ZnPg==', Locked = true;
        Ptext: Label 'dGhpcyBpcyBub3QgYW4gaW1hZ2UsIGp1c3QgcGxhaW4gdGV4dCBieXRlcw==', Locked = true;
        Prandom: Label 'pU3KGCUwux1tEyze1iN7LtkeP3IfyxlxF0SU1kk8nVw0YL4xIB5p/tqg7ui5mX9cfCmZ/a/lkyU81lSvTfrXFA==', Locked = true;
        Ppngsig: Label 'iVBORw0KGgo=', Locked = true;
        Pjpegsig: Label '/9j/', Locked = true;
        Pwebptrunc: Label 'UklGRoARAQBXRUJQVlA4WAoAAAAoAAAAHwMA3wMASUNDUKgBAAAAAAGobGNtcwIQAABtbnRyUkdCIFhZWiAH3AABABkAAwApADlhY3NwQVBQTAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA9tYAAQAAAADTLWxj', Locked = true;
        Pwebp: Label 'UklGRh4AAABXRUJQVlA4TBEAAAAvAAAAAAfQ//73v/+BiOh/AAA=', Locked = true;

#if not BC29PLUS
    [Test]
    procedure Media_ImportStream_ImageMime_NotAPicture_ReturnsNullAndSetsLastError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Ptext, 'text', 'image/png', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Ptext, 'text', 'image/jpeg', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Ptext, 'text', 'image/gif', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Ptext, 'text', 'image/bmp', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Ptext, 'text', 'image/tiff', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Ptext, 'text', 'image/webp', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Ptext, 'text', 'image/x-icon', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Ptext, 'text', 'IMAGE/PNG', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Prandom, 'random', 'image/png', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Prandom, 'random', 'image/jpeg', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Prandom, 'random', 'image/gif', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Prandom, 'random', 'image/bmp', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Prandom, 'random', 'image/tiff', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Prandom, 'random', 'image/webp', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Prandom, 'random', 'image/x-icon', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Prandom, 'random', 'IMAGE/PNG', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Psvg, 'svg', 'image/png', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Psvg, 'svg', 'image/jpeg', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Psvg, 'svg', 'image/gif', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Psvg, 'svg', 'image/bmp', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Psvg, 'svg', 'image/tiff', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Psvg, 'svg', 'image/webp', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Psvg, 'svg', 'image/x-icon', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Psvg, 'svg', 'IMAGE/PNG', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebp, 'webp', 'image/png', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebp, 'webp', 'image/jpeg', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebp, 'webp', 'image/gif', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebp, 'webp', 'image/bmp', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebp, 'webp', 'image/tiff', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebp, 'webp', 'image/webp', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebp, 'webp', 'image/x-icon', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebp, 'webp', 'IMAGE/PNG', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebptrunc, 'webptrunc', 'image/png', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebptrunc, 'webptrunc', 'image/jpeg', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebptrunc, 'webptrunc', 'image/gif', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebptrunc, 'webptrunc', 'image/bmp', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebptrunc, 'webptrunc', 'image/tiff', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebptrunc, 'webptrunc', 'image/webp', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebptrunc, 'webptrunc', 'image/x-icon', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebptrunc, 'webptrunc', 'IMAGE/PNG', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pjpegsig, 'jpegsig', 'image/png', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pjpegsig, 'jpegsig', 'image/jpeg', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pjpegsig, 'jpegsig', 'image/gif', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pjpegsig, 'jpegsig', 'image/bmp', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pjpegsig, 'jpegsig', 'image/tiff', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pjpegsig, 'jpegsig', 'image/webp', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pjpegsig, 'jpegsig', 'image/x-icon', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pjpegsig, 'jpegsig', 'IMAGE/PNG', false, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Observer.Verify();
    end;

    [Test]
    procedure MediaSet_ImportStream_ImageMime_NotAPicture_ReturnsNullAndSetsLastError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Ptext, 'text', 'image/png', true, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Ptext, 'text', 'image/jpeg', true, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Ptext, 'text', 'image/gif', true, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Ptext, 'text', 'image/bmp', true, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Ptext, 'text', 'image/tiff', true, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Ptext, 'text', 'image/webp', true, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Ptext, 'text', 'image/x-icon', true, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Ptext, 'text', 'IMAGE/PNG', true, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebp, 'webp', 'image/png', true, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebp, 'webp', 'image/jpeg', true, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebp, 'webp', 'image/gif', true, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebp, 'webp', 'image/bmp', true, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebp, 'webp', 'image/tiff', true, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebp, 'webp', 'image/webp', true, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebp, 'webp', 'image/x-icon', true, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Cell(Pwebp, 'webp', 'IMAGE/PNG', true, 'NOT-IMAGE|ImageLoadError:Argument', Observer);
        Observer.Verify();
    end;
#endif

#if BC29PLUS
    [Test]
    procedure Media_ImportStream_Webp_NotValidated_Bc29()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Pwebp, 'webp', 'image/webp', false, 'ok|mime=image/webp', Observer);
        Cell(Pwebptrunc, 'webptrunc', 'image/webp', false, 'ok|mime=image/webp', Observer);
        Cell(Pwebp, 'webp', 'image/webp', true, 'ok|mime=image/webp', Observer);
        Cell(Pwebptrunc, 'webptrunc', 'image/webp', true, 'ok|mime=image/webp', Observer);
        Observer.Verify();
    end;
#endif

    [Test]
    procedure Media_ImportStream_ImageMime_Picture_KeepsTheGivenMimeType()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Ppng, 'png', 'image/png', false, 'ok|mime=image/png', Observer);
        Cell(Ppng, 'png', 'image/jpeg', false, 'ok|mime=image/jpeg', Observer);
        Cell(Ppng, 'png', 'image/gif', false, 'ok|mime=image/gif', Observer);
        Cell(Ppng, 'png', 'image/bmp', false, 'ok|mime=image/bmp', Observer);
        Cell(Ppng, 'png', 'image/tiff', false, 'ok|mime=image/tiff', Observer);
        Cell(Ppng, 'png', 'image/x-icon', false, 'ok|mime=image/x-icon', Observer);
        Cell(Ppng, 'png', 'IMAGE/PNG', false, 'ok|mime=IMAGE/PNG', Observer);
        Cell(Pjpeg, 'jpeg', 'image/png', false, 'ok|mime=image/png', Observer);
        Cell(Pjpeg, 'jpeg', 'image/jpeg', false, 'ok|mime=image/jpeg', Observer);
        Cell(Pjpeg, 'jpeg', 'image/gif', false, 'ok|mime=image/gif', Observer);
        Cell(Pjpeg, 'jpeg', 'image/bmp', false, 'ok|mime=image/bmp', Observer);
        Cell(Pjpeg, 'jpeg', 'image/tiff', false, 'ok|mime=image/tiff', Observer);
        Cell(Pjpeg, 'jpeg', 'image/x-icon', false, 'ok|mime=image/x-icon', Observer);
        Cell(Pjpeg, 'jpeg', 'IMAGE/PNG', false, 'ok|mime=IMAGE/PNG', Observer);
        Cell(Pgif, 'gif', 'image/png', false, 'ok|mime=image/png', Observer);
        Cell(Pgif, 'gif', 'image/jpeg', false, 'ok|mime=image/jpeg', Observer);
        Cell(Pgif, 'gif', 'image/gif', false, 'ok|mime=image/gif', Observer);
        Cell(Pgif, 'gif', 'image/bmp', false, 'ok|mime=image/bmp', Observer);
        Cell(Pgif, 'gif', 'image/tiff', false, 'ok|mime=image/tiff', Observer);
        Cell(Pgif, 'gif', 'image/x-icon', false, 'ok|mime=image/x-icon', Observer);
        Cell(Pgif, 'gif', 'IMAGE/PNG', false, 'ok|mime=IMAGE/PNG', Observer);
        Cell(Pbmp, 'bmp', 'image/png', false, 'ok|mime=image/png', Observer);
        Cell(Pbmp, 'bmp', 'image/jpeg', false, 'ok|mime=image/jpeg', Observer);
        Cell(Pbmp, 'bmp', 'image/gif', false, 'ok|mime=image/gif', Observer);
        Cell(Pbmp, 'bmp', 'image/bmp', false, 'ok|mime=image/bmp', Observer);
        Cell(Pbmp, 'bmp', 'image/tiff', false, 'ok|mime=image/tiff', Observer);
        Cell(Pbmp, 'bmp', 'image/x-icon', false, 'ok|mime=image/x-icon', Observer);
        Cell(Pbmp, 'bmp', 'IMAGE/PNG', false, 'ok|mime=IMAGE/PNG', Observer);
        Cell(Ptiff, 'tiff', 'image/png', false, 'ok|mime=image/png', Observer);
        Cell(Ptiff, 'tiff', 'image/jpeg', false, 'ok|mime=image/jpeg', Observer);
        Cell(Ptiff, 'tiff', 'image/gif', false, 'ok|mime=image/gif', Observer);
        Cell(Ptiff, 'tiff', 'image/bmp', false, 'ok|mime=image/bmp', Observer);
        Cell(Ptiff, 'tiff', 'image/tiff', false, 'ok|mime=image/tiff', Observer);
        Cell(Ptiff, 'tiff', 'image/x-icon', false, 'ok|mime=image/x-icon', Observer);
        Cell(Ptiff, 'tiff', 'IMAGE/PNG', false, 'ok|mime=IMAGE/PNG', Observer);
        Cell(Picon, 'icon', 'image/png', false, 'ok|mime=image/png', Observer);
        Cell(Picon, 'icon', 'image/jpeg', false, 'ok|mime=image/jpeg', Observer);
        Cell(Picon, 'icon', 'image/gif', false, 'ok|mime=image/gif', Observer);
        Cell(Picon, 'icon', 'image/bmp', false, 'ok|mime=image/bmp', Observer);
        Cell(Picon, 'icon', 'image/tiff', false, 'ok|mime=image/tiff', Observer);
        Cell(Picon, 'icon', 'image/x-icon', false, 'ok|mime=image/x-icon', Observer);
        Cell(Picon, 'icon', 'IMAGE/PNG', false, 'ok|mime=IMAGE/PNG', Observer);
        Observer.Verify();
    end;

    [Test]
    procedure MediaSet_ImportStream_ImageMime_Picture_KeepsTheGivenMimeType()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Ppng, 'png', 'image/png', true, 'ok|mime=image/png', Observer);
        Cell(Ppng, 'png', 'image/jpeg', true, 'ok|mime=image/jpeg', Observer);
        Cell(Ppng, 'png', 'image/gif', true, 'ok|mime=image/gif', Observer);
        Cell(Ppng, 'png', 'image/bmp', true, 'ok|mime=image/bmp', Observer);
        Cell(Ppng, 'png', 'image/tiff', true, 'ok|mime=image/tiff', Observer);
        Cell(Ppng, 'png', 'image/x-icon', true, 'ok|mime=image/x-icon', Observer);
        Cell(Ppng, 'png', 'IMAGE/PNG', true, 'ok|mime=IMAGE/PNG', Observer);
        Cell(Pjpeg, 'jpeg', 'image/png', true, 'ok|mime=image/png', Observer);
        Cell(Pjpeg, 'jpeg', 'image/jpeg', true, 'ok|mime=image/jpeg', Observer);
        Cell(Pjpeg, 'jpeg', 'image/gif', true, 'ok|mime=image/gif', Observer);
        Cell(Pjpeg, 'jpeg', 'image/bmp', true, 'ok|mime=image/bmp', Observer);
        Cell(Pjpeg, 'jpeg', 'image/tiff', true, 'ok|mime=image/tiff', Observer);
        Cell(Pjpeg, 'jpeg', 'image/x-icon', true, 'ok|mime=image/x-icon', Observer);
        Cell(Pjpeg, 'jpeg', 'IMAGE/PNG', true, 'ok|mime=IMAGE/PNG', Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Media_ImportStream_OtherMime_NeverLooksAtTheBytes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Ptext, 'text', 'image/svg+xml', false, 'ok|mime=image/svg+xml', Observer);
        Cell(Ptext, 'text', 'text/plain', false, 'ok|mime=text/plain', Observer);
        Cell(Ptext, 'text', 'application/octet-stream', false, 'ok|mime=application/octet-stream', Observer);
        Cell(Ptext, 'text', 'application/pdf', false, 'ok|mime=application/pdf', Observer);
        Cell(Prandom, 'random', 'image/svg+xml', false, 'ok|mime=image/svg+xml', Observer);
        Cell(Prandom, 'random', 'text/plain', false, 'ok|mime=text/plain', Observer);
        Cell(Prandom, 'random', 'application/octet-stream', false, 'ok|mime=application/octet-stream', Observer);
        Cell(Prandom, 'random', 'application/pdf', false, 'ok|mime=application/pdf', Observer);
        Cell(Psvg, 'svg', 'image/svg+xml', false, 'ok|mime=image/svg+xml', Observer);
        Cell(Psvg, 'svg', 'text/plain', false, 'ok|mime=text/plain', Observer);
        Cell(Psvg, 'svg', 'application/octet-stream', false, 'ok|mime=application/octet-stream', Observer);
        Cell(Psvg, 'svg', 'application/pdf', false, 'ok|mime=application/pdf', Observer);
        Cell(Pwebp, 'webp', 'image/svg+xml', false, 'ok|mime=image/svg+xml', Observer);
        Cell(Pwebp, 'webp', 'text/plain', false, 'ok|mime=text/plain', Observer);
        Cell(Pwebp, 'webp', 'application/octet-stream', false, 'ok|mime=application/octet-stream', Observer);
        Cell(Pwebp, 'webp', 'application/pdf', false, 'ok|mime=application/pdf', Observer);
        Cell(Pwebptrunc, 'webptrunc', 'image/svg+xml', false, 'ok|mime=image/svg+xml', Observer);
        Cell(Pwebptrunc, 'webptrunc', 'text/plain', false, 'ok|mime=text/plain', Observer);
        Cell(Pwebptrunc, 'webptrunc', 'application/octet-stream', false, 'ok|mime=application/octet-stream', Observer);
        Cell(Pwebptrunc, 'webptrunc', 'application/pdf', false, 'ok|mime=application/pdf', Observer);
        Cell(Pjpegsig, 'jpegsig', 'image/svg+xml', false, 'ok|mime=image/svg+xml', Observer);
        Cell(Pjpegsig, 'jpegsig', 'text/plain', false, 'ok|mime=text/plain', Observer);
        Cell(Pjpegsig, 'jpegsig', 'application/octet-stream', false, 'ok|mime=application/octet-stream', Observer);
        Cell(Pjpegsig, 'jpegsig', 'application/pdf', false, 'ok|mime=application/pdf', Observer);
        Cell(Ppng, 'png', 'image/svg+xml', false, 'ok|mime=image/svg+xml', Observer);
        Cell(Ppng, 'png', 'text/plain', false, 'ok|mime=text/plain', Observer);
        Cell(Ppng, 'png', 'application/octet-stream', false, 'ok|mime=application/octet-stream', Observer);
        Cell(Ppng, 'png', 'application/pdf', false, 'ok|mime=application/pdf', Observer);
        Cell(Ppngsig, 'pngsig', 'image/svg+xml', false, 'ok|mime=image/svg+xml', Observer);
        Cell(Ppngsig, 'pngsig', 'text/plain', false, 'ok|mime=text/plain', Observer);
        Cell(Ppngsig, 'pngsig', 'application/octet-stream', false, 'ok|mime=application/octet-stream', Observer);
        Cell(Ppngsig, 'pngsig', 'application/pdf', false, 'ok|mime=application/pdf', Observer);
        Observer.Verify();
    end;

    [Test]
    procedure MediaSet_ImportStream_OtherMime_NeverLooksAtTheBytes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Ptext, 'text', 'image/svg+xml', true, 'ok|mime=image/svg+xml', Observer);
        Cell(Ptext, 'text', 'text/plain', true, 'ok|mime=text/plain', Observer);
        Cell(Ptext, 'text', 'application/octet-stream', true, 'ok|mime=application/octet-stream', Observer);
        Cell(Ptext, 'text', 'application/pdf', true, 'ok|mime=application/pdf', Observer);
        Cell(Pwebp, 'webp', 'image/svg+xml', true, 'ok|mime=image/svg+xml', Observer);
        Cell(Pwebp, 'webp', 'text/plain', true, 'ok|mime=text/plain', Observer);
        Cell(Pwebp, 'webp', 'application/octet-stream', true, 'ok|mime=application/octet-stream', Observer);
        Cell(Pwebp, 'webp', 'application/pdf', true, 'ok|mime=application/pdf', Observer);
        Observer.Verify();
    end;

    [Test]
    procedure Media_ImportStream_EmptyMime_NonPictureBytes_IsOctetStream()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Ptext, 'text', '', false, 'ok|mime=application/octet-stream', Observer);
        Cell(Prandom, 'random', '', false, 'ok|mime=application/octet-stream', Observer);
        Cell(Psvg, 'svg', '', false, 'ok|mime=application/octet-stream', Observer);
        Cell(Pwebp, 'webp', '', false, 'ok|mime=application/octet-stream', Observer);
        Cell(Pwebptrunc, 'webptrunc', '', false, 'ok|mime=application/octet-stream', Observer);
        Cell(Pjpegsig, 'jpegsig', '', false, 'ok|mime=application/octet-stream', Observer);
        Observer.Verify();
    end;
}
