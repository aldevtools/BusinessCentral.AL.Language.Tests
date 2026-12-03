// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-registertableconnection-method
// Scope: in-scope (Cloud-compatible: CRM is the one TableConnectionType a Cloud extension may register)
// Fixtures used: Probe Observer (69160); table 71974 (a CRM table with triggers), test codeunit 71975
// Probe: al-runner issue 7837. Observed in the corpus CI (BC on Linux, 27.5, 28.5 and 29.0, run of 2026-11-14); the values were the same on all
//   three versions and were turned into the Expect lines by script.
// Facts: on a TableType = CRM table served by the '@@test@@' table connection, whether the table's own OnInsert, OnModify,
//   OnDelete and OnRename triggers run for Insert(true), Modify(true), Delete(true) and Rename, and that they do not for
//   Insert(false), Modify(false) and Delete(false); what a field the trigger sets reads back after the call and from the
//   connection (Get); the order against the global OnDatabaseInsert is not covered here.
//   Already pinned elsewhere: Insert/Get/Modify/Delete on a CRM table without triggers (TestDatabaseTableConnectionCrm.al,
//   al-language-onprem/session-system/Y16CrmTableConnectionOps.al).
// Result: Insert(true), Modify(true), Delete(true) and Rename run the table's trigger; Insert(false), Modify(false) and Delete(false)
//   do not. A field the trigger sets reads back on the variable and from the connection (Get). Insert(true) with an empty Guid key
//   assigns one. Rename inside a TryFunction succeeds.
// BC versions: 27, 28, 29 by CI

// local object: the triggers of a TableType = CRM table are under test; the shared CRM fixture (60291) has none
codeunit 56738 "SES CRM Triggered Tests Modify"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        ConnectionNameTok: Label 'SESTRIG', Locked = true;
        TestConnectionStringTok: Label '@@test@@', Locked = true;

    local procedure Initialize()
    begin
        if HasTableConnection(TableConnectionType::CRM, ConnectionNameTok) then
            UnregisterTableConnection(TableConnectionType::CRM, ConnectionNameTok);
        RegisterTableConnection(TableConnectionType::CRM, ConnectionNameTok, TestConnectionStringTok);
        SetDefaultTableConnection(TableConnectionType::CRM, ConnectionNameTok);
    end;

    local procedure UnregisterAndVerify()
    begin
        UnregisterTableConnection(TableConnectionType::CRM, ConnectionNameTok);
        Observer.Verify();
    end;

    local procedure StoredNote(Id: Guid): Text
    var
        T: Record "SES CRM Triggered";
    begin
        if not T.Get(Id) then
            exit('<not found>');
        exit(T.Note);
    end;

    [Test]
    procedure Crm_ModifyTrue_RunsOnModify()
    var
        T: Record "SES CRM Triggered";
    begin
        Initialize();
        T.ThingId := CreateGuid();
        T.Insert(false);
        T.Name := 'b';
        T.Modify(true);
        Observer.Observe('note after modify', T.Note);
        Observer.Observe('stored note', StoredNote(T.ThingId));
        Observer.Expect('note after modify', 'modify trigger');
        Observer.Expect('stored note', 'modify trigger');
        UnregisterAndVerify();
    end;

    [Test]
    procedure Crm_ModifyFalse_SkipsOnModify()
    var
        T: Record "SES CRM Triggered";
    begin
        Initialize();
        T.ThingId := CreateGuid();
        T.Insert(false);
        T.Name := 'b';
        T.Modify(false);
        Observer.Observe('note after modify', T.Note);
        Observer.Observe('stored note', StoredNote(T.ThingId));
        Observer.Expect('note after modify', '');
        Observer.Expect('stored note', '');
        UnregisterAndVerify();
    end;
}
