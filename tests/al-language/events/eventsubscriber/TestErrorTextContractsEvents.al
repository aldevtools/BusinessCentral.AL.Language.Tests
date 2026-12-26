// Split from TestErrorTextContracts.al (corpus restructure): the tests of this file that belong to events/eventsubscriber.

codeunit 50071 "Test Error Text Contracts Ev"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ==================== Event subscriber propagation ====================

    [Test]
    procedure EventSubscriber_Error_PropagatesThroughPublisher()
    var
        Publisher: Codeunit "ALT Event Publisher";
        TrigLog: Record "ALT Trigger Log";
    begin
        Initialize();
        Publisher.TriggerBefore(1);
        TrigLog.SetRange("TriggerName", 'OnBeforeAction');
        TrigLog.SetRange("SourceEntryNo", 1);
        Assert.AreEqual(1, TrigLog.Count(), 'Event must propagate to subscriber and be logged');
    end;

    // ==================== Local helper procedures ====================

    local procedure Initialize()
    begin
        ClearLastError();
        Cleanup.Initialize();
    end;
}
