// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-permissions
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from the corpus main app (a dependency of this app, no runner set names its tables
//   unless stated): "LT Y19 Row" (91900, no set), "LT Y19 Ext Row" (91905, the main app's permissionsetextension of D365 BASIC
//   grants RIMD), "LT Y19 Frame Writer" (91908, Permissions = tabledata "LT Y19 Row" = ri), "LT Y19 Deleter" (91906, = d),
//   "LT Y19 Modifier" (91907, = m), "LT P116 Inh RIMD" (70445, InherentPermissions = RIMD), "LT P116 Inh R" (70446,
//   InherentPermissions = R), "LT Y90 Inherit Proc" (94887, a procedure with [InherentPermissions] 'I' on "LT Y90 Guard");
//   Microsoft's Tests-TestLibraries and System Application Test Library tables, used by id only (this app has no compile
//   dependency on them).
// Probe: al-runtime-rs ADR-062 stage 4 (assumption runner-permission-sets-grant-all, "Still wanted"): what a test session may
//   read and write under the sets Microsoft's test runner assigns before each test method whose TestPermissions is not Disabled
//   (130302 "Set State Test Run": All Objects, D365 FULL ACCESS, TEST TABLES, D365 BASIC, LOCAL), with Tests-TestLibraries
//   installed so TEST TABLES exists (CI job "BC TestLibraries"). Every test method declares [HandlerFunctions] and raises one
//   Message, so the CI runner routes the codeunit to Microsoft's test runner (BiTpHelper.al). Every write runs inside asserterror
//   and ends with an own error, so nothing stays behind. Neighbours already pinned: BiTp*.al (own table of this app, Customer,
//   G/L Entry and Access Control permissions), Y24RunnerPerms.al (Data Type Buffer insert and read, a main-app table read and
//   insert from this app, G/L Entry insert, a posting, lowering on top), QcRunnerSets.al (no Tests-TestLibraries).
// Facts (local BC 29.0, a standalone app first and then this file, same values; 27.5 and 28.5 by the CI matrix):
//   - TEST TABLES exists and grants its tables (Data Type Buffer) and those of "System Application Test Tables" (Test Table A):
//     ReadPermission and WritePermission Yes, insert, modify and delete work.
//   - A Tests-TestLibraries or System Application Test Library table no set names (Watch Employee, Email Related Record Test), and a
//     dependency table no set names ("LT Y19 Row"): ReadPermission and WritePermission No; insert fails with DB:ClientInsertDenied
//     and the text names the app of the code that does the insert. A table with InherentPermissions = RIMD (Record Link Test Cross
//     Company, "LT P116 Inh RIMD") is fully usable; InherentPermissions = R gives read only.
//   - Reads of an EMPTY table no set names raise nothing: FindFirst, IsEmpty, Count, Get (Record and RecordRef) return the empty
//     result although ReadPermission is No (QcRunnerSets.al pins the denied read of a non-empty table).
//   - Code of the dependency with Permissions = ri / m / d on the table does not lift it: IndirectInsert / IndirectModify /
//     IndirectDelete denied (the session has no indirect permission); a table procedure called from that code: Insert denied.
//     A procedure with [InherentPermissions] 'I' inserts; the same insert without it is denied.
//   - permissionsetextension of D365 BASIC (dependency) and of D365 FULL ACCESS (this app): the table is fully usable.
//   - G/L Entry: read Yes, WritePermission No; direct insert, modify, delete denied (ClientInsertDenied, ClientModifyDenied,
//     ClientDeleteDenied). Tenant Media: read Yes, WritePermission No, insert denied.
// BC versions: 27, 28, 29

// A table of this app that this app's permissionsetextension of D365 FULL ACCESS grants.
table 81656 "LT RS Full Ext Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Value; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

permissionsetextension 81657 "LT RS Full PSX" extends "D365 FULL ACCESS"
{
    Permissions = tabledata "LT RS Full Ext Row" = RIMD;
}

codeunit 81667 "LT RS Probe"
{
    // ReadPermission, WritePermission, FindFirst, IsEmpty, and Insert + Modify + Delete of one new row, through a RecordRef.
    procedure ObserveTable(var Observer: Codeunit "Probe Observer"; Prefix: Text; TableId: Integer)
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(TableId);
        Observer.Observe(Prefix + '_r', Format(RecRef.ReadPermission()));
        Observer.Observe(Prefix + '_w', Format(RecRef.WritePermission()));
        RecRef.Close();
        asserterror ReadThenFail(TableId);
        Observer.ObserveError(Prefix + '_findfirst');
        asserterror IsEmptyThenFail(TableId);
        Observer.ObserveError(Prefix + '_isempty');
        asserterror InsertModifyDeleteThenFail(TableId);
        Observer.ObserveError(Prefix + '_imd');
    end;

    // Modify and Delete of the last existing row.
    procedure ObserveExisting(var Observer: Codeunit "Probe Observer"; Prefix: Text; TableId: Integer)
    begin
        asserterror ModifyExistingThenFail(TableId);
        Observer.ObserveError(Prefix + '_modify_existing');
        asserterror DeleteExistingThenFail(TableId);
        Observer.ObserveError(Prefix + '_delete_existing');
    end;

    // Writes through code of the corpus main app (the dependency).
    procedure ObserveDependencyCode(var Observer: Codeunit "Probe Observer")
    begin
        asserterror FrameWriterInsert();
        Observer.ObserveError('perm_prop_ri_insert');
        asserterror FrameWriterTableProc();
        Observer.ObserveError('perm_prop_ri_table_proc_insert');
        asserterror ModifierModify();
        Observer.ObserveError('perm_prop_m_modify');
        asserterror DeleterDelete();
        Observer.ObserveError('perm_prop_d_delete');
        asserterror InheritProcInsert();
        Observer.ObserveError('inherent_attr_i_insert');
        asserterror InheritProcPlainInsert();
        Observer.ObserveError('plain_proc_insert');
    end;

    // Reads of the empty dependency table "LT Y19 Row" through a Record variable (the RecordRef reads are in ObserveTable).
    procedure ObserveRecordReads(var Observer: Codeunit "Probe Observer")
    begin
        asserterror RecordFindFirst();
        Observer.ObserveError('record_findfirst');
        asserterror RecordIsEmpty();
        Observer.ObserveError('record_isempty');
        asserterror RecordCount();
        Observer.ObserveError('record_count');
        asserterror RecordGet();
        Observer.ObserveError('record_get');
    end;

    local procedure RecordFindFirst()
    var
        Row: Record "LT Y19 Row";
    begin
        Error('LT RS findfirst %1', Row.FindFirst());
    end;

    local procedure RecordIsEmpty()
    var
        Row: Record "LT Y19 Row";
    begin
        Error('LT RS isempty %1', Row.IsEmpty());
    end;

    local procedure RecordCount()
    var
        Row: Record "LT Y19 Row";
    begin
        Error('LT RS count %1', Row.Count());
    end;

    local procedure RecordGet()
    var
        Row: Record "LT Y19 Row";
    begin
        Error('LT RS get %1', Row.Get(81656));
    end;

    local procedure ReadThenFail(TableId: Integer)
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(TableId);
        if RecRef.FindFirst() then
            Error('LT RS found');
        Error('LT RS none');
    end;

    local procedure IsEmptyThenFail(TableId: Integer)
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(TableId);
        Error('LT RS isempty %1', RecRef.IsEmpty());
    end;

    local procedure InsertModifyDeleteThenFail(TableId: Integer)
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(TableId);
        RecRef.Init();
        RecRef.Insert();
        RecRef.Modify();
        RecRef.Delete();
        Error('LT RS inserted modified deleted');
    end;

    local procedure ModifyExistingThenFail(TableId: Integer)
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(TableId);
        if not RecRef.FindLast() then
            Error('LT RS no row');
        RecRef.Modify();
        Error('LT RS modified');
    end;

    local procedure DeleteExistingThenFail(TableId: Integer)
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(TableId);
        if not RecRef.FindLast() then
            Error('LT RS no row');
        RecRef.Delete();
        Error('LT RS deleted');
    end;

    local procedure FrameWriterInsert()
    var
        Writer: Codeunit "LT Y19 Frame Writer";
    begin
        Writer.InsertDirect(81656);
        Error('LT RS inserted');
    end;

    local procedure FrameWriterTableProc()
    var
        Writer: Codeunit "LT Y19 Frame Writer";
    begin
        Writer.InsertViaTableProc(81657);
        Error('LT RS inserted');
    end;

    local procedure ModifierModify()
    var
        Modifier: Codeunit "LT Y19 Modifier";
    begin
        Modifier.ModifyRow(81656, 1);
        Error('LT RS modified');
    end;

    local procedure DeleterDelete()
    var
        Deleter: Codeunit "LT Y19 Deleter";
    begin
        Deleter.DeleteRow(81656);
        Error('LT RS deleted');
    end;

    local procedure InheritProcInsert()
    var
        Inherit: Codeunit "LT Y90 Inherit Proc";
    begin
        Inherit.InsertOwn();
        Error('LT RS inserted');
    end;

    local procedure InheritProcPlainInsert()
    var
        Inherit: Codeunit "LT Y90 Inherit Proc";
    begin
        Inherit.InsertOwnPlain();
        Error('LT RS inserted');
    end;
}

codeunit 81562 "LT RS Runner Sets"
{
    Subtype = Test;

    // Tests-TestLibraries table 135000 "Data Type Buffer": TEST TABLES names it (RIMD).
    [Test]
    [HandlerFunctions('RsMsg')]
    procedure Rs_TestTablesNamed()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RS Probe";
    begin
        Message('LT RS');
        Probe.ObserveTable(Observer, 'data_type_buffer', 135000);
        Observer.Expect('data_type_buffer_r', 'Yes');
        Observer.Expect('data_type_buffer_w', 'Yes');
        Observer.Expect('data_type_buffer_findfirst|text', 'LT RS none');
        Observer.Expect('data_type_buffer_findfirst|code', 'Dialog');
        Observer.Expect('data_type_buffer_isempty|text', 'LT RS isempty Yes');
        Observer.Expect('data_type_buffer_isempty|code', 'Dialog');
        Observer.Expect('data_type_buffer_imd|text', 'LT RS inserted modified deleted');
        Observer.Expect('data_type_buffer_imd|code', 'Dialog');
        Observer.Verify();
    end;

    // Tests-TestLibraries table 131322 "Watch Employee": no set names it.
    [Test]
    [HandlerFunctions('RsMsg')]
    procedure Rs_TestLibTableNotNamed()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RS Probe";
    begin
        Message('LT RS');
        Probe.ObserveTable(Observer, 'watch_employee', 131322);
        Observer.Expect('watch_employee_r', 'No');
        Observer.Expect('watch_employee_w', 'No');
        Observer.Expect('watch_employee_findfirst|text', 'LT RS none');
        Observer.Expect('watch_employee_findfirst|code', 'Dialog');
        Observer.Expect('watch_employee_isempty|text', 'LT RS isempty Yes');
        Observer.Expect('watch_employee_isempty|code', 'Dialog');
        Observer.Expect('watch_employee_imd|text', 'Sorry, the current permissions prevented the action. (TableData 131322 Watch Employee Insert: AL Language Coverage Tests (Test Libraries))');
        Observer.Expect('watch_employee_imd|code', 'DB:ClientInsertDenied');
        Observer.Verify();
    end;

    // System Application Test Library: 135036 "Test Table A" ("System Application Test Tables", included by TEST TABLES, names
    // it), 134684 "Email Related Record Test" (no set names it), 132514 "Record Link Test Cross Company" (no set names it; the
    // table declares InherentPermissions = RIMD).
    [Test]
    [HandlerFunctions('RsMsg')]
    procedure Rs_SysAppTestTable()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RS Probe";
    begin
        Message('LT RS');
        Probe.ObserveTable(Observer, 'test_table_a', 135036);
        Probe.ObserveTable(Observer, 'email_related_record_test', 134684);
        Probe.ObserveTable(Observer, 'record_link_cross_company', 132514);
        Observer.Expect('test_table_a_r', 'Yes');
        Observer.Expect('test_table_a_w', 'Yes');
        Observer.Expect('test_table_a_findfirst|text', 'LT RS none');
        Observer.Expect('test_table_a_findfirst|code', 'Dialog');
        Observer.Expect('test_table_a_isempty|text', 'LT RS isempty Yes');
        Observer.Expect('test_table_a_isempty|code', 'Dialog');
        Observer.Expect('test_table_a_imd|text', 'LT RS inserted modified deleted');
        Observer.Expect('test_table_a_imd|code', 'Dialog');
        Observer.Expect('email_related_record_test_r', 'No');
        Observer.Expect('email_related_record_test_w', 'No');
        Observer.Expect('email_related_record_test_findfirst|text', 'LT RS none');
        Observer.Expect('email_related_record_test_findfirst|code', 'Dialog');
        Observer.Expect('email_related_record_test_isempty|text', 'LT RS isempty Yes');
        Observer.Expect('email_related_record_test_isempty|code', 'Dialog');
        Observer.Expect('email_related_record_test_imd|text', 'Sorry, the current permissions prevented the action. (TableData 134684 Email Related Record Test Insert: AL Language Coverage Tests (Test Libraries))');
        Observer.Expect('email_related_record_test_imd|code', 'DB:ClientInsertDenied');
        Observer.Expect('record_link_cross_company_r', 'Yes');
        Observer.Expect('record_link_cross_company_w', 'Yes');
        Observer.Expect('record_link_cross_company_findfirst|text', 'LT RS none');
        Observer.Expect('record_link_cross_company_findfirst|code', 'Dialog');
        Observer.Expect('record_link_cross_company_isempty|text', 'LT RS isempty Yes');
        Observer.Expect('record_link_cross_company_isempty|code', 'Dialog');
        Observer.Expect('record_link_cross_company_imd|text', 'LT RS inserted modified deleted');
        Observer.Expect('record_link_cross_company_imd|code', 'Dialog');
        Observer.Verify();
    end;

    // A table of the corpus main app (a dependency) that no set names: from this test, and through the main app's codeunits with a
    // Permissions property and with [InherentPermissions].
    [Test]
    [HandlerFunctions('RsMsg')]
    procedure Rs_DepExtTable_NoSet()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RS Probe";
    begin
        Message('LT RS');
        Probe.ObserveTable(Observer, 'dep_row', Database::"LT Y19 Row");
        Probe.ObserveDependencyCode(Observer);
        Observer.Expect('dep_row_r', 'No');
        Observer.Expect('dep_row_w', 'No');
        Observer.Expect('dep_row_findfirst|text', 'LT RS none');
        Observer.Expect('dep_row_findfirst|code', 'Dialog');
        Observer.Expect('dep_row_isempty|text', 'LT RS isempty Yes');
        Observer.Expect('dep_row_isempty|code', 'Dialog');
        Observer.Expect('dep_row_imd|text', 'Sorry, the current permissions prevented the action. (TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests (Test Libraries))');
        Observer.Expect('dep_row_imd|code', 'DB:ClientInsertDenied');
        Observer.Expect('perm_prop_ri_insert|text', 'Sorry, the current permissions prevented the action. (TableData 91900 LT Y19 Row IndirectInsert: AL Language Coverage Tests)');
        Observer.Expect('perm_prop_ri_insert|code', 'DB:ClientInsertDenied');
        Observer.Expect('perm_prop_ri_table_proc_insert|text', 'Sorry, the current permissions prevented the action. (TableData 91900 LT Y19 Row Insert: AL Language Coverage Tests)');
        Observer.Expect('perm_prop_ri_table_proc_insert|code', 'DB:ClientInsertDenied');
        Observer.Expect('perm_prop_m_modify|text', 'Sorry, the current permissions prevented the action. (TableData 91900 LT Y19 Row IndirectModify: AL Language Coverage Tests)');
        Observer.Expect('perm_prop_m_modify|code', 'DB:ClientModifyDenied');
        Observer.Expect('perm_prop_d_delete|text', 'Sorry, the current permissions prevented the action. (TableData 91900 LT Y19 Row IndirectDelete: AL Language Coverage Tests)');
        Observer.Expect('perm_prop_d_delete|code', 'DB:ClientDeleteDenied');
        Observer.Expect('inherent_attr_i_insert|text', 'LT RS inserted');
        Observer.Expect('inherent_attr_i_insert|code', 'Dialog');
        Observer.Expect('plain_proc_insert|text', 'Sorry, the current permissions prevented the action. (TableData 94781 LT Y90 Guard Insert: AL Language Coverage Tests)');
        Observer.Expect('plain_proc_insert|code', 'DB:ClientInsertDenied');
        Observer.Verify();
    end;

    // The same empty dependency table, read through a Record variable: FindFirst, IsEmpty, Count, Get.
    [Test]
    [HandlerFunctions('RsMsg')]
    procedure Rs_DepExtTable_NoSet_RecordReads()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RS Probe";
    begin
        Message('LT RS');
        Probe.ObserveRecordReads(Observer);
        Observer.Expect('record_findfirst|text', 'LT RS findfirst No');
        Observer.Expect('record_findfirst|code', 'Dialog');
        Observer.Expect('record_isempty|text', 'LT RS isempty Yes');
        Observer.Expect('record_isempty|code', 'Dialog');
        Observer.Expect('record_count|text', 'LT RS count 0');
        Observer.Expect('record_count|code', 'Dialog');
        Observer.Expect('record_get|text', 'LT RS get No');
        Observer.Expect('record_get|code', 'Dialog');
        Observer.Verify();
    end;

    // A dependency table granted by the dependency's permissionsetextension of D365 BASIC, and an own table granted by this app's
    // permissionsetextension of D365 FULL ACCESS.
    [Test]
    [HandlerFunctions('RsMsg')]
    procedure Rs_DepExtTable_SetExt()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RS Probe";
    begin
        Message('LT RS');
        Probe.ObserveTable(Observer, 'dep_basic_ext', Database::"LT Y19 Ext Row");
        Probe.ObserveTable(Observer, 'own_full_ext', Database::"LT RS Full Ext Row");
        Observer.Expect('dep_basic_ext_r', 'Yes');
        Observer.Expect('dep_basic_ext_w', 'Yes');
        Observer.Expect('dep_basic_ext_findfirst|text', 'LT RS none');
        Observer.Expect('dep_basic_ext_findfirst|code', 'Dialog');
        Observer.Expect('dep_basic_ext_isempty|text', 'LT RS isempty Yes');
        Observer.Expect('dep_basic_ext_isempty|code', 'Dialog');
        Observer.Expect('dep_basic_ext_imd|text', 'LT RS inserted modified deleted');
        Observer.Expect('dep_basic_ext_imd|code', 'Dialog');
        Observer.Expect('own_full_ext_r', 'Yes');
        Observer.Expect('own_full_ext_w', 'Yes');
        Observer.Expect('own_full_ext_findfirst|text', 'LT RS none');
        Observer.Expect('own_full_ext_findfirst|code', 'Dialog');
        Observer.Expect('own_full_ext_isempty|text', 'LT RS isempty Yes');
        Observer.Expect('own_full_ext_isempty|code', 'Dialog');
        Observer.Expect('own_full_ext_imd|text', 'LT RS inserted modified deleted');
        Observer.Expect('own_full_ext_imd|code', 'Dialog');
        Observer.Verify();
    end;

    // Dependency tables with InherentPermissions = RIMD and = R.
    [Test]
    [HandlerFunctions('RsMsg')]
    procedure Rs_DepExtTable_Inherent()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RS Probe";
    begin
        Message('LT RS');
        Probe.ObserveTable(Observer, 'dep_inh_rimd', Database::"LT P116 Inh RIMD");
        Probe.ObserveTable(Observer, 'dep_inh_r', Database::"LT P116 Inh R");
        Observer.Expect('dep_inh_rimd_r', 'Yes');
        Observer.Expect('dep_inh_rimd_w', 'Yes');
        Observer.Expect('dep_inh_rimd_findfirst|text', 'LT RS none');
        Observer.Expect('dep_inh_rimd_findfirst|code', 'Dialog');
        Observer.Expect('dep_inh_rimd_isempty|text', 'LT RS isempty Yes');
        Observer.Expect('dep_inh_rimd_isempty|code', 'Dialog');
        Observer.Expect('dep_inh_rimd_imd|text', 'LT RS inserted modified deleted');
        Observer.Expect('dep_inh_rimd_imd|code', 'Dialog');
        Observer.Expect('dep_inh_r_r', 'Yes');
        Observer.Expect('dep_inh_r_w', 'No');
        Observer.Expect('dep_inh_r_findfirst|text', 'LT RS none');
        Observer.Expect('dep_inh_r_findfirst|code', 'Dialog');
        Observer.Expect('dep_inh_r_isempty|text', 'LT RS isempty Yes');
        Observer.Expect('dep_inh_r_isempty|code', 'Dialog');
        Observer.Expect('dep_inh_r_imd|text', 'Sorry, the current permissions prevented the action. (TableData 70446 LT P116 Inh R Insert: AL Language Coverage Tests (Test Libraries))');
        Observer.Expect('dep_inh_r_imd|code', 'DB:ClientInsertDenied');
        Observer.Verify();
    end;

    // G/L Entry (D365 FULL ACCESS: read, indirect write): direct insert, and modify and delete of an existing entry.
    [Test]
    [HandlerFunctions('RsMsg')]
    procedure Rs_GLEntry_Direct()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RS Probe";
    begin
        Message('LT RS');
        Probe.ObserveTable(Observer, 'gl_entry', 17);
        Probe.ObserveExisting(Observer, 'gl_entry', 17);
        Observer.Expect('gl_entry_r', 'Yes');
        Observer.Expect('gl_entry_w', 'No');
        Observer.Expect('gl_entry_findfirst|text', 'LT RS found');
        Observer.Expect('gl_entry_findfirst|code', 'Dialog');
        Observer.Expect('gl_entry_isempty|text', 'LT RS isempty No');
        Observer.Expect('gl_entry_isempty|code', 'Dialog');
        Observer.Expect('gl_entry_imd|text', 'Sorry, the current permissions prevented the action. (TableData 17 G/L Entry Insert: AL Language Coverage Tests (Test Libraries))');
        Observer.Expect('gl_entry_imd|code', 'DB:ClientInsertDenied');
        Observer.Expect('gl_entry_modify_existing|text', 'Sorry, the current permissions prevented the action. (TableData 17 G/L Entry Modify: AL Language Coverage Tests (Test Libraries))');
        Observer.Expect('gl_entry_modify_existing|code', 'DB:ClientModifyDenied');
        Observer.Expect('gl_entry_delete_existing|text', 'Sorry, the current permissions prevented the action. (TableData 17 G/L Entry Delete: AL Language Coverage Tests (Test Libraries))');
        Observer.Expect('gl_entry_delete_existing|code', 'DB:ClientDeleteDenied');
        Observer.Verify();
    end;

    // System table 2000000184 Tenant Media.
    [Test]
    [HandlerFunctions('RsMsg')]
    procedure Rs_TenantMedia()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT RS Probe";
    begin
        Message('LT RS');
        Probe.ObserveTable(Observer, 'tenant_media', 2000000184);
        Observer.Expect('tenant_media_r', 'Yes');
        Observer.Expect('tenant_media_w', 'No');
        Observer.Expect('tenant_media_findfirst|text', 'LT RS found');
        Observer.Expect('tenant_media_findfirst|code', 'Dialog');
        Observer.Expect('tenant_media_isempty|text', 'LT RS isempty No');
        Observer.Expect('tenant_media_isempty|code', 'Dialog');
        Observer.Expect('tenant_media_imd|text', 'Sorry, the current permissions prevented the action. (TableData 2000000184 Tenant Media Insert: AL Language Coverage Tests (Test Libraries))');
        Observer.Expect('tenant_media_imd|code', 'DB:ClientInsertDenied');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure RsMsg(Msg: Text[1024])
    begin
    end;
}
