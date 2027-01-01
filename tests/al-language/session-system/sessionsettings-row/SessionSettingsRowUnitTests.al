// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/sessionsettings/sessionsettings-init-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the LT SSI codeunit "LT SSI Tool" of SsiFixtures.al.
// Probe: the same SessionSettings.Init rule as SessionSettingsRowTests.al, in a test codeunit under the default test isolation.
//   Each test starts from the row 1033/1033/UTC and puts the row it found back.
// BC result (measured on BC 28.5): Init() answers the row as the session reads it, uncommitted and committed; a change rolled
//   back by asserterror leaves the old row.
// Not measured: BC 27.5 and 29.0.
codeunit 99857 "LT SSI Unit Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Tool: Codeunit "LT SSI Tool";
        Observer: Codeunit "Probe Observer";
        Saved: Record "User Personalization";
        HadRow: Boolean;

    [Test]
    procedure SessionSettings_Init_CodeunitIsolationOwnRowChange_ReadsTheRowUncommittedAndCommitted()
    begin
        HadRow := Tool.Save(Saved);
        Tool.Reset();
        Observer.Observe('base', Tool.Both());
        Tool.SetGerman();
        Observer.Observe('uncommitted', Tool.Both());
        Commit();
        Observer.Observe('committed', Tool.Both());
        Tool.Restore(Saved, HadRow);
        Observer.Expect('base', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Expect('uncommitted', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Expect('committed', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Verify();
    end;

    [Test]
    procedure SessionSettings_Init_CodeunitIsolationChangeRolledBack_ReadsTheOldRow()
    begin
        HadRow := Tool.Save(Saved);
        Tool.Reset();
        Tool.SetGerman();
        Observer.Observe('uncommitted', Tool.Both());
        asserterror Error('planned');
        Observer.Observe('rolledback', Tool.Both());
        Tool.Restore(Saved, HadRow);
        Observer.Expect('uncommitted', '1031/1031/Tokyo Standard Time row=1031/1031/Tokyo Standard Time');
        Observer.Expect('rolledback', '1033/1033/UTC row=1033/1033/UTC');
        Observer.Verify();
    end;
}
