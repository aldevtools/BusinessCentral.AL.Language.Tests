// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-inherent-permissions
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-securityfiltering-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT Y19 Perm Helper (codeunit 91935, record/Y19PermObjects.al); Permissions Mock (codeunit 131006) from the
//   dependencies; permission set "LT PC Only B" (97347, Y19PermExtAndCompose.al), which grants Read on table "LT PC B" only; own tables 59272 to 59274, codeunit 59272
// local object: the inherent permissions of the tables and of the procedures are what the cells vary
// Probe (AL Runner issue 7854): a session has no Read permission on a table that has rows. Y19PermExtAndCompose.al (test PC_C_NoMatchReadsAndDelete) and corpus
//   pull requests 2294 and 2318 measured that IsEmpty answers true when its filter matches no row, and that FindSet, and IsEmpty with a matching row, raise
//   DB:ClientReadDenied. Their Record variables set no SecurityFiltering, their tables and procedures have no inherent permission, the rows are in the session's
//   company, and none of them reads through a RecordRef. Question: does the same hold with each of these?
// Cells, each with the same three reads, made by a local procedure of the test codeunit, with their results used:
//   CO  a Record variable with nothing set: cell B of corpus pull request 2294
//   SI  SecurityFiltering(SecurityFilter::Ignored) on the variable
//   SF  SecurityFiltering(SecurityFilter::Filtered)
//   SD  SecurityFiltering(SecurityFilter::Disallowed)
//   SV  SecurityFiltering(SecurityFilter::Validated), the value of a variable that sets none
//   TI  a table with InherentPermissions = I, a right that is not Read
//   TR  a table with InherentPermissions = R: the read is allowed
//   PI  a procedure with [InherentPermissions(PermissionObjectType::TableData, <table>, 'I')]
//   PR  the same attribute with 'R': the read is allowed. perm is read outside the procedure
//   OC  ChangeCompany to another company of the database, which holds the same two rows
//   OW  ChangeCompany(CompanyName())
//   RO  a RecordRef by Open, the filter through a FieldRef
//   RG  a RecordRef by GetTable of a filtered Record
// Reads: findset_none and isempty_none with SetRange(Id, 100), which matches no row, isempty_match with SetRange(Id, 1), which matches one.
// Shape: each read clears the assignment, stores two rows, assigns the set "LT PC Only B", and runs inside asserterror, which ends with
//   the own error 'REC DnRd ok <result>'; text and code are observed. `perm` is ReadPermission() of the table in the test codeunit under that set.
// PREDICTED, not measured yet: as in the two pull requests for every cell but TR and PR, where the inherent Read allows the three reads.
//   The weakest ones are SD (Disallowed may raise an error of its own) and OC (the error may name something else).
// Not measured: an indirect Read in the assigned sets, an entitlement, a session that a license limits; the other reads (FindLast, Find('-'), Count).
// Object ids 59272 to 59274 (tables), 59272 (codeunit).
// BC versions: 27, 28, 29 by CI
table 59272 "REC DnRd Row"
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

