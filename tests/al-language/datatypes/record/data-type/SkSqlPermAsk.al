// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/sessioninformation/sessioninformation-data-type
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-permissions
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Permissions Mock (131006) from the dependency; own tables 76303-76315, permission sets
//   76303-76304, codeunits 76303-76307.
// local object: the permission state of the session is the thing under test, so the tables and permission sets are own objects.
// Probe (review of al-runner PR 10286, finding H2): SkSqlBudget.al "plain first" (SZ_FirstInsert_TriggerSetupRunsAl) was measured with
//   TestPermissions = Disabled only, with ReadPermission called in the trigger setup ask (GlobalTriggerManagement
//   OnAfterGetDatabaseTableTriggerSetup) by xapp-a's relay (LmXaLoginCaches.al). Here a manual subscriber bound by the test calls
//   ReadPermission of an own setup table in the setup ask of one table ("rp") and only counts the ask of a second table ("ctl"). Each
//   test codeunit changes one fact, the permission state:
//   - TestPermissions = Restrictive, Permissions Mock started with a set that grants R on the setup table (ReadPermission answers Yes);
//   - TestPermissions = Restrictive, Permissions Mock started with a set without the setup table (ReadPermission answers No);
//   - TestPermissions = NonRestrictive, no mock;
//   - TestPermissions = Disabled, no mock (the base cell in this shape).
//   Each codeunit has its own three tables, each first used in the session by that test: after a Commit, a first Insert into a warm-up
//   table, then the first and second Insert into "ctl", then into "rp", then Count of "rp". Value: SqlStatementsExecuted() change.
// Facts: the first Insert into the table whose ask calls ReadPermission costs as many statements as the first Insert into the control
//   table, under every permission state, also when ReadPermission answers No. The ask runs once per table. The second Insert of each
//   table costs 0. The first Insert after the Commit (warm-up table) costs more under the mock and under NonRestrictive than under
//   Disabled and differed per state; only "at least 1" is asserted for it.
// Order: the absolute cost of a first Insert depends on what earlier tests of the session left in Base Application's Change Log
//   Management (SingleInstance). In a fresh session the control table's first Insert costs 1 (BC 27.5, 28.5 and 29.0). After
//   "LT LM Login Cache Tests" and "... Tests B" (75887, 75888) it costs 2 on every table, the "rp" table too. Likely cause (read
//   from the Base Application source, not isolated per test): ChangeLog_AfterLogin activates the Change Log Setup inside a
//   rolled-back asserterror and calls InitChangeLog; the next ask's `if ChangeLogSetup.Get() then;` finds no row after the rollback
//   and keeps the stale "Change Log Activated" = true, so each later new table's ask reads Change Log Setup (Table) once.
//   The CI shard of BC 27.5 ran these tests after 75887, so only the relation is asserted.
//   rp first equaled ctl first in every run, 1 = 1 and 2 = 2.
// Measured on BC 27.5, 28.5 and 29.0 (standalone app and corpus app alone: 1 everywhere, local observe), and with 75887 and 75888
//   run first (corpus app, local observe), 2026-12-04: BC 27.5 gives 2 in all four codeunits; on BC 29.0 the test host ran the
//   Disabled codeunit right after 75888 (2) and the three others later in a separate batch (1), so the value follows the session
//   state, not the BC version.
// BC versions: 27 - 29

