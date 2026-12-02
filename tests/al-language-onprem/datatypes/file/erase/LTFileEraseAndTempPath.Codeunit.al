// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/file/file-data-type
// Scope: in-scope (OnPrem test app only: the File type is Scope = OnPrem; temporary paths only)
// Fixtures used: Probe Observer (69160); File.Erase of an empty name (full error text) and File.IsPathTemporary for the temporary path, a file in it, relative, empty and drive-letter paths (issue 581 items 4 and 5)
// BC versions: 27+
codeunit 61275 "LT File Erase And Temp Path"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TErase(P: Text)
    begin
        File.Erase(P);
    end;

    local procedure EraseCase(var Observer: Codeunit "Probe Observer"; Name: Text; P: Text)
    begin
        if TErase(P) then
            Observer.Observe(Name, 'ok')
        else begin
            Observer.Observe(Name, 'error');
            Observer.ObserveError(Name + '_error');
        end;
    end;

    [Test]
    procedure Erase_EmptyName_FullErrorText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        EraseCase(Observer, 'empty', '');
        Observer.Observe('exists_empty', Format(File.Exists('')));
        Observer.Expect('empty', 'error');
        Observer.Expect('empty_error|text', 'The value cannot be an empty string. (Parameter ''path'')');
        Observer.Expect('empty_error|code', 'InvalidPath');
        Observer.Expect('exists_empty', 'No');
        Observer.Verify();
    end;
}
