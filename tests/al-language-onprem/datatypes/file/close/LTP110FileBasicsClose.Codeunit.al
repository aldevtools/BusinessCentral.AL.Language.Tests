// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/file/file-data-type
// Scope: in-scope (OnPrem app only: the File type is Scope = OnPrem; temporary paths only)
// Fixtures used: Probe Observer (69160); P110 file basics
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
codeunit 98107 "LT P110 File Basics Close"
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

    [TryFunction]
    local procedure TName(var F: File; var N: Text)
    begin
        N := F.Name();
    end;

    [TryFunction]
    local procedure TClose(var F: File)
    begin
        F.Close();
    end;

    [Test]
    procedure P110_CloseTwiceAndName()
    var
        F: File;
        N: Text;
        Observer: Codeunit "Probe Observer";
        P: Text;
    begin
        P := TempName();
        F.Create(P);
        F.Close();
        if TClose(F) then
            Observer.Observe('close_twice', 'ok')
        else
            Observer.Observe('close_twice', 'error: ' + GetLastErrorText() + ' code=' + GetLastErrorCode());
        if TName(F, N) then
            Observer.Observe('name_after_close', Format(N = P))
        else
            Observer.Observe('name_after_close', 'error: ' + GetLastErrorText() + ' code=' + GetLastErrorCode());
        Cleanup(P);
        Observer.Expect('close_twice', 'error: The file is not open. code=FileNotOpened');
        Observer.Expect('name_after_close', 'error: The file is not open. code=FileNotOpened');
        Observer.Verify();
    end;
}
