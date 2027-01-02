// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/isolatedstorage/isolatedstorage-set-string-string-datascope-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-integer-integer-string-table-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
// Scope: in-scope
// Fixtures used: none
// Probe (AL Runner pull request 12157): does a later codeunit find a Module scope key that a session set which a hub codeunit
//   with RequiredTestIsolation = Disabled started? The key is set by the codeunit of the session, by one of its company-open
//   subscribers, or by a session in another company; with a Commit statement, or committed by the end of the session alone.
//   "SKS Starts" and "SKS Starts Failing" (hub leg) start one session per test. "SKS Reads" and "SKS Reads Failing" read the keys.
// Measured on BC 28.5, local BC on Linux, as a standalone app (2027-01-02), one codeunit per session and the reader right after
//   it: every key is there in the next codeunit and in a later codeunit under Codeunit isolation. A session that fails with Error
//   keeps the key it committed, and a key it did not commit is not there.
// Route: the values describe the bc-linux route (hub leg first, then 130450). BC 27 has no hub leg; not measured there.
// Object ids 88952-88966. The other company is the first company whose name differs; a run with one company fails the two tests.
// BC versions: 28.5

#if BC28PLUS

/// The company-open subscriber that sets a key. One row while a test of "SKS Starts" waits for its session, else empty.
table 88952 "SKS Arm"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;

    fields
    {
        field(1; Place; Code[20]) { }
        field(2; Commits; Boolean) { }
        field(3; KeyName; Text[50]) { }
    }

    keys
    {
        key(PK; Place) { Clustered = true; }
    }
}

codeunit 88953 "SKS Run Commits"
{
    trigger OnRun()
    begin
        IsolatedStorage.Set('SKSRunCommits', 'a');
        Commit();
    end;
}

codeunit 88954 "SKS Run Plain"
{
    trigger OnRun()
    begin
        IsolatedStorage.Set('SKSRunPlain', 'a');
    end;
}

codeunit 88955 "SKS Other Commits"
{
    trigger OnRun()
    begin
        IsolatedStorage.Set('SKSOtherCommits', 'a');
        Commit();
    end;
}

codeunit 88956 "SKS Other Plain"
{
    trigger OnRun()
    begin
        IsolatedStorage.Set('SKSOtherPlain', 'a');
    end;
}

codeunit 88957 "SKS Fail Commits"
{
    trigger OnRun()
    begin
        IsolatedStorage.Set('SKSFailCommits', 'a');
        Commit();
        Error('stop');
    end;
}

codeunit 88958 "SKS Fail Plain"
{
    trigger OnRun()
    begin
        IsolatedStorage.Set('SKSFailPlain', 'a');
        Error('stop');
    end;
}

codeunit 88959 "SKS Quiet"
{
    trigger OnRun()
    begin
    end;
}

