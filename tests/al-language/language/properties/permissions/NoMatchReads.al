// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT Y19 Perm Helper (91935, record/Y19PermObjects.al); Permissions Mock (131006), Analysis View (table 363) and
//   Update Analysis View (codeunit 410) from the dependencies; LT Y19 XA Row (61184, xapp-a); own
//   tables 85602 to 85605, permission sets 85606 to 85608, codeunits 85609 to 85611
// local object: the tables, the permission sets and the codeunit with a Permissions property are what the cells vary
// Probe (AL Runner issue 7854): reads whose filter matches no row of a table that has rows, when the session has no Read permission on the table.
//   Y19PermExtAndCompose.al (test PC_C_NoMatchReadsAndDelete) has one shape of this, A: an Integer key, two rows, SetRange(Id, 100), read by a
//   local procedure of the test codeunit, one assigned set. There IsEmpty returns true, and FindSet, FindLast, Find('-') and Count are denied.
//   Question: does the same hold when the number of rows, the filter, the key, the isolation, the reading object or the assigned sets differ?
// Cells. Each runs five reads: IsEmpty, FindSet, FindLast, Find('-') and Count, all with their result used.
//   B      as A, three rows
//   C      as A, SetRange(Id, 99)
//   D      as A, read by another codeunit without a Permissions property
//   E      a Code key, a filter on the key
//   F      a Code key, a filter on a Boolean field outside the key
//   G      a Code key, filters on two Boolean fields of which one matches, ReadIsolation ReadUncommitted, read by a codeunit with
//          Permissions = tabledata "LT NMR Code" = rm
//   GR, GI the parts of G: GR is E read by that codeunit, GI is F with ReadIsolation ReadUncommitted
//   TA, TF A and F, read by the test method itself
//   SA, SF A and F with two assigned sets, neither of which grants the table
//   SG     control: as SA, the second set grants Read on the table
//   K      control: as A, the filter matches a row; KF and KR: IsEmpty of F and GR with a filter that matches a row
//   Tables and code of another app (IsEmpty, FindSet and Count; U and UK only the IsEmpty of the procedure):
//   P      the Base Application table "Analysis View", a filter on its Code key that matches no row, read by the test codeunit
//   U      the same table, read by the Base Application: UpdateAll("Ledger Entries", true) of codeunit 410, whose first read is IsEmpty with Blocked = false and
//          "Update on Posting" = true under ReadUncommitted, in an object with Permissions = tabledata "Analysis View" = rm. It returns when true
//   X      a table of xapp-a, read by the test codeunit
//   PK, UK, XK: controls, the filter matches the row that the test inserted. UK shows that U reaches the IsEmpty
// Shape: each read clears the assignment, seeds, assigns, and runs inside asserterror, which ends with the own error 'LT NMR ok <result>'; text
//   and code are observed. `perm` is ReadPermission() of the table in the test codeunit under the assigned sets.
//
// MEASURED on BC 27.5, 28.5 and 29.0 before Initialize() and RestoreAnalysisViews() were added and the tests got names with their outcome,
//   identical on all three. Every value was predicted before its run. The CLAIM line of each test names its cell.
//   As in A, IsEmpty returns true and the other four are denied, in every cell from B to SF. In the codeunit with rm the denied right is IndirectRead.
//   With a matching row IsEmpty is denied too (K, KF, KR). A second set that grants Read (SG): nothing is denied, and no read finds a row.
//   P, U and X are as A, whatever app declares the table or makes the read: IsEmpty returns true, also in Microsoft's own code (U). With the
//   matching row it is denied (PK, UK, XK), and the error names the app of the code that reads.
// Demo rows of "Analysis View": each read of P, PK, U and UK starts with "Update on Posting" = false in all of them, so only the test's row decides.
//   The test itself undoes that: the first seed notes which rows had it, and RestoreAnalysisViews gives it back and deletes the test's row LTNMR1
//   before the Verify. UpdateAll runs inside the asserterror, so what it writes is rolled back with it. Nothing depends on the test isolation.
// One test per cell, on purpose: a cell is one run of five reads with the same rows and sets, and the probe asks whether the reads of one cell
//   agree. A failing read still names itself, because each reading is keyed <cell>_<read>. Initialize() empties the tables first in every test.
// Not measured: FindFirst (it is in the same test as A), Get, Find('+'), Find('='), CountApprox, CalcSums, GetBySystemId, a RecordRef, a FlowField
//   filter, marked records, rows of another company, a temporary table, inherent permissions, an entitlement, a read by code of xapp-a (it has no
//   procedure that reads a stored table with a filter).
// BC versions: 27, 28, 29 by CI
table 85602 "LT NMR Int"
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

