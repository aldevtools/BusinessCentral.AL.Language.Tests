// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-testpermissions-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (corpus issue 1559, AL Runner issue 9993): in which order do the corpus CI legs run the TestRunnerHub codeunits and the
//   codeunits of "Test Runner - Isol. Codeunit" (130450), and which later codeunit sees the row a hub codeunit with
//   RequiredTestIsolation = Disabled left?
// Harness (see RqIsolationModes.al and DiscoveryOnRun.al in this folder): on BC 28+ a codeunit with TestPermissions = Disabled and no
//   [HandlerFunctions] runs through the service tier's TestRunnerHub with its RequiredTestIsolation. Every other codeunit (handlers,
//   or TestPermissions Restrictive or NonRestrictive) runs through the websocket runner under 130450, which first runs the OnRun of
//   every test codeunit of its suite once (the discovery of 130452) and then runs the codeunits. BC 27 legs run every codeunit the
//   websocket way.
// Cells. Every OnRun appends a 'RUN' row with its codeunit id to table 87320 and commits. "LGO Hub A" (hub, Disabled) inserts a
//   'MARK' row in its first test and commits nothing. Each codeunit's observing test records whether the MARK row is there and the
//   ids of the 'RUN' rows in the order they were written (the OnRun log). Codeunits in id order:
//   - 87322 130450, no TestPermissions, lower id than A (issue cell 1); 87323 130450, TestPermissions = NonRestrictive, lower id;
//     87324 130450 by [HandlerFunctions], lower id.
//   - 87325 hub Disabled, lower id than A (control); 87326 "LGO Hub A"; 87327 hub, RequiredTestIsolation = Codeunit, higher id (its
//     OnRun row is rolled back with the codeunit, so it is not in the later logs).
//   - 87328 130450 by [HandlerFunctions], higher id (issue cell 2); 87329 130450, no TestPermissions, higher id (issue cell 3); 87330
//     130450, NonRestrictive, higher id; 87331 hub Disabled, higher id (issue cell 4: the log gives the run order of all of them).
// Measured on BC 27.5, 28.5 and 29.0, local BC on Linux legs that mirror the CI legs (2026-12-04), first as a standalone app, then as
//   this file; same values both times:
//   - BC 28.5 and 29.0: the hub leg runs first, in ascending id order (87325, 87326, 87327, 87331). No hub codeunit sees an OnRun
//     row of a 130450 codeunit, not even of the ones with a lower id (87322-87324): the whole 130450 leg, its discovery included,
//     runs after the last hub codeunit. Then the 130450 leg runs the discovery OnRun of its six codeunits in id order, then the
//     codeunits in id order. A codeunit's own run leaves no row for the next one (rolled back with the codeunit, Commit or not);
//     the discovery rows stay.
//   - The MARK row of "LGO Hub A" (Disabled, no Commit) is seen by the later hub codeunits (87327 Codeunit, 87331 Disabled), not by
//     the hub codeunit with the lower id (87325), and by every 130450 codeunit: lower or higher id, with handlers, with
//     TestPermissions NonRestrictive or without TestPermissions (issue cells 1, 2 and 3 all read true).
//   - BC 27.5: every codeunit runs under 130450: the discovery OnRun of all ten in id order, then the ten in id order. The MARK row
//     is seen only inside "LGO Hub A"; it is rolled back with that codeunit, so no other codeunit sees it.
//   - So, on a BC 28+ CI leg, the rows a hub codeunit with RequiredTestIsolation = Disabled leaves are seen by the hub codeunits with
//     a higher id and by every 130450 codeunit of the SAME shard. Codeunits of another shard never see them: each shard of a leg runs
//     in a BC container of its own (.github/workflows/bc-leg.yml, the shard job; boundaries in .github/ci-shards.json). On a BC 27
//     leg no later codeunit sees them.
// Shards: the asserts need all ten codeunits (87322-87331) in ONE shard. A change of .github/ci-shards.json that splits them breaks
//   the logs.
// Route: the BC 28+ values describe the bc-linux route (hub leg first, then 130450). The Windows nightly runs everything on one route,
//   so its BC 28+ values for these tests are expected to differ.
// Fresh database: the asserts assume a fresh database, as every CI leg has. A second run on the same database fails: rows of the first
//   run stay (the MARK row of "LGO Hub A" on BC 28+, the discovery OnRun rows on every version). On BC 27 the first OnRun (87322) cannot
//   clear them, because discovery and its own run both call it and both see the same rows.
// Not measured: the order inside a TestRunnerHub reconnect (bc-linux retries an interrupted codeunit once), and Windows BC.
// Object ids 87320-87331.
// BC versions: 27.5, 28.5, 29.0


