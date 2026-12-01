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
// Facts: see the Expect lines; written from the observation of BC (local BC 29.0 first, then the CI matrix).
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

codeunit 81658 "LT RS Probe"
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

codeunit 81659 "LT RS Runner Sets"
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
    end;

    [MessageHandler]
    procedure RsMsg(Msg: Text[1024])
    begin
    end;
}
