// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-permissions
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Permissions Mock (131006) from the dependency; own objects 75490-75495.
// Probe (al-runner issue 7854, a follow-up of SystemTableReadsNarrowSet.al (corpus pull request 1762)): the values a read of a system table returns under a
//   narrow permission set, for the tables whose read goes through without a grant. For each table the test reads it twice, under
//   a set that names none of these tables and under a set that grants Read on each, and compares the two answers to each other:
//   IsEmpty, FindFirst and the RecordId FindFirst found. A control read of a table that denies under the narrow set comes first
//   in each test, so the narrow set is shown in force. The reading is 'same' when both reads end in the same 'SysTblVal v ...' text,
//   and the two texts otherwise. It does not depend on the rows the database holds: the two answers are compared, not a value.
//   Also: (b) "MD SysTblVal Default Perms" (75495), a test codeunit with the default TestPermissions and no mock, reads User, a table that
//   denies under a narrow set; (c) SV_TwoSets_DenyTableRead, the narrow set plus a second assigned set that grants another system
//   table, then a read of User. This file holds the tables a Cloud app can name; SystemTableValuesNarrowSetOnPrem.al in the OnPrem
//   app holds the Scope = OnPrem ones. The tables, in the order of the cells (cell name t<last three digits of the id>):
//      1 2000000004 Permission Set
//      2 2000000005 Permission
//      3 2000000026 Integer
//      4 2000000039 Printer
//      5 2000000049 Code Coverage
//      6 2000000050 Language Selection
//      7 2000000053 Access Control
//      8 2000000058 AllObjWithCaption
//      9 2000000063 Key
//     10 2000000068 Record Link
//     11 2000000078 Chart
//     12 2000000132 Entity Text
//     13 2000000136 Table Metadata
//     14 2000000137 CodeUnit Metadata
//     15 2000000138 Page Metadata
//     16 2000000139 Report Metadata
//     17 2000000140 Event Subscription
//     18 2000000141 Table Relations Metadata
//     19 2000000142 Query Metadata
//     20 2000000165 Tenant Permission Set
//     21 2000000166 Tenant Permission
//     22 2000000167 Aggregate Permission Set
//     23 2000000178 All Profile
//     24 2000000189 Tenant License State
//     25 2000000196 Object Options
//     26 2000000201 NAV App Setting
//     27 2000000203 Report Data Items
//     28 2000000205 Object Access Intent Override
//     29 2000000211 Feature Key
//     30 2000000232 Tenant Report Layout
//     31 2000000234 Report Layout List
//     32 2000000237 Privacy Notice
//     33 2000000238 Privacy Notice Approval
//     34 2000000250 Metadata Permission Set
//     35 2000000252 Metadata Permission Set Rel.
//     36 2000000253 Tenant Permission Set Rel.
//     37 2000000255 Signup Context
//     38 2000000280 XmlPort Metadata
//     39 2000000288 Code Coverage Test Lookup
//     40 2000000289 Code Coverage Tests Run
// Record Link: BC checks its read only when the table holds a row (SystemTableReadsNarrowSet.al), so t068 compares the two sets on
//   an emptied table.
// Facts (BC 29.0.54011.57673, BC on Linux):
//   - (a) The control: the read of User, a table that denies under the narrow set, is denied (DB:ClientReadDenied), so the narrow set is in force. Every table of this file reads the same under the narrow set and under the
//     granting set: the same IsEmpty, the same FindFirst result and the same RecordId found ('same').
//   - (b) With the default TestPermissions and no Permissions Mock, the reads of User go through ('SysTblVal ok').
//   - (c) With the narrow set and a second assigned set that grants Read on Tenant Media, the reads of User are still denied
//     (DB:ClientReadDenied, 'Sorry, the current permissions prevented the action. (TableData 2000000120 User Read: <app name>)'),
//     and the read of Tenant Media goes through: the second set adds its grant and nothing more.
//   Asserted from those readings on every version.
// BC versions: 27, 28, 29

// local object: the own table the narrow sets grant, so a set grants something besides the system tables.
table 75490 "MD SysTblVal Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: the narrow set: the own table only.
permissionset 75491 "MD SysTblVal Narrow"
{
    Assignable = true;
    Permissions = tabledata "MD SysTblVal Row" = R;
}

