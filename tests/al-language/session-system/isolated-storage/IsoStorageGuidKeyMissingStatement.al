// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/isolatedstorage/isolatedstorage-get-string-datascope-text-method
// Scope: in-scope. IsolatedStorage.Get of a missing key given as a Guid, as a STATEMENT (not in an if), into a SecretText and into a
//   Text, with DataScope::Company, DataScope::Module and no scope. IsoStorageGuidKey.al pins the Boolean form of a Guid key;
//   this file pins the error a statement raises. Nothing is stored: each test first checks with Contains that the key is not
//   there in any scope used.
// Fixtures used: Probe Observer (codeunit 69160); own object codeunit 82996 "Iso Storage Guid Missing Stmt"
// Probe: from al-runner issue 8036 (IsolatedStorage.Get of a missing Guid key). A mutation that empties the guard checking
//   Contains first leaves the Get to run on a key that was never set.
// Facts (this file run as it stands on BC 28.4 (Linux host, W1); this pull request's CI checks 27.5, 28.5 and 29.0):
//   - Contains is false in every scope used. Get as a statement raises, for a SecretText and a Text target alike, 'The Isolated
//     Storage does not exist. Identification fields and values: App Id='<this app>',Scope='<scope>',Company Name='<company or
//     blank>',User Id='{00000000-...}',Key='<the Guid formatted with braces, upper case>'' with code DB:RecordNotFound. With no
//     scope the scope is Module; Company Name is blank for Module and the company for Company.
// BC versions: 27, 28, 29 by CI
codeunit 82996 "Iso Storage Guid Missing Stmt"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure MissingKey(): Guid
    begin
        exit('{6B1D5C0E-8296-4C1A-9E3F-82996C0DE701}');
    end;

    [TryFunction]
    local procedure TryGetSecret(K: Guid; Scope: Integer)
    var
        S: SecretText;
    begin
        case Scope of
            0:
                IsolatedStorage.Get(K, S);
            1:
                IsolatedStorage.Get(K, DataScope::Module, S);
            2:
                IsolatedStorage.Get(K, DataScope::Company, S);
        end;
    end;

    [TryFunction]
    local procedure TryGetText(K: Guid; Scope: Integer)
    var
        T: Text;
    begin
        case Scope of
            0:
                IsolatedStorage.Get(K, T);
            1:
                IsolatedStorage.Get(K, DataScope::Module, T);
            2:
                IsolatedStorage.Get(K, DataScope::Company, T);
        end;
    end;

    // The error names the app that owns the storage; this file's app id is replaced by <AppId> so the text does not depend on it.
    local procedure Outcome(Ok: Boolean): Text
    var
        Info: ModuleInfo;
    begin
        if Ok then
            exit('ok');
        NavApp.GetCurrentModuleInfo(Info);
        exit('error:' + GetLastErrorText().Replace(Format(Info.Id), '<AppId>') + '|' + GetLastErrorCode());
    end;

    local procedure NotFound(Scope: Text; CompanyText: Text): Text
    begin
        exit('error:The Isolated Storage does not exist. Identification fields and values: App Id=''<AppId>'',Scope=''' + Scope +
            ''',Company Name=''' + CompanyText + ''',User Id=''{00000000-0000-0000-0000-000000000000}'',Key=''{6B1D5C0E-8296-4C1A-9E3F-82996C0DE701}''|DB:RecordNotFound');
    end;

    [Test]
    procedure MissingGuidKey_Get_AsStatement()
    var
        Observer: Codeunit "Probe Observer";
        K: Guid;
        Scope: Integer;
    begin
        K := MissingKey();
        Observer.Observe('contains', Format(IsolatedStorage.Contains(K)) + '|' + Format(IsolatedStorage.Contains(K, DataScope::Module)) + '|' + Format(IsolatedStorage.Contains(K, DataScope::Company)));
        for Scope := 0 to 2 do begin
            ClearLastError();
            Observer.Observe('secret' + Format(Scope), Outcome(TryGetSecret(K, Scope)));
            ClearLastError();
            Observer.Observe('text' + Format(Scope), Outcome(TryGetText(K, Scope)));
        end;
        Observer.Expect('contains', 'No|No|No');
        Observer.Expect('secret0', NotFound('Module', ''));
        Observer.Expect('text0', NotFound('Module', ''));
        Observer.Expect('secret1', NotFound('Module', ''));
        Observer.Expect('text1', NotFound('Module', ''));
        Observer.Expect('secret2', NotFound('Company', '<Company>'));
        Observer.Expect('text2', NotFound('Company', '<Company>'));
        Observer.Verify();
    end;
}
