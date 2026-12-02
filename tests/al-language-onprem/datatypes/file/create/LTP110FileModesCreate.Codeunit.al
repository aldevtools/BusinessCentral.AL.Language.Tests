// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/file/file-data-type
// Scope: in-scope (OnPrem test app only: the File type is Scope = OnPrem; temporary paths only)
// Fixtures used: Probe Observer (69160); P110 File.TextMode WriteMode Create/Open encoding
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
codeunit 98108 "LT P110 File Modes Create"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure TempName(): Text
    begin
        exit(TemporaryPath() + DelChr(Format(CreateGuid()), '=', '{}-') + '.tmp');
    end;

    local procedure Cleanup(Name: Text)
    begin
        if File.Exists(Name) then
            File.Erase(Name);
    end;

    [Test]
    procedure P110_CreateOpenEncodingVariants()
    var
        F: File;
        Observer: Codeunit "Probe Observer";
        P: Text;
        V: Text;
    begin
        P := TempName();
        Observer.Observe('create_utf8', Format(F.Create(P, TextEncoding::UTF8)));
        F.TextMode(true);
        F.Write('äöü');
        Observer.Observe('len_utf8', Format(F.Len()));
        F.Close();
        Observer.Observe('open_utf8', Format(F.Open(P, TextEncoding::UTF8)));
        F.TextMode(true);
        F.Read(V);
        Observer.Observe('read_utf8', '[' + V + ']');
        F.Close();
        Observer.Observe('open_utf16_of_utf8_file', Format(F.Open(P, TextEncoding::UTF16)));
        Observer.Observe('len_open_utf16', Format(F.Len()));
        F.Close();
        Observer.Observe('create_utf16', Format(F.Create(P, TextEncoding::UTF16)));
        F.TextMode(true);
        F.Write('äöü');
        Observer.Observe('len_utf16', Format(F.Len()));
        F.Close();
        Observer.Observe('create_msdos', Format(F.Create(P, TextEncoding::MSDos)));
        F.TextMode(true);
        F.Write('äöü');
        Observer.Observe('len_msdos', Format(F.Len()));
        F.Close();
        Observer.Observe('create_windows', Format(F.Create(P, TextEncoding::Windows)));
        F.TextMode(true);
        F.Write('äöü');
        Observer.Observe('len_windows', Format(F.Len()));
        F.Close();
        Cleanup(P);
        Observer.Expect('create_utf8', 'Yes');
        Observer.Expect('len_utf8', '8');
        Observer.Expect('open_utf8', 'Yes');
        Observer.Expect('read_utf8', '[äöü]');
        Observer.Expect('open_utf16_of_utf8_file', 'Yes');
        Observer.Expect('len_open_utf16', '8');
        Observer.Expect('create_utf16', 'Yes');
        Observer.Expect('len_utf16', '10');
        Observer.Expect('create_msdos', 'Yes');
        Observer.Expect('len_msdos', '5');
        Observer.Expect('create_windows', 'Yes');
        Observer.Expect('len_windows', '5');
        Observer.Verify();
    end;
}
