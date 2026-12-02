// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-datafileinformation-method
// Scope: in-scope (OnPrem test app only: Database.DataFileInformation and Database.ImportData are Scope = OnPrem)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; self-contained codeunit 98992
// Probe: Database.DataFileInformation and Database.ImportData with ShowDialog = false in a test session. ODatabaseOps.al (61258) and PDataFileInfo.al (61249) observe these calls but leave them unasserted.
// An official Windows container raised NotSupportedFileDialogProvider for each of them on BC 27.5 and 29.0 (corpus runs 39125184978 and 39125190236); the Linux image raises the same since
// MsDyn365Bc.On.Linux PR #127 (before, Linux returned an empty result without an error). Only missing files and blank names are used.
// Expected values: measured on official Microsoft Windows containers (onprem artifact, w1, en-US), BC 27.5 and 29.0, corpus runs 39216765049 and 39216768276 (both gave the same values).
// BC versions: 27, 28, 29
codeunit 98112 "LT BG DataFileInfo ImportData"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryImport(Path: Text)
    var
        FileName: Text;
    begin
        FileName := Path;
        Database.ImportData(false, FileName);
    end;

    local procedure ImportCase(var Observer: Codeunit "Probe Observer"; Name: Text; Path: Text)
    begin
        if TryImport(Path) then
            Observer.Observe(Name, 'no error')
        else
            Observer.ObserveError(Name);
    end;

    [Test]
    procedure BG_ImportData_RaisesNotSupported()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ImportCase(Observer, 'import missing temp', TemporaryPath() + 'lt-bg-missing.navdata');
        ImportCase(Observer, 'import blank', '');
        ImportCase(Observer, 'import missing relative', 'lt-bg-no-such-file.navdata');
        Observer.Expect('import missing temp|text', 'The operation cannot complete because it uses a feature that is not supported (AL File function.)');
        Observer.Expect('import missing temp|code', 'NotSupportedFileDialogProvider:NotSupportedFileDialogProvider');
        Observer.Expect('import blank|text', 'The operation cannot complete because it uses a feature that is not supported (AL File function.)');
        Observer.Expect('import blank|code', 'NotSupportedFileDialogProvider:NotSupportedFileDialogProvider');
        Observer.Expect('import missing relative|text', 'The operation cannot complete because it uses a feature that is not supported (AL File function.)');
        Observer.Expect('import missing relative|code', 'NotSupportedFileDialogProvider:NotSupportedFileDialogProvider');
        Observer.Verify();
    end;
}
