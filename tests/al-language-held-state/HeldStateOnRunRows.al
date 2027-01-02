// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); HLS Seen (87241) and HLS State (87242), tests/al-language-held-state-login, whose
//   OnAfterLogin subscriber (87243) writes the login rows
// Probe (al-runner PR 11666, issue 11837): what a later codeunit of runner 130450 reads of the login's rows after the OnRun of an
//   earlier one changed them. LgnRunnerSessionsFill.al measures an Insert, a Delete and a Rename in OnRun (rolled back when the codeunit
//   ends); this file adds the Modify, the ModifyAll, each with and without Commit(), all kinds in one OnRun with Commit(), and an OnRun
//   that changes a login table and also a table the login does not write, without and with Commit().
// Fixture: the login writes one row per kind of state into "HLS Seen", keyed by the session id: LANGUAGE = 1031, AREA =
//   #Basic,#Suite, ROWS = 2. "HLSR Other" holds one row that the install code of this file writes: SEED = installed.
//   A writer changes rows only when its session has the login's rows, so the discovery session, which has none, changes nothing.
//   A SingleInstance memo keeps the writers that changed rows; every reader asserts that its writer is in it and that the session
//   logged in once, so writer and reader ran in one session.
// Object ids: codeunits 89621-89626, 89650-89651, 89653-89654, 89658-89661, 89664-89665; table 89650.
// BC versions: 28.5 (measured on a local BC on Linux, as a standalone extension); 29.0 from the CI run. Not BC 27.5 (no TestRunnerHub), as
//   the other cell files of this app.

#if BC28PLUS
table 89650 "HLSR Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Name; Code[10]) { }
        field(2; Value; Text[30]) { }
    }

    keys
    {
        key(PK; Name) { Clustered = true; }
    }
}

codeunit 89624 "HLSR Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    var
        Other: Record "HLSR Other";
    begin
        Other.DeleteAll();
        Other.Name := 'SEED';
        Other.Value := 'installed';
        Other.Insert();
    end;
}

// singleinstance-shared-on-purpose: the subject is what the codeunits of one session share; only the writers of this file fill it.
codeunit 89621 "HLSR Memo"
{
    SingleInstance = true;

    var
        Writers: List of [Text];

    procedure AddWriter(Writer: Text)
    begin
        Writers.Add(Writer);
    end;

    procedure HasWriter(Writer: Text): Boolean
    begin
        exit(Writers.Contains(Writer));
    end;
}

codeunit 89622 "HLSR Probe"
{
    procedure Value(Name: Code[30]): Text
    var
        Seen: Record "HLS Seen";
    begin
        if Seen.Get(SessionId(), Name) then
            exit(Seen.Value);
        exit('no row');
    end;

    procedure Rows(): Text
    begin
        exit('LANGUAGE ' + Value('LANGUAGE') + '; AREA ' + Value('AREA') + '; ROWS ' + Value('ROWS') + '; RENAMED ' + Value('RENAMED') + '; NEW ' + Value('NEW'));
    end;

    procedure OtherValue(Name: Code[10]): Text
    var
        Other: Record "HLSR Other";
    begin
        if Other.Get(Name) then
            exit(Other.Value);
        exit('no row');
    end;

    procedure OtherRows(): Text
    begin
        exit('SEED ' + OtherValue('SEED') + '; INSERTED ' + OtherValue('INSERTED'));
    end;

    // Asserts that the writer changed rows in this session and that the session logged in once.
    procedure SameSession(var Observer: Codeunit "Probe Observer"; Writer: Text)
    var
        Memo: Codeunit "HLSR Memo";
        State: Codeunit "HLS State";
    begin
        Observer.Observe('the writer ran in this session', Format(Memo.HasWriter(Writer)));
        Observer.Observe('logins of this session', Format(State.GetLogins()));
        Observer.Expect('the writer ran in this session', 'Yes');
        Observer.Expect('logins of this session', '1');
    end;
}

// The Disabled codeunit without handlers runs through the TestRunnerHub first and holds the login (BC 28 and later).
codeunit 89623 "HLSR Hub"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSR Probe";

    [Test]
    procedure HLSR_Hub_Rows()
    begin
        Observer.Observe('rows of this session', Probe.Rows());
        Observer.Expect('rows of this session', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Verify();
    end;
}

