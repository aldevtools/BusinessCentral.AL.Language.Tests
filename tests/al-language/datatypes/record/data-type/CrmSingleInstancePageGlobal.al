// Probe: Insert(true) on a record of a table with TableType = CRM after a SingleInstance codeunit that holds a Page global
//   no code uses (AL Runner pull request 11697)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-connection-crm
// Scope: in-scope
// Fixtures used: none
// The test connection is '@@test@@', registered and default. The row is in the platform's in-memory test provider; the test
//   unregisters the connection.
// The cell: the holder codeunit is touched, then a record is inserted with RunTrigger true. Note holds what OnInsert wrote.
// BC versions: 27, 28, 29 by CI

table 69783 "SIP CRM Thing"
{
    TableType = CRM;
    ExternalName = 'sip_thing';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; ThingId; Guid)
        {
            ExternalName = 'sip_thingid';
            ExternalType = 'Uniqueidentifier';
            ExternalAccess = Insert;
            DataClassification = SystemMetadata;
        }
        field(2; Note; Text[100])
        {
            ExternalName = 'sip_note';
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
}

page 69784 "SIP Empty"
{
    layout
    {
        area(Content) { }
    }
}

codeunit 69785 "SIP Page Holder"
{
    SingleInstance = true;

    var
        Held: Page "SIP Empty";

    procedure Touch()
    begin
    end;
}

codeunit 69786 "SIP CRM PageVariable Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure CrmInsert_PageVariableNeverUsed_RunsOnInsert()
    var
        T: Record "SIP CRM Thing";
        Holder: Codeunit "SIP Page Holder";
        Assert: Codeunit Assert;
    begin
        Holder.Touch();
        if HasTableConnection(TableConnectionType::CRM, 'sip') then
            UnregisterTableConnection(TableConnectionType::CRM, 'sip');
        RegisterTableConnection(TableConnectionType::CRM, 'sip', '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, 'sip');
        T.ThingId := CreateGuid();
        T.Insert(true);
        UnregisterTableConnection(TableConnectionType::CRM, 'sip');
        Assert.AreEqual('insert trigger', T.Note, 'note after Insert(true)');
    end;
}
