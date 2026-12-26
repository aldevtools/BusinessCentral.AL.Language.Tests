// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/isolatedstorage/isolatedstorage-get-string-datascope-text-method
// Scope: in-scope
// Fixtures used: none (the keys are seeded in each codeunit's OnRun: the app has no install code)
// Probe (AL Runner issue 9815, corpus issue 1759): the value of an isolated storage key that the FIRST test of a
// codeunit with RequiredTestIsolation = Function committed and then overwrote, read from the second to the eighth test.
// Every codeunit: OnRun sets the key to v0 and commits; test A_ commits and writes v1 (SetEncrypted for Module scope, Set
// for Company scope); tests B_ to H_ read the key and expect the value after the isolation rolled test A_ back.
//
// Measured on BC 27.5, 28.5 and 29.0 (the same on all three, through the TestRunnerHub; a standalone app with the same
// shapes, keys seeded by install code instead of OnRun, gave the same readings on 29.0, 28.5 and 27.5):
//   - Every read, in the second to the eighth test, gives v0: the value from before test A_. The write of A_ does not
//     reach any later test, not even after Commit(), for Module scope with SetEncrypted and for Company scope with Set.
//   - Chain (77551, 77552): OnRun and A_ read the key. Skip (77553, 77554): test B_ does not touch the key; C_ to H_ still
//     read v0. No Reads (77555, 77556): no read in OnRun and none in A_. OnRun Only (77557, 77558): a read in OnRun and none
//     in A_. All of them read v0 in every later test: a read of the key before the write does not decide the later value.
//   - Contains (77559, 77560): the key is found in every test after A_.
//   - Reporter's repro (77550): the Module key written with SetEncrypted and the Company key written with Set in one test
//     A_ after Commit(); the next two tests each read v0.
//
// Not measured: User and CompanyAndUser scope; Delete, or a Set of the other scope, instead of the write in A_; a write
// without a Commit(); a failed test A_; a write that is not in the first test; a ninth test or later; two writes in
// different tests; IsolatedStorage.Get with an IsolationLevel (BC 29 only); a key that is first created (not overwritten)
// in A_; RequiredTestIsolation = Codeunit or Disabled; seeding by install code (the corpus app has none, rule: no
// Subtype = Install), so the seed here is a committed write in OnRun.
// Test runner route (corpus PR CI, 2026-12-03): the values above are what the TestRunnerHub route gives. The corpus CI leg of
// BC 27.5 cannot use that route (the altool runner needs BC 28.0+): it runs the tests through Microsoft's page 130455 and
// codeunit 130450 "Test Runner - Isol. Codeunit". There every read after A_ gives v1 (A_'s write is kept), and the Contains
// tests still find the key. The same 27.5 container through the TestRunnerHub gives v0 (local run, all 94 tests green).
// The difference is the runner, not the BC version, so these codeunits compile on BC 28 and later only.
// Object ids 77550-77560.
// BC versions: 28.5, 29.0 (asserted); 27.5 measured, not asserted (runner route, see above)

#if BC28PLUS

codeunit 77550 "IsoStorage Hub Reporter Repro"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
        IsolatedStorage.Set('HUBKEY1', 'v0', DataScope::Module);
        IsolatedStorage.Set('HUBKEY2', 'v0', DataScope::Company);
        Commit();
    end;

    [Test]
    procedure A_Changes()
    begin
        Commit();
        IsolatedStorage.SetEncrypted('HUBKEY1', 'v1', DataScope::Module);
        IsolatedStorage.Set('HUBKEY2', 'v1', DataScope::Company);
    end;

    [Test]
    procedure B_ReadsModuleKey()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('HUBKEY1', DataScope::Module, Value);
        if Value <> ExpectedValue() then
            Error('Module key: expected %1, got %2', ExpectedValue(), Value);
    end;

    [Test]
    procedure C_ReadsCompanyKey()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('HUBKEY2', DataScope::Company, Value);
        if Value <> ExpectedValue() then
            Error('Company key: expected %1, got %2', ExpectedValue(), Value);
    end;

    local procedure ExpectedValue(): Text
    begin
        exit('v0');
    end;
}