table 85603 "LT NMR Code"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Blocked; Boolean) { }
        field(3; "On Posting"; Boolean) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 85604 "LT NMR Other"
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

table 85605 "LT NMR Third"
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

permissionset 85606 "LT NMR Other R"
{
    Assignable = true;
    Permissions = tabledata "LT NMR Other" = R;
}

permissionset 85607 "LT NMR Third R"
{
    Assignable = true;
    Permissions = tabledata "LT NMR Third" = R;
}

permissionset 85608 "LT NMR Int R"
{
    Assignable = true;
    Permissions = tabledata "LT NMR Int" = R;
}

// Cell D: reads without a Permissions property.
codeunit 85609 "LT NMR Plain Reader"
{
    procedure ReadId(RowId: Integer; Method: Text)
    var
        Row: Record "LT NMR Int";
    begin
        Row.SetRange(Id, RowId);
        ReadInt(Row, Method);
    end;

    local procedure ReadInt(var Row: Record "LT NMR Int"; Method: Text)
    begin
        case Method of
            'isempty':
                Error('LT NMR ok %1', Row.IsEmpty());
            'findset':
                Error('LT NMR ok %1', Row.FindSet());
            'findlast':
                Error('LT NMR ok %1', Row.FindLast());
            'find-':
                Error('LT NMR ok %1', Row.Find('-'));
            'count':
                Error('LT NMR ok %1', Row.Count());
        end;
    end;
}

// Cells G, GR and KR: reads with an indirect Read and Modify on the table.
codeunit 85610 "LT NMR Granted Reader"
{
    Permissions = tabledata "LT NMR Code" = rm;

    procedure ReadKey(RowCode: Code[10]; Method: Text)
    var
        Row: Record "LT NMR Code";
    begin
        Row.SetRange("Code", RowCode);
        ReadCode(Row, Method);
    end;

    procedure ReadFlags(Method: Text)
    var
        Row: Record "LT NMR Code";
    begin
        Row.ReadIsolation := IsolationLevel::ReadUncommitted;
        Row.SetRange(Blocked, false);
        Row.SetRange("On Posting", true);
        ReadCode(Row, Method);
    end;

    local procedure ReadCode(var Row: Record "LT NMR Code"; Method: Text)
    begin
        case Method of
            'isempty':
                Error('LT NMR ok %1', Row.IsEmpty());
            'findset':
                Error('LT NMR ok %1', Row.FindSet());
            'findlast':
                Error('LT NMR ok %1', Row.FindLast());
            'find-':
                Error('LT NMR ok %1', Row.Find('-'));
            'count':
                Error('LT NMR ok %1', Row.Count());
        end;
    end;
}