table 59273 "REC DnRd Inh I"
{
    DataClassification = SystemMetadata;
    InherentPermissions = I;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 59274 "REC DnRd Inh R"
{
    DataClassification = SystemMetadata;
    InherentPermissions = R;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 59272 "REC DnRd Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y19 Perm Helper";
        Mock: Codeunit "Permissions Mock";

    // A Record variable with nothing set: cell B of corpus pull request 2294.
    [Test]
    procedure DeniedRead_Control()
    begin
        RunCell('CO');
        Observer.Expect('CO_perm', 'No');
        Observer.Expect('CO_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('CO_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('CO_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('CO_isempty_none|code', 'Dialog');
        Observer.Expect('CO_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('CO_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // SecurityFiltering(SecurityFilter::Ignored) on the variable.
    [Test]
    procedure DeniedRead_SecurityFilteringIgnored()
    begin
        RunCell('SI');
        Observer.Expect('SI_perm', 'No');
        Observer.Expect('SI_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('SI_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('SI_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('SI_isempty_none|code', 'Dialog');
        Observer.Expect('SI_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('SI_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // SecurityFiltering(SecurityFilter::Filtered).
    [Test]
    procedure DeniedRead_SecurityFilteringFiltered()
    begin
        RunCell('SF');
        Observer.Expect('SF_perm', 'No');
        Observer.Expect('SF_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('SF_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('SF_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('SF_isempty_none|code', 'Dialog');
        Observer.Expect('SF_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('SF_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // SecurityFiltering(SecurityFilter::Disallowed).
    [Test]
    procedure DeniedRead_SecurityFilteringDisallowed()
    begin
        RunCell('SD');
        Observer.Expect('SD_perm', 'No');
        Observer.Expect('SD_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('SD_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('SD_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('SD_isempty_none|code', 'Dialog');
        Observer.Expect('SD_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('SD_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // SecurityFiltering(SecurityFilter::Validated), the value of a variable that sets none.
    [Test]
    procedure DeniedRead_SecurityFilteringValidated()
    begin
        RunCell('SV');
        Observer.Expect('SV_perm', 'No');
        Observer.Expect('SV_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('SV_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('SV_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('SV_isempty_none|code', 'Dialog');
        Observer.Expect('SV_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('SV_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A table with InherentPermissions = I, a right that is not Read.
    [Test]
    procedure DeniedRead_InherentInsertOfTable()
    begin
        RunCell('TI');
        Observer.Expect('TI_perm', 'No');
        Observer.Expect('TI_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59273 REC DnRd Inh I Read: AL Language Coverage Tests)');
        Observer.Expect('TI_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('TI_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('TI_isempty_none|code', 'Dialog');
        Observer.Expect('TI_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59273 REC DnRd Inh I Read: AL Language Coverage Tests)');
        Observer.Expect('TI_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A table with InherentPermissions = R: the read is allowed.
    [Test]
    procedure DeniedRead_InherentReadOfTable()
    begin
        RunCell('TR');
        Observer.Expect('TR_perm', 'Yes');
        Observer.Expect('TR_findset_none|text', 'REC DnRd ok No');
        Observer.Expect('TR_findset_none|code', 'Dialog');
        Observer.Expect('TR_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('TR_isempty_none|code', 'Dialog');
        Observer.Expect('TR_isempty_match|text', 'REC DnRd ok No');
        Observer.Expect('TR_isempty_match|code', 'Dialog');
        Observer.Verify();
    end;

    // A procedure with [InherentPermissions(PermissionObjectType::TableData, <table>, 'I')].
    [Test]
    procedure DeniedRead_InherentInsertOfProcedure()
    begin
        RunCell('PI');
        Observer.Expect('PI_perm', 'No');
        Observer.Expect('PI_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('PI_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('PI_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('PI_isempty_none|code', 'Dialog');
        Observer.Expect('PI_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('PI_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // The same attribute with 'R': the read is allowed. perm is read outside the procedure.
    [Test]
    procedure DeniedRead_InherentReadOfProcedure()
    begin
        RunCell('PR');
        Observer.Expect('PR_perm', 'No');
        Observer.Expect('PR_findset_none|text', 'REC DnRd ok No');
        Observer.Expect('PR_findset_none|code', 'Dialog');
        Observer.Expect('PR_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('PR_isempty_none|code', 'Dialog');
        Observer.Expect('PR_isempty_match|text', 'REC DnRd ok No');
        Observer.Expect('PR_isempty_match|code', 'Dialog');
        Observer.Verify();
    end;

    // ChangeCompany to another company of the database, which holds the same two rows.
    [Test]
    procedure DeniedRead_OtherCompany()
    begin
        RunCell('OC');
        Observer.Expect('OC_perm', 'No');
        Observer.Expect('OC_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('OC_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('OC_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('OC_isempty_none|code', 'Dialog');
        Observer.Expect('OC_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('OC_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // ChangeCompany(CompanyName()).
    [Test]
    procedure DeniedRead_OwnCompanyByName()
    begin
        RunCell('OW');
        Observer.Expect('OW_perm', 'No');
        Observer.Expect('OW_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('OW_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('OW_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('OW_isempty_none|code', 'Dialog');
        Observer.Expect('OW_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('OW_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A RecordRef by Open, the filter through a FieldRef.
    [Test]
    procedure DeniedRead_RecordRefOpen()
    begin
        RunCell('RO');
        Observer.Expect('RO_perm', 'No');
        Observer.Expect('RO_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('RO_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('RO_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('RO_isempty_none|code', 'Dialog');
        Observer.Expect('RO_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('RO_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A RecordRef by GetTable of a filtered Record.
    [Test]
    procedure DeniedRead_RecordRefGetTable()
    begin
        RunCell('RG');
        Observer.Expect('RG_perm', 'No');
        Observer.Expect('RG_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('RG_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('RG_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('RG_isempty_none|code', 'Dialog');
        Observer.Expect('RG_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59272 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('RG_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    local procedure RunCell(Cell: Text)
    var
        WasStarted: Boolean;
    begin
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        Prepare();
        Observer.Observe(Cell + '_perm', Format(ReadPermissionOf(Cell)));
        RunRead(Cell, 'findset_none');
        RunRead(Cell, 'isempty_none');
        RunRead(Cell, 'isempty_match');
        Helper.RestoreMock(Mock, WasStarted);
    end;

    local procedure RunRead(Cell: Text; Read: Text)
    var
        OtherName: Text;
    begin
        // The name is read while no set is assigned.
        Mock.ClearAssignments();
        if Cell = 'OC' then
            OtherName := OtherCompany();
        Prepare();
        asserterror ReadBy(Cell, Read, OtherName);
        Observer.ObserveError(Cell + '_' + Read);
        Mock.ClearAssignments();
    end;

    local procedure ReadPermissionOf(Cell: Text): Boolean
    var
        Row: Record "REC DnRd Row";
        InhI: Record "REC DnRd Inh I";
        InhR: Record "REC DnRd Inh R";
    begin
        case Cell of
            'TI':
                exit(InhI.ReadPermission());
            'TR':
                exit(InhR.ReadPermission());
        end;
        exit(Row.ReadPermission());
    end;

    // Two rows in each table, and in the other company, then the set that grants another table.
    local procedure Prepare()
    var
        Row: Record "REC DnRd Row";
        OtherRow: Record "REC DnRd Row";
        InhI: Record "REC DnRd Inh I";
        InhR: Record "REC DnRd Inh R";
        I: Integer;
    begin
        Mock.ClearAssignments();
        OtherRow.ChangeCompany(OtherCompany());
        Row.DeleteAll();
        OtherRow.DeleteAll();
        InhI.DeleteAll();
        InhR.DeleteAll();
        for I := 1 to 2 do begin
            Row.Id := I;
            Row.Insert();
            OtherRow.Id := I;
            OtherRow.Insert();
            InhI.Id := I;
            InhI.Insert();
            InhR.Id := I;
            InhR.Insert();
        end;
        Mock.Set('LT PC Only B');
    end;

    local procedure OtherCompany(): Text
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        if Company.FindFirst() then
            exit(Company.Name);
        Error('The database has no other company.');
    end;

    local procedure ReadBy(Cell: Text; Read: Text; OtherName: Text)
    var
        Row: Record "REC DnRd Row";
        InhI: Record "REC DnRd Inh I";
        InhR: Record "REC DnRd Inh R";
        RR: RecordRef;
        Method: Text;
        RowId: Integer;
    begin
        Method := Read.Split('_').Get(1);
        RowId := 100;
        if Read.EndsWith('_match') then
            RowId := 1;
        case Cell of
            'SI':
                Row.SecurityFiltering(SecurityFilter::Ignored);
            'SF':
                Row.SecurityFiltering(SecurityFilter::Filtered);
            'SD':
                Row.SecurityFiltering(SecurityFilter::Disallowed);
            'SV':
                Row.SecurityFiltering(SecurityFilter::Validated);
            'OC':
                Row.ChangeCompany(OtherName);
            'OW':
                Row.ChangeCompany(CompanyName());
        end;
        case Cell of
            'TI':
                begin
                    InhI.SetRange(Id, RowId);
                    if Method = 'findset' then
                        Error('REC DnRd ok %1', InhI.FindSet());
                    Error('REC DnRd ok %1', InhI.IsEmpty());
                end;
            'TR':
                begin
                    InhR.SetRange(Id, RowId);
                    if Method = 'findset' then
                        Error('REC DnRd ok %1', InhR.FindSet());
                    Error('REC DnRd ok %1', InhR.IsEmpty());
                end;
            'PI':
                ReadWithInherentInsert(RowId, Method);
            'PR':
                ReadWithInherentRead(RowId, Method);
            'RO':
                begin
                    RR.Open(Database::"REC DnRd Row");
                    RR.Field(1).SetRange(RowId);
                    ReadRef(RR, Method);
                end;
            'RG':
                begin
                    Row.SetRange(Id, RowId);
                    RR.GetTable(Row);
                    ReadRef(RR, Method);
                end;
            else begin
                Row.SetRange(Id, RowId);
                if Method = 'findset' then
                    Error('REC DnRd ok %1', Row.FindSet());
                Error('REC DnRd ok %1', Row.IsEmpty());
            end;
        end;
    end;

    local procedure ReadRef(var RR: RecordRef; Method: Text)
    begin
        if Method = 'findset' then
            Error('REC DnRd ok %1', RR.FindSet());
        Error('REC DnRd ok %1', RR.IsEmpty());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"REC DnRd Row", 'I')]
    local procedure ReadWithInherentInsert(RowId: Integer; Method: Text)
    var
        Row: Record "REC DnRd Row";
    begin
        Row.SetRange(Id, RowId);
        if Method = 'findset' then
            Error('REC DnRd ok %1', Row.FindSet());
        Error('REC DnRd ok %1', Row.IsEmpty());
    end;

    [InherentPermissions(PermissionObjectType::TableData, Database::"REC DnRd Row", 'R')]
    local procedure ReadWithInherentRead(RowId: Integer; Method: Text)
    var
        Row: Record "REC DnRd Row";
    begin
        Row.SetRange(Id, RowId);
        if Method = 'findset' then
            Error('REC DnRd ok %1', Row.FindSet());
        Error('REC DnRd ok %1', Row.IsEmpty());
    end;
}
