// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/isolatedstorage/isolatedstorage-get-string-datascope-text-method
// Scope: in-scope
// Fixtures used: install codeunit 73339 "LT SQH Install" (SeqNextHubFunction.al) sets the keys I30K4C, I30K5C, I30K4L and I30K5L to v0
// Probe (AL Runner issue 9815, corpus issue 1759): the value of an isolated storage key that the FIRST test of a codeunit with
// RequiredTestIsolation = Function committed and then overwrote, read up to the thirtieth test, for the two ways the key gets its
// value before the tests: by install code (77571 to 77574) and by the codeunit's OnRun with one Set and one Commit() (77575 to 77578).
// Test T01 reads the key, commits and writes v1 (SetEncrypted for Module scope, Set for Company scope), then reads v1 back.
//   - Chain (77571, 77572 install; 77575, 77576 OnRun): OnRun checks the key with Contains; T02 to T30 read it with a Get and expect v0.
//   - Late (77573, 77574 install; 77577, 77578 OnRun): T02 to T29 do not touch the key; T30 reads it with a Get and expects v0.
// Measured with a standalone app of the same codeunits (install seed by its own Subtype = Install codeunit) on local BC 27.5, 28.5 and
// 29.0 through the TestRunnerHub: every test passed (248 of 248 on each). Neighbour: IsolatedStorageHubChain.al (corpus PR 1832, tests
// 2 to 8 of the OnRun seed, with Skip, No Reads, OnRun Only and Contains variants).
//
// Not measured: a thirty-first test or later; User and CompanyAndUser scope; Delete or a Set of the other scope in T01; a write without a
// Commit(); a failed T01; an OnRun that writes the key without a Commit() or makes two; RequiredTestIsolation = Codeunit or Disabled.
// Test runner route (corpus PR CI, 2026-12-02): the values above are what the TestRunnerHub route gives. The corpus CI leg of
// BC 27.5 runs the tests through Microsoft's page 130455 and codeunit 130450 "Test Runner - Isol. Codeunit" (no TestRunnerHub
// before BC 28). There T01's write is kept: every Get in T02 to T30 of the Chain codeunits and in T30 of the Late codeunits gives
// v1, for both seeds and both scopes (all 120 of those tests). The difference is the runner, not the
// BC version (corpus-writer rule 2; the same as IsolatedStorageHubChain.al), so these codeunits compile on BC 28 and later only.
// Object ids 77571-77578.
// BC versions: 28.5, 29.0 (asserted); 27.5 measured, not asserted (runner route, see above)

#if BC28PLUS

codeunit 77571 "IsoStorage H30 Inst K4 Chain"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
        if not IsolatedStorage.Contains('I30K4C', DataScope::Module) then
            Error('OnRun: key missing');
    end;

    [Test]
    procedure T01_Writes()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(1, Value);
        Commit();
        IsolatedStorage.SetEncrypted('I30K4C', 'v1', DataScope::Module);
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        if Value <> 'v1' then
            Error('Test 1: own write not visible, got %1', Value);
    end;

    [Test]
    procedure T02_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(2, Value);
    end;

    [Test]
    procedure T03_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(3, Value);
    end;

    [Test]
    procedure T04_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(4, Value);
    end;

    [Test]
    procedure T05_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(5, Value);
    end;

    [Test]
    procedure T06_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(6, Value);
    end;

    [Test]
    procedure T07_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(7, Value);
    end;

    [Test]
    procedure T08_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(8, Value);
    end;

    [Test]
    procedure T09_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(9, Value);
    end;

    [Test]
    procedure T10_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(10, Value);
    end;

    [Test]
    procedure T11_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(11, Value);
    end;

    [Test]
    procedure T12_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(12, Value);
    end;

    [Test]
    procedure T13_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(13, Value);
    end;

    [Test]
    procedure T14_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(14, Value);
    end;

    [Test]
    procedure T15_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(15, Value);
    end;

    [Test]
    procedure T16_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(16, Value);
    end;

    [Test]
    procedure T17_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(17, Value);
    end;

    [Test]
    procedure T18_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(18, Value);
    end;

    [Test]
    procedure T19_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(19, Value);
    end;

    [Test]
    procedure T20_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(20, Value);
    end;

    [Test]
    procedure T21_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(21, Value);
    end;

    [Test]
    procedure T22_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(22, Value);
    end;

    [Test]
    procedure T23_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(23, Value);
    end;

    [Test]
    procedure T24_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(24, Value);
    end;

    [Test]
    procedure T25_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(25, Value);
    end;

    [Test]
    procedure T26_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(26, Value);
    end;

    [Test]
    procedure T27_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(27, Value);
    end;

    [Test]
    procedure T28_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(28, Value);
    end;

    [Test]
    procedure T29_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(29, Value);
    end;

    [Test]
    procedure T30_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4C', DataScope::Module, Value);
        AssertValue(30, Value);
    end;

    local procedure AssertValue(Position: Integer; Value: Text)
    begin
        if Value <> 'v0' then
            Error('Test %1: expected v0, got %2', Position, Value);
    end;
}

