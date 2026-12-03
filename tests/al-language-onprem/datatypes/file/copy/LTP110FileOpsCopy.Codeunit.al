// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/file/file-data-type
// Scope: in-scope (OnPrem test app only: the File type is Scope = OnPrem; temporary paths only)
// Fixtures used: Probe Observer (69160); P110 File.Rename Copy GetStamp SetStamp Exists Erase
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
codeunit 98110 "LT P110 File Ops Copy"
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

    local procedure MakeFile(P: Text; Content: Text)
    var
        F: File;
    begin
        F.Create(P);
        F.TextMode(true);
        F.Write(Content);
        F.Close();
    end;

    local procedure LenOf(P: Text): Integer
    var
        F: File;
        L: Integer;
    begin
        F.Open(P);
        L := F.Len();
        F.Close();
        exit(L);
    end;

    [Test]
    procedure P110_Copy()
    var
        Observer: Codeunit "Probe Observer";
        A: Text;
        B: Text;
    begin
        A := TempName();
        B := TempName();
        MakeFile(A, 'copy me');
        Observer.Observe('copy', Format(File.Copy(A, B)));
        Observer.Observe('exists_a', Format(File.Exists(A)));
        Observer.Observe('exists_b', Format(File.Exists(B)));
        Observer.Observe('len_a', Format(LenOf(A)));
        Observer.Observe('len_b', Format(LenOf(B)));
        Cleanup(A);
        Cleanup(B);
        Observer.Expect('copy', 'Yes');
        Observer.Expect('exists_a', 'Yes');
        Observer.Expect('exists_b', 'Yes');
        Observer.Expect('len_a', '9');
        Observer.Expect('len_b', '9');
        Observer.Verify();
    end;
}
