// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-inherent-permissions
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-securityfiltering-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT Y19 Perm Helper (codeunit 91935, record/Y19PermObjects.al); Permissions Mock (codeunit 131006) from the
//   dependencies; permission set "LT PC Only B" (97347, Y19PermExtAndCompose.al), which grants Read on table "LT PC B" only; own tables 59281 to 59283, codeunit 59281
// local object: the inherent permissions of the tables and of the procedures, and what a Record did before, are what the cells vary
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
//   DT  a table of a dependency app with demo rows, Customer; none is a key that no customer has, match is the first customer
//   Where the read stands and what the Record did before, each with the filter set after the set was assigned:
//   DF, DP, DW  in the test method itself, inside the asserterror: a Record never used; one positioned by FindFirst; one that inserted a third row
//   HF, HP, HW  the same three in a local procedure that the test method calls
//   FF, FP, FW  the same three in a local procedure called by another one that only passes the Record on
// Reads: findset_none and isempty_none with SetRange(Id, 100), which matches no row, isempty_match with SetRange(Id, 1), which matches one.
//   The reads of DT filter "No.". OC has four more with SetRange(Id, 1): get_match, findfirst_match, findset_match and count_match.
// Shape: each read clears the assignment, stores two rows, assigns the set "LT PC Only B", and runs inside asserterror, which ends with
//   the own error 'REC DnRd ok <result>'; text and code are observed. `perm` is ReadPermission() of the table in the test codeunit under that set.
// OC and DT have a test for each read. OC replaces the company name and the session id in the text.
// MEASURED in run 49827934907, the same on 27.5, 28.5 and 29.0: as in the two pull requests for every cell but TR and PR, where the inherent Read allows the
//   three reads, and OC, whose errors have another text, which names the company and the session, with the same code; so do its four reads with a match. The
//   error of DT names the app of this codeunit, not the app of the table.
// A license that limits a table has no cell: a test cannot give the session another license.
// Not measured: an indirect Read in the assigned sets, an entitlement; the other reads (FindLast, Find('-'), Count).
// Object ids 59281 to 59283 (tables), 59281 (codeunit).
// The probe form differs on purpose: the comment above each test names its cell, and the cell's claim is the MEASURED text above and the
//   test's Expect lines. No Initialize(): Prepare(), which every read runs first, clears the mock assignments and deletes the rows of the
//   tables in both companies before it stores the cell's rows.
// BC versions: 27, 28, 29 by CI
table 59281 "REC DnRd Row"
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

table 59282 "REC DnRd Inh I"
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

table 59283 "REC DnRd Inh R"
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