codeunit 77572 "IsoStorage H30 Inst K5 Chain"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
    end;

    [Test]
    procedure T01_Writes()
    var
        Value: Text;
    begin
        Commit();
        IsolatedStorage.Set('I30K5C', 'v1', DataScope::Company);
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        if Value <> 'v1' then
            Error('Test 1: own write not visible, got %1', Value);
    end;

    [Test]
    procedure T02_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(2, Value);
    end;

    [Test]
    procedure T03_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(3, Value);
    end;

    [Test]
    procedure T04_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(4, Value);
    end;

    [Test]
    procedure T05_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(5, Value);
    end;

    [Test]
    procedure T06_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(6, Value);
    end;

    [Test]
    procedure T07_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(7, Value);
    end;

    [Test]
    procedure T08_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(8, Value);
    end;

    [Test]
    procedure T09_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(9, Value);
    end;

    [Test]
    procedure T10_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(10, Value);
    end;

    [Test]
    procedure T11_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(11, Value);
    end;

    [Test]
    procedure T12_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(12, Value);
    end;

    [Test]
    procedure T13_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(13, Value);
    end;

    [Test]
    procedure T14_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(14, Value);
    end;

    [Test]
    procedure T15_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(15, Value);
    end;

    [Test]
    procedure T16_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(16, Value);
    end;

    [Test]
    procedure T17_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(17, Value);
    end;

    [Test]
    procedure T18_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(18, Value);
    end;

    [Test]
    procedure T19_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(19, Value);
    end;

    [Test]
    procedure T20_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(20, Value);
    end;

    [Test]
    procedure T21_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(21, Value);
    end;

    [Test]
    procedure T22_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(22, Value);
    end;

    [Test]
    procedure T23_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(23, Value);
    end;

    [Test]
    procedure T24_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(24, Value);
    end;

    [Test]
    procedure T25_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(25, Value);
    end;

    [Test]
    procedure T26_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(26, Value);
    end;

    [Test]
    procedure T27_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(27, Value);
    end;

    [Test]
    procedure T28_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(28, Value);
    end;

    [Test]
    procedure T29_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(29, Value);
    end;

    [Test]
    procedure T30_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5C', DataScope::Company, Value);
        AssertValue(30, Value);
    end;

    local procedure AssertValue(Position: Integer; Value: Text)
    begin
        if Value <> 'v0' then
            Error('Test %1: expected v0, got %2', Position, Value);
    end;
}

codeunit 77573 "IsoStorage H30 Inst K4 Late"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
    end;

    [Test]
    procedure T01_Writes()
    var
        Value: Text;
    begin
        Commit();
        IsolatedStorage.SetEncrypted('I30K4L', 'v1', DataScope::Module);
        IsolatedStorage.Get('I30K4L', DataScope::Module, Value);
        if Value <> 'v1' then
            Error('Test 1: own write not visible, got %1', Value);
    end;

    [Test]
    procedure T02_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T03_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T04_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T05_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T06_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T07_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T08_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T09_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T10_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T11_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T12_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T13_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T14_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T15_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T16_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T17_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T18_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T19_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T20_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T21_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T22_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T23_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T24_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T25_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T26_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T27_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T28_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T29_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T30_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K4L', DataScope::Module, Value);
        AssertValue(30, Value);
    end;

    local procedure AssertValue(Position: Integer; Value: Text)
    begin
        if Value <> 'v0' then
            Error('Test %1: expected v0, got %2', Position, Value);
    end;
}