table 87320 "LGO Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Seq; Integer) { }
        field(2; "Codeunit Id"; Integer) { }
        field(3; Kind; Code[10]) { }
    }

    keys
    {
        key(PK; Seq) { Clustered = true; }
    }
}

// The log every codeunit of this file writes and reads.
codeunit 87321 "LGO Probe"
{
    procedure Log(CuId: Integer)
    begin
        Add(CuId, 'RUN');
    end;

    procedure Mark(CuId: Integer)
    begin
        Add(CuId, 'MARK');
    end;

    local procedure Add(CuId: Integer; Kind: Code[10])
    var
        Row: Record "LGO Row";
        Next: Integer;
    begin
        if Row.FindLast() then
            Next := Row.Seq;
        Row.Init();
        Row.Seq := Next + 1;
        Row."Codeunit Id" := CuId;
        Row.Kind := Kind;
        Row.Insert();
    end;

    procedure RunLog(): Text
    var
        Row: Record "LGO Row";
        Ids: Text;
    begin
        Row.SetRange(Kind, 'RUN');
        if Row.FindSet() then
            repeat
                if Ids <> '' then
                    Ids += ',';
                Ids += Format(Row."Codeunit Id");
            until Row.Next() = 0;
        exit(Ids);
    end;

    procedure ObserveAll(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LGO Row";
    begin
        Row.SetRange(Kind, 'MARK');
        Observer.Observe('MARK row of LGO Hub A', Format(not Row.IsEmpty(), 0, 9));
        Observer.Observe('OnRun log', RunLog());
    end;
}

codeunit 87322 "LGO W Restr Low"
{
    Subtype = Test;

    var
        Probe: Codeunit "LGO Probe";

    trigger OnRun()
    begin
        Probe.Log(87322);
        Commit();
    end;

    [Test]
    procedure LGO_WRestrLow_Sees()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveAll(Observer);
#if BC28PLUS
        Observer.Expect('MARK row of LGO Hub A', 'true');
        Observer.Expect('OnRun log', '87325,87326,87331,87322,87323,87324,87328,87329,87330,87322');
        Observer.Verify();
#else
        Observer.Expect('MARK row of LGO Hub A', 'false');
        Observer.Expect('OnRun log', '87322,87323,87324,87325,87326,87327,87328,87329,87330,87331,87322');
        Observer.Verify();
#endif
    end;
}

codeunit 87323 "LGO W NonRestr Low"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Probe: Codeunit "LGO Probe";

    trigger OnRun()
    begin
        Probe.Log(87323);
        Commit();
    end;

    [Test]
    procedure LGO_WNonRestrLow_Sees()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveAll(Observer);
#if BC28PLUS
        Observer.Expect('MARK row of LGO Hub A', 'true');
        Observer.Expect('OnRun log', '87325,87326,87331,87322,87323,87324,87328,87329,87330,87323');
        Observer.Verify();
#else
        Observer.Expect('MARK row of LGO Hub A', 'false');
        Observer.Expect('OnRun log', '87322,87323,87324,87325,87326,87327,87328,87329,87330,87331,87323');
        Observer.Verify();
#endif
    end;
}

codeunit 87324 "LGO W Handler Low"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "LGO Probe";

    trigger OnRun()
    begin
        Probe.Log(87324);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure LGO_WHandlerLow_Sees()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('LGO');
        Probe.ObserveAll(Observer);
#if BC28PLUS
        Observer.Expect('MARK row of LGO Hub A', 'true');
        Observer.Expect('OnRun log', '87325,87326,87331,87322,87323,87324,87328,87329,87330,87324');
        Observer.Verify();
#else
        Observer.Expect('MARK row of LGO Hub A', 'false');
        Observer.Expect('OnRun log', '87322,87323,87324,87325,87326,87327,87328,87329,87330,87331,87324');
        Observer.Verify();
#endif
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text[1024])
    begin
    end;
}

codeunit 87325 "LGO Hub Low"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "LGO Probe";

    trigger OnRun()
    begin
        Probe.Log(87325);
        Commit();
    end;

    [Test]
    procedure LGO_HubLow_Sees()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveAll(Observer);
#if BC28PLUS
        Observer.Expect('MARK row of LGO Hub A', 'false');
        Observer.Expect('OnRun log', '87325');
        Observer.Verify();
#else
        Observer.Expect('MARK row of LGO Hub A', 'false');
        Observer.Expect('OnRun log', '87322,87323,87324,87325,87326,87327,87328,87329,87330,87331,87325');
        Observer.Verify();
#endif
    end;
}

