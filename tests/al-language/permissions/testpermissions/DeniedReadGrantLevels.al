// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT Y19 Perm Helper (codeunit 91935, record/Y19PermObjects.al); Permissions Mock (codeunit 131006) from
//   the dependencies; permission set "LT PC Only B" (97347, objects/permissionset/properties/permissions/LTPCProbes.Codeunit.al), which grants
//   Read on table "LT PC B" only; own table 64634, codeunits 64637 to 64640 and 64642, page 64641
// local object: the Permissions property of the reading object and the kind of that object are what the cells vary
// Probe (AL Runner issue 7854): a session has no Read permission on a table that has rows, and the Permissions property of the object whose code reads
//   grants it. Corpus pull request 2294 measured this for a codeunit with rm: FindSet with a filter that matches no row raises DB:ClientReadDenied and names
//   IndirectRead, IsEmpty with that filter answers true, and IsEmpty with a matching row raises as FindSet does.
//   Question: does the same hold for another grant (r, R, rimd), and for a procedure of a page?
// Cells, one per reading object, each with the same three reads and their results used:
//   RM    a codeunit with Permissions = tabledata "REC GrLv Row" = rm      control: cells GR and KR of corpus pull request 2294
//   LR    a codeunit with r
//   UR    a codeunit with R
//   RIMD  a codeunit with rimd
//   PG    a procedure of a page with rm. The page is not opened
// Reads: findset_none and isempty_none with a filter on the key that matches no row, isempty_match with one that matches a row.
// Shape: each read clears the assignment, stores two rows, assigns the set "LT PC Only B", and runs inside asserterror, which ends with
//   the own error 'REC GrLv ok <result>'; text and code are observed. `perm` is ReadPermission() of the table in the test codeunit under that set.
//
// MEASURED in run 49740726353 (head 2be6653b) on BC 27.5, 28.5 and 29.0, identical on all three; every value was predicted before the run. In all five
//   cells perm is No, FindSet without a match and IsEmpty with one raise DB:ClientReadDenied and name IndirectRead, and IsEmpty without a match answers
//   true. Neither the letters of the grant nor the kind of the object matters here.
// Not measured: a grant without Read; RIMD in upper case; a report, a query or an XMLport as the reading object; a trigger of a page; a page that is open;
//   the other reads (FindLast, Find('-') and Count are measured for rm in a codeunit only).
// Object ids 64634 (table), 64637 to 64640 and 64642 (codeunits), 64641 (page).
// BC versions: 27, 28, 29 by CI
table 64634 "REC GrLv Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

codeunit 64637 "REC GrLv RM"
{
    Permissions = tabledata "REC GrLv Row" = rm;

    procedure ReadRows(RowCode: Code[10]; Method: Text)
    var
        Row: Record "REC GrLv Row";
    begin
        Row.SetRange("Code", RowCode);
        case Method of
            'findset':
                Error('REC GrLv ok %1', Row.FindSet());
            'isempty':
                Error('REC GrLv ok %1', Row.IsEmpty());
        end;
    end;
}

codeunit 64638 "REC GrLv LR"
{
    Permissions = tabledata "REC GrLv Row" = r;

    procedure ReadRows(RowCode: Code[10]; Method: Text)
    var
        Row: Record "REC GrLv Row";
    begin
        Row.SetRange("Code", RowCode);
        case Method of
            'findset':
                Error('REC GrLv ok %1', Row.FindSet());
            'isempty':
                Error('REC GrLv ok %1', Row.IsEmpty());
        end;
    end;
}

codeunit 64639 "REC GrLv UR"
{
    Permissions = tabledata "REC GrLv Row" = R;

    procedure ReadRows(RowCode: Code[10]; Method: Text)
    var
        Row: Record "REC GrLv Row";
    begin
        Row.SetRange("Code", RowCode);
        case Method of
            'findset':
                Error('REC GrLv ok %1', Row.FindSet());
            'isempty':
                Error('REC GrLv ok %1', Row.IsEmpty());
        end;
    end;
}

codeunit 64640 "REC GrLv RIMD"
{
    Permissions = tabledata "REC GrLv Row" = rimd;

    procedure ReadRows(RowCode: Code[10]; Method: Text)
    var
        Row: Record "REC GrLv Row";
    begin
        Row.SetRange("Code", RowCode);
        case Method of
            'findset':
                Error('REC GrLv ok %1', Row.FindSet());
            'isempty':
                Error('REC GrLv ok %1', Row.IsEmpty());
        end;
    end;
}

page 64641 "REC GrLv PG"
{
    PageType = Card;
    Permissions = tabledata "REC GrLv Row" = rm;

    procedure ReadRows(RowCode: Code[10]; Method: Text)
    var
        Row: Record "REC GrLv Row";
    begin
        Row.SetRange("Code", RowCode);
        case Method of
            'findset':
                Error('REC GrLv ok %1', Row.FindSet());
            'isempty':
                Error('REC GrLv ok %1', Row.IsEmpty());
        end;
    end;
}