table 76303 "SKP Setup" { DataClassification = SystemMetadata; fields { field(1; Id; Integer) { } } keys { key(PK; Id) { Clustered = true; } } }
table 76304 "SKP Warm Grant" { DataClassification = SystemMetadata; fields { field(1; Id; Integer) { } } keys { key(PK; Id) { Clustered = true; } } }
table 76305 "SKP Ctl Grant" { DataClassification = SystemMetadata; fields { field(1; Id; Integer) { } } keys { key(PK; Id) { Clustered = true; } } }
table 76306 "SKP Rp Grant" { DataClassification = SystemMetadata; fields { field(1; Id; Integer) { } } keys { key(PK; Id) { Clustered = true; } } }
table 76307 "SKP Warm Deny" { DataClassification = SystemMetadata; fields { field(1; Id; Integer) { } } keys { key(PK; Id) { Clustered = true; } } }
table 76308 "SKP Ctl Deny" { DataClassification = SystemMetadata; fields { field(1; Id; Integer) { } } keys { key(PK; Id) { Clustered = true; } } }
table 76309 "SKP Rp Deny" { DataClassification = SystemMetadata; fields { field(1; Id; Integer) { } } keys { key(PK; Id) { Clustered = true; } } }
table 76310 "SKP Warm NonR" { DataClassification = SystemMetadata; fields { field(1; Id; Integer) { } } keys { key(PK; Id) { Clustered = true; } } }
table 76311 "SKP Ctl NonR" { DataClassification = SystemMetadata; fields { field(1; Id; Integer) { } } keys { key(PK; Id) { Clustered = true; } } }
table 76312 "SKP Rp NonR" { DataClassification = SystemMetadata; fields { field(1; Id; Integer) { } } keys { key(PK; Id) { Clustered = true; } } }
table 76313 "SKP Warm Dis" { DataClassification = SystemMetadata; fields { field(1; Id; Integer) { } } keys { key(PK; Id) { Clustered = true; } } }
table 76314 "SKP Ctl Dis" { DataClassification = SystemMetadata; fields { field(1; Id; Integer) { } } keys { key(PK; Id) { Clustered = true; } } }
table 76315 "SKP Rp Dis" { DataClassification = SystemMetadata; fields { field(1; Id; Integer) { } } keys { key(PK; Id) { Clustered = true; } } }

permissionset 76303 "SKP GRANT"
{
    Assignable = true;
    Permissions = tabledata "SKP Setup" = R, tabledata "SKP Warm Grant" = RIMD, tabledata "SKP Ctl Grant" = RIMD, tabledata "SKP Rp Grant" = RIMD;
}

permissionset 76304 "SKP DENY"
{
    Assignable = true;
    Permissions = tabledata "SKP Warm Deny" = RIMD, tabledata "SKP Ctl Deny" = RIMD, tabledata "SKP Rp Deny" = RIMD;
}

// The setup-ask subscriber: for the "rp" table it calls ReadPermission of the setup table; for the "ctl" table it only counts the ask.
codeunit 76303 "SKP Ask Subs"
{
    EventSubscriberInstance = Manual;

    var
        RpTable: Integer;
        CtlTable: Integer;
        RpAsks: Integer;
        CtlAsks: Integer;
        Answers: Text;

    procedure Arm(NewRpTable: Integer; NewCtlTable: Integer)
    begin
        RpTable := NewRpTable;
        CtlTable := NewCtlTable;
    end;

    procedure State(): Text
    begin
        exit(StrSubstNo('rp asks %1 answers [%2]; ctl asks %3', RpAsks, Answers, CtlAsks));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::GlobalTriggerManagement, 'OnAfterGetDatabaseTableTriggerSetup', '', false, false)]
    local procedure Setup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        SetupRec: Record "SKP Setup";
    begin
        if TableId = RpTable then begin
            RpAsks += 1;
            Answers += Format(SetupRec.ReadPermission());
        end;
        if TableId = CtlTable then
            CtlAsks += 1;
    end;
}

codeunit 76304 "SKP Restrictive Grant"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        Stmts: BigInteger;

    local procedure Mark()
    begin
        Stmts := SessionInformation.SqlStatementsExecuted();
    end;

    local procedure Delta(): BigInteger
    begin
        exit(SessionInformation.SqlStatementsExecuted() - Stmts);
    end;

    [Test]
    procedure SKP_Restrictive_GrantingSet()
    var
        Observer: Codeunit "Probe Observer";
        Subs: Codeunit "SKP Ask Subs";
        Mock: Codeunit "Permissions Mock";
        Warm: Record "SKP Warm Grant";
        Ctl: Record "SKP Ctl Grant";
        Rp: Record "SKP Rp Grant";
        SetupRec: Record "SKP Setup";
        WarmFirst: BigInteger;
        CtlFirst: BigInteger;
        RpFirst: BigInteger;
    begin
        Mock.Start();
        Mock.Set('SKP GRANT');
        BindSubscription(Subs);
        Subs.Arm(Database::"SKP Rp Grant", Database::"SKP Ctl Grant");
        Commit();
        Mark();
        Warm.Id := 1;
        Warm.Insert();
        WarmFirst := Delta();
        Mark();
        Ctl.Id := 1;
        Ctl.Insert();
        CtlFirst := Delta();
        Mark();
        Ctl.Id := 2;
        Ctl.Insert();
        Observer.Observe('ctl second', Format(Delta()));
        Mark();
        Rp.Id := 1;
        Rp.Insert();
        RpFirst := Delta();
        Observer.Observe('rp first equals ctl first', Format(RpFirst = CtlFirst));
        Mark();
        Rp.Id := 2;
        Rp.Insert();
        Observer.Observe('rp second', Format(Delta()));
        Mark();
        Observer.Observe('rp count', Format(Rp.Count()) + ' ' + Format(Delta()));
        Observer.Observe('warm first at least 1', Format(WarmFirst >= 1));
        Observer.Observe('subscriber', Subs.State());
        Observer.Observe('test ReadPermission', Format(SetupRec.ReadPermission()));
        UnbindSubscription(Subs);
        Mock.Stop();
        Observer.Expect('ctl second', '0');
        Observer.Expect('rp first equals ctl first', 'Yes');
        Observer.Expect('rp second', '0');
        Observer.Expect('rp count', '2 3');
        Observer.Expect('warm first at least 1', 'Yes');
        Observer.Expect('subscriber', 'rp asks 1 answers [Yes]; ctl asks 1');
        Observer.Expect('test ReadPermission', 'Yes');
        Observer.Verify();
    end;
}

