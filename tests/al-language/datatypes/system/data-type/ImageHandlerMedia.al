// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-introduction
// Scope: in-scope
// Fixtures used: Probe Observer (69160), "LT IH Images" (72991); Base Application "Image Handler Management" (5080), "Tenant Media"
// Probe (al-runner issue 10021): GetImageSizeBlob and GetImageSize on images that went through a Media and a MediaSet field first. Object ids
// 72994 and 72995. A Media import re-encodes PNG as PNG (not the same bytes). JPEG and GIF are stored as PNG on BC 27 and 28 and unchanged
// on BC 29. The size returned by Image Handler Management is the size of the image on every version. Plain text imported into a Media field is
// exported unchanged and gives 1x1.

using System.Media;
using System.Utilities;
using System.Text;

table 72995 "LT IH Media Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Picture; Media) { }
        field(3; Gallery; MediaSet) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

codeunit 72994 "LT IH Media"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure ExportPicture(var Row: Record "LT IH Media Row"; var Target: Codeunit "Temp Blob")
    var
        OutStr: OutStream;
    begin
        Target.CreateOutStream(OutStr);
        Row.Picture.ExportStream(OutStr);
    end;

    local procedure Probe(var Observer: Codeunit "Probe Observer"; ImageName: Text)
    var
        Images: Codeunit "LT IH Images";
        Mgt: Codeunit "Image Handler Management";
        Base64Convert: Codeunit "Base64 Convert";
        Source: Codeunit "Temp Blob";
        Target: Codeunit "Temp Blob";
        Row: Record "LT IH Media Row";
        InStr: InStream;
        ResultIn: InStream;
        Exported: Text;
        Width: Integer;
        Height: Integer;
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Images.Load(ImageName, Source);
        Source.CreateInStream(InStr);
        Row."Entry No." := 1;
        Row.Picture.ImportStream(InStr, ImageName);
        Row.Insert();
        Observer.Observe(ImageName + ' media has value', Format(Row.Picture.HasValue));
        Row.Get(1);
        ExportPicture(Row, Target);
        Target.CreateInStream(ResultIn);
        Exported := Base64Convert.ToBase64(ResultIn);
        Observer.Observe(ImageName + ' exported same bytes as input', Format(Exported = Images.Encoded(ImageName)));
        Observer.Observe(ImageName + ' exported starts with', CopyStr(Exported, 1, 8));
        Observer.Observe(ImageName + ' input starts with', CopyStr(Images.Encoded(ImageName), 1, 8));
        Width := -1;
        Height := -1;
        ClearLastError();
        Ok := Mgt.GetImageSizeBlob(Target, Width, Height);
        Observer.Observe(ImageName + ' GetImageSizeBlob ok', Format(Ok));
        Observer.Observe(ImageName + ' GetImageSizeBlob size', Format(Width) + 'x' + Format(Height));
        if not Ok then
            Observer.ObserveError(ImageName + ' GetImageSizeBlob error');
    end;

    [Test]
    procedure Media_Png_GetImageSizeBlob()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'png8x4');
        Observer.Expect('png8x4 media has value', 'Yes');
        Observer.Expect('png8x4 exported same bytes as input', 'No');
        Observer.Expect('png8x4 exported starts with', 'iVBORw0K');
        Observer.Expect('png8x4 input starts with', 'iVBORw0K');
        Observer.Expect('png8x4 GetImageSizeBlob ok', 'Yes');
        Observer.Expect('png8x4 GetImageSizeBlob size', '8x4');
        Observer.Verify();
    end;

    [Test]
    procedure Media_Jpeg_GetImageSizeBlob()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'jpeg8x4');
        Observer.Expect('jpeg8x4 media has value', 'Yes');
#if BC29PLUS
        Observer.Expect('jpeg8x4 exported same bytes as input', 'Yes');
        Observer.Expect('jpeg8x4 exported starts with', '/9j/4AAQ');
#else
        // Windows BC 28.4 (Windows nightly on master of 2026-12-22, commit 2338c5d05b): the export is not the input's bytes and is still a JPEG.
        Observer.Expect('jpeg8x4 exported same bytes as input', 'No');
        Observer.Expect('jpeg8x4 exported starts with', '/9j/4AAQ');
#endif
        Observer.Expect('jpeg8x4 input starts with', '/9j/4AAQ');
        Observer.Expect('jpeg8x4 GetImageSizeBlob ok', 'Yes');
        Observer.Expect('jpeg8x4 GetImageSizeBlob size', '8x4');
        Observer.Verify();
    end;

    [Test]
    procedure Media_Gif_GetImageSizeBlob()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'gif8x4');
        Observer.Expect('gif8x4 media has value', 'Yes');
#if BC29PLUS
        Observer.Expect('gif8x4 exported same bytes as input', 'Yes');
        Observer.Expect('gif8x4 exported starts with', 'R0lGODdh');
#else
        Observer.Expect('gif8x4 exported same bytes as input', 'No');
        Observer.Expect('gif8x4 exported starts with', 'iVBORw0K');
#endif
        Observer.Expect('gif8x4 input starts with', 'R0lGODdh');
        Observer.Expect('gif8x4 GetImageSizeBlob ok', 'Yes');
        Observer.Expect('gif8x4 GetImageSizeBlob size', '8x4');
        Observer.Verify();
    end;

    [Test]
    procedure Media_Invalid_GetImageSizeBlob()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe(Observer, 'text');
        Observer.Expect('text media has value', 'Yes');
        Observer.Expect('text exported same bytes as input', 'Yes');
        Observer.Expect('text exported starts with', 'dGhpcyBp');
        Observer.Expect('text input starts with', 'dGhpcyBp');
        Observer.Expect('text GetImageSizeBlob ok', 'Yes');
        Observer.Expect('text GetImageSizeBlob size', '1x1');
        Observer.Verify();
    end;

    [Test]
    procedure MediaSet_Png_GetImageSize()
    var
        Observer: Codeunit "Probe Observer";
        Images: Codeunit "LT IH Images";
        Mgt: Codeunit "Image Handler Management";
        Source: Codeunit "Temp Blob";
        Row: Record "LT IH Media Row";
        TenantMedia: Record "Tenant Media";
        InStr: InStream;
        MediaInStr: InStream;
        Width: Integer;
        Height: Integer;
        Ok: Boolean;
    begin
        Row.DeleteAll();
        Images.Load('png4x8', Source);
        Source.CreateInStream(InStr);
        Row."Entry No." := 1;
        Row.Gallery.ImportStream(InStr, 'gallery');
        Row.Insert();
        Row.Get(1);
        Observer.Observe('gallery count', Format(Row.Gallery.Count));
        TenantMedia.Get(Row.Gallery.Item(1));
        TenantMedia.CalcFields(Content);
        Observer.Observe('tenant media content has value', Format(TenantMedia.Content.HasValue));
        TenantMedia.Content.CreateInStream(MediaInStr);
        Width := -1;
        Height := -1;
        Ok := Mgt.GetImageSize(MediaInStr, Width, Height);
        Observer.Observe('GetImageSize ok', Format(Ok));
        Observer.Observe('GetImageSize size', Format(Width) + 'x' + Format(Height));
        Observer.Expect('gallery count', '1');
        Observer.Expect('tenant media content has value', 'Yes');
        Observer.Expect('GetImageSize ok', 'Yes');
        Observer.Expect('GetImageSize size', '4x8');
        Observer.Verify();
    end;
}
