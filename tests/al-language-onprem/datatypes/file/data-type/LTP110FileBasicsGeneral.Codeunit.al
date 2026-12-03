// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/file/file-data-type
// Scope: in-scope (OnPrem app only: the File type is Scope = OnPrem; temporary paths only)
// Fixtures used: Probe Observer (69160); P110 file basics
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
codeunit 98106 "LT P110 File Basics General"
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
    procedure P110_OpenExisting()
    var
        F: File;
        Observer: Codeunit "Probe Observer";
        P: Text;
    begin
        P := TempName();
        F.Create(P);
        F.Write('abc');
        F.Close();
        Observer.Observe('open', Format(F.Open(P)));
        Observer.Observe('len', Format(F.Len()));
        Observer.Observe('pos', Format(F.Pos()));
        Observer.Observe('name_is_path', Format(F.Name() = P));
        F.Close();
        Observer.Observe('open_again', Format(F.Open(P)));
        F.Close();
        Cleanup(P);
        Observer.Expect('open', 'Yes');
        Observer.Expect('len', '4');
        Observer.Expect('pos', '0');
        Observer.Expect('name_is_path', 'No');
        Observer.Expect('open_again', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P110_Closed_File_Never_Opened()
    var
        F: File;
        Observer: Codeunit "Probe Observer";
    begin
        asserterror F.Close();
        Observer.ObserveError('close_unopened');
        asserterror Observer.Observe('name_unopened', F.Name());
        Observer.ObserveError('name_unopened');
        asserterror Observer.Observe('len_unopened', Format(F.Len()));
        Observer.ObserveError('len_unopened');
        asserterror Observer.Observe('pos_unopened', Format(F.Pos()));
        Observer.ObserveError('pos_unopened');
        Observer.Expect('close_unopened|text', 'The file is not open.');
        Observer.Expect('close_unopened|code', 'FileNotOpened');
        Observer.Expect('name_unopened|text', 'The file is not open.');
        Observer.Expect('name_unopened|code', 'FileNotOpened');
        Observer.Expect('len_unopened|text', 'The file is not open.');
        Observer.Expect('len_unopened|code', 'FileNotOpened');
        Observer.Expect('pos_unopened|text', 'The file is not open.');
        Observer.Expect('pos_unopened|code', 'FileNotOpened');
        Observer.Verify();
    end;
}