codeunit 85611 "LT NMR No Match Reads"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y19 Perm Helper";
        Mock: Codeunit "Permissions Mock";
        PlainReader: Codeunit "LT NMR Plain Reader";
        GrantedReader: Codeunit "LT NMR Granted Reader";
        ViewsOnPosting: List of [Code[10]];
        ViewsSaved: Boolean;

    [Test]
    procedure Record_NoMatchReads_ThreeRows_IsEmptyTrueOthersDenied()
    // CLAIM: cell B, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied (Read), Count
    //   is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunCell('B');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('B_perm', 'No');
        Observer.Expect('B_isempty|text', 'LT NMR ok Yes');
        Observer.Expect('B_isempty|code', 'Dialog');
        Observer.Expect('B_findset|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('B_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('B_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('B_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('B_find-|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('B_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('B_count|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('B_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Record_NoMatchReads_OtherFilterValue_IsEmptyTrueOthersDenied()
    // CLAIM: cell C, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied (Read), Count
    //   is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunCell('C');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('C_perm', 'No');
        Observer.Expect('C_isempty|text', 'LT NMR ok Yes');
        Observer.Expect('C_isempty|code', 'Dialog');
        Observer.Expect('C_findset|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('C_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('C_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('C_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('C_find-|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('C_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('C_count|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('C_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Record_NoMatchReads_OtherCodeunit_IsEmptyTrueOthersDenied()
    // CLAIM: cell D, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied (Read), Count
    //   is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunCell('D');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('D_perm', 'No');
        Observer.Expect('D_isempty|text', 'LT NMR ok Yes');
        Observer.Expect('D_isempty|code', 'Dialog');
        Observer.Expect('D_findset|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('D_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('D_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('D_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('D_find-|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('D_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('D_count|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('D_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Record_NoMatchReads_CodeKey_IsEmptyTrueOthersDenied()
    // CLAIM: cell E, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied (Read), Count
    //   is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunCell('E');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('E_perm', 'No');
        Observer.Expect('E_isempty|text', 'LT NMR ok Yes');
        Observer.Expect('E_isempty|code', 'Dialog');
        Observer.Expect('E_findset|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('E_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('E_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('E_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('E_find-|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('E_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('E_count|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('E_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Record_NoMatchReads_BooleanFilter_IsEmptyTrueOthersDenied()
    // CLAIM: cell F, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied (Read), Count
    //   is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunCell('F');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('F_perm', 'No');
        Observer.Expect('F_isempty|text', 'LT NMR ok Yes');
        Observer.Expect('F_isempty|code', 'Dialog');
        Observer.Expect('F_findset|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('F_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('F_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('F_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('F_find-|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('F_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('F_count|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('F_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Record_NoMatchReads_GrantedCodeunitTwoFiltersReadUncommitted_IsEmptyTrueOthersIndirectReadDenied()
    // CLAIM: cell G, ReadPermission No: IsEmpty answers true, FindSet is denied (IndirectRead), FindLast is denied (IndirectRead), Find('-') is
    //   denied (IndirectRead), Count is denied (IndirectRead).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunCell('G');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('G_perm', 'No');
        Observer.Expect('G_isempty|text', 'LT NMR ok Yes');
        Observer.Expect('G_isempty|code', 'Dialog');
        Observer.Expect('G_findset|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('G_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('G_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('G_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('G_find-|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('G_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('G_count|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('G_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Record_NoMatchReads_GrantedCodeunitKeyFilter_IsEmptyTrueOthersIndirectReadDenied()
    // CLAIM: cell GR, ReadPermission No: IsEmpty answers true, FindSet is denied (IndirectRead), FindLast is denied (IndirectRead), Find('-') is
    //   denied (IndirectRead), Count is denied (IndirectRead).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunCell('GR');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('GR_perm', 'No');
        Observer.Expect('GR_isempty|text', 'LT NMR ok Yes');
        Observer.Expect('GR_isempty|code', 'Dialog');
        Observer.Expect('GR_findset|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('GR_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('GR_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('GR_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('GR_find-|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('GR_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('GR_count|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('GR_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Record_NoMatchReads_BooleanFilterReadUncommitted_IsEmptyTrueOthersDenied()
    // CLAIM: cell GI, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied (Read), Count
    //   is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunCell('GI');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('GI_perm', 'No');
        Observer.Expect('GI_isempty|text', 'LT NMR ok Yes');
        Observer.Expect('GI_isempty|code', 'Dialog');
        Observer.Expect('GI_findset|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('GI_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('GI_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('GI_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('GI_find-|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('GI_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('GI_count|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('GI_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // The reads are statements of the test method, not of a procedure that it calls.
    [Test]
    procedure Record_NoMatchReads_InTestMethodIntegerKey_IsEmptyTrueOthersDenied()
    // CLAIM: cell TA, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied (Read), Count
    //   is denied (Read).
    var
        Row: Record "LT NMR Int";
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        Row.SetRange(Id, 100);
        Prepare('TA');
        Observer.Observe('TA_perm', Format(Row.ReadPermission()));
        asserterror Error('LT NMR ok %1', Row.IsEmpty());
        Observer.ObserveError('TA_isempty');
        Prepare('TA');
        asserterror Error('LT NMR ok %1', Row.FindSet());
        Observer.ObserveError('TA_findset');
        Prepare('TA');
        asserterror Error('LT NMR ok %1', Row.FindLast());
        Observer.ObserveError('TA_findlast');
        Prepare('TA');
        asserterror Error('LT NMR ok %1', Row.Find('-'));
        Observer.ObserveError('TA_find-');
        Prepare('TA');
        asserterror Error('LT NMR ok %1', Row.Count());
        Observer.ObserveError('TA_count');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('TA_perm', 'No');
        Observer.Expect('TA_isempty|text', 'LT NMR ok Yes');
        Observer.Expect('TA_isempty|code', 'Dialog');
        Observer.Expect('TA_findset|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('TA_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('TA_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('TA_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('TA_find-|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('TA_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('TA_count|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('TA_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // The reads are statements of the test method, not of a procedure that it calls.
    [Test]
    procedure Record_NoMatchReads_InTestMethodBooleanFilter_IsEmptyTrueOthersDenied()
    // CLAIM: cell TF, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied (Read), Count
    //   is denied (Read).
    var
        Row: Record "LT NMR Code";
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        Row.SetRange("On Posting", true);
        Prepare('TF');
        Observer.Observe('TF_perm', Format(Row.ReadPermission()));
        asserterror Error('LT NMR ok %1', Row.IsEmpty());
        Observer.ObserveError('TF_isempty');
        Prepare('TF');
        asserterror Error('LT NMR ok %1', Row.FindSet());
        Observer.ObserveError('TF_findset');
        Prepare('TF');
        asserterror Error('LT NMR ok %1', Row.FindLast());
        Observer.ObserveError('TF_findlast');
        Prepare('TF');
        asserterror Error('LT NMR ok %1', Row.Find('-'));
        Observer.ObserveError('TF_find-');
        Prepare('TF');
        asserterror Error('LT NMR ok %1', Row.Count());
        Observer.ObserveError('TF_count');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('TF_perm', 'No');
        Observer.Expect('TF_isempty|text', 'LT NMR ok Yes');
        Observer.Expect('TF_isempty|code', 'Dialog');
        Observer.Expect('TF_findset|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('TF_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('TF_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('TF_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('TF_find-|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('TF_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('TF_count|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('TF_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Record_NoMatchReads_TwoSetsIntegerKey_IsEmptyTrueOthersDenied()
    // CLAIM: cell SA, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied (Read), Count
    //   is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunCell('SA');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('SA_perm', 'No');
        Observer.Expect('SA_isempty|text', 'LT NMR ok Yes');
        Observer.Expect('SA_isempty|code', 'Dialog');
        Observer.Expect('SA_findset|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('SA_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('SA_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('SA_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('SA_find-|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('SA_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('SA_count|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('SA_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Record_NoMatchReads_TwoSetsBooleanFilter_IsEmptyTrueOthersDenied()
    // CLAIM: cell SF, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied (Read), Count
    //   is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunCell('SF');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('SF_perm', 'No');
        Observer.Expect('SF_isempty|text', 'LT NMR ok Yes');
        Observer.Expect('SF_isempty|code', 'Dialog');
        Observer.Expect('SF_findset|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('SF_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('SF_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('SF_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('SF_find-|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('SF_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('SF_count|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('SF_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Record_NoMatchReads_SecondSetGrantsRead_NothingDeniedNothingFound()
    // CLAIM: cell SG, ReadPermission Yes: IsEmpty answers true, FindSet answers false, FindLast answers false, Find('-') answers false, Count answers 0.
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunCell('SG');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('SG_perm', 'Yes');
        Observer.Expect('SG_isempty|text', 'LT NMR ok Yes');
        Observer.Expect('SG_isempty|code', 'Dialog');
        Observer.Expect('SG_findset|text', 'LT NMR ok No');
        Observer.Expect('SG_findset|code', 'Dialog');
        Observer.Expect('SG_findlast|text', 'LT NMR ok No');
        Observer.Expect('SG_findlast|code', 'Dialog');
        Observer.Expect('SG_find-|text', 'LT NMR ok No');
        Observer.Expect('SG_find-|code', 'Dialog');
        Observer.Expect('SG_count|text', 'LT NMR ok 0');
        Observer.Expect('SG_count|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Record_MatchingReads_IntegerKeyAndBooleanFilter_AllDenied()
    // CLAIM: cell K, ReadPermission No: IsEmpty is denied (Read), FindSet is denied (Read), FindLast is denied (Read), Find('-') is denied (Read),
    //   Count is denied (Read). Cell KF: IsEmpty is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunCell('K');
        RunRead('KF', 'isempty');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('K_perm', 'No');
        Observer.Expect('K_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('K_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('K_findset|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('K_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('K_findlast|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('K_findlast|code', 'DB:ClientReadDenied');
        Observer.Expect('K_find-|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('K_find-|code', 'DB:ClientReadDenied');
        Observer.Expect('K_count|text', 'Sorry, the current permissions prevented the action. (TableData 85602 LT NMR Int Read: AL Language Coverage Tests)');
        Observer.Expect('K_count|code', 'DB:ClientReadDenied');
        Observer.Expect('KF_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code Read: AL Language Coverage Tests)');
        Observer.Expect('KF_isempty|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Record_MatchingReads_GrantedCodeunitKeyFilter_IsEmptyIndirectReadDenied()
    // CLAIM: cell KR: IsEmpty is denied (IndirectRead).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunRead('KR', 'isempty');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('KR_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 85603 LT NMR Code IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('KR_isempty|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Record_NoMatchReads_BaseAppTable_IsEmptyTrueOthersDenied()
    // CLAIM: cell P, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), Count is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunOtherAppCell('P');
        Helper.RestoreMock(Mock, WasStarted);
        RestoreAnalysisViews();
        Observer.Expect('P_perm', 'No');
        Observer.Expect('P_isempty|text', 'LT NMR ok Yes');
        Observer.Expect('P_isempty|code', 'Dialog');
        Observer.Expect('P_findset|text', 'Sorry, the current permissions prevented the action. (TableData 363 Analysis View Read: AL Language Coverage Tests)');
        Observer.Expect('P_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('P_count|text', 'Sorry, the current permissions prevented the action. (TableData 363 Analysis View Read: AL Language Coverage Tests)');
        Observer.Expect('P_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Record_MatchingReads_BaseAppTable_AllDenied()
    // CLAIM: cell PK, ReadPermission No: IsEmpty is denied (Read), FindSet is denied (Read), Count is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunOtherAppCell('PK');
        Helper.RestoreMock(Mock, WasStarted);
        RestoreAnalysisViews();
        Observer.Expect('PK_perm', 'No');
        Observer.Expect('PK_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 363 Analysis View Read: AL Language Coverage Tests)');
        Observer.Expect('PK_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('PK_findset|text', 'Sorry, the current permissions prevented the action. (TableData 363 Analysis View Read: AL Language Coverage Tests)');
        Observer.Expect('PK_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('PK_count|text', 'Sorry, the current permissions prevented the action. (TableData 363 Analysis View Read: AL Language Coverage Tests)');
        Observer.Expect('PK_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Record_NoMatchReads_BaseAppCodeUpdateAll_Returns()
    // CLAIM: cell U: UpdateAll of the Base Application, with no Read permission on "Analysis View", returns after its IsEmpty finds no row.
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunRead('U', 'isempty');
        Helper.RestoreMock(Mock, WasStarted);
        RestoreAnalysisViews();
        Observer.Expect('U_isempty|text', 'LT NMR ok returned');
        Observer.Expect('U_isempty|code', 'Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure Record_MatchingReads_BaseAppCodeUpdateAll_IsEmptyIndirectReadDenied()
    // CLAIM: cell UK: IsEmpty is denied (IndirectRead).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunRead('UK', 'isempty');
        Helper.RestoreMock(Mock, WasStarted);
        RestoreAnalysisViews();
        Observer.Expect('UK_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 363 Analysis View IndirectRead: Base Application)');
        Observer.Expect('UK_isempty|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Record_NoMatchReads_XAppTable_IsEmptyTrueOthersDenied()
    // CLAIM: cell X, ReadPermission No: IsEmpty answers true, FindSet is denied (Read), Count is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunOtherAppCell('X');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('X_perm', 'No');
        Observer.Expect('X_isempty|text', 'LT NMR ok Yes');
        Observer.Expect('X_isempty|code', 'Dialog');
        Observer.Expect('X_findset|text', 'Sorry, the current permissions prevented the action. (TableData 61184 LT Y19 XA Row Read: AL Language Coverage Tests)');
        Observer.Expect('X_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('X_count|text', 'Sorry, the current permissions prevented the action. (TableData 61184 LT Y19 XA Row Read: AL Language Coverage Tests)');
        Observer.Expect('X_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure Record_MatchingReads_XAppTable_AllDenied()
    // CLAIM: cell XK, ReadPermission No: IsEmpty is denied (Read), FindSet is denied (Read), Count is denied (Read).
    var
        WasStarted: Boolean;
    begin
        Initialize();
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        RunOtherAppCell('XK');
        Helper.RestoreMock(Mock, WasStarted);
        Observer.Expect('XK_perm', 'No');
        Observer.Expect('XK_isempty|text', 'Sorry, the current permissions prevented the action. (TableData 61184 LT Y19 XA Row Read: AL Language Coverage Tests)');
        Observer.Expect('XK_isempty|code', 'DB:ClientReadDenied');
        Observer.Expect('XK_findset|text', 'Sorry, the current permissions prevented the action. (TableData 61184 LT Y19 XA Row Read: AL Language Coverage Tests)');
        Observer.Expect('XK_findset|code', 'DB:ClientReadDenied');
        Observer.Expect('XK_count|text', 'Sorry, the current permissions prevented the action. (TableData 61184 LT Y19 XA Row Read: AL Language Coverage Tests)');
        Observer.Expect('XK_count|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // The tables of the cells start empty: the two own tables, the row of xapp-a, and the row of "Analysis View" that a cell inserts. A cell
    // that stopped before its RestoreAnalysisViews is undone here.
    local procedure Initialize()
    var
        IntRow: Record "LT NMR Int";
        CodeRow: Record "LT NMR Code";
        XaRow: Record "LT Y19 XA Row";
    begin
        IntRow.DeleteAll();
        CodeRow.DeleteAll();
        XaRow.DeleteAll();
        RestoreAnalysisViews();
    end;

    // The rows of "Analysis View" that had "Update on Posting" get it back, and the cell's own row goes (cells P, PK, U and UK).
    local procedure RestoreAnalysisViews()
    var
        AnalysisView: Record "Analysis View";
        ViewCode: Code[10];
    begin
        foreach ViewCode in ViewsOnPosting do
            if AnalysisView.Get(ViewCode) then begin
                AnalysisView."Update on Posting" := true;
                AnalysisView.Modify();
            end;
        Clear(ViewsOnPosting);
        ViewsSaved := false;
        if AnalysisView.Get('LTNMR1') then
            AnalysisView.Delete();
    end;

    local procedure RunOtherAppCell(Cell: Text)
    var
        AnalysisView: Record "Analysis View";
        XaRow: Record "LT Y19 XA Row";
    begin
        Prepare(Cell);
        if Cell in ['P', 'PK'] then
            Observer.Observe(Cell + '_perm', Format(AnalysisView.ReadPermission()))
        else
            Observer.Observe(Cell + '_perm', Format(XaRow.ReadPermission()));
        RunRead(Cell, 'isempty');
        RunRead(Cell, 'findset');
        RunRead(Cell, 'count');
    end;

    local procedure RunCell(Cell: Text)
    var
        IntRow: Record "LT NMR Int";
        CodeRow: Record "LT NMR Code";
    begin
        Prepare(Cell);
        if Cell in ['E', 'F', 'G', 'GR', 'GI', 'SF'] then
            Observer.Observe(Cell + '_perm', Format(CodeRow.ReadPermission()))
        else
            Observer.Observe(Cell + '_perm', Format(IntRow.ReadPermission()));
        RunRead(Cell, 'isempty');
        RunRead(Cell, 'findset');
        RunRead(Cell, 'findlast');
        RunRead(Cell, 'find-');
        RunRead(Cell, 'count');
    end;

    local procedure RunRead(Cell: Text; Method: Text)
    begin
        Prepare(Cell);
        asserterror Op(Cell, Method);
        Observer.ObserveError(Cell + '_' + Method);
        Mock.ClearAssignments();
    end;

    // Two rows per table (three in cell B), then the assigned sets of the cell.
    local procedure Prepare(Cell: Text)
    begin
        Mock.ClearAssignments();
        Seed(Cell = 'B');
        case Cell of
            'P', 'PK', 'U', 'UK':
                SeedAnalysisView(Cell = 'UK');
            'X', 'XK':
                SeedXaRow();
        end;
        Mock.Set('LT NMR Other R');
        case Cell of
            'SA', 'SF':
                Mock.Assign('LT NMR Third R');
            'SG':
                Mock.Assign('LT NMR Int R');
        end;
    end;

    // One row of the test's own, not blocked. No other row has "Update on Posting".
    local procedure SeedAnalysisView(UpdateOnPosting: Boolean)
    var
        AnalysisView: Record "Analysis View";
    begin
        if not ViewsSaved then begin
            AnalysisView.SetRange("Update on Posting", true);
            AnalysisView.SetFilter("Code", '<>%1', 'LTNMR1');
            if AnalysisView.FindSet() then
                repeat
                    ViewsOnPosting.Add(AnalysisView."Code");
                until AnalysisView.Next() = 0;
            AnalysisView.Reset();
            ViewsSaved := true;
        end;
        AnalysisView.ModifyAll("Update on Posting", false);
        if AnalysisView.Get('LTNMR1') then
            AnalysisView.Delete();
        AnalysisView.Init();
        AnalysisView."Code" := 'LTNMR1';
        AnalysisView."Update on Posting" := UpdateOnPosting;
        AnalysisView.Insert();
    end;

    local procedure SeedXaRow()
    var
        XaRow: Record "LT Y19 XA Row";
    begin
        XaRow.DeleteAll();
        XaRow.Id := 1;
        XaRow.Insert();
    end;

    local procedure Seed(ThirdRow: Boolean)
    var
        IntRow: Record "LT NMR Int";
        CodeRow: Record "LT NMR Code";
    begin
        IntRow.DeleteAll();
        CodeRow.DeleteAll();
        InsertRows(1);
        InsertRows(2);
        if ThirdRow then
            InsertRows(3);
    end;

    local procedure InsertRows(Id: Integer)
    var
        IntRow: Record "LT NMR Int";
        CodeRow: Record "LT NMR Code";
    begin
        IntRow.Id := Id;
        IntRow.Insert();
        CodeRow."Code" := CopyStr('R' + Format(Id), 1, MaxStrLen(CodeRow."Code"));
        CodeRow.Insert();
    end;

    local procedure Op(Cell: Text; Method: Text)
    var
        IntRow: Record "LT NMR Int";
        CodeRow: Record "LT NMR Code";
    begin
        case Cell of
            'B', 'SA', 'SG':
                begin
                    IntRow.SetRange(Id, 100);
                    ReadInt(IntRow, Method);
                end;
            'C':
                begin
                    IntRow.SetRange(Id, 99);
                    ReadInt(IntRow, Method);
                end;
            'K':
                begin
                    IntRow.SetRange(Id, 1);
                    ReadInt(IntRow, Method);
                end;
            'D':
                PlainReader.ReadId(100, Method);
            'E':
                begin
                    CodeRow.SetRange("Code", 'NONE');
                    ReadCode(CodeRow, Method);
                end;
            'F', 'SF':
                begin
                    CodeRow.SetRange("On Posting", true);
                    ReadCode(CodeRow, Method);
                end;
            'GI':
                begin
                    CodeRow.ReadIsolation := IsolationLevel::ReadUncommitted;
                    CodeRow.SetRange("On Posting", true);
                    ReadCode(CodeRow, Method);
                end;
            'KF':
                begin
                    CodeRow.SetRange("On Posting", false);
                    ReadCode(CodeRow, Method);
                end;
            'G':
                GrantedReader.ReadFlags(Method);
            'GR':
                GrantedReader.ReadKey('NONE', Method);
            'KR':
                GrantedReader.ReadKey('R1', Method);
            'P':
                ReadAnalysisView('LTNMR9', Method);
            'PK':
                ReadAnalysisView('LTNMR1', Method);
            'U', 'UK':
                RunUpdateAll();
            'X':
                ReadXaRow(100, Method);
            'XK':
                ReadXaRow(1, Method);
        end;
    end;

    local procedure ReadAnalysisView(ViewCode: Code[10]; Method: Text)
    var
        AnalysisView: Record "Analysis View";
    begin
        AnalysisView.SetRange("Code", ViewCode);
        case Method of
            'isempty':
                Error('LT NMR ok %1', AnalysisView.IsEmpty());
            'findset':
                Error('LT NMR ok %1', AnalysisView.FindSet());
            'count':
                Error('LT NMR ok %1', AnalysisView.Count());
        end;
    end;

    // As posting calls it (DirectlyFromPosting = true). Without a match it returns right after the IsEmpty.
    local procedure RunUpdateAll()
    var
        UpdateAnalysisView: Codeunit "Update Analysis View";
        Which: Option "Ledger Entries","Budget Entries",Both;
    begin
        UpdateAnalysisView.UpdateAll(Which::"Ledger Entries", true);
        Error('LT NMR ok returned');
    end;

    local procedure ReadXaRow(RowId: Integer; Method: Text)
    var
        XaRow: Record "LT Y19 XA Row";
    begin
        XaRow.SetRange(Id, RowId);
        case Method of
            'isempty':
                Error('LT NMR ok %1', XaRow.IsEmpty());
            'findset':
                Error('LT NMR ok %1', XaRow.FindSet());
            'count':
                Error('LT NMR ok %1', XaRow.Count());
        end;
    end;

    local procedure ReadInt(var Row: Record "LT NMR Int"; Method: Text)
    begin
        case Method of
            'isempty':
                Error('LT NMR ok %1', Row.IsEmpty());
            'findset':
                Error('LT NMR ok %1', Row.FindSet());
            'findlast':
                Error('LT NMR ok %1', Row.FindLast());
            'find-':
                Error('LT NMR ok %1', Row.Find('-'));
            'count':
                Error('LT NMR ok %1', Row.Count());
        end;
    end;

    local procedure ReadCode(var Row: Record "LT NMR Code"; Method: Text)
    begin
        case Method of
            'isempty':
                Error('LT NMR ok %1', Row.IsEmpty());
            'findset':
                Error('LT NMR ok %1', Row.FindSet());
            'findlast':
                Error('LT NMR ok %1', Row.FindLast());
            'find-':
                Error('LT NMR ok %1', Row.Find('-'));
            'count':
                Error('LT NMR ok %1', Row.Count());
        end;
    end;
}