codeunit 76305 "SKP Restrictive Deny"
{
    Subtype = Test;
    TestPermissions = Restrictive;

    var
        Stmts: BigInteger;

    local procedure Mark()
    begin
        Stmts := SessionInformation.SqlStatementsExecuted();
    end;

    local procedure Delta(): BigInteger
    begin
        exit(SessionInformation.SqlStatementsExecuted() - Stmts);
    end;

    [Test]
    procedure SKP_Restrictive_DenyingSet()
    var
        Observer: Codeunit "Probe Observer";
        Subs: Codeunit "SKP Ask Subs";
        Mock: Codeunit "Permissions Mock";
        Warm: Record "SKP Warm Deny";
        Ctl: Record "SKP Ctl Deny";
        Rp: Record "SKP Rp Deny";
        SetupRec: Record "SKP Setup";
        WarmFirst: BigInteger;
        CtlFirst: BigInteger;
        RpFirst: BigInteger;
    begin
        Mock.Start();
        Mock.Set('SKP DENY');
        BindSubscription(Subs);
        Subs.Arm(Database::"SKP Rp Deny", Database::"SKP Ctl Deny");
        Commit();
        Mark();
        Warm.Id := 1;
        Warm.Insert();
        WarmFirst := Delta();
        Mark();
        Ctl.Id := 1;
        Ctl.Insert();
        CtlFirst := Delta();
        Mark();
        Ctl.Id := 2;
        Ctl.Insert();
        Observer.Observe('ctl second', Format(Delta()));
        Mark();
        Rp.Id := 1;
        Rp.Insert();
        RpFirst := Delta();
        Observer.Observe('rp first equals ctl first', Format(RpFirst = CtlFirst));
        Mark();
        Rp.Id := 2;
        Rp.Insert();
        Observer.Observe('rp second', Format(Delta()));
        Mark();
        Observer.Observe('rp count', Format(Rp.Count()) + ' ' + Format(Delta()));
        Observer.Observe('warm first at least 1', Format(WarmFirst >= 1));
        Observer.Observe('subscriber', Subs.State());
        Observer.Observe('test ReadPermission', Format(SetupRec.ReadPermission()));
        UnbindSubscription(Subs);
        Mock.Stop();
        Observer.Expect('ctl second', '0');
        Observer.Expect('rp first equals ctl first', 'Yes');
        Observer.Expect('rp second', '0');
        Observer.Expect('rp count', '2 3');
        Observer.Expect('warm first at least 1', 'Yes');
        Observer.Expect('subscriber', 'rp asks 1 answers [No]; ctl asks 1');
        Observer.Expect('test ReadPermission', 'No');
        Observer.Verify();
    end;
}