codeunit 87326 "LGO Hub A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "LGO Probe";

    trigger OnRun()
    begin
        Probe.Log(87326);
        Commit();
    end;

    [Test]
    procedure LGO_HubA_WritesMark()
    begin
        Probe.Mark(87326);
    end;

    [Test]
    procedure LGO_HubA_Sees()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveAll(Observer);
#if BC28PLUS
        Observer.Expect('MARK row of LGO Hub A', 'true');
        Observer.Expect('OnRun log', '87325,87326');
        Observer.Verify();
#else
        Observer.Expect('MARK row of LGO Hub A', 'true');
        Observer.Expect('OnRun log', '87322,87323,87324,87325,87326,87327,87328,87329,87330,87331,87326');
        Observer.Verify();
#endif
    end;
}

codeunit 87327 "LGO Hub Codeunit High"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    var
        Probe: Codeunit "LGO Probe";

    trigger OnRun()
    begin
        Probe.Log(87327);
        Commit();
    end;

    [Test]
    procedure LGO_HubCodeunitHigh_Sees()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveAll(Observer);
#if BC28PLUS
        Observer.Expect('MARK row of LGO Hub A', 'true');
        Observer.Expect('OnRun log', '87325,87326,87327');
        Observer.Verify();
#else
        Observer.Expect('MARK row of LGO Hub A', 'false');
        Observer.Expect('OnRun log', '87322,87323,87324,87325,87326,87327,87328,87329,87330,87331,87327');
        Observer.Verify();
#endif
    end;
}

codeunit 87328 "LGO W Handler High"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "LGO Probe";

    trigger OnRun()
    begin
        Probe.Log(87328);
        Commit();
    end;

    [Test]
    [HandlerFunctions('MsgHandler')]
    procedure LGO_WHandlerHigh_Sees()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('LGO');
        Probe.ObserveAll(Observer);
#if BC28PLUS
        Observer.Expect('MARK row of LGO Hub A', 'true');
        Observer.Expect('OnRun log', '87325,87326,87331,87322,87323,87324,87328,87329,87330,87328');
        Observer.Verify();
#else
        Observer.Expect('MARK row of LGO Hub A', 'false');
        Observer.Expect('OnRun log', '87322,87323,87324,87325,87326,87327,87328,87329,87330,87331,87328');
        Observer.Verify();
#endif
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text[1024])
    begin
    end;
}

codeunit 87329 "LGO W Restr High"
{
    Subtype = Test;

    var
        Probe: Codeunit "LGO Probe";

    trigger OnRun()
    begin
        Probe.Log(87329);
        Commit();
    end;

    [Test]
    procedure LGO_WRestrHigh_Sees()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveAll(Observer);
#if BC28PLUS
        Observer.Expect('MARK row of LGO Hub A', 'true');
        Observer.Expect('OnRun log', '87325,87326,87331,87322,87323,87324,87328,87329,87330,87329');
        Observer.Verify();
#else
        Observer.Expect('MARK row of LGO Hub A', 'false');
        Observer.Expect('OnRun log', '87322,87323,87324,87325,87326,87327,87328,87329,87330,87331,87329');
        Observer.Verify();
#endif
    end;
}

codeunit 87330 "LGO W NonRestr High"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Probe: Codeunit "LGO Probe";

    trigger OnRun()
    begin
        Probe.Log(87330);
        Commit();
    end;

    [Test]
    procedure LGO_WNonRestrHigh_Sees()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveAll(Observer);
#if BC28PLUS
        Observer.Expect('MARK row of LGO Hub A', 'true');
        Observer.Expect('OnRun log', '87325,87326,87331,87322,87323,87324,87328,87329,87330,87330');
        Observer.Verify();
#else
        Observer.Expect('MARK row of LGO Hub A', 'false');
        Observer.Expect('OnRun log', '87322,87323,87324,87325,87326,87327,87328,87329,87330,87331,87330');
        Observer.Verify();
#endif
    end;
}

codeunit 87331 "LGO Hub High"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "LGO Probe";

    trigger OnRun()
    begin
        Probe.Log(87331);
        Commit();
    end;

    [Test]
    procedure LGO_HubHigh_Sees()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveAll(Observer);
#if BC28PLUS
        Observer.Expect('MARK row of LGO Hub A', 'true');
        Observer.Expect('OnRun log', '87325,87326,87331');
        Observer.Verify();
#else
        Observer.Expect('MARK row of LGO Hub A', 'false');
        Observer.Expect('OnRun log', '87322,87323,87324,87325,87326,87327,87328,87329,87330,87331,87331');
        Observer.Verify();
#endif
    end;
}
