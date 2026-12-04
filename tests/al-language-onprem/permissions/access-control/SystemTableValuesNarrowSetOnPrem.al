// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-permissions
// Scope: in-scope (OnPrem app: these tables are Scope = OnPrem)
// Fixtures used: Probe Observer (69160); SFP Mock Switch (76740, tests/al-language/permissions/SysFlowPermMock.al) over Permissions
//   Mock; "MD SysTblVal Row" (75490) and "MD SysTblVal Narrow" (75491) of tests/al-language/metadata/platform-tables/SystemTableValuesNarrowSet.al; own objects
//   98004-98005.
// Probe (al-runner issue 7854, a follow-up of SystemTableReadsNarrowSet.al (corpus pull request 1762)): the values a read of a system table returns under a
//   narrow permission set, for the tables whose read goes through without a grant. For each table the test reads it twice, under
//   a set that names none of these tables and under a set that grants Read on each, and compares the two answers to each other:
//   IsEmpty, FindFirst and the RecordId FindFirst found. A control read of a table that denies under the narrow set comes first
//   in each test, so the narrow set is shown in force. The reading is 'same' when both reads end in the same 'SysTblVal v ...' text,
//   and the two texts otherwise. It does not depend on the rows the database holds: the two answers are compared, not a value.
//   This file holds the Scope = OnPrem tables; SystemTableValuesNarrowSet.al in the main app holds the others. The tables, in the
//   order of the cells (cell name t<last three digits of the id>):
//      1 2000000095 API Webhook Subscription
//      2 2000000096 API Webhook Notification
//      3 2000000098 API Webhook Notification Aggr
//      4 2000000114 Document Service
//      5 2000000115 Document Service Scenario
//      6 2000000130 Device
//      7 2000000135 Table Synch. Setup
//      8 2000000146 Intelligent Cloud
//      9 2000000157 NAV App Extra
//     10 2000000170 Configuration Package File
//     11 2000000187 Tenant Profile Page Metadata
//     12 2000000194 Webhook Notification
//     13 2000000199 Webhook Subscription
//     14 2000000228 Report Settings Override
//     15 2000000293 MCP Configuration Tool
// Facts (BC 29.0.54011.57673, BC on Linux):
//   - (a) The control: the read of Published Application, a table that denies under the narrow set, is denied (DB:ClientReadDenied), so the narrow
//     set is in force. Every table of this file reads the same under the narrow set and under the
//     granting set: the same IsEmpty, the same FindFirst result and the same RecordId found ('same').
//   Asserted from those readings on every version.
// BC versions: 27, 28, 29

// local object: Read on every system table of this file, and the own table.
permissionset 98004 "PRM SysTblVal OnPrem"
{
    Assignable = true;
    Permissions =
        tabledata "API Webhook Subscription" = R,
        tabledata "API Webhook Notification" = R,
        tabledata "API Webhook Notification Aggr" = R,
        tabledata "Document Service" = R,
        tabledata "Document Service Scenario" = R,
        tabledata "Device" = R,
        tabledata "Table Synch. Setup" = R,
        tabledata "Intelligent Cloud" = R,
        tabledata "NAV App Extra" = R,
        tabledata "Configuration Package File" = R,
        tabledata "Tenant Profile Page Metadata" = R,
        tabledata "Webhook Notification" = R,
        tabledata "Webhook Subscription" = R,
        tabledata "Report Settings Override" = R,
        tabledata "MCP Configuration Tool" = R,
        tabledata "MD SysTblVal Row" = R;
}