// local object: Read on every system table of this file, and the own table.
permissionset 75492 "MD SysTblVal Grant"
{
    Assignable = true;
    Permissions =
        tabledata "Permission Set" = R,
        tabledata "Permission" = R,
        tabledata "Integer" = R,
        tabledata "Printer" = R,
        tabledata "Code Coverage" = R,
        tabledata "Language Selection" = R,
        tabledata "Access Control" = R,
        tabledata "AllObjWithCaption" = R,
        tabledata "Key" = R,
        tabledata "Record Link" = R,
        tabledata "Chart" = R,
        tabledata "Entity Text" = R,
        tabledata "Table Metadata" = R,
        tabledata "CodeUnit Metadata" = R,
        tabledata "Page Metadata" = R,
        tabledata "Report Metadata" = R,
        tabledata "Event Subscription" = R,
        tabledata "Table Relations Metadata" = R,
        tabledata "Query Metadata" = R,
        tabledata "Tenant Permission Set" = R,
        tabledata "Tenant Permission" = R,
        tabledata "Aggregate Permission Set" = R,
        tabledata "All Profile" = R,
        tabledata "Tenant License State" = R,
        tabledata "Object Options" = R,
        tabledata "NAV App Setting" = R,
        tabledata "Report Data Items" = R,
        tabledata "Object Access Intent Override" = R,
        tabledata "Feature Key" = R,
        tabledata "Tenant Report Layout" = R,
        tabledata "Report Layout List" = R,
        tabledata "Privacy Notice" = R,
        tabledata "Privacy Notice Approval" = R,
        tabledata "Metadata Permission Set" = R,
        tabledata "Metadata Permission Set Rel." = R,
        tabledata "Tenant Permission Set Rel." = R,
        tabledata "Signup Context" = R,
        tabledata "XmlPort Metadata" = R,
        tabledata "Code Coverage Test Lookup" = R,
        tabledata "Code Coverage Tests Run" = R,
        tabledata "MD SysTblVal Row" = R;
}

// local object: the second set of (c): Read on Tenant Media, a system table other than the one (c) reads.
permissionset 75493 "MD SysTblVal Other"
{
    Assignable = true;
    Permissions = tabledata "Tenant Media" = R;
}