codeunit 59281 "REC DnRd Tests"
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
        Observer.Expect('CO_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('CO_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('CO_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('CO_isempty_none|code', 'Dialog');
        Observer.Expect('CO_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('CO_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // SecurityFiltering(SecurityFilter::Ignored) on the variable.
    [Test]
    procedure DeniedRead_SecurityFilteringIgnored()
    begin
        RunCell('SI');
        Observer.Expect('SI_perm', 'No');
        Observer.Expect('SI_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('SI_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('SI_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('SI_isempty_none|code', 'Dialog');
        Observer.Expect('SI_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('SI_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // SecurityFiltering(SecurityFilter::Filtered).
    [Test]
    procedure DeniedRead_SecurityFilteringFiltered()
    begin
        RunCell('SF');
        Observer.Expect('SF_perm', 'No');
        Observer.Expect('SF_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('SF_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('SF_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('SF_isempty_none|code', 'Dialog');
        Observer.Expect('SF_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('SF_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // SecurityFiltering(SecurityFilter::Disallowed).
    [Test]
    procedure DeniedRead_SecurityFilteringDisallowed()
    begin
        RunCell('SD');
        Observer.Expect('SD_perm', 'No');
        Observer.Expect('SD_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('SD_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('SD_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('SD_isempty_none|code', 'Dialog');
        Observer.Expect('SD_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('SD_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // SecurityFiltering(SecurityFilter::Validated), the value of a variable that sets none.
    [Test]
    procedure DeniedRead_SecurityFilteringValidated()
    begin
        RunCell('SV');
        Observer.Expect('SV_perm', 'No');
        Observer.Expect('SV_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('SV_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('SV_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('SV_isempty_none|code', 'Dialog');
        Observer.Expect('SV_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('SV_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A table with InherentPermissions = I, a right that is not Read.
    [Test]
    procedure DeniedRead_InherentInsertOfTable()
    begin
        RunCell('TI');
        Observer.Expect('TI_perm', 'No');
        Observer.Expect('TI_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59282 REC DnRd Inh I Read: AL Language Coverage Tests)');
        Observer.Expect('TI_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('TI_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('TI_isempty_none|code', 'Dialog');
        Observer.Expect('TI_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59282 REC DnRd Inh I Read: AL Language Coverage Tests)');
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
        Observer.Expect('PI_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('PI_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('PI_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('PI_isempty_none|code', 'Dialog');
        Observer.Expect('PI_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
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
    procedure DeniedRead_OtherCompany_FindSetNone()
    begin
        RunOneRead('OC', 'findset_none');
        Observer.Expect('OC_perm', 'No');
        Observer.Expect('OC_findset_none|text', 'You do not have the following permissions on TableData 59281 REC DnRd Row: Read for company <other company>.\\To view details about your permissions, see the Effective Permissions page. To report a problem, refer to the following server session ID: <session id>.');
        Observer.Expect('OC_findset_none|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure DeniedRead_OtherCompany_IsEmptyNone()
    begin
        RunOneRead('OC', 'isempty_none');
        Observer.Expect('OC_perm', 'No');
        Observer.Expect('OC_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('OC_isempty_none|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure DeniedRead_OtherCompany_IsEmptyMatch()
    begin
        RunOneRead('OC', 'isempty_match');
        Observer.Expect('OC_perm', 'No');
        Observer.Expect('OC_isempty_match|text', 'You do not have the following permissions on TableData 59281 REC DnRd Row: Read for company <other company>.\\To view details about your permissions, see the Effective Permissions page. To report a problem, refer to the following server session ID: <session id>.');
        Observer.Expect('OC_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure DeniedRead_OtherCompany_GetMatch()
    begin
        RunOneRead('OC', 'get_match');
        Observer.Expect('OC_perm', 'No');
        Observer.Expect('OC_get_match|text', 'You do not have the following permissions on TableData 59281 REC DnRd Row: Read for company <other company>.\\To view details about your permissions, see the Effective Permissions page. To report a problem, refer to the following server session ID: <session id>.');
        Observer.Expect('OC_get_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure DeniedRead_OtherCompany_FindFirstMatch()
    begin
        RunOneRead('OC', 'findfirst_match');
        Observer.Expect('OC_perm', 'No');
        Observer.Expect('OC_findfirst_match|text', 'You do not have the following permissions on TableData 59281 REC DnRd Row: Read for company <other company>.\\To view details about your permissions, see the Effective Permissions page. To report a problem, refer to the following server session ID: <session id>.');
        Observer.Expect('OC_findfirst_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure DeniedRead_OtherCompany_FindSetMatch()
    begin
        RunOneRead('OC', 'findset_match');
        Observer.Expect('OC_perm', 'No');
        Observer.Expect('OC_findset_match|text', 'You do not have the following permissions on TableData 59281 REC DnRd Row: Read for company <other company>.\\To view details about your permissions, see the Effective Permissions page. To report a problem, refer to the following server session ID: <session id>.');
        Observer.Expect('OC_findset_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure DeniedRead_OtherCompany_CountMatch()
    begin
        RunOneRead('OC', 'count_match');
        Observer.Expect('OC_perm', 'No');
        Observer.Expect('OC_count_match|text', 'You do not have the following permissions on TableData 59281 REC DnRd Row: Read for company <other company>.\\To view details about your permissions, see the Effective Permissions page. To report a problem, refer to the following server session ID: <session id>.');
        Observer.Expect('OC_count_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // ChangeCompany(CompanyName()).
    [Test]
    procedure DeniedRead_OwnCompanyByName()
    begin
        RunCell('OW');
        Observer.Expect('OW_perm', 'No');
        Observer.Expect('OW_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('OW_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('OW_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('OW_isempty_none|code', 'Dialog');
        Observer.Expect('OW_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('OW_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A RecordRef by Open, the filter through a FieldRef.
    [Test]
    procedure DeniedRead_RecordRefOpen()
    begin
        RunCell('RO');
        Observer.Expect('RO_perm', 'No');
        Observer.Expect('RO_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('RO_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('RO_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('RO_isempty_none|code', 'Dialog');
        Observer.Expect('RO_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('RO_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A RecordRef by GetTable of a filtered Record.
    [Test]
    procedure DeniedRead_RecordRefGetTable()
    begin
        RunCell('RG');
        Observer.Expect('RG_perm', 'No');
        Observer.Expect('RG_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('RG_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('RG_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('RG_isempty_none|code', 'Dialog');
        Observer.Expect('RG_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('RG_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A table of a dependency app with demo rows.
    [Test]
    procedure DeniedRead_DependencyTable_FindSetNone()
    begin
        RunOneRead('DT', 'findset_none');
        Observer.Expect('DT_perm', 'No');
        Observer.Expect('DT_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 18 Customer Read: AL Language Coverage Tests)');
        Observer.Expect('DT_findset_none|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure DeniedRead_DependencyTable_IsEmptyNone()
    begin
        RunOneRead('DT', 'isempty_none');
        Observer.Expect('DT_perm', 'No');
        Observer.Expect('DT_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('DT_isempty_none|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure DeniedRead_DependencyTable_IsEmptyMatch()
    begin
        RunOneRead('DT', 'isempty_match');
        Observer.Expect('DT_perm', 'No');
        Observer.Expect('DT_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 18 Customer Read: AL Language Coverage Tests)');
        Observer.Expect('DT_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // In the test method, a Record never used.
    [Test]
    procedure DeniedRead_InTestMethod_Fresh()
    var
        Row: array[3] of Record "REC DnRd Row";
        WasStarted: Boolean;
    begin
        StartCell('DF', WasStarted);
        PrepareRecord(Row[1], 'F');
        asserterror begin
            Row[1].SetRange(Id, 100);
            Error('REC DnRd ok %1', Row[1].FindSet());
        end;
        Observer.ObserveError('DF_findset_none');
        PrepareRecord(Row[2], 'F');
        asserterror begin
            Row[2].SetRange(Id, 100);
            Error('REC DnRd ok %1', Row[2].IsEmpty());
        end;
        Observer.ObserveError('DF_isempty_none');
        PrepareRecord(Row[3], 'F');
        asserterror begin
            Row[3].SetRange(Id, 1);
            Error('REC DnRd ok %1', Row[3].IsEmpty());
        end;
        Observer.ObserveError('DF_isempty_match');
        EndCell(WasStarted);
        Observer.Expect('DF_perm', 'No');
        Observer.Expect('DF_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('DF_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('DF_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('DF_isempty_none|code', 'Dialog');
        Observer.Expect('DF_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('DF_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // In the test method, a Record positioned by FindFirst before.
    [Test]
    procedure DeniedRead_InTestMethod_Positioned()
    var
        Row: array[3] of Record "REC DnRd Row";
        WasStarted: Boolean;
    begin
        StartCell('DP', WasStarted);
        PrepareRecord(Row[1], 'P');
        asserterror begin
            Row[1].SetRange(Id, 100);
            Error('REC DnRd ok %1', Row[1].FindSet());
        end;
        Observer.ObserveError('DP_findset_none');
        PrepareRecord(Row[2], 'P');
        asserterror begin
            Row[2].SetRange(Id, 100);
            Error('REC DnRd ok %1', Row[2].IsEmpty());
        end;
        Observer.ObserveError('DP_isempty_none');
        PrepareRecord(Row[3], 'P');
        asserterror begin
            Row[3].SetRange(Id, 1);
            Error('REC DnRd ok %1', Row[3].IsEmpty());
        end;
        Observer.ObserveError('DP_isempty_match');
        EndCell(WasStarted);
        Observer.Expect('DP_perm', 'No');
        Observer.Expect('DP_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('DP_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('DP_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('DP_isempty_none|code', 'Dialog');
        Observer.Expect('DP_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('DP_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // In the test method, a Record that inserted a row before.
    [Test]
    procedure DeniedRead_InTestMethod_Written()
    var
        Row: array[3] of Record "REC DnRd Row";
        WasStarted: Boolean;
    begin
        StartCell('DW', WasStarted);
        PrepareRecord(Row[1], 'W');
        asserterror begin
            Row[1].SetRange(Id, 100);
            Error('REC DnRd ok %1', Row[1].FindSet());
        end;
        Observer.ObserveError('DW_findset_none');
        PrepareRecord(Row[2], 'W');
        asserterror begin
            Row[2].SetRange(Id, 100);
            Error('REC DnRd ok %1', Row[2].IsEmpty());
        end;
        Observer.ObserveError('DW_isempty_none');
        PrepareRecord(Row[3], 'W');
        asserterror begin
            Row[3].SetRange(Id, 1);
            Error('REC DnRd ok %1', Row[3].IsEmpty());
        end;
        Observer.ObserveError('DW_isempty_match');
        EndCell(WasStarted);
        Observer.Expect('DW_perm', 'No');
        Observer.Expect('DW_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('DW_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('DW_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('DW_isempty_none|code', 'Dialog');
        Observer.Expect('DW_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('DW_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // In a local procedure, a Record never used.
    [Test]
    procedure DeniedRead_InHelper_Fresh()
    var
        Row: array[3] of Record "REC DnRd Row";
        WasStarted: Boolean;
    begin
        StartCell('HF', WasStarted);
        PrepareRecord(Row[1], 'F');
        asserterror ReadRecord(Row[1], 100, 'findset');
        Observer.ObserveError('HF_findset_none');
        PrepareRecord(Row[2], 'F');
        asserterror ReadRecord(Row[2], 100, 'isempty');
        Observer.ObserveError('HF_isempty_none');
        PrepareRecord(Row[3], 'F');
        asserterror ReadRecord(Row[3], 1, 'isempty');
        Observer.ObserveError('HF_isempty_match');
        EndCell(WasStarted);
        Observer.Expect('HF_perm', 'No');
        Observer.Expect('HF_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('HF_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('HF_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('HF_isempty_none|code', 'Dialog');
        Observer.Expect('HF_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('HF_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // In a local procedure, a Record positioned by FindFirst before.
    [Test]
    procedure DeniedRead_InHelper_Positioned()
    var
        Row: array[3] of Record "REC DnRd Row";
        WasStarted: Boolean;
    begin
        StartCell('HP', WasStarted);
        PrepareRecord(Row[1], 'P');
        asserterror ReadRecord(Row[1], 100, 'findset');
        Observer.ObserveError('HP_findset_none');
        PrepareRecord(Row[2], 'P');
        asserterror ReadRecord(Row[2], 100, 'isempty');
        Observer.ObserveError('HP_isempty_none');
        PrepareRecord(Row[3], 'P');
        asserterror ReadRecord(Row[3], 1, 'isempty');
        Observer.ObserveError('HP_isempty_match');
        EndCell(WasStarted);
        Observer.Expect('HP_perm', 'No');
        Observer.Expect('HP_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('HP_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('HP_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('HP_isempty_none|code', 'Dialog');
        Observer.Expect('HP_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('HP_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // In a local procedure, a Record that inserted a row before.
    [Test]
    procedure DeniedRead_InHelper_Written()
    var
        Row: array[3] of Record "REC DnRd Row";
        WasStarted: Boolean;
    begin
        StartCell('HW', WasStarted);
        PrepareRecord(Row[1], 'W');
        asserterror ReadRecord(Row[1], 100, 'findset');
        Observer.ObserveError('HW_findset_none');
        PrepareRecord(Row[2], 'W');
        asserterror ReadRecord(Row[2], 100, 'isempty');
        Observer.ObserveError('HW_isempty_none');
        PrepareRecord(Row[3], 'W');
        asserterror ReadRecord(Row[3], 1, 'isempty');
        Observer.ObserveError('HW_isempty_match');
        EndCell(WasStarted);
        Observer.Expect('HW_perm', 'No');
        Observer.Expect('HW_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('HW_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('HW_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('HW_isempty_none|code', 'Dialog');
        Observer.Expect('HW_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('HW_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // Through a forwarding procedure, a Record never used.
    [Test]
    procedure DeniedRead_ThroughForwarder_Fresh()
    var
        Row: array[3] of Record "REC DnRd Row";
        WasStarted: Boolean;
    begin
        StartCell('FF', WasStarted);
        PrepareRecord(Row[1], 'F');
        asserterror ForwardRecord(Row[1], 100, 'findset');
        Observer.ObserveError('FF_findset_none');
        PrepareRecord(Row[2], 'F');
        asserterror ForwardRecord(Row[2], 100, 'isempty');
        Observer.ObserveError('FF_isempty_none');
        PrepareRecord(Row[3], 'F');
        asserterror ForwardRecord(Row[3], 1, 'isempty');
        Observer.ObserveError('FF_isempty_match');
        EndCell(WasStarted);
        Observer.Expect('FF_perm', 'No');
        Observer.Expect('FF_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('FF_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('FF_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('FF_isempty_none|code', 'Dialog');
        Observer.Expect('FF_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('FF_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // Through a forwarding procedure, a Record positioned by FindFirst before.
    [Test]
    procedure DeniedRead_ThroughForwarder_Positioned()
    var
        Row: array[3] of Record "REC DnRd Row";
        WasStarted: Boolean;
    begin
        StartCell('FP', WasStarted);
        PrepareRecord(Row[1], 'P');
        asserterror ForwardRecord(Row[1], 100, 'findset');
        Observer.ObserveError('FP_findset_none');
        PrepareRecord(Row[2], 'P');
        asserterror ForwardRecord(Row[2], 100, 'isempty');
        Observer.ObserveError('FP_isempty_none');
        PrepareRecord(Row[3], 'P');
        asserterror ForwardRecord(Row[3], 1, 'isempty');
        Observer.ObserveError('FP_isempty_match');
        EndCell(WasStarted);
        Observer.Expect('FP_perm', 'No');
        Observer.Expect('FP_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('FP_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('FP_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('FP_isempty_none|code', 'Dialog');
        Observer.Expect('FP_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('FP_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // Through a forwarding procedure, a Record that inserted a row before.
    [Test]
    procedure DeniedRead_ThroughForwarder_Written()
    var
        Row: array[3] of Record "REC DnRd Row";
        WasStarted: Boolean;
    begin
        StartCell('FW', WasStarted);
        PrepareRecord(Row[1], 'W');
        asserterror ForwardRecord(Row[1], 100, 'findset');
        Observer.ObserveError('FW_findset_none');
        PrepareRecord(Row[2], 'W');
        asserterror ForwardRecord(Row[2], 100, 'isempty');
        Observer.ObserveError('FW_isempty_none');
        PrepareRecord(Row[3], 'W');
        asserterror ForwardRecord(Row[3], 1, 'isempty');
        Observer.ObserveError('FW_isempty_match');
        EndCell(WasStarted);
        Observer.Expect('FW_perm', 'No');
        Observer.Expect('FW_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('FW_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('FW_isempty_none|text', 'REC DnRd ok Yes');
        Observer.Expect('FW_isempty_none|code', 'Dialog');
        Observer.Expect('FW_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59281 REC DnRd Row Read: AL Language Coverage Tests)');
        Observer.Expect('FW_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    local procedure StartCell(Cell: Text; var WasStarted: Boolean)
    begin
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        Prepare();
        Observer.Observe(Cell + '_perm', Format(ReadPermissionOf(Cell)));
    end;

    local procedure EndCell(WasStarted: Boolean)
    begin
        Mock.ClearAssignments();
        Helper.RestoreMock(Mock, WasStarted);
    end;

    // Two rows, then what Row does before the set that grants another table is assigned: nothing (F), FindFirst (P), an Insert (W).
    local procedure PrepareRecord(var Row: Record "REC DnRd Row"; State: Text)
    begin
        Prepare();
        Mock.ClearAssignments();
        case State of
            'P':
                Row.FindFirst();
            'W':
                begin
                    Row.Id := 3;
                    Row.Insert();
                end;
        end;
        Mock.Set('LT PC Only B');
    end;

    local procedure ForwardRecord(var Row: Record "REC DnRd Row"; RowId: Integer; Method: Text)
    begin
        ReadRecord(Row, RowId, Method);
    end;

    local procedure ReadRecord(var Row: Record "REC DnRd Row"; RowId: Integer; Method: Text)
    begin
        Row.SetRange(Id, RowId);
        if Method = 'findset' then
            Error('REC DnRd ok %1', Row.FindSet());
        Error('REC DnRd ok %1', Row.IsEmpty());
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

    // One read of a cell in a test of its own, so that a difference hides no other read.
    local procedure RunOneRead(Cell: Text; Read: Text)
    var
        WasStarted: Boolean;
    begin
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        Prepare();
        Observer.Observe(Cell + '_perm', Format(ReadPermissionOf(Cell)));
        RunRead(Cell, Read);
        Helper.RestoreMock(Mock, WasStarted);
    end;

    local procedure RunRead(Cell: Text; Read: Text)
    var
        OtherName: Text;
    begin
        // The name is read while no set is assigned.
        Mock.ClearAssignments();
        case Cell of
            'OC':
                OtherName := OtherCompany();
            'DT':
                OtherName := FirstCustomer();
        end;
        Prepare();
        asserterror ReadBy(Cell, Read, OtherName);
        if Cell = 'OC' then
            ObserveOtherCompanyError(Cell + '_' + Read, OtherName)
        else
            Observer.ObserveError(Cell + '_' + Read);
        Mock.ClearAssignments();
    end;

    // The text names the company and the id of the session.
    local procedure ObserveOtherCompanyError(ReadName: Text; OtherName: Text)
    var
        Seen: Text;
    begin
        Seen := GetLastErrorText().Replace('for company ' + OtherName + '.', 'for company <other company>.');
        Seen := Seen.Replace('server session ID: ''' + Format(SessionId()) + '''.', 'server session ID: <session id>.');
        Observer.Observe(ReadName + '|text', Seen);
        Observer.Observe(ReadName + '|code', GetLastErrorCode());
        ClearLastError();
    end;

    local procedure ReadPermissionOf(Cell: Text): Boolean
    var
        Row: Record "REC DnRd Row";
        InhI: Record "REC DnRd Inh I";
        InhR: Record "REC DnRd Inh R";
        Customer: Record Customer;
    begin
        case Cell of
            'DT':
                exit(Customer.ReadPermission());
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

    local procedure FirstCustomer(): Text
    var
        Customer: Record Customer;
    begin
        Customer.FindFirst();
        exit(Customer."No.");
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
        Customer: Record Customer;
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
            'DT':
                begin
                    if RowId = 100 then
                        OtherName := 'REC DNRD NONE';
                    Customer.SetRange("No.", OtherName);
                    if Method = 'findset' then
                        Error('REC DnRd ok %1', Customer.FindSet());
                    Error('REC DnRd ok %1', Customer.IsEmpty());
                end;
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
                case Method of
                    'get':
                        Error('REC DnRd ok %1', Row.Get(RowId));
                    'findfirst':
                        Error('REC DnRd ok %1', Row.FindFirst());
                    'findset':
                        Error('REC DnRd ok %1', Row.FindSet());
                    'count':
                        Error('REC DnRd ok %1', Row.Count());
                end;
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