codeunit 98005 "PRM SysTblVal Tests OnPrem"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Switch: Codeunit "SFP Mock Switch";

    [Test]
    procedure SV_SameValues_NarrowAndGranted()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ControlCase(Observer);
        ValuesCase(Observer, 't095', 1);
        ValuesCase(Observer, 't096', 2);
        ValuesCase(Observer, 't098', 3);
        ValuesCase(Observer, 't114', 4);
        ValuesCase(Observer, 't115', 5);
        ValuesCase(Observer, 't130', 6);
        ValuesCase(Observer, 't135', 7);
        ValuesCase(Observer, 't146', 8);
        ValuesCase(Observer, 't157', 9);
        ValuesCase(Observer, 't170', 10);
        ValuesCase(Observer, 't187', 11);
        ValuesCase(Observer, 't194', 12);
        ValuesCase(Observer, 't199', 13);
        ValuesCase(Observer, 't228', 14);
        ValuesCase(Observer, 't293', 15);
        Observer.Expect('control_narrow_published_application|text', 'Sorry, the current permissions prevented the action. (TableData 2000000206 Published Application Read: AL Language Coverage Tests (OnPrem))');
        Observer.Expect('control_narrow_published_application|code', 'DB:ClientReadDenied');
        Observer.Expect('t095', 'same');
        Observer.Expect('t096', 'same');
        Observer.Expect('t098', 'same');
        Observer.Expect('t114', 'same');
        Observer.Expect('t115', 'same');
        Observer.Expect('t130', 'same');
        Observer.Expect('t135', 'same');
        Observer.Expect('t146', 'same');
        Observer.Expect('t157', 'same');
        Observer.Expect('t170', 'same');
        Observer.Expect('t187', 'same');
        Observer.Expect('t194', 'same');
        Observer.Expect('t199', 'same');
        Observer.Expect('t228', 'same');
        Observer.Expect('t293', 'same');
        Observer.Verify();
    end;

    local procedure ValuesCase(var Observer: Codeunit "Probe Observer"; Name: Text; Which: Integer)
    var
        Narrow: Text;
        Granted: Text;
    begin
        Switch.SetOnly(OwnSet());
        ClearLastError();
        asserterror Values(Which);
        Narrow := GetLastErrorText();
        Switch.SetOnly(GrantSet());
        ClearLastError();
        asserterror Values(Which);
        Granted := GetLastErrorText();
        Switch.Restore();
        if (Narrow = Granted) and Narrow.StartsWith('SysTblVal v ') then
            Observer.Observe(Name, 'same')
        else
            Observer.Observe(Name, Narrow + ' / ' + Granted);
    end;

    // The control: under the narrow set, a read of Published Application, a table that denies under it, so the narrow set is shown in force.
    local procedure ControlCase(var Observer: Codeunit "Probe Observer")
    begin
        Switch.SetOnly(OwnSet());
        asserterror ControlRead();
        Observer.ObserveError('control_narrow_published_application');
        Switch.Restore();
    end;

    local procedure ControlRead()
    var
        ControlRec: Record "Published Application";
    begin
        if ControlRec.IsEmpty() then;
        Error('SysTblVal ok');
    end;

    local procedure OwnSet(): Code[20]
    begin
        exit('MD SysTblVal Narrow');
    end;

    local procedure GrantSet(): Code[20]
    begin
        exit('PRM SysTblVal OnPrem');
    end;

    // IsEmpty, FindFirst and the RecordId FindFirst found, as the own error 'SysTblVal v <IsEmpty>|<FindFirst>|<RecordId>', so nothing stays.
    local procedure Values(Which: Integer)
    var
        R1: Record "API Webhook Subscription";
        R2: Record "API Webhook Notification";
        R3: Record "API Webhook Notification Aggr";
        R4: Record "Document Service";
        R5: Record "Document Service Scenario";
        R6: Record "Device";
        R7: Record "Table Synch. Setup";
        R8: Record "Intelligent Cloud";
        R9: Record "NAV App Extra";
        R10: Record "Configuration Package File";
        R11: Record "Tenant Profile Page Metadata";
        R12: Record "Webhook Notification";
        R13: Record "Webhook Subscription";
        R14: Record "Report Settings Override";
        R15: Record "MCP Configuration Tool";
        IsEmptyText: Text;
        IdText: Text;
        Found: Boolean;
    begin
        case Which of
            1:
                begin
                    IsEmptyText := Format(R1.IsEmpty());
                    Found := R1.FindFirst();
                    if Found then
                        IdText := Format(R1.RecordId());
                end;
            2:
                begin
                    IsEmptyText := Format(R2.IsEmpty());
                    Found := R2.FindFirst();
                    if Found then
                        IdText := Format(R2.RecordId());
                end;
            3:
                begin
                    IsEmptyText := Format(R3.IsEmpty());
                    Found := R3.FindFirst();
                    if Found then
                        IdText := Format(R3.RecordId());
                end;
            4:
                begin
                    IsEmptyText := Format(R4.IsEmpty());
                    Found := R4.FindFirst();
                    if Found then
                        IdText := Format(R4.RecordId());
                end;
            5:
                begin
                    IsEmptyText := Format(R5.IsEmpty());
                    Found := R5.FindFirst();
                    if Found then
                        IdText := Format(R5.RecordId());
                end;
            6:
                begin
                    IsEmptyText := Format(R6.IsEmpty());
                    Found := R6.FindFirst();
                    if Found then
                        IdText := Format(R6.RecordId());
                end;
            7:
                begin
                    IsEmptyText := Format(R7.IsEmpty());
                    Found := R7.FindFirst();
                    if Found then
                        IdText := Format(R7.RecordId());
                end;
            8:
                begin
                    IsEmptyText := Format(R8.IsEmpty());
                    Found := R8.FindFirst();
                    if Found then
                        IdText := Format(R8.RecordId());
                end;
            9:
                begin
                    IsEmptyText := Format(R9.IsEmpty());
                    Found := R9.FindFirst();
                    if Found then
                        IdText := Format(R9.RecordId());
                end;
            10:
                begin
                    IsEmptyText := Format(R10.IsEmpty());
                    Found := R10.FindFirst();
                    if Found then
                        IdText := Format(R10.RecordId());
                end;
            11:
                begin
                    IsEmptyText := Format(R11.IsEmpty());
                    Found := R11.FindFirst();
                    if Found then
                        IdText := Format(R11.RecordId());
                end;
            12:
                begin
                    IsEmptyText := Format(R12.IsEmpty());
                    Found := R12.FindFirst();
                    if Found then
                        IdText := Format(R12.RecordId());
                end;
            13:
                begin
                    IsEmptyText := Format(R13.IsEmpty());
                    Found := R13.FindFirst();
                    if Found then
                        IdText := Format(R13.RecordId());
                end;
            14:
                begin
                    IsEmptyText := Format(R14.IsEmpty());
                    Found := R14.FindFirst();
                    if Found then
                        IdText := Format(R14.RecordId());
                end;
            15:
                begin
                    IsEmptyText := Format(R15.IsEmpty());
                    Found := R15.FindFirst();
                    if Found then
                        IdText := Format(R15.RecordId());
                end;
        end;
        Error('SysTblVal v %1|%2|%3', IsEmptyText, Found, IdText);
    end;
}
