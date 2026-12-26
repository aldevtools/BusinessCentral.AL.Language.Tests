// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/isolatedstorage/isolatedstorage-get-string-datascope-text-method
// Scope: in-scope. IsolatedStorage.Get of a missing key given as a Guid, as a STATEMENT (not in an if), into a SecretText and into a
//   Text, with no scope and with DataScope::Module, Company, User and CompanyAndUser. IsoStorageGuidKey.al pins the
//   Boolean form of a Guid key; this file pins the error a statement raises. Nothing is stored: both tests first check with
//   Contains that the key is not there in any scope used.
// Fixtures used: Probe Observer (codeunit 69160); own object codeunit 82996 "Iso Storage Guid Missing Stmt"
// Probe: from al-runner issue 8036 (IsolatedStorage.Get of a missing Guid key). A mutation that empties the guard checking
//   Contains first leaves the Get to run on a key that was never set.
// Facts (measured by this pull request's CI on 27.5, 28.5 and 29.0, the same on all three):
//   - Contains is false in every scope used. Get as a statement raises, for a SecretText and a Text target alike, 'The Isolated
//     Storage does not exist. Identification fields and values: App Id='<this app>',Scope='<scope>',Company Name='<company or
//     blank>',User Id='<user id>',Key='<the Guid formatted with braces, upper case>'' with code DB:RecordNotFound.
//   - With no scope the scope is Module. Company Name is blank for Module and User, and the company for Company and
//     CompanyAndUser. User Id is {00000000-0000-0000-0000-000000000000} for Module and Company, and the session's user
//     (UserSecurityId) for User and CompanyAndUser.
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
            3:
                IsolatedStorage.Get(K, DataScope::User, S);
            4:
                IsolatedStorage.Get(K, DataScope::CompanyAndUser, S);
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
            3:
                IsolatedStorage.Get(K, DataScope::User, T);
            4:
                IsolatedStorage.Get(K, DataScope::CompanyAndUser, T);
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

    // With a user scope the error can name the session's user: that id is replaced by <UserId>. A blank user id stays as it is.
    local procedure WithoutUserId(T: Text): Text
    begin
        if IsNullGuid(UserSecurityId()) then
            exit(T);
        exit(T.Replace(Format(UserSecurityId()), '<UserId>'));
    end;

    local procedure NotFound(Scope: Text; CompanyText: Text): Text
    begin
        exit(NotFound(Scope, CompanyText, '{00000000-0000-0000-0000-000000000000}'));
    end;

    local procedure NotFound(Scope: Text; CompanyText: Text; UserText: Text): Text
    begin
        exit('error:The Isolated Storage does not exist. Identification fields and values: App Id=''<AppId>'',Scope=''' + Scope +
            ''',Company Name=''' + CompanyText + ''',User Id=''' + UserText + ''',Key=''{6B1D5C0E-8296-4C1A-9E3F-82996C0DE701}''|DB:RecordNotFound');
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

    [Test]
    procedure MissingGuidKey_Get_AsStatement_UserScopes()
    var
        Observer: Codeunit "Probe Observer";
        K: Guid;
        Scope: Integer;
    begin
        K := MissingKey();
        Observer.Observe('contains', Format(IsolatedStorage.Contains(K, DataScope::User)) + '|' + Format(IsolatedStorage.Contains(K, DataScope::CompanyAndUser)));
        for Scope := 3 to 4 do begin
            ClearLastError();
            Observer.Observe('secret' + Format(Scope), WithoutUserId(Outcome(TryGetSecret(K, Scope))));
            ClearLastError();
            Observer.Observe('text' + Format(Scope), WithoutUserId(Outcome(TryGetText(K, Scope))));
        end;
        Observer.Expect('contains', 'No|No');
        Observer.Expect('secret3', NotFound('User', '', '<UserId>'));
        Observer.Expect('text3', NotFound('User', '', '<UserId>'));
        Observer.Expect('secret4', NotFound('CompanyAndUser', '<Company>', '<UserId>'));
        Observer.Expect('text4', NotFound('CompanyAndUser', '<Company>', '<UserId>'));
        Observer.Verify();
    end;
}
