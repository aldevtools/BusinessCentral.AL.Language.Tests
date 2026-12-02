// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/file/file-ispathtemporary-method
// Scope: in-scope (OnPrem test app only: the File type is Scope = OnPrem)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; self-contained codeunit 98990
// Probe: File.IsPathTemporary for paths outside the service tier's temporary folder: other drive letters, a UNC path, the root "/", an absolute path outside the folder and a path that climbs out of it with "..".
// The paths C:\, D:\, Z:/, UNC and "/" are the ones of FileEraseAndTempPath.al (61275) and FileTemp.al (61270), which leave them unasserted. An official Windows container answered No for each of them on BC 27.5 and 29.0
// (corpus runs 39125184978 and 39125190236); the Linux image answers the same since MsDyn365Bc.On.Linux PR #127 (before, every path was temporary on Linux).
// Expected values: measured on official Microsoft Windows containers (onprem artifact, w1, en-US), BC 27.5 and 29.0, corpus runs 39216765049 and 39216768276 (both gave the same values).
// BC versions: 27, 28, 29
codeunit 98990 "LT BG IsPathTemporary Outside"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TIsTemp(P: Text; var R: Boolean)
    begin
        R := File.IsPathTemporary(P);
    end;

    local procedure TempCase(var Observer: Codeunit "Probe Observer"; Name: Text; P: Text)
    var
        R: Boolean;
    begin
        if TIsTemp(P, R) then
            Observer.Observe(Name, Format(R))
        else begin
            Observer.Observe(Name, 'error');
            Observer.ObserveError(Name + '_error');
        end;
    end;

    [Test]
    procedure BG_IsPathTemporary_OutsideTemporaryFolder()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TempCase(Observer, 'other_drive_c', 'C:\lt-other.tmp');
        TempCase(Observer, 'other_drive_d', 'D:\lt-other.tmp');
        TempCase(Observer, 'other_drive_z_slash', 'Z:/lt-other.tmp');
        TempCase(Observer, 'unc', '\\lt-server\share\lt-other.tmp');
        TempCase(Observer, 'root', '/');
        TempCase(Observer, 'drive_c_root', 'C:\');
        TempCase(Observer, 'etc_passwd', '/etc/passwd');
        TempCase(Observer, 'temporary_path_dotdot', TemporaryPath() + '../lt-bg-x.tmp');
        TempCase(Observer, 'temporary_path_file', TemporaryPath() + 'lt-bg-inside.tmp');
        Observer.Expect('other_drive_c', 'No');
        Observer.Expect('other_drive_d', 'No');
        Observer.Expect('other_drive_z_slash', 'No');
        Observer.Expect('unc', 'No');
        Observer.Expect('root', 'No');
        Observer.Expect('drive_c_root', 'No');
        Observer.Expect('etc_passwd', 'No');
        Observer.Expect('temporary_path_dotdot', 'Yes');
        Observer.Expect('temporary_path_file', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure IsPathTemporary_Paths()
    var
        Observer: Codeunit "Probe Observer";
        Temp: Text;
    begin
        Temp := TemporaryPath();
        Observer.Observe('temporary_path_ends_with_separator', Format(Temp.EndsWith('/') or Temp.EndsWith('\')));
        TempCase(Observer, 'temporary_path', Temp);
        TempCase(Observer, 'file_in_temporary_path', Temp + 'lt-ispathtemp.tmp');
        TempCase(Observer, 'subfolder_file_in_temporary_path', Temp + 'lt-sub/lt-ispathtemp.tmp');
        TempCase(Observer, 'relative', 'lt-relative.tmp');
        TempCase(Observer, 'relative_subfolder', 'lt-sub/lt-relative.tmp');
        TempCase(Observer, 'empty', '');
        TempCase(Observer, 'blank', ' ');
        TempCase(Observer, 'other_drive_c', 'C:\lt-other.tmp');
        TempCase(Observer, 'other_drive_d', 'D:\lt-other.tmp');
        TempCase(Observer, 'other_drive_z_slash', 'Z:/lt-other.tmp');
        TempCase(Observer, 'unc', '\\lt-server\share\lt-other.tmp');
        TempCase(Observer, 'root', '/');
        Observer.Expect('temporary_path_ends_with_separator', 'Yes');
        Observer.Expect('temporary_path', 'Yes');
        Observer.Expect('file_in_temporary_path', 'Yes');
        Observer.Expect('subfolder_file_in_temporary_path', 'Yes');
        Observer.Expect('relative', 'Yes');
        Observer.Expect('relative_subfolder', 'Yes');
        Observer.Expect('empty', 'Yes');
        Observer.Expect('blank', 'Yes');
        // Linux container differs from Windows BC (run 39125184978 / 39125190236): Windows says No for C:\, D:\, Z:/, a UNC path and "/"; Linux says Yes. other_drive_c, other_drive_d, other_drive_z_slash, unc and root are not asserted.
        Observer.Ignore('other_drive_c');
        Observer.Ignore('other_drive_c_error|text');
        Observer.Ignore('other_drive_c_error|code');
        Observer.Ignore('other_drive_d');
        Observer.Ignore('other_drive_d_error|text');
        Observer.Ignore('other_drive_d_error|code');
        Observer.Ignore('other_drive_z_slash');
        Observer.Ignore('other_drive_z_slash_error|text');
        Observer.Ignore('other_drive_z_slash_error|code');
        Observer.Ignore('unc');
        Observer.Ignore('unc_error|text');
        Observer.Ignore('unc_error|code');
        Observer.Ignore('root');
        Observer.Ignore('root_error|text');
        Observer.Ignore('root_error|code');
        Observer.Verify();
    end;
}