codeunit 77574 "IsoStorage H30 Inst K5 Late"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
    end;

    [Test]
    procedure T01_Writes()
    var
        Value: Text;
    begin
        Commit();
        IsolatedStorage.Set('I30K5L', 'v1', DataScope::Company);
        IsolatedStorage.Get('I30K5L', DataScope::Company, Value);
        if Value <> 'v1' then
            Error('Test 1: own write not visible, got %1', Value);
    end;

    [Test]
    procedure T02_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T03_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T04_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T05_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T06_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T07_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T08_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T09_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T10_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T11_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T12_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T13_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T14_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T15_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T16_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T17_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T18_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T19_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T20_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T21_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T22_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T23_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T24_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T25_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T26_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T27_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T28_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T29_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T30_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('I30K5L', DataScope::Company, Value);
        AssertValue(30, Value);
    end;

    local procedure AssertValue(Position: Integer; Value: Text)
    begin
        if Value <> 'v0' then
            Error('Test %1: expected v0, got %2', Position, Value);
    end;
}

codeunit 77575 "IsoStorage H30 OnRun K4 Chain"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
        // Seed: one plain Set, then one Commit().
        IsolatedStorage.Set('O30K4C', 'v0', DataScope::Module);
        Commit();
        if not IsolatedStorage.Contains('O30K4C', DataScope::Module) then
            Error('OnRun: key missing');
    end;

    [Test]
    procedure T01_Writes()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(1, Value);
        Commit();
        IsolatedStorage.SetEncrypted('O30K4C', 'v1', DataScope::Module);
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        if Value <> 'v1' then
            Error('Test 1: own write not visible, got %1', Value);
    end;

    [Test]
    procedure T02_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(2, Value);
    end;

    [Test]
    procedure T03_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(3, Value);
    end;

    [Test]
    procedure T04_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(4, Value);
    end;

    [Test]
    procedure T05_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(5, Value);
    end;

    [Test]
    procedure T06_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(6, Value);
    end;

    [Test]
    procedure T07_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(7, Value);
    end;

    [Test]
    procedure T08_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(8, Value);
    end;

    [Test]
    procedure T09_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(9, Value);
    end;

    [Test]
    procedure T10_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(10, Value);
    end;

    [Test]
    procedure T11_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(11, Value);
    end;

    [Test]
    procedure T12_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(12, Value);
    end;

    [Test]
    procedure T13_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(13, Value);
    end;

    [Test]
    procedure T14_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(14, Value);
    end;

    [Test]
    procedure T15_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(15, Value);
    end;

    [Test]
    procedure T16_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(16, Value);
    end;

    [Test]
    procedure T17_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(17, Value);
    end;

    [Test]
    procedure T18_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(18, Value);
    end;

    [Test]
    procedure T19_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(19, Value);
    end;

    [Test]
    procedure T20_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(20, Value);
    end;

    [Test]
    procedure T21_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(21, Value);
    end;

    [Test]
    procedure T22_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(22, Value);
    end;

    [Test]
    procedure T23_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(23, Value);
    end;

    [Test]
    procedure T24_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(24, Value);
    end;

    [Test]
    procedure T25_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(25, Value);
    end;

    [Test]
    procedure T26_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(26, Value);
    end;

    [Test]
    procedure T27_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(27, Value);
    end;

    [Test]
    procedure T28_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(28, Value);
    end;

    [Test]
    procedure T29_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(29, Value);
    end;

    [Test]
    procedure T30_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4C', DataScope::Module, Value);
        AssertValue(30, Value);
    end;

    local procedure AssertValue(Position: Integer; Value: Text)
    begin
        if Value <> 'v0' then
            Error('Test %1: expected v0, got %2', Position, Value);
    end;
}