// OnRun modifies a row the login wrote, no Commit()
codeunit 89650 "HLSR W Modify"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSR Probe";
        Before: Text;
        After: Text;

    trigger OnRun()
    var
        Seen: Record "HLS Seen";
        Memo: Codeunit "HLSR Memo";
    begin
        Before := Probe.Rows();
        if Seen.Get(SessionId(), 'LANGUAGE') then begin
            Seen.Value := 'MODIFIED';
            Seen.Modify();
            Memo.AddWriter('Modify');
        end;
        After := Probe.Rows();
    end;

    [Test]
    procedure HLSR_Modify_Own()
    begin
        Observer.Observe('rows before the change in OnRun', Before);
        Observer.Observe('rows after the change in OnRun', After);
        Observer.Observe('rows in the test', Probe.Rows());
        Observer.Expect('rows before the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('rows after the change in OnRun', 'LANGUAGE MODIFIED; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('rows in the test', 'LANGUAGE MODIFIED; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Verify();
    end;
}

// Reads after the Modify
codeunit 89651 "HLSR R Modify"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSR Probe";
        Before: Text;
        After: Text;

    trigger OnRun()
    begin
        Before := Probe.Rows();
        After := Probe.Rows();
    end;

    [Test]
    procedure HLSR_Modify_Next()
    begin
        Probe.SameSession(Observer, 'Modify');
        Observer.Observe('rows before the change in OnRun', Before);
        Observer.Observe('rows after the change in OnRun', After);
        Observer.Observe('rows in the test', Probe.Rows());
        Observer.Expect('rows before the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('rows after the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('rows in the test', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Verify();
    end;
}

// OnRun modifies a row the login wrote and commits
codeunit 89653 "HLSR W Modify Commit"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSR Probe";
        Before: Text;
        After: Text;

    trigger OnRun()
    var
        Seen: Record "HLS Seen";
        Memo: Codeunit "HLSR Memo";
    begin
        Before := Probe.Rows();
        if Seen.Get(SessionId(), 'LANGUAGE') then begin
            Seen.Value := 'MODIFIED';
            Seen.Modify();
            Memo.AddWriter('ModifyCommit');
        end;
        Commit();
        After := Probe.Rows();
    end;

    [Test]
    procedure HLSR_ModifyCommit_Own()
    begin
        Observer.Observe('rows before the change in OnRun', Before);
        Observer.Observe('rows after the change in OnRun', After);
        Observer.Observe('rows in the test', Probe.Rows());
        Observer.Expect('rows before the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('rows after the change in OnRun', 'LANGUAGE MODIFIED; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('rows in the test', 'LANGUAGE MODIFIED; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Verify();
    end;
}

// Reads after the committed Modify
codeunit 89654 "HLSR R Modify Commit"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSR Probe";
        Before: Text;
        After: Text;

    trigger OnRun()
    begin
        Before := Probe.Rows();
        After := Probe.Rows();
    end;

    [Test]
    procedure HLSR_ModifyCommit_Next()
    begin
        Probe.SameSession(Observer, 'ModifyCommit');
        Observer.Observe('rows before the change in OnRun', Before);
        Observer.Observe('rows after the change in OnRun', After);
        Observer.Observe('rows in the test', Probe.Rows());
        Observer.Expect('rows before the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('rows after the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('rows in the test', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Verify();
    end;
}

// OnRun runs ModifyAll over rows the login wrote and commits
codeunit 89625 "HLSR W ModifyAll"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSR Probe";
        Before: Text;
        After: Text;

    trigger OnRun()
    var
        Seen: Record "HLS Seen";
        Memo: Codeunit "HLSR Memo";
    begin
        Before := Probe.Rows();
        if Seen.Get(SessionId(), 'LANGUAGE') then begin
            Seen.SetRange("Session No.", SessionId());
            Seen.SetFilter(Name, 'LANGUAGE|AREA');
            Seen.ModifyAll(Value, 'ALL');
            Memo.AddWriter('ModifyAll');
        end;
        Commit();
        After := Probe.Rows();
    end;

    [Test]
    procedure HLSR_ModifyAll_Own()
    begin
        Observer.Observe('rows before the change in OnRun', Before);
        Observer.Observe('rows after the change in OnRun', After);
        Observer.Observe('rows in the test', Probe.Rows());
        Observer.Expect('rows before the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('rows after the change in OnRun', 'LANGUAGE ALL; AREA ALL; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('rows in the test', 'LANGUAGE ALL; AREA ALL; ROWS 2; RENAMED no row; NEW no row');
        Observer.Verify();
    end;
}

// Reads after the committed ModifyAll
codeunit 89626 "HLSR R ModifyAll"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSR Probe";
        Before: Text;
        After: Text;

    trigger OnRun()
    begin
        Before := Probe.Rows();
        After := Probe.Rows();
    end;

    [Test]
    procedure HLSR_ModifyAll_Next()
    begin
        Probe.SameSession(Observer, 'ModifyAll');
        Observer.Observe('rows before the change in OnRun', Before);
        Observer.Observe('rows after the change in OnRun', After);
        Observer.Observe('rows in the test', Probe.Rows());
        Observer.Expect('rows before the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('rows after the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('rows in the test', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Verify();
    end;
}

// OnRun modifies, deletes, renames and inserts, and commits
codeunit 89658 "HLSR W Mixed"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSR Probe";
        Before: Text;
        After: Text;

    trigger OnRun()
    var
        Seen: Record "HLS Seen";
        Memo: Codeunit "HLSR Memo";
    begin
        Before := Probe.Rows();
        if Seen.Get(SessionId(), 'LANGUAGE') then begin
            Seen.Value := 'MODIFIED';
            Seen.Modify();
            if Seen.Get(SessionId(), 'AREA') then
                Seen.Delete();
            if Seen.Get(SessionId(), 'ROWS') then begin
                Seen.Rename(SessionId(), 'RENAMED');
                Seen.Init();
                Seen."Session No." := SessionId();
                Seen.Name := 'NEW';
                Seen.Value := 'INSERTED';
                Seen.Insert();
            end;
            Memo.AddWriter('Mixed');
        end;
        Commit();
        After := Probe.Rows();
    end;

    [Test]
    procedure HLSR_Mixed_Own()
    begin
        Observer.Observe('rows before the change in OnRun', Before);
        Observer.Observe('rows after the change in OnRun', After);
        Observer.Observe('rows in the test', Probe.Rows());
        Observer.Expect('rows before the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('rows after the change in OnRun', 'LANGUAGE MODIFIED; AREA no row; ROWS no row; RENAMED 2; NEW INSERTED');
        Observer.Expect('rows in the test', 'LANGUAGE MODIFIED; AREA no row; ROWS no row; RENAMED 2; NEW INSERTED');
        Observer.Verify();
    end;
}

// Reads after the four kinds of change
codeunit 89659 "HLSR R Mixed"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSR Probe";
        Before: Text;
        After: Text;

    trigger OnRun()
    begin
        Before := Probe.Rows();
        After := Probe.Rows();
    end;

    [Test]
    procedure HLSR_Mixed_Next()
    begin
        Probe.SameSession(Observer, 'Mixed');
        Observer.Observe('rows before the change in OnRun', Before);
        Observer.Observe('rows after the change in OnRun', After);
        Observer.Observe('rows in the test', Probe.Rows());
        Observer.Expect('rows before the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('rows after the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('rows in the test', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Verify();
    end;
}

// OnRun modifies a login row and modifies and inserts rows of a table the login does not write, no Commit()
codeunit 89660 "HLSR W Tables"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSR Probe";
        Before: Text;
        After: Text;
        BeforeOther: Text;
        AfterOther: Text;

    trigger OnRun()
    var
        Seen: Record "HLS Seen";
        Other: Record "HLSR Other";
        Memo: Codeunit "HLSR Memo";
    begin
        Before := Probe.Rows();
        BeforeOther := Probe.OtherRows();
        if Seen.Get(SessionId(), 'LANGUAGE') then begin
            Seen.Value := 'MODIFIED';
            Seen.Modify();
            Other.Get('SEED');
            Other.Value := 'CHANGED';
            Other.Modify();
            Other.Name := 'INSERTED';
            Other.Value := 'new';
            Other.Insert();
            Memo.AddWriter('Tables');
        end;
        After := Probe.Rows();
        AfterOther := Probe.OtherRows();
    end;

    [Test]
    procedure HLSR_Tables_Own_Login()
    begin
        Observer.Observe('login rows before the change in OnRun', Before);
        Observer.Observe('login rows after the change in OnRun', After);
        Observer.Observe('login rows in the test', Probe.Rows());
        Observer.Expect('login rows before the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('login rows after the change in OnRun', 'LANGUAGE MODIFIED; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('login rows in the test', 'LANGUAGE MODIFIED; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Verify();
    end;

    [Test]
    procedure HLSR_Tables_Own_Other()
    begin
        Observer.Observe('other rows before the change in OnRun', BeforeOther);
        Observer.Observe('other rows after the change in OnRun', AfterOther);
        Observer.Observe('other rows in the test', Probe.OtherRows());
        Observer.Expect('other rows before the change in OnRun', 'SEED installed; INSERTED no row');
        Observer.Expect('other rows after the change in OnRun', 'SEED CHANGED; INSERTED new');
        Observer.Expect('other rows in the test', 'SEED CHANGED; INSERTED new');
        Observer.Verify();
    end;
}

// Reads both tables after the changes of both
codeunit 89661 "HLSR R Tables"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSR Probe";
        Before: Text;
        After: Text;
        BeforeOther: Text;
        AfterOther: Text;

    trigger OnRun()
    begin
        Before := Probe.Rows();
        After := Probe.Rows();
        BeforeOther := Probe.OtherRows();
        AfterOther := Probe.OtherRows();
    end;

    [Test]
    procedure HLSR_Tables_Next_Login()
    begin
        Probe.SameSession(Observer, 'Tables');
        Observer.Observe('login rows before the change in OnRun', Before);
        Observer.Observe('login rows after the change in OnRun', After);
        Observer.Observe('login rows in the test', Probe.Rows());
        Observer.Expect('login rows before the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('login rows after the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('login rows in the test', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Verify();
    end;

    [Test]
    procedure HLSR_Tables_Next_Other()
    begin
        Probe.SameSession(Observer, 'Tables');
        Observer.Observe('other rows before the change in OnRun', BeforeOther);
        Observer.Observe('other rows after the change in OnRun', AfterOther);
        Observer.Observe('other rows in the test', Probe.OtherRows());
        Observer.Expect('other rows before the change in OnRun', 'SEED installed; INSERTED no row');
        Observer.Expect('other rows after the change in OnRun', 'SEED installed; INSERTED no row');
        Observer.Expect('other rows in the test', 'SEED installed; INSERTED no row');
        Observer.Verify();
    end;
}

// OnRun modifies a login row and modifies and inserts rows of a table the login does not write, and commits
codeunit 89664 "HLSR W Tables Commit"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSR Probe";
        Before: Text;
        After: Text;
        BeforeOther: Text;
        AfterOther: Text;

    trigger OnRun()
    var
        Seen: Record "HLS Seen";
        Other: Record "HLSR Other";
        Memo: Codeunit "HLSR Memo";
    begin
        Before := Probe.Rows();
        BeforeOther := Probe.OtherRows();
        if Seen.Get(SessionId(), 'LANGUAGE') then begin
            Seen.Value := 'MODIFIED';
            Seen.Modify();
            Other.Get('SEED');
            Other.Value := 'CHANGED';
            Other.Modify();
            Other.Name := 'INSERTED';
            Other.Value := 'new';
            Other.Insert();
            Memo.AddWriter('TablesCommit');
        end;
        Commit();
        After := Probe.Rows();
        AfterOther := Probe.OtherRows();
    end;

    [Test]
    procedure HLSR_TablesCommit_Own_Login()
    begin
        Observer.Observe('login rows before the change in OnRun', Before);
        Observer.Observe('login rows after the change in OnRun', After);
        Observer.Observe('login rows in the test', Probe.Rows());
        Observer.Expect('login rows before the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('login rows after the change in OnRun', 'LANGUAGE MODIFIED; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('login rows in the test', 'LANGUAGE MODIFIED; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Verify();
    end;

    [Test]
    procedure HLSR_TablesCommit_Own_Other()
    begin
        Observer.Observe('other rows before the change in OnRun', BeforeOther);
        Observer.Observe('other rows after the change in OnRun', AfterOther);
        Observer.Observe('other rows in the test', Probe.OtherRows());
        Observer.Expect('other rows before the change in OnRun', 'SEED installed; INSERTED no row');
        Observer.Expect('other rows after the change in OnRun', 'SEED CHANGED; INSERTED new');
        Observer.Expect('other rows in the test', 'SEED CHANGED; INSERTED new');
        Observer.Verify();
    end;
}

// Reads both tables after the committed changes of both
codeunit 89665 "HLSR R Tables Commit"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLSR Probe";
        Before: Text;
        After: Text;
        BeforeOther: Text;
        AfterOther: Text;

    trigger OnRun()
    begin
        Before := Probe.Rows();
        After := Probe.Rows();
        BeforeOther := Probe.OtherRows();
        AfterOther := Probe.OtherRows();
    end;

    [Test]
    procedure HLSR_TablesCommit_Next_Login()
    begin
        Probe.SameSession(Observer, 'TablesCommit');
        Observer.Observe('login rows before the change in OnRun', Before);
        Observer.Observe('login rows after the change in OnRun', After);
        Observer.Observe('login rows in the test', Probe.Rows());
        Observer.Expect('login rows before the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('login rows after the change in OnRun', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Expect('login rows in the test', 'LANGUAGE 1031; AREA #Basic,#Suite; ROWS 2; RENAMED no row; NEW no row');
        Observer.Verify();
    end;

    [Test]
    procedure HLSR_TablesCommit_Next_Other()
    begin
        Probe.SameSession(Observer, 'TablesCommit');
        Observer.Observe('other rows before the change in OnRun', BeforeOther);
        Observer.Observe('other rows after the change in OnRun', AfterOther);
        Observer.Observe('other rows in the test', Probe.OtherRows());
        Observer.Expect('other rows before the change in OnRun', 'SEED installed; INSERTED no row');
        Observer.Expect('other rows after the change in OnRun', 'SEED installed; INSERTED no row');
        Observer.Expect('other rows in the test', 'SEED installed; INSERTED no row');
        Observer.Verify();
    end;
}
#endif
