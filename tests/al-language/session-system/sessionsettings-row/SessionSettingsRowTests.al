// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/sessionsettings/sessionsettings-init-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the LT SSI table and codeunits of SsiFixtures.al.
// Probe: al-runner issue 12200 and the SessionSettings.Init rule. What does Init() answer for language, locale and time zone when
//   the session changes its own User Personalization row, and in a session StartSession started? Each observed step is
//   "language/locale/zone row=language/locale/zone": what Init() answers and what the row holds. Each test starts from the
//   committed row 1033/1033/UTC and puts the row it found back.
// BC result (measured on BC 28.5):
//   1. Init() answers the row as the session reads it: uncommitted, committed and set back, one field or all three, and blank
//      values (language 0, locale 0, zone empty).
//   2. A change rolled back by asserterror or by a failed Codeunit.Run leaves the old row, read in between or not.
//   3. Without a row Init() answers GlobalLanguage, locale 1033 and UTC. With a row, GlobalLanguage does not change the answer
//      (also pinned by SessionSettings_Init_FollowsGlobalLanguage in codeunit 60000 block W5SessionSettings.al).
//   4. A started session answers the same way for its own changes. It reads a starter's rolled back or uncommitted change as the
//      old row. A starter's committed change is pinned by "LT SHV Tests" (StartedSession_PERS_RUN).
// Not measured: BC 27.5 and 29.0.
// BC 28 and later only: StartSession needs TestIsolation = Disabled, which BC 27 has no runner for.
#if BC28PLUS
codeunit 99856 "LT SSI Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Tool: Codeunit "LT SSI Tool";
        Keep: Codeunit "LT SSI Keep";
        Observer: Codeunit "Probe Observer";
        Saved: Record "User Personalization";
        HadRow: Boolean;

    local procedure Start()
    begin
        HadRow := Tool.Save(Saved);
        Tool.Reset();
    end;

    local procedure Done()
    begin
        Tool.Restore(Saved, HadRow);
    end;

    [Test]
    procedure SessionSettings_Init_OwnRowChange_ReadsTheRowUncommittedAndCommitted()
    begin
        Start();
        Observer.Observe('base', Tool.Both());
        Tool.SetGerman();
        Observer.Observe('uncommitted', Tool.Both());
        Commit();
        Observer.Observe('committed', Tool.Both());
        Tool.SetRow(1033, 1033, 'UTC');
        Observer.Observe('backuncommitted', Tool.Both());
        Commit();
        Observer.Observe('backcommitted', Tool.Both());
        Done();
        Observer.Expect('base', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Expect('uncommitted', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Expect('committed', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Expect('backuncommitted', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Expect('backcommitted', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Verify();
    end;

    [Test]
    procedure SessionSettings_Init_UncommittedRowNotReadBefore_ReadsTheNewRow()
    begin
        Start();
        Tool.SetGerman();
        Observer.Observe('uncommitted', Tool.Now());
        Done();
        Observer.Expect('uncommitted', '1031/1031/Tokyo Standard Time');
        Observer.Verify();
    end;

    [Test]
    procedure SessionSettings_Init_ChangeRolledBackByAssertError_ReadsTheOldRow()
    begin
        Start();
        Tool.SetGerman();
        asserterror Error('planned');
        Observer.Observe('rolledback', Tool.Both());
        Done();
        Observer.Expect('rolledback', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Verify();
    end;

    [Test]
    procedure SessionSettings_Init_ChangeReadThenRolledBack_ReadsTheOldRow()
    begin
        Start();
        Tool.SetGerman();
        Observer.Observe('uncommitted', Tool.Both());
        asserterror Error('planned');
        Observer.Observe('rolledback', Tool.Both());
        Done();
        Observer.Expect('uncommitted', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Expect('rolledback', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Verify();
    end;

    [Test]
    procedure SessionSettings_Init_ChangeInFailedCodeunitRun_ReadsTheOldRow()
    var
        Ok: Boolean;
    begin
        Start();
        Ok := Codeunit.Run(Codeunit::"LT SSI Change Read Fail");
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('inside', Keep.Take());
        Observer.Observe('rolledback', Tool.Both());
        Done();
        Observer.Expect('ok', 'No');
        Observer.Expect('inside', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Expect('rolledback', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Verify();
    end;

    [Test]
    procedure SessionSettings_Init_ChangeInSuccessfulCodeunitRun_ReadsTheNewRow()
    var
        Ok: Boolean;
    begin
        Start();
        Ok := Codeunit.Run(Codeunit::"LT SSI Change Ok");
        Observer.Observe('ok', Format(Ok));
        Observer.Observe('inside', Keep.Take());
        Observer.Observe('after', Tool.Both());
        Done();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('inside', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Expect('after', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Verify();
    end;

    [Test]
    procedure SessionSettings_Init_OneFieldUncommitted_ChangesThatFieldOnly()
    begin
        Start();
        Tool.SetRow(1031, 1033, 'UTC');
        Observer.Observe('lang', Tool.Both());
        Tool.SetRow(1033, 1031, 'UTC');
        Observer.Observe('locale', Tool.Both());
        Tool.SetRow(1033, 1033, 'Tokyo Standard Time');
        Observer.Observe('zone', Tool.Both());
        Done();
        Observer.Expect('lang', '1031/1033/UTC row=1031/1033/UTC');
        Observer.Expect('locale', '1033/1031/UTC row=1033/1031/UTC');
        Observer.Expect('zone', '1033/1033/Tokyo Standard Time row=1033/1033/Tokyo Standard Time');
        Observer.Verify();
    end;

    [Test]
    procedure SessionSettings_Init_OneFieldCommitted_ChangesThatFieldOnly()
    begin
        Start();
        Tool.SetRow(1031, 1033, 'UTC');
        Commit();
        Observer.Observe('lang', Tool.Both());
        Tool.SetRow(1033, 1031, 'UTC');
        Commit();
        Observer.Observe('locale', Tool.Both());
        Tool.SetRow(1033, 1033, 'Tokyo Standard Time');
        Commit();
        Observer.Observe('zone', Tool.Both());
        Done();
        Observer.Expect('lang', '1031/1033/UTC row=1031/1033/UTC');
        Observer.Expect('locale', '1033/1031/UTC row=1033/1031/UTC');
        Observer.Expect('zone', '1033/1033/Tokyo Standard Time row=1033/1033/Tokyo Standard Time');
        Observer.Verify();
    end;

    [Test]
    procedure SessionSettings_Init_BlankValueInRow_ReadsBlank()
    var
        OldLanguage: Integer;
    begin
        Start();
        OldLanguage := GlobalLanguage();
        GlobalLanguage(1030);
        Tool.SetRow(0, 1033, 'UTC');
        Observer.Observe('langU', Tool.Both());
        Commit();
        Observer.Observe('langC', Tool.Both());
        Tool.SetRow(1033, 0, 'UTC');
        Observer.Observe('localeU', Tool.Both());
        Commit();
        Observer.Observe('localeC', Tool.Both());
        Tool.SetRow(1033, 1033, '');
        Observer.Observe('zoneU', Tool.Both());
        Commit();
        Observer.Observe('zoneC', Tool.Both());
        Tool.SetRow(0, 0, '');
        Commit();
        Observer.Observe('allC', Tool.Both());
        GlobalLanguage(OldLanguage);
        Done();
        Observer.Expect('langU', '0/1033/UTC row=0/1033/UTC');
        Observer.Expect('langC', '0/1033/UTC row=0/1033/UTC');
        Observer.Expect('localeU', '1033/0/UTC row=1033/0/UTC');
        Observer.Expect('localeC', '1033/0/UTC row=1033/0/UTC');
        Observer.Expect('zoneU', '1033/1033/ row=1033/1033/');
        Observer.Expect('zoneC', '1033/1033/ row=1033/1033/');
        Observer.Expect('allC', '0/0/ row=0/0/');
        Observer.Verify();
    end;

    [Test]
    procedure SessionSettings_Init_RowDeleted_ReadsTheRunningSession()
    var
        Pers: Record "User Personalization";
        OldLanguage: Integer;
    begin
        Start();
        OldLanguage := GlobalLanguage();
        GlobalLanguage(1030);
        Pers.Get(UserSecurityId());
        Pers.Delete();
        Observer.Observe('deletedU', Tool.Both());
        Commit();
        Observer.Observe('deletedC', Tool.Both());
        Tool.SetGerman();
        Observer.Observe('insertedU', Tool.Both());
        Commit();
        Observer.Observe('insertedC', Tool.Both());
        GlobalLanguage(OldLanguage);
        Done();
        Observer.Expect('deletedU', '1030/1033/UTC row=no row');
        Observer.Expect('deletedC', '1030/1033/UTC row=no row');
        Observer.Expect('insertedU', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Expect('insertedC', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Verify();
    end;

    [Test]
    procedure SessionSettings_Init_GlobalLanguageOtherThanRow_ReadsTheRow()
    var
        OldLanguage: Integer;
    begin
        Start();
        OldLanguage := GlobalLanguage();
        GlobalLanguage(1030);
        Observer.Observe('base', Tool.Both());
        Tool.SetGerman();
        Observer.Observe('uncommitted', Tool.Both());
        GlobalLanguage(OldLanguage);
        Done();
        Observer.Expect('base', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Expect('uncommitted', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Verify();
    end;

    local procedure Arm(Mode: Code[20])
    var
        Step: Record "LT SSI Step";
    begin
        Step.DeleteAll();
        Step.PK := 'MODE';
        Step.Txt := Mode;
        Step.Insert();
        Commit();
    end;

    local procedure Launch()
    var
        Id: Integer;
        I: Integer;
        Ok: Boolean;
    begin
        Ok := StartSession(Id, Codeunit::"LT SSI Ran");
        while Session.IsSessionActive(Id) and (I < 150) do begin
            Sleep(200);
            I += 1;
        end;
        SelectLatestVersion();
        Observer.Observe('ok', Format(Ok));
    end;

    local procedure Logged(Name: Code[20]; Fact: Text)
    var
        Step: Record "LT SSI Step";
    begin
        if Step.Get(Name) then
            Observer.Observe(Fact, Step.Txt)
        else
            Observer.Observe(Fact, 'nothing logged');
    end;

    // Takes the log rows away and puts the personalization row back.
    local procedure DoneStarted()
    var
        Step: Record "LT SSI Step";
    begin
        Step.DeleteAll();
        Done();
    end;

    [Test]
    procedure SessionSettings_Init_StartedSessionOwnRowChange_ReadsTheRowUncommittedAndCommitted()
    begin
        Start();
        Arm('UNC');
        Launch();
        Logged('START', 'start');
        Logged('UNCOMMITTED', 'uncommitted');
        Logged('COMMITTED', 'committed');
        Observer.Observe('after', Tool.Both());
        DoneStarted();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('start', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Expect('uncommitted', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Expect('committed', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Expect('after', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Verify();
    end;

    [Test]
    procedure SessionSettings_Init_StartedSessionOneFieldUncommitted_ChangesThatFieldOnly()
    begin
        Start();
        Arm('UNCLANG');
        Launch();
        Logged('START', 'start');
        Logged('UNCOMMITTED', 'uncommitted');
        Observer.Observe('after', Tool.Both());
        DoneStarted();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('start', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Expect('uncommitted', '1031/1033/UTC row=1031/1033/UTC');
        Observer.Expect('after', '1031/1033/UTC row=1031/1033/UTC');
        Observer.Verify();
    end;

    [Test]
    procedure SessionSettings_Init_StartedSessionRolledBack_ReadsTheOldRow()
    begin
        Start();
        Arm('ROLL');
        Launch();
        Logged('START', 'start');
        Logged('ROLLEDBACK', 'rolledback');
        Observer.Observe('after', Tool.Both());
        DoneStarted();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('start', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Expect('rolledback', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Expect('after', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Verify();
    end;

    [Test]
    procedure SessionSettings_Init_StartedSessionReadThenRolledBack_ReadsTheOldRow()
    begin
        Start();
        Arm('ROLLREAD');
        Launch();
        Logged('START', 'start');
        Logged('INSIDE', 'inside');
        Logged('ROLLEDBACK', 'rolledback');
        Observer.Observe('after', Tool.Both());
        DoneStarted();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('start', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Expect('inside', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Expect('rolledback', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Expect('after', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Verify();
    end;

    [Test]
    procedure SessionSettings_Init_StarterChangeRolledBack_StartedSessionReadsTheOldRow()
    begin
        Start();
        Arm('NONE');
        Tool.SetGerman();
        asserterror Error('planned');
        Launch();
        Logged('START', 'start');
        Observer.Observe('after', Tool.Both());
        DoneStarted();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('start', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Expect('after', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Verify();
    end;

    [Test]
    procedure SessionSettings_Init_StarterChangeUncommitted_StartedSessionReadsTheOldRow()
    begin
        Start();
        Arm('NONE');
        Tool.SetGerman();
        Launch();
        Logged('START', 'start');
        Observer.Observe('after', Tool.Both());
        Commit();
        DoneStarted();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('start', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Expect('after', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Verify();
    end;
}
#endif
