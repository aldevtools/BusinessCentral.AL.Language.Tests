// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope (OnPrem app: the Published Application table is OnPrem)
// Fixtures used: Probe Observer (codeunit 69160); the cross-app fixtures tests/al-language-xapp-logo-* (one app per logo, no object, the
//   logo declared in app.json; CONTRIBUTING.md, "Multi-app fixtures"). The SHA-256 of each logo file is in a label below.
// Probe (outside issue al-runner 8061, measured by its reporter on BC 28.5 with 8 logo shapes and Logo.ExportStream; the 8 shapes are
//   the cells r01 to r08, the same files): what BC stores for the logo of an app that declares a picture in app.json. The reporter's
//   cells hold some facts constant (a 16 x 8 baseline JPEG with 3 components, the Media row and Logo.ExportStream as the readers, the
//   manifest as the store). The other cells change one fact each:
//   - the header segments before the first quantization table: none, Exif only, JFIF + ICC profile (APP2), as the reporter's
//     Exif / Ducky / Adobe / second APP1 / JFIF + Exif variants (h1 to h3, r01 to r04);
//   - the encoding: progressive, grayscale (1 component), CMYK (4 components), 4:2:0 subsampling (e1 to e4);
//   - the size: 1 x 1 and 17 x 9 next to 8 x 8, 16 x 8 and 64 x 40 (s1, s2, r05, r07, r08);
//   - the format: PNG (RGBA, RGB, palette, interlaced), GIF and BMP (r06, p1 to p3, f1, f2);
//   - the file name against the bytes: JPEG bytes named logo.png, PNG bytes named logo.jpg, a .jpeg name (x1 to x3);
//   - no logo at all (n1).
//   The reader changes the same way: the Media row (LTUSAppLogoMatrixRead), Logo.ExportStream (LTUSAppLogoMatrixExport) and an own
//   Media field that imports the exported bytes with Media.ImportStream (LTUSAppLogoMatrixImport).
// What BC did (BC on Linux 27.5, 28.5 and 29.0, standalone app on the local observe host, 2026-12-15; the PR run of this branch is the
//   evidence):
//   - The Media row of the logo holds the bytes of the file unchanged, for every JPEG, PNG, GIF and BMP above (SHA-256 equal), and the
//     Height and Width of the picture frame (Height first: a 16 x 8 file has Height 8, Width 16). The other columns are the same for
//     every logo: empty Description and File Name, no company, no user, no token, no expiration, Prohibit Cache No.
//   - Logo.ExportStream returns true and the same bytes. The app without a logo: Logo.HasValue No, no Media row, ExportStream false.
//   - The Mime Type follows the bytes, not the file name: JPEG bytes named logo.png give image/jpeg, PNG bytes named logo.jpg give
//     image/png. Format and Height / Width do not depend on the header segments, the encoding, the size or the file name.
//   - A JPEG, GIF or BMP logo of an app is accepted at publish; a WebP logo is refused at publish ("The media object 'logo.webp' could
//     not be loaded because it is not a valid image type, such as JPEG, GIF, or PNG." on 27.5, 28.5 and 29.0; not a test, an app that
//     fails to publish breaks the whole run).
// Host dependent (BC on Linux 27.5 and 28.5 against 29.0). These cells are observed but not asserted on 27 and 28 (Observer.Ignore):
//   - Mime Type of the logo Media row: BC on Linux 27.5 and 28.5 give image/png for every picture, JPEG, GIF and BMP included; BC on Linux
//     29.0 gives image/jpeg, image/png, image/gif and image/bmp (asserted under BC29PLUS). The reporter measured image/jpeg for every
//     JPEG and image/png for the PNG on BC 28.5.54151.58075 and 28.5.54976.59776 (Windows containers, al-runner issue 8061, JFIF 8 x 8
//     and 16 x 8, Exif, Ducky, Adobe, two APP1, 64 x 40); the corpus header of UsAppLogoJpegSizes.al has Windows 27.5 and 29.0
//     image/jpeg. So image/jpeg is the value of BC on Windows on 27 and 28 too; BC on Linux 27 and 28 report image/png (a known BC on Linux difference,
//     BC on Linux issue 240). No test pins the Windows value for 27 and 28.
//   - Media.ImportStream into an own Media field (the exported bytes of the logo, the 2-argument form with a text description): BC on
//     Linux 27.5 and 28.5 re-encode every picture to a PNG (Mime Type image/png, other length); BC on Linux 29.0 keeps JPEG, GIF and BMP
//     bytes and re-encodes PNG files (143 bytes become 131 for the RGBA PNG). Windows rewrites 3 bytes of the JFIF header on import
//     (UsAppLogoJpegSizes.al). So the Mime Type (27 and 28), the length, the equality with the file and the differing bytes are host
//     dependent and are not asserted; the Height and Width of the stored picture and the columns are the same on every host and version.
// Not measured: more than one picture per shape; other APPn segments than APP0, APP1, APP2, APP12 and APP14; a 12-bit JPEG; JPEG
//   with restart markers; the logo of a dependency that is published global; the Guided Experience icon of these logos (see
//   UsAppLogoJpegSizes.al for the sizes that are pinned there); Media.ImportStream with another description form or a MIME type;
//   Logo.ExportFile; BC on Windows 27.5 and 29.0 for these fixtures (only the reporter's 28.5 and the Windows readings of UsAppLogoJpegSizes.al).
// BC versions: 27, 28, 29
table 98088 "LT US Logo Import"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer)
        {
        }
        field(2; Pic; Media)
        {
        }
    }

    keys
    {
        key(PK; Id)
        {
            Clustered = true;
        }
    }
}