codeunit 77576 "IsoStorage H30 OnRun K5 Chain"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
        // Seed: one plain Set, then one Commit().
        IsolatedStorage.Set('O30K5C', 'v0', DataScope::Company);
        Commit();
    end;

    [Test]
    procedure T01_Writes()
    var
        Value: Text;
    begin
        Commit();
        IsolatedStorage.Set('O30K5C', 'v1', DataScope::Company);
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        if Value <> 'v1' then
            Error('Test 1: own write not visible, got %1', Value);
    end;

    [Test]
    procedure T02_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(2, Value);
    end;

    [Test]
    procedure T03_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(3, Value);
    end;

    [Test]
    procedure T04_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(4, Value);
    end;

    [Test]
    procedure T05_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(5, Value);
    end;

    [Test]
    procedure T06_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(6, Value);
    end;

    [Test]
    procedure T07_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(7, Value);
    end;

    [Test]
    procedure T08_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(8, Value);
    end;

    [Test]
    procedure T09_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(9, Value);
    end;

    [Test]
    procedure T10_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(10, Value);
    end;

    [Test]
    procedure T11_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(11, Value);
    end;

    [Test]
    procedure T12_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(12, Value);
    end;

    [Test]
    procedure T13_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(13, Value);
    end;

    [Test]
    procedure T14_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(14, Value);
    end;

    [Test]
    procedure T15_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(15, Value);
    end;

    [Test]
    procedure T16_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(16, Value);
    end;

    [Test]
    procedure T17_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(17, Value);
    end;

    [Test]
    procedure T18_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(18, Value);
    end;

    [Test]
    procedure T19_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(19, Value);
    end;

    [Test]
    procedure T20_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(20, Value);
    end;

    [Test]
    procedure T21_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(21, Value);
    end;

    [Test]
    procedure T22_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(22, Value);
    end;

    [Test]
    procedure T23_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(23, Value);
    end;

    [Test]
    procedure T24_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(24, Value);
    end;

    [Test]
    procedure T25_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(25, Value);
    end;

    [Test]
    procedure T26_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(26, Value);
    end;

    [Test]
    procedure T27_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(27, Value);
    end;

    [Test]
    procedure T28_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(28, Value);
    end;

    [Test]
    procedure T29_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(29, Value);
    end;

    [Test]
    procedure T30_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5C', DataScope::Company, Value);
        AssertValue(30, Value);
    end;

    local procedure AssertValue(Position: Integer; Value: Text)
    begin
        if Value <> 'v0' then
            Error('Test %1: expected v0, got %2', Position, Value);
    end;
}

codeunit 77577 "IsoStorage H30 OnRun K4 Late"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
        // Seed: one plain Set, then one Commit().
        IsolatedStorage.Set('O30K4L', 'v0', DataScope::Module);
        Commit();
    end;

    [Test]
    procedure T01_Writes()
    var
        Value: Text;
    begin
        Commit();
        IsolatedStorage.SetEncrypted('O30K4L', 'v1', DataScope::Module);
        IsolatedStorage.Get('O30K4L', DataScope::Module, Value);
        if Value <> 'v1' then
            Error('Test 1: own write not visible, got %1', Value);
    end;

    [Test]
    procedure T02_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T03_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T04_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T05_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T06_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T07_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T08_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T09_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T10_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T11_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T12_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T13_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T14_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T15_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T16_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T17_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T18_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T19_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T20_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T21_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T22_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T23_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T24_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T25_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T26_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T27_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T28_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T29_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T30_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K4L', DataScope::Module, Value);
        AssertValue(30, Value);
    end;

    local procedure AssertValue(Position: Integer; Value: Text)
    begin
        if Value <> 'v0' then
            Error('Test %1: expected v0, got %2', Position, Value);
    end;
}

codeunit 77578 "IsoStorage H30 OnRun K5 Late"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    begin
        // Seed: one plain Set, then one Commit().
        IsolatedStorage.Set('O30K5L', 'v0', DataScope::Company);
        Commit();
    end;

    [Test]
    procedure T01_Writes()
    var
        Value: Text;
    begin
        Commit();
        IsolatedStorage.Set('O30K5L', 'v1', DataScope::Company);
        IsolatedStorage.Get('O30K5L', DataScope::Company, Value);
        if Value <> 'v1' then
            Error('Test 1: own write not visible, got %1', Value);
    end;

    [Test]
    procedure T02_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T03_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T04_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T05_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T06_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T07_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T08_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T09_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T10_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T11_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T12_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T13_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T14_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T15_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T16_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T17_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T18_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T19_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T20_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T21_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T22_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T23_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T24_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T25_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T26_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T27_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T28_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T29_NoRead()
    begin
        // Does not touch the key.
    end;

    [Test]
    procedure T30_Reads()
    var
        Value: Text;
    begin
        IsolatedStorage.Get('O30K5L', DataScope::Company, Value);
        AssertValue(30, Value);
    end;

    local procedure AssertValue(Position: Integer; Value: Text)
    begin
        if Value <> 'v0' then
            Error('Test %1: expected v0, got %2', Position, Value);
    end;
}

#endif