codeunit 76306 "SKP NonRestrictive"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Stmts: BigInteger;

    local procedure Mark()
    begin
        Stmts := SessionInformation.SqlStatementsExecuted();
    end;

    local procedure Delta(): BigInteger
    begin
        exit(SessionInformation.SqlStatementsExecuted() - Stmts);
    end;

    [Test]
    procedure SKP_NonRestrictive_NoMock()
    var
        Observer: Codeunit "Probe Observer";
        Subs: Codeunit "SKP Ask Subs";
        Warm: Record "SKP Warm NonR";
        Ctl: Record "SKP Ctl NonR";
        Rp: Record "SKP Rp NonR";
        SetupRec: Record "SKP Setup";
        WarmFirst: BigInteger;
        CtlFirst: BigInteger;
        RpFirst: BigInteger;
    begin
        BindSubscription(Subs);
        Subs.Arm(Database::"SKP Rp NonR", Database::"SKP Ctl NonR");
        Commit();
        Mark();
        Warm.Id := 1;
        Warm.Insert();
        WarmFirst := Delta();
        Mark();
        Ctl.Id := 1;
        Ctl.Insert();
        CtlFirst := Delta();
        Mark();
        Ctl.Id := 2;
        Ctl.Insert();
        Observer.Observe('ctl second', Format(Delta()));
        Mark();
        Rp.Id := 1;
        Rp.Insert();
        RpFirst := Delta();
        Observer.Observe('rp first equals ctl first', Format(RpFirst = CtlFirst));
        Mark();
        Rp.Id := 2;
        Rp.Insert();
        Observer.Observe('rp second', Format(Delta()));
        Mark();
        Observer.Observe('rp count', Format(Rp.Count()) + ' ' + Format(Delta()));
        Observer.Observe('warm first at least 1', Format(WarmFirst >= 1));
        Observer.Observe('subscriber', Subs.State());
        Observer.Observe('test ReadPermission', Format(SetupRec.ReadPermission()));
        UnbindSubscription(Subs);
        Observer.Expect('ctl second', '0');
        Observer.Expect('rp first equals ctl first', 'Yes');
        Observer.Expect('rp second', '0');
        Observer.Expect('rp count', '2 3');
        Observer.Expect('warm first at least 1', 'Yes');
        Observer.Expect('subscriber', 'rp asks 1 answers [Yes]; ctl asks 1');
        Observer.Expect('test ReadPermission', 'Yes');
        Observer.Verify();
    end;
}

codeunit 76307 "SKP Disabled"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Stmts: BigInteger;

    local procedure Mark()
    begin
        Stmts := SessionInformation.SqlStatementsExecuted();
    end;

    local procedure Delta(): BigInteger
    begin
        exit(SessionInformation.SqlStatementsExecuted() - Stmts);
    end;

    [Test]
    procedure SKP_Disabled_NoMock()
    var
        Observer: Codeunit "Probe Observer";
        Subs: Codeunit "SKP Ask Subs";
        Warm: Record "SKP Warm Dis";
        Ctl: Record "SKP Ctl Dis";
        Rp: Record "SKP Rp Dis";
        SetupRec: Record "SKP Setup";
        WarmFirst: BigInteger;
        CtlFirst: BigInteger;
        RpFirst: BigInteger;
    begin
        BindSubscription(Subs);
        Subs.Arm(Database::"SKP Rp Dis", Database::"SKP Ctl Dis");
        Commit();
        Mark();
        Warm.Id := 1;
        Warm.Insert();
        WarmFirst := Delta();
        Mark();
        Ctl.Id := 1;
        Ctl.Insert();
        CtlFirst := Delta();
        Mark();
        Ctl.Id := 2;
        Ctl.Insert();
        Observer.Observe('ctl second', Format(Delta()));
        Mark();
        Rp.Id := 1;
        Rp.Insert();
        RpFirst := Delta();
        Observer.Observe('rp first equals ctl first', Format(RpFirst = CtlFirst));
        Mark();
        Rp.Id := 2;
        Rp.Insert();
        Observer.Observe('rp second', Format(Delta()));
        Mark();
        Observer.Observe('rp count', Format(Rp.Count()) + ' ' + Format(Delta()));
        Observer.Observe('warm first at least 1', Format(WarmFirst >= 1));
        Observer.Observe('subscriber', Subs.State());
        Observer.Observe('test ReadPermission', Format(SetupRec.ReadPermission()));
        UnbindSubscription(Subs);
        Observer.Expect('ctl second', '0');
        Observer.Expect('rp first equals ctl first', 'Yes');
        Observer.Expect('rp second', '0');
        Observer.Expect('rp count', '2 3');
        Observer.Expect('warm first at least 1', 'Yes');
        Observer.Expect('subscriber', 'rp asks 1 answers [Yes]; ctl asks 1');
        Observer.Expect('test ReadPermission', 'Yes');
        Observer.Verify();
    end;
}