codeunit 98087 "LT US App Logo Matrix Import"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        AppR01Id: Label 'cdb1b04c-a503-5c1b-8b58-b89e8ea50bd0', Locked = true;
        AppR02Id: Label 'fec8a08b-43d8-5c42-84ce-1ed95ec353d3', Locked = true;
        AppR03Id: Label '04651dd4-a316-57b1-930c-2c54752f09df', Locked = true;
        AppR04Id: Label 'fb75aa43-f2ca-5467-b9ea-252eb0c1020f', Locked = true;
        AppR05Id: Label 'eef903d5-686c-5403-983c-d9dd21f02e22', Locked = true;
        AppR06Id: Label 'e36a3a24-0e52-5d49-93bd-f274ad47d018', Locked = true;
        AppR07Id: Label '98bb8575-6212-5c07-b404-4471d948989a', Locked = true;
        AppR08Id: Label '7916b5c2-fd25-5756-a609-017a704b5d7e', Locked = true;
        AppH1Id: Label '2e0e963c-1cba-5cae-8fd0-9c5e50fd17a2', Locked = true;
        AppH2Id: Label '5b22ffe4-6762-57d8-8b19-01b97b64fc2f', Locked = true;
        AppH3Id: Label 'e156a8af-f0ae-5683-b064-463547e704dd', Locked = true;
        AppE1Id: Label '76292241-56fd-5738-a685-0c2b26c314ad', Locked = true;
        AppE2Id: Label '7008dc2a-e0ba-5cfa-9b4d-1b8c404c594d', Locked = true;
        AppE3Id: Label '2e410e05-412f-5139-9ca2-4355d6591665', Locked = true;
        AppE4Id: Label 'b0be181c-e75b-53af-8613-9a51ad5a4a3f', Locked = true;
        AppS1Id: Label 'a86721b5-6f82-55dc-8c59-fe284cf57b84', Locked = true;
        AppS2Id: Label '7b6e0d3f-ffad-522a-ad12-a88d373b7478', Locked = true;
        AppP1Id: Label '2e802634-8eaa-512b-b711-30df864e15e6', Locked = true;
        AppP2Id: Label '6fac7892-3380-508b-87a3-5633291d03eb', Locked = true;
        AppP3Id: Label 'ab9abcdd-4153-507f-8b95-9a29b1ea4478', Locked = true;
        AppF1Id: Label '49ba8c6d-d064-58a9-b745-9a56181a49f6', Locked = true;
        AppF2Id: Label '47e1483f-c0b0-5bb6-8196-17da234410c6', Locked = true;
        AppX1Id: Label '9f0f12ea-1d67-5ec6-8932-d5811cf17669', Locked = true;
        AppX2Id: Label '56843b89-7b06-5fbd-b65c-7e65b77a0ec0', Locked = true;
        AppX3Id: Label '3f9f2dcd-c27e-5265-b0d0-e42eac9c6f5b', Locked = true;
        AppN1Id: Label 'ee3d9506-20f1-50df-a8af-3779bc27a8f0', Locked = true;
        ShaR01: Label 'd9443ddc63ac9d16472e6e4adbbbc329950df8b51f68cc213cec06699866efc3', Locked = true;
        ShaR02: Label '34c7429376458f6798491602fb199047283d48bc9c2aceb66623122753e5e402', Locked = true;
        ShaR03: Label '049e5ab150ded59009d15d8b918f76b56c8e64134a535b732d4d54bca5e9a99c', Locked = true;
        ShaR04: Label '95033f6b0a4a4ca1bd8dd13073d50299da1d45470fba823309e7e16ff1a71ed3', Locked = true;
        ShaR05: Label '1d6c0d244803d2f6626fc44e15773db66a3d4fb9688a48ca87efaa12c1aafd5f', Locked = true;
        ShaR06: Label 'fa68c93eeb2fe9f1685c3e07b001f2442fdf7ad55da72d965d42ed98501abeda', Locked = true;
        ShaR07: Label 'c10fe4b9732397aa1f2ebd639cb32e0048411aa76502ad56d86d74e86d8371e9', Locked = true;
        ShaR08: Label '48f37dd851da550de550ce25f7ba076657ed51500037a3b536ee8fbcb202f566', Locked = true;
        ShaH1: Label 'bdb746877d468ace5e1641c2847ef0f0b9e35b65d732f59add256d75164ad615', Locked = true;
        ShaH2: Label '986d6bdd95b23b4f76acd52a80e4e53214792d2e307c03cbce28f8962c278699', Locked = true;
        ShaH3: Label '91c23a146547cfc8bc2b1656570b2c95c54dba352eebd30ba8ce2714a7754408', Locked = true;
        ShaE1: Label '729e18e327bfbb6980cf26055a4764ce7c9fe77161f17a16282cb8bff73d2f10', Locked = true;
        ShaE2: Label '603f23b26e9f329b069f16a1ca54dee1e5852dd4aa6be9a634f6882d62070939', Locked = true;
        ShaE3: Label 'a979eec70bc6afc467104804218adb7226d26c034a96efef4923648201fa5dd5', Locked = true;
        ShaE4: Label '4d974f906b50fdca79918c5fa83c564a04a290ab4491cf8a4cec91c80e64090b', Locked = true;
        ShaS1: Label 'd92a992b003f81e8529746529cbd6fc12d72ba52e4c91d7c9f7c0b655523b5ed', Locked = true;
        ShaS2: Label '1096d6454d0c4a4d725c3a9494e37dce7ab84588bb8f88d1f8ae039a63376c35', Locked = true;
        ShaP1: Label 'a42f17b57db0ead6d922832f10da7b6a3441cffa18529ffe2d8e892c72d35dcf', Locked = true;
        ShaP2: Label '1bd9412340af0db0b6890d0dab3909c75917d31c32d2901e14179c4fc8ac1fae', Locked = true;
        ShaP3: Label 'a81fa8b9a2114f8bba6ccca49a4766d1ee0db91b81da03c966bcef6362a42325', Locked = true;
        ShaF1: Label '71771a81c97de4baf16f27d0e49bcfcaf12b1aa93030fd62bd29b6d755e3e20e', Locked = true;
        ShaF2: Label '7cbcfb8c2f809650ef3da27f16fa8042963b008a93d2e58098ef183616313b4e', Locked = true;
        ShaX1: Label 'bbd6480ec68c0cbb2d8769deb54beeb0ebe5611f5bbde8745be4514955ff9b1e', Locked = true;
        ShaX2: Label '0b8854791d549bebf3d6847bc7716e3871c1426eea0c5e1af47f8bbbf09a0a19', Locked = true;
        ShaX3: Label 'bbd6480ec68c0cbb2d8769deb54beeb0ebe5611f5bbde8745be4514955ff9b1e', Locked = true;

    local procedure Sha256Of(var TempBlob: Codeunit "Temp Blob"): Text
    var
        Crypto: Codeunit "Cryptography Management";
        InS: InStream;
    begin
        TempBlob.CreateInStream(InS);
        exit(LowerCase(Crypto.GenerateHash(InS, 2)));
    end;

    // Every column of a Media or Tenant Media row except Mime Type (observed on its own, host dependent). Blob, Guid and DateTime
    // columns give only whether they hold a value; Company Name, Creating User and Security Token only whether they are empty
    // (no company or user values in the corpus).
    local procedure ColumnDump(Ref: RecordRef): Text
    var
        Fld: FieldRef;
        Index: Integer;
        Result: Text;
    begin
        for Index := 1 to Ref.FieldCount() do begin
            Fld := Ref.FieldIndex(Index);
            case true of
                Fld.Name() = 'Mime Type':
                    ;
                Fld.Type() = FieldType::Blob:
                    Result += Fld.Name() + '=<blob>;';
                Fld.Type() = FieldType::Guid:
                    Result += Fld.Name() + '=<guid null=' + Format(IsNullGuid(Fld.Value())) + '>;';
                Fld.Type() = FieldType::DateTime:
                    Result += Fld.Name() + '=<datetime empty=' + Format(Format(Fld.Value()) = '') + '>;';
                Fld.Name() in ['Company Name', 'Creating User', 'Security Token']:
                    Result += Fld.Name() + '=<empty=' + Format(Format(Fld.Value()) = '') + '>;';
                else
                    Result += Fld.Name() + '=' + Format(Fld.Value()) + ';';
            end;
        end;
        exit(Result);
    end;

    // Lists the 1-based positions where A and B differ as position:byte of A/byte of B (at most 12), then the count.
    local procedure Differences(var A: Codeunit "Temp Blob"; var B: Codeunit "Temp Blob"): Text
    var
        InA: InStream;
        InB: InStream;
        ByteA: Byte;
        ByteB: Byte;
        IntA: Integer;
        IntB: Integer;
        Position: Integer;
        Count: Integer;
        Result: Text;
    begin
        if A.Length() <> B.Length() then
            exit(StrSubstNo('lengths %1 vs %2', A.Length(), B.Length()));
        A.CreateInStream(InA);
        B.CreateInStream(InB);
        while not InA.EOS() do begin
            Position += 1;
            InA.Read(ByteA);
            InB.Read(ByteB);
            if ByteA <> ByteB then begin
                Count += 1;
                IntA := ByteA;
                IntB := ByteB;
                if Count <= 12 then
                    Result += StrSubstNo('%1:%2/%3 ', Position, IntA, IntB);
            end;
        end;
        exit(Result + StrSubstNo('count %1', Count));
    end;

    local procedure ObserveImport(var Observer: Codeunit "Probe Observer"; AppIdText: Text; Sha: Text)
    var
        App: Record "Published Application";
        Target: Record "LT US Logo Import";
        TenantMedia: Record "Tenant Media";
        Source: Codeunit "Temp Blob";
        Stored: Codeunit "Temp Blob";
        Ref: RecordRef;
        InS: InStream;
        OutS: OutStream;
        Id: Guid;
        ImportedId: Guid;
    begin
        Evaluate(Id, AppIdText);
        App.SetRange(ID, Id);
        App.SetRange("Tenant Visible", true);
        App.FindFirst();
        Source.CreateOutStream(OutS);
        App.Logo.ExportStream(OutS);
        Observer.Observe('source length', Format(Source.Length()));
        Source.CreateInStream(InS);
        Target.DeleteAll();
        Target.Id := 1;
        ImportedId := Target.Pic.ImportStream(InS, 'probe');
        Target.Insert();
        Observer.Observe('import media id null', Format(IsNullGuid(ImportedId)));
        Observer.Observe('pic has value', Format(Target.Pic.HasValue()));
        TenantMedia.SetRange(ID, Target.Pic.MediaId());
        Observer.Observe('tenant media found', Format(TenantMedia.FindFirst()));
        Observer.Observe('mime type', TenantMedia."Mime Type");
        Observer.Observe('height', Format(TenantMedia.Height));
        Observer.Observe('width', Format(TenantMedia.Width));
        Ref.GetTable(TenantMedia);
        Observer.Observe('columns', ColumnDump(Ref));
        TenantMedia.CalcFields(Content);
        TenantMedia.Content.CreateInStream(InS);
        Stored.CreateOutStream(OutS);
        CopyStream(OutS, InS);
        Observer.Observe('length', Format(Stored.Length()));
        Observer.Observe('equals file', Format(Sha256Of(Stored) = Sha));
        Observer.Observe('differing bytes', Differences(Source, Stored));
    end;

    [Test]
    procedure UsLogoImport_R01_ExifDuckyAdobe16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppR01Id, ShaR01);
        Observer.Expect('source length', '773');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_R02_TwoApp116x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppR02Id, ShaR02);
        Observer.Expect('source length', '912');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_R03_JfifApp116x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppR03Id, ShaR03);
        Observer.Expect('source length', '756');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_R04_JfifDuckyApp1Adobe16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppR04Id, ShaR04);
        Observer.Expect('source length', '791');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_R05_Jfif8x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppR05Id, ShaR05);
        Observer.Expect('source length', '702');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '8');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=8;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_R06_PngRgba16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppR06Id, ShaR06);
        Observer.Expect('source length', '143');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
        Observer.Expect('mime type', 'image/png');
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_R07_ExifDuckyAdobe64x40()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppR07Id, ShaR07);
        Observer.Expect('source length', '965');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '40');
        Observer.Expect('width', '64');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=40;Width=64;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_R08_Jfif16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppR08Id, ShaR08);
        Observer.Expect('source length', '732');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_H1_NoApp16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppH1Id, ShaH1);
        Observer.Expect('source length', '684');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_H2_ExifOnly16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppH2Id, ShaH2);
        Observer.Expect('source length', '708');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_H3_JfifIcc16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppH3Id, ShaH3);
        Observer.Expect('source length', '760');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_E1_Progressive16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppE1Id, ShaE1);
        Observer.Expect('source length', '580');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_E2_Gray16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppE2Id, ShaE2);
        Observer.Expect('source length', '346');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_E3_Cmyk16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppE3Id, ShaE3);
        Observer.Expect('source length', '464');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_E4_Subsampling42016x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppE4Id, ShaE4);
        Observer.Expect('source length', '677');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_S1_Jfif1x1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppS1Id, ShaS1);
        Observer.Expect('source length', '631');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '1');
        Observer.Expect('width', '1');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=1;Width=1;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_S2_Jfif17x9()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppS2Id, ShaS2);
        Observer.Expect('source length', '711');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '9');
        Observer.Expect('width', '17');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=9;Width=17;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_P1_PngRgb8x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppP1Id, ShaP1);
        Observer.Expect('source length', '97');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
        Observer.Expect('mime type', 'image/png');
        Observer.Expect('height', '8');
        Observer.Expect('width', '8');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=8;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_P2_PngPalette16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppP2Id, ShaP2);
        Observer.Expect('source length', '98');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
        Observer.Expect('mime type', 'image/png');
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_P3_PngInterlaced16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppP3Id, ShaP3);
        Observer.Expect('source length', '335');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
        Observer.Expect('mime type', 'image/png');
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_F1_Gif16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppF1Id, ShaF1);
        Observer.Expect('source length', '69');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/gif');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_F2_Bmp16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppF2Id, ShaF2);
        Observer.Expect('source length', '438');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/bmp');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_X1_JpegBytesPngName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppX1Id, ShaX1);
        Observer.Expect('source length', '702');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_X2_PngBytesJpgName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppX2Id, ShaX2);
        Observer.Expect('source length', '98');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
        Observer.Expect('mime type', 'image/png');
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_X3_JpegExt()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppX3Id, ShaX3);
        Observer.Expect('source length', '702');
        Observer.Expect('import media id null', 'No');
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('columns', 'ID=<guid null=No>;Description=probe;Content=<blob>;Height=8;Width=16;Company Name=<empty=No>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoImport_N1_NoLogo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, AppN1Id, '');
        Observer.Expect('source length', '0');
        Observer.Expect('import media id null', 'Yes');
        Observer.Expect('pic has value', 'No');
        Observer.Expect('tenant media found', 'No');
        Observer.Expect('mime type', '');
        Observer.Expect('height', '0');
        Observer.Expect('width', '0');
        Observer.Expect('columns', 'ID=<guid null=Yes>;Description=;Content=<blob>;Height=0;Width=0;Company Name=<empty=Yes>;Expiration Date=<datetime empty=Yes>;Prohibit Cache=No;File Name=;Security Token=<empty=Yes>;Creating User=<empty=Yes>;');
        Observer.Ignore('length');
        Observer.Ignore('equals file');
        Observer.Ignore('differing bytes');
        Observer.Verify();
    end;

    // The call Guided Experience makes with an app's logo: the description is the app id, a Guid. Read: the row of the new
    // media and the answer of Media.ExportStream. The exported bytes are not asserted (host dependent).
    local procedure ObserveIcon(var Observer: Codeunit "Probe Observer"; AppIdText: Text)
    var
        App: Record "Published Application";
        Target: Record "LT US Logo Import";
        TenantMedia: Record "Tenant Media";
        Source: Codeunit "Temp Blob";
        Exported: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
        Id: Guid;
    begin
        Evaluate(Id, AppIdText);
        App.SetRange(ID, Id);
        App.SetRange("Tenant Visible", true);
        App.FindFirst();
        Source.CreateOutStream(OutS);
        App.Logo.ExportStream(OutS);
        Source.CreateInStream(InS);
        Target.DeleteAll();
        Target.Id := 1;
        Target.Pic.ImportStream(InS, Id);
        Target.Insert();
        Observer.Observe('pic has value', Format(Target.Pic.HasValue()));
        TenantMedia.SetRange(ID, Target.Pic.MediaId());
        Observer.Observe('tenant media found', Format(TenantMedia.FindFirst()));
        Observer.Observe('mime type', TenantMedia."Mime Type");
        Observer.Observe('height', Format(TenantMedia.Height));
        Observer.Observe('width', Format(TenantMedia.Width));
        Observer.Observe('description is the app id', Format(TenantMedia.Description = Format(Id)));
        Exported.CreateOutStream(OutS);
        Observer.Observe('export result', Format(Target.Pic.ExportStream(OutS)));
    end;

    [Test]
    procedure UsLogoIcon_R05_Jfif8x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveIcon(Observer, AppR05Id);
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '8');
        Observer.Expect('description is the app id', 'Yes');
        Observer.Expect('export result', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoIcon_H1_NoApp16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveIcon(Observer, AppH1Id);
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('description is the app id', 'Yes');
        Observer.Expect('export result', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoIcon_E1_Progressive16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveIcon(Observer, AppE1Id);
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/jpeg');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('description is the app id', 'Yes');
        Observer.Expect('export result', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoIcon_F1_Gif16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveIcon(Observer, AppF1Id);
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/gif');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('description is the app id', 'Yes');
        Observer.Expect('export result', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure UsLogoIcon_F2_Bmp16x8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveIcon(Observer, AppF2Id);
        Observer.Expect('pic has value', 'Yes');
        Observer.Expect('tenant media found', 'Yes');
#if BC29PLUS
        Observer.Expect('mime type', 'image/bmp');
#else
        Observer.Ignore('mime type');
#endif
        Observer.Expect('height', '8');
        Observer.Expect('width', '16');
        Observer.Expect('description is the app id', 'Yes');
        Observer.Expect('export result', 'Yes');
        Observer.Verify();
    end;
}