codeunit 75494 "MD SysTblVal Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mock: Codeunit "Permissions Mock";

    [Test]
    procedure SV_SameValues_NarrowAndGranted()
    var
        Observer: Codeunit "Probe Observer";
        WasStarted: Boolean;
    begin
        ClearRecordLinks();
        WasStarted := Mock.IsStarted();
        if not WasStarted then
            Mock.Start();
        ControlCase(Observer);
        ValuesCase(Observer, 't004', 1);
        ValuesCase(Observer, 't005', 2);
        ValuesCase(Observer, 't026', 3);
        ValuesCase(Observer, 't039', 4);
        ValuesCase(Observer, 't049', 5);
        ValuesCase(Observer, 't050', 6);
        ValuesCase(Observer, 't053', 7);
        ValuesCase(Observer, 't058', 8);
        ValuesCase(Observer, 't063', 9);
        ValuesCase(Observer, 't068', 10);
        ValuesCase(Observer, 't078', 11);
        ValuesCase(Observer, 't132', 12);
        ValuesCase(Observer, 't136', 13);
        ValuesCase(Observer, 't137', 14);
        ValuesCase(Observer, 't138', 15);
        ValuesCase(Observer, 't139', 16);
        ValuesCase(Observer, 't140', 17);
        ValuesCase(Observer, 't141', 18);
        ValuesCase(Observer, 't142', 19);
        ValuesCase(Observer, 't165', 20);
        ValuesCase(Observer, 't166', 21);
        ValuesCase(Observer, 't167', 22);
        ValuesCase(Observer, 't178', 23);
        ValuesCase(Observer, 't189', 24);
        ValuesCase(Observer, 't196', 25);
        ValuesCase(Observer, 't201', 26);
        ValuesCase(Observer, 't203', 27);
        ValuesCase(Observer, 't205', 28);
        ValuesCase(Observer, 't211', 29);
        ValuesCase(Observer, 't232', 30);
        ValuesCase(Observer, 't234', 31);
        ValuesCase(Observer, 't237', 32);
        ValuesCase(Observer, 't238', 33);
        ValuesCase(Observer, 't250', 34);
        ValuesCase(Observer, 't252', 35);
        ValuesCase(Observer, 't253', 36);
        ValuesCase(Observer, 't255', 37);
        ValuesCase(Observer, 't280', 38);
        ValuesCase(Observer, 't288', 39);
        ValuesCase(Observer, 't289', 40);
        Mock.ClearAssignments();
        if not WasStarted then
            Mock.Stop();
        Observer.Expect('control_narrow_user|text', 'Sorry, the current permissions prevented the action. (TableData 2000000120 User Read: AL Language Coverage Tests)');
        Observer.Expect('control_narrow_user|code', 'DB:ClientReadDenied');
        Observer.Expect('t004', 'same');
        Observer.Expect('t005', 'same');
        Observer.Expect('t026', 'same');
        Observer.Expect('t039', 'same');
        Observer.Expect('t049', 'same');
        Observer.Expect('t050', 'same');
        Observer.Expect('t053', 'same');
        Observer.Expect('t058', 'same');
        Observer.Expect('t063', 'same');
        Observer.Expect('t068', 'same');
        Observer.Expect('t078', 'same');
        Observer.Expect('t132', 'same');
        Observer.Expect('t136', 'same');
        Observer.Expect('t137', 'same');
        Observer.Expect('t138', 'same');
        Observer.Expect('t139', 'same');
        Observer.Expect('t140', 'same');
        Observer.Expect('t141', 'same');
        Observer.Expect('t142', 'same');
        Observer.Expect('t165', 'same');
        Observer.Expect('t166', 'same');
        Observer.Expect('t167', 'same');
        Observer.Expect('t178', 'same');
        Observer.Expect('t189', 'same');
        Observer.Expect('t196', 'same');
        Observer.Expect('t201', 'same');
        Observer.Expect('t203', 'same');
        Observer.Expect('t205', 'same');
        Observer.Expect('t211', 'same');
        Observer.Expect('t232', 'same');
        Observer.Expect('t234', 'same');
        Observer.Expect('t237', 'same');
        Observer.Expect('t238', 'same');
        Observer.Expect('t250', 'same');
        Observer.Expect('t252', 'same');
        Observer.Expect('t253', 'same');
        Observer.Expect('t255', 'same');
        Observer.Expect('t280', 'same');
        Observer.Expect('t288', 'same');
        Observer.Expect('t289', 'same');
        Observer.Verify();
    end;

    // (c) Two assigned sets: the narrow set, then a second set that grants Read on another system table (Tenant Media); then
    // reads of a table that denies under the narrow set (User), and of Tenant Media as the control that the second set took
    // effect. An observe round.
    [Test]
    procedure SV_TwoSets_DenyTableRead()
    var
        Observer: Codeunit "Probe Observer";
        WasStarted: Boolean;
    begin
        WasStarted := Mock.IsStarted();
        if not WasStarted then
            Mock.Start();
        TwoSetsCase(Observer, 'user_isempty', 1);
        TwoSetsCase(Observer, 'user_findfirst', 2);
        TwoSetsCase(Observer, 'tenant_media_isempty', 3);
        Mock.ClearAssignments();
        if not WasStarted then
            Mock.Stop();
        Observer.Expect('user_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 2000000120 User Read: AL Language Coverage Tests)');
        Observer.Expect('user_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('user_findfirst|text', 'Sorry, the current permissions prevented the action. (TableData 2000000120 User Read: AL Language Coverage Tests)');
        Observer.Expect('user_findfirst|code', 'DB:ClientReadDenied');
        Observer.Expect('tenant_media_isempty|text', 'SysTblVal ok');
        Observer.Expect('tenant_media_isempty|code', 'Dialog');
        Observer.Verify();
    end;

    local procedure TwoSetsCase(var Observer: Codeunit "Probe Observer"; Name: Text; Which: Integer)
    begin
        Mock.ClearAssignments();
        Mock.Set('MD SysTblVal Narrow');
        Mock.Assign('MD SysTblVal Other');
        asserterror DenyTableRead(Which);
        Observer.ObserveError(Name);
        Mock.ClearAssignments();
    end;

    // 1: User IsEmpty; 2: User FindFirst; 3: Tenant Media IsEmpty. Ends in the own error 'SysTblVal ok', so nothing stays.
    local procedure DenyTableRead(Which: Integer)
    var
        UserRec: Record User;
        TenantMedia: Record "Tenant Media";
    begin
        case Which of
            1:
                if UserRec.IsEmpty() then;
            2:
                if UserRec.FindFirst() then;
            3:
                if TenantMedia.IsEmpty() then;
        end;
        Error('SysTblVal ok');
    end;

    local procedure ValuesCase(var Observer: Codeunit "Probe Observer"; Name: Text; Which: Integer)
    var
        Narrow: Text;
        Granted: Text;
    begin
        Mock.ClearAssignments();
        Mock.Set(OwnSet());
        ClearLastError();
        asserterror Values(Which);
        Narrow := GetLastErrorText();
        Mock.ClearAssignments();
        Mock.Set(GrantSet());
        ClearLastError();
        asserterror Values(Which);
        Granted := GetLastErrorText();
        Mock.ClearAssignments();
        if (Narrow = Granted) and Narrow.StartsWith('SysTblVal v ') then
            Observer.Observe(Name, 'same')
        else
            Observer.Observe(Name, Narrow + ' / ' + Granted);
    end;

    // The control: under the narrow set, a read of User, a table that denies under it, so the narrow set is shown in force.
    // Deletes every Record Link row and commits, so the delete survives the rollback of asserterror: BC checks the read of
    // Record Link only when the table holds a row, and other tests can leave one behind.
    local procedure ClearRecordLinks()
    var
        RecordLink: Record "Record Link";
    begin
        RecordLink.DeleteAll();
        Commit();
    end;

    local procedure ControlCase(var Observer: Codeunit "Probe Observer")
    begin
        Mock.ClearAssignments();
        Mock.Set(OwnSet());
        asserterror ControlRead();
        Observer.ObserveError('control_narrow_user');
        Mock.ClearAssignments();
    end;

    local procedure ControlRead()
    var
        ControlRec: Record "User";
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
        exit('MD SysTblVal Grant');
    end;

    // IsEmpty, FindFirst and the RecordId FindFirst found, as the own error 'SysTblVal v <IsEmpty>|<FindFirst>|<RecordId>', so nothing stays.
    local procedure Values(Which: Integer)
    var
        R1: Record "Permission Set";
        R2: Record "Permission";
        R3: Record "Integer";
        R4: Record "Printer";
        R5: Record "Code Coverage";
        R6: Record "Language Selection";
        R7: Record "Access Control";
        R8: Record "AllObjWithCaption";
        R9: Record "Key";
        R10: Record "Record Link";
        R11: Record "Chart";
        R12: Record "Entity Text";
        R13: Record "Table Metadata";
        R14: Record "CodeUnit Metadata";
        R15: Record "Page Metadata";
        R16: Record "Report Metadata";
        R17: Record "Event Subscription";
        R18: Record "Table Relations Metadata";
        R19: Record "Query Metadata";
        R20: Record "Tenant Permission Set";
        R21: Record "Tenant Permission";
        R22: Record "Aggregate Permission Set";
        R23: Record "All Profile";
        R24: Record "Tenant License State";
        R25: Record "Object Options";
        R26: Record "NAV App Setting";
        R27: Record "Report Data Items";
        R28: Record "Object Access Intent Override";
        R29: Record "Feature Key";
        R30: Record "Tenant Report Layout";
        R31: Record "Report Layout List";
        R32: Record "Privacy Notice";
        R33: Record "Privacy Notice Approval";
        R34: Record "Metadata Permission Set";
        R35: Record "Metadata Permission Set Rel.";
        R36: Record "Tenant Permission Set Rel.";
        R37: Record "Signup Context";
        R38: Record "XmlPort Metadata";
        R39: Record "Code Coverage Test Lookup";
        R40: Record "Code Coverage Tests Run";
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
            16:
                begin
                    IsEmptyText := Format(R16.IsEmpty());
                    Found := R16.FindFirst();
                    if Found then
                        IdText := Format(R16.RecordId());
                end;
            17:
                begin
                    IsEmptyText := Format(R17.IsEmpty());
                    Found := R17.FindFirst();
                    if Found then
                        IdText := Format(R17.RecordId());
                end;
            18:
                begin
                    IsEmptyText := Format(R18.IsEmpty());
                    Found := R18.FindFirst();
                    if Found then
                        IdText := Format(R18.RecordId());
                end;
            19:
                begin
                    IsEmptyText := Format(R19.IsEmpty());
                    Found := R19.FindFirst();
                    if Found then
                        IdText := Format(R19.RecordId());
                end;
            20:
                begin
                    IsEmptyText := Format(R20.IsEmpty());
                    Found := R20.FindFirst();
                    if Found then
                        IdText := Format(R20.RecordId());
                end;
            21:
                begin
                    IsEmptyText := Format(R21.IsEmpty());
                    Found := R21.FindFirst();
                    if Found then
                        IdText := Format(R21.RecordId());
                end;
            22:
                begin
                    IsEmptyText := Format(R22.IsEmpty());
                    Found := R22.FindFirst();
                    if Found then
                        IdText := Format(R22.RecordId());
                end;
            23:
                begin
                    IsEmptyText := Format(R23.IsEmpty());
                    Found := R23.FindFirst();
                    if Found then
                        IdText := Format(R23.RecordId());
                end;
            24:
                begin
                    IsEmptyText := Format(R24.IsEmpty());
                    Found := R24.FindFirst();
                    if Found then
                        IdText := Format(R24.RecordId());
                end;
            25:
                begin
                    IsEmptyText := Format(R25.IsEmpty());
                    Found := R25.FindFirst();
                    if Found then
                        IdText := Format(R25.RecordId());
                end;
            26:
                begin
                    IsEmptyText := Format(R26.IsEmpty());
                    Found := R26.FindFirst();
                    if Found then
                        IdText := Format(R26.RecordId());
                end;
            27:
                begin
                    IsEmptyText := Format(R27.IsEmpty());
                    Found := R27.FindFirst();
                    if Found then
                        IdText := Format(R27.RecordId());
                end;
            28:
                begin
                    IsEmptyText := Format(R28.IsEmpty());
                    Found := R28.FindFirst();
                    if Found then
                        IdText := Format(R28.RecordId());
                end;
            29:
                begin
                    IsEmptyText := Format(R29.IsEmpty());
                    Found := R29.FindFirst();
                    if Found then
                        IdText := Format(R29.RecordId());
                end;
            30:
                begin
                    IsEmptyText := Format(R30.IsEmpty());
                    Found := R30.FindFirst();
                    if Found then
                        IdText := Format(R30.RecordId());
                end;
            31:
                begin
                    IsEmptyText := Format(R31.IsEmpty());
                    Found := R31.FindFirst();
                    if Found then
                        IdText := Format(R31.RecordId());
                end;
            32:
                begin
                    IsEmptyText := Format(R32.IsEmpty());
                    Found := R32.FindFirst();
                    if Found then
                        IdText := Format(R32.RecordId());
                end;
            33:
                begin
                    IsEmptyText := Format(R33.IsEmpty());
                    Found := R33.FindFirst();
                    if Found then
                        IdText := Format(R33.RecordId());
                end;
            34:
                begin
                    IsEmptyText := Format(R34.IsEmpty());
                    Found := R34.FindFirst();
                    if Found then
                        IdText := Format(R34.RecordId());
                end;
            35:
                begin
                    IsEmptyText := Format(R35.IsEmpty());
                    Found := R35.FindFirst();
                    if Found then
                        IdText := Format(R35.RecordId());
                end;
            36:
                begin
                    IsEmptyText := Format(R36.IsEmpty());
                    Found := R36.FindFirst();
                    if Found then
                        IdText := Format(R36.RecordId());
                end;
            37:
                begin
                    IsEmptyText := Format(R37.IsEmpty());
                    Found := R37.FindFirst();
                    if Found then
                        IdText := Format(R37.RecordId());
                end;
            38:
                begin
                    IsEmptyText := Format(R38.IsEmpty());
                    Found := R38.FindFirst();
                    if Found then
                        IdText := Format(R38.RecordId());
                end;
            39:
                begin
                    IsEmptyText := Format(R39.IsEmpty());
                    Found := R39.FindFirst();
                    if Found then
                        IdText := Format(R39.RecordId());
                end;
            40:
                begin
                    IsEmptyText := Format(R40.IsEmpty());
                    Found := R40.FindFirst();
                    if Found then
                        IdText := Format(R40.RecordId());
                end;
        end;
        Error('SysTblVal v %1|%2|%3', IsEmptyText, Found, IdText);
    end;
}

// (b) A test codeunit with the default TestPermissions (the property is not set) and no Permissions Mock: a read of User, a table
// that denies under a narrow set. An observe round.
codeunit 75495 "MD SysTblVal Default Perms"
{
    Subtype = Test;

    [Test]
    procedure SV_DefaultTestPermissions_UserReadGoesThrough()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror ReadUser(1);
        Observer.ObserveError('user_isempty');
        asserterror ReadUser(2);
        Observer.ObserveError('user_findfirst');
        Observer.Expect('user_isempty|text', 'SysTblVal ok');
        Observer.Expect('user_isempty|code', 'Dialog');
        Observer.Expect('user_findfirst|text', 'SysTblVal ok');
        Observer.Expect('user_findfirst|code', 'Dialog');
        Observer.Verify();
    end;

    // Ends in the own error 'SysTblVal ok', so nothing stays.
    local procedure ReadUser(Which: Integer)
    var
        UserRec: Record User;
    begin
        case Which of
            1:
                if UserRec.IsEmpty() then;
            2:
                if UserRec.FindFirst() then;
        end;
        Error('SysTblVal ok');
    end;
}