codeunit 88960 "SKS Open"
{
    InherentPermissions = X;
    InherentEntitlements = X;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure AtCompanyOpen()
    begin
        SetAt('OPEN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AtLogin()
    begin
        SetAt('LOGIN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure AtCompleted()
    begin
        SetAt('COMPLETED');
    end;

    local procedure SetAt(Place: Code[20])
    var
        Arm: Record "SKS Arm";
    begin
        if CurrentClientType() <> ClientType::Background then
            exit;
        if not Arm.Get(Place) then
            exit;
        IsolatedStorage.Set(Arm.KeyName, 'a');
        if Arm.Commits then
            Commit();
    end;
}

codeunit 88961 "SKS Tools"
{
    procedure StartWithOpen(Place: Code[20]; Commits: Boolean; KeyName: Text[50]; InCompany: Text[30])
    var
        Arm: Record "SKS Arm";
        Id: Integer;
    begin
        Arm.Place := Place;
        Arm.Commits := Commits;
        Arm.KeyName := KeyName;
        Arm.Insert();
        Commit();
        StartSession(Id, Codeunit::"SKS Quiet", InCompany);
        WaitFor(KeyName);
        Arm.Delete();
        Commit();
    end;

    /// The session runs beside the test: waits for the key it sets, 30 seconds at most.
    procedure WaitFor(KeyName: Text)
    var
        Tries: Integer;
    begin
        while not IsolatedStorage.Contains(KeyName) and (Tries < 150) do begin
            Sleep(200);
            Tries += 1;
        end;
    end;

    procedure OtherCompany(): Text[30]
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        Company.FindFirst();
        exit(Company.Name);
    end;

    procedure IsThere(KeyName: Text)
    var
        Value: Text;
    begin
        if not IsolatedStorage.Get(KeyName, Value) then
            Error('%1 is not there', KeyName);
        if Value <> 'a' then
            Error('%1 holds <%2>', KeyName, Value);
    end;
}

codeunit 88962 "SKS Starts"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure RunCommits()
    var
        Id: Integer;
    begin
        Commit();
        StartSession(Id, Codeunit::"SKS Run Commits");
        Tools.WaitFor('SKSRunCommits');
    end;

    [Test]
    procedure RunPlain()
    var
        Id: Integer;
    begin
        Commit();
        StartSession(Id, Codeunit::"SKS Run Plain");
        Tools.WaitFor('SKSRunPlain');
    end;

    [Test]
    procedure OtherCommits()
    var
        Id: Integer;
    begin
        Commit();
        StartSession(Id, Codeunit::"SKS Other Commits", Tools.OtherCompany());
        Tools.WaitFor('SKSOtherCommits');
    end;

    [Test]
    procedure OtherPlain()
    var
        Id: Integer;
    begin
        Commit();
        StartSession(Id, Codeunit::"SKS Other Plain", Tools.OtherCompany());
        Tools.WaitFor('SKSOtherPlain');
    end;

    [Test]
    procedure CompletedCommits()
    begin
        Tools.StartWithOpen('COMPLETED', true, 'SKSCompletedCommits', OwnCompany());
    end;

    [Test]
    procedure CompletedPlain()
    begin
        Tools.StartWithOpen('COMPLETED', false, 'SKSCompletedPlain', OwnCompany());
    end;

    [Test]
    procedure OpenCommits()
    begin
        Tools.StartWithOpen('OPEN', true, 'SKSOpenCommits', OwnCompany());
    end;

    [Test]
    procedure OpenPlain()
    begin
        Tools.StartWithOpen('OPEN', false, 'SKSOpenPlain', OwnCompany());
    end;

    [Test]
    procedure LoginCommits()
    begin
        Tools.StartWithOpen('LOGIN', true, 'SKSLoginCommits', OwnCompany());
    end;

    [Test]
    procedure LoginPlain()
    begin
        Tools.StartWithOpen('LOGIN', false, 'SKSLoginPlain', OwnCompany());
    end;

    [Test]
    procedure OtherOpenPlain()
    begin
        Tools.StartWithOpen('COMPLETED', false, 'SKSOtherOpenPlain', Tools.OtherCompany());
    end;

    local procedure OwnCompany(): Text[30]
    begin
        exit(CopyStr(CompanyName(), 1, 30));
    end;

    var
        Tools: Codeunit "SKS Tools";
}

codeunit 88963 "SKS Reads"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure RunCommits()
    begin
        Tools.IsThere('SKSRunCommits');
    end;

    [Test]
    procedure RunPlain()
    begin
        Tools.IsThere('SKSRunPlain');
    end;

    [Test]
    procedure OtherCommits()
    begin
        Tools.IsThere('SKSOtherCommits');
    end;

    [Test]
    procedure OtherPlain()
    begin
        Tools.IsThere('SKSOtherPlain');
    end;

    [Test]
    procedure CompletedCommits()
    begin
        Tools.IsThere('SKSCompletedCommits');
    end;

    [Test]
    procedure CompletedPlain()
    begin
        Tools.IsThere('SKSCompletedPlain');
    end;

    [Test]
    procedure OpenCommits()
    begin
        Tools.IsThere('SKSOpenCommits');
    end;

    [Test]
    procedure OpenPlain()
    begin
        Tools.IsThere('SKSOpenPlain');
    end;

    [Test]
    procedure LoginCommits()
    begin
        Tools.IsThere('SKSLoginCommits');
    end;

    [Test]
    procedure LoginPlain()
    begin
        Tools.IsThere('SKSLoginPlain');
    end;

    [Test]
    procedure OtherOpenPlain()
    begin
        Tools.IsThere('SKSOtherOpenPlain');
    end;

    var
        Tools: Codeunit "SKS Tools";
}

codeunit 88964 "SKS Starts Failing"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure FailPlain()
    var
        Id: Integer;
    begin
        Commit();
        StartSession(Id, Codeunit::"SKS Fail Plain");
    end;

    [Test]
    procedure FailCommits()
    var
        Tools: Codeunit "SKS Tools";
        Id: Integer;
    begin
        Commit();
        StartSession(Id, Codeunit::"SKS Fail Commits");
        Tools.WaitFor('SKSFailCommits');
    end;
}

codeunit 88965 "SKS Reads Failing"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure FailCommits()
    var
        Tools: Codeunit "SKS Tools";
    begin
        Tools.IsThere('SKSFailCommits');
    end;

    [Test]
    procedure FailPlain_IsNotThere()
    begin
        if IsolatedStorage.Contains('SKSFailPlain') then
            Error('SKSFailPlain is there');
    end;
}

codeunit 88966 "SKS Reads Later"
{
    Subtype = Test;

    [Test]
    procedure RunPlain()
    var
        Tools: Codeunit "SKS Tools";
    begin
        Tools.IsThere('SKSRunPlain');
    end;

    [Test]
    procedure OtherPlain()
    var
        Tools: Codeunit "SKS Tools";
    begin
        Tools.IsThere('SKSOtherPlain');
    end;

    [Test]
    procedure OpenPlain()
    var
        Tools: Codeunit "SKS Tools";
    begin
        Tools.IsThere('SKSOpenPlain');
    end;
}

#endif
