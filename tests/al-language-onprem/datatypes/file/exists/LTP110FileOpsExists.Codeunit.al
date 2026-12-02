// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/file/file-data-type
// Scope: in-scope (OnPrem test app only: the File type is Scope = OnPrem; temporary paths only)
// Fixtures used: Probe Observer (69160); P110 File.Rename Copy GetStamp SetStamp Exists Erase
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
codeunit 98111 "LT P110 File Ops Exists"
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

    [Test]
    procedure P110_EraseExistsReturnValues()
    var
        Observer: Codeunit "Probe Observer";
        A: Text;
    begin
        A := TempName();
        MakeFile(A, 'x');
        Observer.Observe('exists', Format(File.Exists(A)));
        Observer.Observe('erase', Format(File.Erase(A)));
        Observer.Observe('exists_after', Format(File.Exists(A)));
        Observer.Observe('exists_directory', Format(File.Exists(TemporaryPath())));
        Cleanup(A);
        Observer.Expect('exists', 'Yes');
        Observer.Expect('erase', 'Yes');
        Observer.Expect('exists_after', 'No');
        Observer.Expect('exists_directory', 'No');
        Observer.Verify();
    end;
}