codeunit 64642 "REC GrLv Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y19 Perm Helper";
        Mock: Codeunit "Permissions Mock";

    [Test]
    procedure GrantRm_Codeunit_Control()
    // CLAIM: control: code of a codeunit with Permissions rm: with no Read permission on the table, FindSet with no match and IsEmpty with a match raise DB:ClientReadDenied naming IndirectRead, and IsEmpty with no match answers true.
    begin
        RunCell('RM');
        Observer.Expect('RM_perm', 'No');
        Observer.Expect('RM_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 64634 REC GrLv Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('RM_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('RM_isempty_none|text', 'REC GrLv ok Yes');
        Observer.Expect('RM_isempty_none|code', 'Dialog');
        Observer.Expect('RM_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 64634 REC GrLv Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('RM_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure GrantLowerR_Codeunit()
    // CLAIM: code of a codeunit with Permissions r: with no Read permission on the table, FindSet with no match and IsEmpty with a match raise DB:ClientReadDenied naming IndirectRead, and IsEmpty with no match answers true, as with rm.
    begin
        RunCell('LR');
        Observer.Expect('LR_perm', 'No');
        Observer.Expect('LR_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 64634 REC GrLv Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LR_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('LR_isempty_none|text', 'REC GrLv ok Yes');
        Observer.Expect('LR_isempty_none|code', 'Dialog');
        Observer.Expect('LR_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 64634 REC GrLv Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LR_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure GrantUpperR_Codeunit()
    // CLAIM: code of a codeunit with Permissions R: with no Read permission on the table, FindSet with no match and IsEmpty with a match raise DB:ClientReadDenied naming IndirectRead, and IsEmpty with no match answers true, as with rm.
    begin
        RunCell('UR');
        Observer.Expect('UR_perm', 'No');
        Observer.Expect('UR_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 64634 REC GrLv Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UR_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('UR_isempty_none|text', 'REC GrLv ok Yes');
        Observer.Expect('UR_isempty_none|code', 'Dialog');
        Observer.Expect('UR_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 64634 REC GrLv Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UR_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure GrantRimd_Codeunit()
    // CLAIM: code of a codeunit with Permissions rimd: with no Read permission on the table, FindSet with no match and IsEmpty with a match raise DB:ClientReadDenied naming IndirectRead, and IsEmpty with no match answers true, as with rm.
    begin
        RunCell('RIMD');
        Observer.Expect('RIMD_perm', 'No');
        Observer.Expect('RIMD_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 64634 REC GrLv Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('RIMD_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('RIMD_isempty_none|text', 'REC GrLv ok Yes');
        Observer.Expect('RIMD_isempty_none|code', 'Dialog');
        Observer.Expect('RIMD_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 64634 REC GrLv Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('RIMD_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    [Test]
    procedure GrantRm_PageProcedure()
    // CLAIM: a procedure of a page with Permissions rm, the page not opened: with no Read permission on the table, FindSet with no match and IsEmpty with a match raise DB:ClientReadDenied naming IndirectRead, and IsEmpty with no match answers true, as in a codeunit.
    begin
        RunCell('PG');
        Observer.Expect('PG_perm', 'No');
        Observer.Expect('PG_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 64634 REC GrLv Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('PG_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('PG_isempty_none|text', 'REC GrLv ok Yes');
        Observer.Expect('PG_isempty_none|code', 'Dialog');
        Observer.Expect('PG_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 64634 REC GrLv Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('PG_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    local procedure RunCell(Cell: Text)
    var
        Row: Record "REC GrLv Row";
        WasStarted: Boolean;
    begin
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        Prepare();
        Observer.Observe(Cell + '_perm', Format(Row.ReadPermission()));
        RunRead(Cell, 'findset_none');
        RunRead(Cell, 'isempty_none');
        RunRead(Cell, 'isempty_match');
        Helper.RestoreMock(Mock, WasStarted);
    end;

    local procedure RunRead(Cell: Text; Read: Text)
    begin
        Prepare();
        asserterror ReadBy(Cell, Read);
        Observer.ObserveError(Cell + '_' + Read);
        Mock.ClearAssignments();
    end;

    // Two rows, then the set that grants another table.
    local procedure Prepare()
    var
        Row: Record "REC GrLv Row";
    begin
        Mock.ClearAssignments();
        Row.DeleteAll();
        Row."Code" := 'R1';
        Row.Insert();
        Row."Code" := 'R2';
        Row.Insert();
        Mock.Set('LT PC Only B');
    end;

    local procedure ReadBy(Cell: Text; Read: Text)
    var
        ReaderRM: Codeunit "REC GrLv RM";
        ReaderLR: Codeunit "REC GrLv LR";
        ReaderUR: Codeunit "REC GrLv UR";
        ReaderRIMD: Codeunit "REC GrLv RIMD";
        ReaderPG: Page "REC GrLv PG";
        Method: Text;
        RowCode: Code[10];
    begin
        Method := Read.Split('_').Get(1);
        RowCode := 'NONE';
        if Read.EndsWith('_match') then
            RowCode := 'R1';
        case Cell of
            'RM':
                ReaderRM.ReadRows(RowCode, Method);
            'LR':
                ReaderLR.ReadRows(RowCode, Method);
            'UR':
                ReaderUR.ReadRows(RowCode, Method);
            'RIMD':
                ReaderRIMD.ReadRows(RowCode, Method);
            'PG':
                ReaderPG.ReadRows(RowCode, Method);
        end;
    end;
}
