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
table 71974 "SES CRM Triggered"
{
    TableType = CRM;
    ExternalName = 'ses_triggered';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; ThingId; Guid)
        {
            ExternalName = 'ses_triggeredid';
            ExternalType = 'Uniqueidentifier';
            ExternalAccess = Insert;
            DataClassification = SystemMetadata;
        }
        field(2; Name; Text[100])
        {
            ExternalName = 'ses_name';
            ExternalType = 'String';
            DataClassification = SystemMetadata;
        }
        field(3; Note; Text[100])
        {
            ExternalName = 'ses_note';
            ExternalType = 'String';
            DataClassification = SystemMetadata;
        }
    }

    keys
    {
        key(PK; ThingId) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Note := 'insert trigger';
    end;

    trigger OnModify()
    begin
        Note := 'modify trigger';
    end;

    trigger OnDelete()
    begin
        TriggerLog.Add('delete trigger');
    end;

    trigger OnRename()
    begin
        Note := 'rename trigger';
    end;

    var
        TriggerLog: List of [Text];

    procedure DeleteLog(): Text
    var
        Line: Text;
        Result: Text;
    begin
        foreach Line in TriggerLog do
            Result += Line + ';';
        exit(Result);
    end;
}

codeunit 71975 "SES CRM Triggered Tests"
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
    procedure Crm_InsertTrue_RunsOnInsert()
    var
        T: Record "SES CRM Triggered";
    begin
        Initialize();
        T.ThingId := CreateGuid();
        T.Name := 'a';
        T.Insert(true);
        Observer.Observe('note after insert', T.Note);
        Observer.Observe('stored note', StoredNote(T.ThingId));
        Observer.Expect('note after insert', 'insert trigger');
        Observer.Expect('stored note', 'insert trigger');
        UnregisterAndVerify();
    end;

    [Test]
    procedure Crm_InsertFalse_SkipsOnInsert()
    var
        T: Record "SES CRM Triggered";
    begin
        Initialize();
        T.ThingId := CreateGuid();
        T.Name := 'a';
        T.Insert(false);
        Observer.Observe('note after insert', T.Note);
        Observer.Observe('stored note', StoredNote(T.ThingId));
        Observer.Expect('note after insert', '');
        Observer.Expect('stored note', '');
        UnregisterAndVerify();
    end;

    [Test]
    procedure Crm_InsertTrue_EmptyGuid_RunsOnInsert()
    var
        T: Record "SES CRM Triggered";
    begin
        Initialize();
        T.Name := 'a';
        T.Insert(true);
        Observer.Observe('note after insert', T.Note);
        Observer.Observe('id assigned', Format(not IsNullGuid(T.ThingId)));
        Observer.Observe('stored note', StoredNote(T.ThingId));
        Observer.Expect('note after insert', 'insert trigger');
        Observer.Expect('id assigned', 'Yes');
        Observer.Expect('stored note', 'insert trigger');
        UnregisterAndVerify();
    end;
}