codeunit 77551 "IsoStorage Hub K4 Chain"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
        // Seed (committed before the first test); this app has no install code.
        IsolatedStorage.Set('CHK4', 'v0', DataScope::Module);
        Commit();
        if not IsolatedStorage.Contains('CHK4', DataScope::Module) then
            Error('OnRun: key missing');
    end;

    [Test]
    procedure A_Writes()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('CHK4', DataScope::Module, Value);
        AssertValue(Value);
        Commit();
        IsolatedStorage.SetEncrypted('CHK4', 'v1', DataScope::Module);
        IsolatedStorage.Get('CHK4', DataScope::Module, Value);
        if Value <> 'v1' then
            Error('A: own write not visible, got %1', Value);
    end;

    [Test]
    procedure B_Reads_SecondTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('CHK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure C_Reads_ThirdTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('CHK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure D_Reads_FourthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('CHK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure E_Reads_FifthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('CHK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure F_Reads_SixthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('CHK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure G_Reads_SeventhTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('CHK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure H_Reads_EighthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('CHK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    local procedure AssertValue(Value: Text)
    begin
        if Value <> ExpectedValue() then
            Error('Expected %1, got %2', ExpectedValue(), Value);
    end;

    local procedure ExpectedValue(): Text
    begin
        exit('v0');
    end;
}

codeunit 77552 "IsoStorage Hub K5 Chain"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
        // Seed (committed before the first test); this app has no install code.
        IsolatedStorage.Set('CHK5', 'v0', DataScope::Company);
        Commit();
        if not IsolatedStorage.Contains('CHK5', DataScope::Company) then
            Error('OnRun: key missing');
    end;

    [Test]
    procedure A_Writes()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('CHK5', DataScope::Company, Value);
        AssertValue(Value);
        Commit();
        IsolatedStorage.Set('CHK5', 'v1', DataScope::Company);
        IsolatedStorage.Get('CHK5', DataScope::Company, Value);
        if Value <> 'v1' then
            Error('A: own write not visible, got %1', Value);
    end;

    [Test]
    procedure B_Reads_SecondTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('CHK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure C_Reads_ThirdTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('CHK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure D_Reads_FourthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('CHK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure E_Reads_FifthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('CHK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure F_Reads_SixthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('CHK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure G_Reads_SeventhTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('CHK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure H_Reads_EighthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('CHK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    local procedure AssertValue(Value: Text)
    begin
        if Value <> ExpectedValue() then
            Error('Expected %1, got %2', ExpectedValue(), Value);
    end;

    local procedure ExpectedValue(): Text
    begin
        exit('v0');
    end;
}

codeunit 77553 "IsoStorage Hub K4 Skip"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
        // Seed (committed before the first test); this app has no install code.
        IsolatedStorage.Set('SKK4', 'v0', DataScope::Module);
        Commit();
        if not IsolatedStorage.Contains('SKK4', DataScope::Module) then
            Error('OnRun: key missing');
    end;

    [Test]
    procedure A_Writes()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('SKK4', DataScope::Module, Value);
        AssertValue(Value);
        Commit();
        IsolatedStorage.SetEncrypted('SKK4', 'v1', DataScope::Module);
        IsolatedStorage.Get('SKK4', DataScope::Module, Value);
        if Value <> 'v1' then
            Error('A: own write not visible, got %1', Value);
    end;

    [Test]
    procedure B_Reads_SecondTest()
    var
        Value: Text;
    begin
        // Does not touch the key.
        if Format(Today()) = '' then
            Error('unreachable');
    end;

    [Test]
    procedure C_Reads_ThirdTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('SKK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure D_Reads_FourthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('SKK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure E_Reads_FifthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('SKK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure F_Reads_SixthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('SKK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure G_Reads_SeventhTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('SKK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure H_Reads_EighthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('SKK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    local procedure AssertValue(Value: Text)
    begin
        if Value <> ExpectedValue() then
            Error('Expected %1, got %2', ExpectedValue(), Value);
    end;

    local procedure ExpectedValue(): Text
    begin
        exit('v0');
    end;
}

codeunit 77554 "IsoStorage Hub K5 Skip"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
        // Seed (committed before the first test); this app has no install code.
        IsolatedStorage.Set('SKK5', 'v0', DataScope::Company);
        Commit();
        if not IsolatedStorage.Contains('SKK5', DataScope::Company) then
            Error('OnRun: key missing');
    end;

    [Test]
    procedure A_Writes()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('SKK5', DataScope::Company, Value);
        AssertValue(Value);
        Commit();
        IsolatedStorage.Set('SKK5', 'v1', DataScope::Company);
        IsolatedStorage.Get('SKK5', DataScope::Company, Value);
        if Value <> 'v1' then
            Error('A: own write not visible, got %1', Value);
    end;

    [Test]
    procedure B_Reads_SecondTest()
    var
        Value: Text;
    begin
        // Does not touch the key.
        if Format(Today()) = '' then
            Error('unreachable');
    end;

    [Test]
    procedure C_Reads_ThirdTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('SKK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure D_Reads_FourthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('SKK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure E_Reads_FifthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('SKK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure F_Reads_SixthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('SKK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure G_Reads_SeventhTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('SKK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure H_Reads_EighthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('SKK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    local procedure AssertValue(Value: Text)
    begin
        if Value <> ExpectedValue() then
            Error('Expected %1, got %2', ExpectedValue(), Value);
    end;

    local procedure ExpectedValue(): Text
    begin
        exit('v0');
    end;
}

codeunit 77555 "IsoStorage Hub K4 No Reads"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
        // Seed (committed before the first test); this app has no install code.
        IsolatedStorage.Set('NRK4', 'v0', DataScope::Module);
        Commit();
    end;

    [Test]
    procedure A_Writes()
    var
        Value: Text;
    begin
        Commit();
        IsolatedStorage.SetEncrypted('NRK4', 'v1', DataScope::Module);
    end;

    [Test]
    procedure B_Reads_SecondTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('NRK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure C_Reads_ThirdTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('NRK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure D_Reads_FourthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('NRK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure E_Reads_FifthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('NRK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure F_Reads_SixthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('NRK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure G_Reads_SeventhTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('NRK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure H_Reads_EighthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('NRK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    local procedure AssertValue(Value: Text)
    begin
        if Value <> ExpectedValue() then
            Error('Expected %1, got %2', ExpectedValue(), Value);
    end;

    local procedure ExpectedValue(): Text
    begin
        exit('v0');
    end;
}

codeunit 77556 "IsoStorage Hub K5 No Reads"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
        // Seed (committed before the first test); this app has no install code.
        IsolatedStorage.Set('NRK5', 'v0', DataScope::Company);
        Commit();
    end;

    [Test]
    procedure A_Writes()
    var
        Value: Text;
    begin
        Commit();
        IsolatedStorage.Set('NRK5', 'v1', DataScope::Company);
    end;

    [Test]
    procedure B_Reads_SecondTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('NRK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure C_Reads_ThirdTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('NRK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure D_Reads_FourthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('NRK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure E_Reads_FifthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('NRK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure F_Reads_SixthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('NRK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure G_Reads_SeventhTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('NRK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure H_Reads_EighthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('NRK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    local procedure AssertValue(Value: Text)
    begin
        if Value <> ExpectedValue() then
            Error('Expected %1, got %2', ExpectedValue(), Value);
    end;

    local procedure ExpectedValue(): Text
    begin
        exit('v0');
    end;
}

codeunit 77557 "IsoStorage Hub K4 OnRun Only"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
        // Seed (committed before the first test); this app has no install code.
        IsolatedStorage.Set('ORK4', 'v0', DataScope::Module);
        Commit();
        if not IsolatedStorage.Contains('ORK4', DataScope::Module) then
            Error('OnRun: key missing');
    end;

    [Test]
    procedure A_Writes()
    var
        Value: Text;
    begin
        Commit();
        IsolatedStorage.SetEncrypted('ORK4', 'v1', DataScope::Module);
    end;

    [Test]
    procedure B_Reads_SecondTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('ORK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure C_Reads_ThirdTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('ORK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure D_Reads_FourthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('ORK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure E_Reads_FifthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('ORK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure F_Reads_SixthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('ORK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure G_Reads_SeventhTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('ORK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure H_Reads_EighthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('ORK4', DataScope::Module, Value);
        AssertValue(Value);
    end;

    local procedure AssertValue(Value: Text)
    begin
        if Value <> ExpectedValue() then
            Error('Expected %1, got %2', ExpectedValue(), Value);
    end;

    local procedure ExpectedValue(): Text
    begin
        exit('v0');
    end;
}

codeunit 77558 "IsoStorage Hub K5 OnRun Only"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
        // Seed (committed before the first test); this app has no install code.
        IsolatedStorage.Set('ORK5', 'v0', DataScope::Company);
        Commit();
        if not IsolatedStorage.Contains('ORK5', DataScope::Company) then
            Error('OnRun: key missing');
    end;

    [Test]
    procedure A_Writes()
    var
        Value: Text;
    begin
        Commit();
        IsolatedStorage.Set('ORK5', 'v1', DataScope::Company);
    end;

    [Test]
    procedure B_Reads_SecondTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('ORK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure C_Reads_ThirdTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('ORK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure D_Reads_FourthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('ORK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure E_Reads_FifthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('ORK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure F_Reads_SixthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('ORK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure G_Reads_SeventhTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('ORK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    [Test]
    procedure H_Reads_EighthTest()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('ORK5', DataScope::Company, Value);
        AssertValue(Value);
    end;

    local procedure AssertValue(Value: Text)
    begin
        if Value <> ExpectedValue() then
            Error('Expected %1, got %2', ExpectedValue(), Value);
    end;

    local procedure ExpectedValue(): Text
    begin
        exit('v0');
    end;
}

codeunit 77559 "IsoStorage Hub K4 Contains"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
        IsolatedStorage.Set('CTK4', 'v0', DataScope::Module);
        Commit();
    end;

    [Test]
    procedure A_Writes()
    begin
        Commit();
        IsolatedStorage.SetEncrypted('CTK4', 'v1', DataScope::Module);
    end;

    [Test]
    procedure B_Contains_SecondTest()
    begin
        if not IsolatedStorage.Contains('CTK4', DataScope::Module) then
            Error('key not found');
    end;

    [Test]
    procedure C_Contains_ThirdTest()
    begin
        if not IsolatedStorage.Contains('CTK4', DataScope::Module) then
            Error('key not found');
    end;

    [Test]
    procedure D_Contains_FourthTest()
    begin
        if not IsolatedStorage.Contains('CTK4', DataScope::Module) then
            Error('key not found');
    end;

    [Test]
    procedure E_Contains_FifthTest()
    begin
        if not IsolatedStorage.Contains('CTK4', DataScope::Module) then
            Error('key not found');
    end;

    [Test]
    procedure F_Contains_SixthTest()
    begin
        if not IsolatedStorage.Contains('CTK4', DataScope::Module) then
            Error('key not found');
    end;

    [Test]
    procedure G_Contains_SeventhTest()
    begin
        if not IsolatedStorage.Contains('CTK4', DataScope::Module) then
            Error('key not found');
    end;

    [Test]
    procedure H_Contains_EighthTest()
    begin
        if not IsolatedStorage.Contains('CTK4', DataScope::Module) then
            Error('key not found');
    end;
}

codeunit 77560 "IsoStorage Hub K5 Contains"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
        IsolatedStorage.Set('CTK5', 'v0', DataScope::Company);
        Commit();
    end;

    [Test]
    procedure A_Writes()
    begin
        Commit();
        IsolatedStorage.Set('CTK5', 'v1', DataScope::Company);
    end;

    [Test]
    procedure B_Contains_SecondTest()
    begin
        if not IsolatedStorage.Contains('CTK5', DataScope::Company) then
            Error('key not found');
    end;

    [Test]
    procedure C_Contains_ThirdTest()
    begin
        if not IsolatedStorage.Contains('CTK5', DataScope::Company) then
            Error('key not found');
    end;

    [Test]
    procedure D_Contains_FourthTest()
    begin
        if not IsolatedStorage.Contains('CTK5', DataScope::Company) then
            Error('key not found');
    end;

    [Test]
    procedure E_Contains_FifthTest()
    begin
        if not IsolatedStorage.Contains('CTK5', DataScope::Company) then
            Error('key not found');
    end;

    [Test]
    procedure F_Contains_SixthTest()
    begin
        if not IsolatedStorage.Contains('CTK5', DataScope::Company) then
            Error('key not found');
    end;

    [Test]
    procedure G_Contains_SeventhTest()
    begin
        if not IsolatedStorage.Contains('CTK5', DataScope::Company) then
            Error('key not found');
    end;

    [Test]
    procedure H_Contains_EighthTest()
    begin
        if not IsolatedStorage.Contains('CTK5', DataScope::Company) then
            Error('key not found');
    end;
}
#endif
