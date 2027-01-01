// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT Y19 Perm Helper (codeunit 91935, record/Y19PermObjects.al); Permissions Mock (codeunit 131006) from
//   the dependencies; permission set "LT PC Only B" (97347) and table "LT PC B" of Y19PermExtAndCompose.al; own table 59284, codeunits 59282 to 59285,
//   pages 59281 to 59285
// local object: the Permissions property of the reading object and the way to its procedure are what the cells vary
// Probe (AL Runner issue 7854): a session has no Read permission on a table that has rows, and the Permissions property of the object whose code reads
//   grants it. Corpus pull requests 2294 and 2318 measured a codeunit with r, R, rm and rimd, and a procedure of a page with rm that is not opened: a read
//   that finds no row, other than IsEmpty, and an IsEmpty that finds one raise DB:ClientReadDenied and name IndirectRead; IsEmpty without a match answers true.
//   Question: does the same hold for RM and RIMD, and for a page with other grants, opened or not, with a direct call or an action?
// Cells, all with the same procedure ReadRows:
//   CM  a codeunit with rm
//   CU  a codeunit with RM
//   CA  a codeunit with RIMD
//   LC  a page with r, not opened, the test calls its procedure
//   LO  a page with r, opened by RunModal, its handler calls the procedure
//   LA  a page with r, opened by a TestPage, an action calls the procedure
//   UC  a page with R, not opened, the test calls its procedure
//   UO  a page with R, opened by RunModal, its handler calls the procedure
//   UA  a page with R, opened by a TestPage, an action calls the procedure
//   MC  a page with rm, not opened, the test calls its procedure
//   MO  a page with rm, opened by RunModal, its handler calls the procedure
//   MA  a page with rm, opened by a TestPage, an action calls the procedure
//   NC  a page with RM, not opened, the test calls its procedure
//   NO  a page with RM, opened by RunModal, its handler calls the procedure
//   NA  a page with RM, opened by a TestPage, an action calls the procedure
//   SO  a page with rm, whose source table is the denied one, opened by RunModal, its handler calls the procedure
//   SA  a page with rm, whose source table is the denied one, opened by a TestPage, an action calls the procedure
//   The source table of the pages is "LT PC B", which the set grants, but for SO and SA. The pages are opened before the set is assigned.
// Reads: FindSet, FindLast, Find('-'), Count and IsEmpty with SetRange(Id, 100), which matches no row (findset_none to isempty_none), and IsEmpty with
//   SetRange(Id, 1), which matches one (isempty_match).
// Shape: each read clears the assignment, stores two rows, commits, assigns the set "LT PC Only B", and runs inside asserterror, which ends with
//   the own error 'REC DnRt ok <result>'; text and code are observed. `perm` is ReadPermission() of the table in the test codeunit under that set.
// LA, UA, MA, NA and SA have a test for each read.
// MEASURED in run 49827934907, the same on 27.5, 28.5 and 29.0: every cell reads as CM, but the actions. LA, UA, MA and NA raise the same text with the code
//   TestWrapped:Permission. In SA all six reads, also IsEmpty without a match, raise a text that starts with "One or more errors occurred while closing the
//   page." and names the table, with the code TestWrapped: that is a read of the page itself, not the one of the action.
// Not measured: a trigger of a page, a page opened by Page.Run, a page extension; a report, a query or an XMLport as the reading object.
// Object ids 59284 (table), 59282 to 59285 (codeunits), 59281 to 59285 (pages).
// The probe form differs on purpose: the comment above each test names its cell, and the cell's claim is the MEASURED text above and the
//   test's Expect lines. No Initialize(): Prepare(), which every read runs first (through RunCell and RunRead), clears the mock assignments,
//   deletes the rows of the table and stores the cell's rows.
// BC versions: 27, 28, 29 by CI
table 59284 "REC DnRt Row"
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

codeunit 59282 "REC DnRt CU rm"
{
    Permissions = tabledata "REC DnRt Row" = rm;

    procedure ReadRows(Read: Text)
    var
        Row: Record "REC DnRt Row";
    begin
        Row.SetRange(Id, 100);
        case Read of
            'findset_none':
                Error('REC DnRt ok %1', Row.FindSet());
            'findlast_none':
                Error('REC DnRt ok %1', Row.FindLast());
            'finddash_none':
                Error('REC DnRt ok %1', Row.Find('-'));
            'count_none':
                Error('REC DnRt ok %1', Row.Count());
            'isempty_none':
                Error('REC DnRt ok %1', Row.IsEmpty());
            'isempty_match':
                begin
                    Row.SetRange(Id, 1);
                    Error('REC DnRt ok %1', Row.IsEmpty());
                end;
        end;
    end;
}

codeunit 59283 "REC DnRt CU RM U"
{
    Permissions = tabledata "REC DnRt Row" = RM;

    procedure ReadRows(Read: Text)
    var
        Row: Record "REC DnRt Row";
    begin
        Row.SetRange(Id, 100);
        case Read of
            'findset_none':
                Error('REC DnRt ok %1', Row.FindSet());
            'findlast_none':
                Error('REC DnRt ok %1', Row.FindLast());
            'finddash_none':
                Error('REC DnRt ok %1', Row.Find('-'));
            'count_none':
                Error('REC DnRt ok %1', Row.Count());
            'isempty_none':
                Error('REC DnRt ok %1', Row.IsEmpty());
            'isempty_match':
                begin
                    Row.SetRange(Id, 1);
                    Error('REC DnRt ok %1', Row.IsEmpty());
                end;
        end;
    end;
}

codeunit 59284 "REC DnRt CU RIMD U"
{
    Permissions = tabledata "REC DnRt Row" = RIMD;

    procedure ReadRows(Read: Text)
    var
        Row: Record "REC DnRt Row";
    begin
        Row.SetRange(Id, 100);
        case Read of
            'findset_none':
                Error('REC DnRt ok %1', Row.FindSet());
            'findlast_none':
                Error('REC DnRt ok %1', Row.FindLast());
            'finddash_none':
                Error('REC DnRt ok %1', Row.Find('-'));
            'count_none':
                Error('REC DnRt ok %1', Row.Count());
            'isempty_none':
                Error('REC DnRt ok %1', Row.IsEmpty());
            'isempty_match':
                begin
                    Row.SetRange(Id, 1);
                    Error('REC DnRt ok %1', Row.IsEmpty());
                end;
        end;
    end;
}

page 59281 "REC DnRt Page r"
{
    PageType = Card;
    SourceTable = "LT PC B";
    Permissions = tabledata "REC DnRt Row" = r;

    layout
    {
        area(Content)
        {
            field(ReadName; ReadName)
            {
                ApplicationArea = All;
                Caption = 'Read';
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RunRead)
            {
                ApplicationArea = All;
                Caption = 'Run Read';

                trigger OnAction()
                begin
                    ReadRows(ReadName);
                end;
            }
        }
    }

    var
        ReadName: Text;

    procedure ReadRows(Read: Text)
    var
        Row: Record "REC DnRt Row";
    begin
        Row.SetRange(Id, 100);
        case Read of
            'findset_none':
                Error('REC DnRt ok %1', Row.FindSet());
            'findlast_none':
                Error('REC DnRt ok %1', Row.FindLast());
            'finddash_none':
                Error('REC DnRt ok %1', Row.Find('-'));
            'count_none':
                Error('REC DnRt ok %1', Row.Count());
            'isempty_none':
                Error('REC DnRt ok %1', Row.IsEmpty());
            'isempty_match':
                begin
                    Row.SetRange(Id, 1);
                    Error('REC DnRt ok %1', Row.IsEmpty());
                end;
        end;
    end;
}

page 59282 "REC DnRt Page R U"
{
    PageType = Card;
    SourceTable = "LT PC B";
    Permissions = tabledata "REC DnRt Row" = R;

    layout
    {
        area(Content)
        {
            field(ReadName; ReadName)
            {
                ApplicationArea = All;
                Caption = 'Read';
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RunRead)
            {
                ApplicationArea = All;
                Caption = 'Run Read';

                trigger OnAction()
                begin
                    ReadRows(ReadName);
                end;
            }
        }
    }

    var
        ReadName: Text;

    procedure ReadRows(Read: Text)
    var
        Row: Record "REC DnRt Row";
    begin
        Row.SetRange(Id, 100);
        case Read of
            'findset_none':
                Error('REC DnRt ok %1', Row.FindSet());
            'findlast_none':
                Error('REC DnRt ok %1', Row.FindLast());
            'finddash_none':
                Error('REC DnRt ok %1', Row.Find('-'));
            'count_none':
                Error('REC DnRt ok %1', Row.Count());
            'isempty_none':
                Error('REC DnRt ok %1', Row.IsEmpty());
            'isempty_match':
                begin
                    Row.SetRange(Id, 1);
                    Error('REC DnRt ok %1', Row.IsEmpty());
                end;
        end;
    end;
}

page 59283 "REC DnRt Page rm"
{
    PageType = Card;
    SourceTable = "LT PC B";
    Permissions = tabledata "REC DnRt Row" = rm;

    layout
    {
        area(Content)
        {
            field(ReadName; ReadName)
            {
                ApplicationArea = All;
                Caption = 'Read';
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RunRead)
            {
                ApplicationArea = All;
                Caption = 'Run Read';

                trigger OnAction()
                begin
                    ReadRows(ReadName);
                end;
            }
        }
    }

    var
        ReadName: Text;

    procedure ReadRows(Read: Text)
    var
        Row: Record "REC DnRt Row";
    begin
        Row.SetRange(Id, 100);
        case Read of
            'findset_none':
                Error('REC DnRt ok %1', Row.FindSet());
            'findlast_none':
                Error('REC DnRt ok %1', Row.FindLast());
            'finddash_none':
                Error('REC DnRt ok %1', Row.Find('-'));
            'count_none':
                Error('REC DnRt ok %1', Row.Count());
            'isempty_none':
                Error('REC DnRt ok %1', Row.IsEmpty());
            'isempty_match':
                begin
                    Row.SetRange(Id, 1);
                    Error('REC DnRt ok %1', Row.IsEmpty());
                end;
        end;
    end;
}

page 59284 "REC DnRt Page RM U"
{
    PageType = Card;
    SourceTable = "LT PC B";
    Permissions = tabledata "REC DnRt Row" = RM;

    layout
    {
        area(Content)
        {
            field(ReadName; ReadName)
            {
                ApplicationArea = All;
                Caption = 'Read';
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RunRead)
            {
                ApplicationArea = All;
                Caption = 'Run Read';

                trigger OnAction()
                begin
                    ReadRows(ReadName);
                end;
            }
        }
    }

    var
        ReadName: Text;

    procedure ReadRows(Read: Text)
    var
        Row: Record "REC DnRt Row";
    begin
        Row.SetRange(Id, 100);
        case Read of
            'findset_none':
                Error('REC DnRt ok %1', Row.FindSet());
            'findlast_none':
                Error('REC DnRt ok %1', Row.FindLast());
            'finddash_none':
                Error('REC DnRt ok %1', Row.Find('-'));
            'count_none':
                Error('REC DnRt ok %1', Row.Count());
            'isempty_none':
                Error('REC DnRt ok %1', Row.IsEmpty());
            'isempty_match':
                begin
                    Row.SetRange(Id, 1);
                    Error('REC DnRt ok %1', Row.IsEmpty());
                end;
        end;
    end;
}

page 59285 "REC DnRt Page Source"
{
    PageType = Card;
    SourceTable = "REC DnRt Row";
    Permissions = tabledata "REC DnRt Row" = rm;

    layout
    {
        area(Content)
        {
            field(ReadName; ReadName)
            {
                ApplicationArea = All;
                Caption = 'Read';
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RunRead)
            {
                ApplicationArea = All;
                Caption = 'Run Read';

                trigger OnAction()
                begin
                    ReadRows(ReadName);
                end;
            }
        }
    }

    var
        ReadName: Text;

    procedure ReadRows(Read: Text)
    var
        Row: Record "REC DnRt Row";
    begin
        Row.SetRange(Id, 100);
        case Read of
            'findset_none':
                Error('REC DnRt ok %1', Row.FindSet());
            'findlast_none':
                Error('REC DnRt ok %1', Row.FindLast());
            'finddash_none':
                Error('REC DnRt ok %1', Row.Find('-'));
            'count_none':
                Error('REC DnRt ok %1', Row.Count());
            'isempty_none':
                Error('REC DnRt ok %1', Row.IsEmpty());
            'isempty_match':
                begin
                    Row.SetRange(Id, 1);
                    Error('REC DnRt ok %1', Row.IsEmpty());
                end;
        end;
    end;
}

codeunit 59285 "REC DnRt Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y19 Perm Helper";
        Mock: Codeunit "Permissions Mock";
        CurrentRead: Text;

    // A codeunit with rm.
    [Test]
    procedure GrantedRead_Codeunit_LowerRm_Control()
    begin
        RunCell('CM');
        Observer.Expect('CM_perm', 'No');
        Observer.Expect('CM_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('CM_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('CM_findlast_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('CM_findlast_none|code', 'DB:ClientReadDenied');
        Observer.Expect('CM_finddash_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('CM_finddash_none|code', 'DB:ClientReadDenied');
        Observer.Expect('CM_count_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('CM_count_none|code', 'DB:ClientReadDenied');
        Observer.Expect('CM_isempty_none|text', 'REC DnRt ok Yes');
        Observer.Expect('CM_isempty_none|code', 'Dialog');
        Observer.Expect('CM_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('CM_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A codeunit with RM.
    [Test]
    procedure GrantedRead_Codeunit_UpperRm()
    begin
        RunCell('CU');
        Observer.Expect('CU_perm', 'No');
        Observer.Expect('CU_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('CU_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('CU_findlast_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('CU_findlast_none|code', 'DB:ClientReadDenied');
        Observer.Expect('CU_finddash_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('CU_finddash_none|code', 'DB:ClientReadDenied');
        Observer.Expect('CU_count_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('CU_count_none|code', 'DB:ClientReadDenied');
        Observer.Expect('CU_isempty_none|text', 'REC DnRt ok Yes');
        Observer.Expect('CU_isempty_none|code', 'Dialog');
        Observer.Expect('CU_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('CU_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A codeunit with RIMD.
    [Test]
    procedure GrantedRead_Codeunit_UpperRimd()
    begin
        RunCell('CA');
        Observer.Expect('CA_perm', 'No');
        Observer.Expect('CA_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('CA_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('CA_findlast_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('CA_findlast_none|code', 'DB:ClientReadDenied');
        Observer.Expect('CA_finddash_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('CA_finddash_none|code', 'DB:ClientReadDenied');
        Observer.Expect('CA_count_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('CA_count_none|code', 'DB:ClientReadDenied');
        Observer.Expect('CA_isempty_none|text', 'REC DnRt ok Yes');
        Observer.Expect('CA_isempty_none|code', 'Dialog');
        Observer.Expect('CA_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('CA_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A page with r, not opened, the test calls its procedure.
    [Test]
    procedure GrantedRead_Page_LowerR_Closed_Direct()
    begin
        RunCell('LC');
        Observer.Expect('LC_perm', 'No');
        Observer.Expect('LC_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LC_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('LC_findlast_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LC_findlast_none|code', 'DB:ClientReadDenied');
        Observer.Expect('LC_finddash_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LC_finddash_none|code', 'DB:ClientReadDenied');
        Observer.Expect('LC_count_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LC_count_none|code', 'DB:ClientReadDenied');
        Observer.Expect('LC_isempty_none|text', 'REC DnRt ok Yes');
        Observer.Expect('LC_isempty_none|code', 'Dialog');
        Observer.Expect('LC_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LC_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A page with r, opened by RunModal, its handler calls the procedure.
    [Test]
    [HandlerFunctions('HandleLowerR')]
    procedure GrantedRead_Page_LowerR_Opened_Direct()
    begin
        RunCell('LO');
        Observer.Expect('LO_perm', 'No');
        Observer.Expect('LO_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LO_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('LO_findlast_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LO_findlast_none|code', 'DB:ClientReadDenied');
        Observer.Expect('LO_finddash_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LO_finddash_none|code', 'DB:ClientReadDenied');
        Observer.Expect('LO_count_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LO_count_none|code', 'DB:ClientReadDenied');
        Observer.Expect('LO_isempty_none|text', 'REC DnRt ok Yes');
        Observer.Expect('LO_isempty_none|code', 'Dialog');
        Observer.Expect('LO_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LO_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A page with r, opened by a TestPage, an action calls the procedure.
    [Test]
    procedure GrantedRead_Page_LowerR_Opened_Action_FindSetNone()
    begin
        RunOneRead('LA', 'findset_none');
        Observer.Expect('LA_perm', 'No');
        Observer.Expect('LA_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LA_findset_none|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_LowerR_Opened_Action_FindLastNone()
    begin
        RunOneRead('LA', 'findlast_none');
        Observer.Expect('LA_perm', 'No');
        Observer.Expect('LA_findlast_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LA_findlast_none|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_LowerR_Opened_Action_FindDashNone()
    begin
        RunOneRead('LA', 'finddash_none');
        Observer.Expect('LA_perm', 'No');
        Observer.Expect('LA_finddash_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LA_finddash_none|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_LowerR_Opened_Action_CountNone()
    begin
        RunOneRead('LA', 'count_none');
        Observer.Expect('LA_perm', 'No');
        Observer.Expect('LA_count_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LA_count_none|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_LowerR_Opened_Action_IsEmptyNone()
    begin
        RunOneRead('LA', 'isempty_none');
        Observer.Expect('LA_perm', 'No');
        Observer.Expect('LA_isempty_none|text', 'REC DnRt ok Yes');
        Observer.Expect('LA_isempty_none|code', 'TestWrapped:Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_LowerR_Opened_Action_IsEmptyMatch()
    begin
        RunOneRead('LA', 'isempty_match');
        Observer.Expect('LA_perm', 'No');
        Observer.Expect('LA_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('LA_isempty_match|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    // A page with R, not opened, the test calls its procedure.
    [Test]
    procedure GrantedRead_Page_UpperR_Closed_Direct()
    begin
        RunCell('UC');
        Observer.Expect('UC_perm', 'No');
        Observer.Expect('UC_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UC_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('UC_findlast_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UC_findlast_none|code', 'DB:ClientReadDenied');
        Observer.Expect('UC_finddash_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UC_finddash_none|code', 'DB:ClientReadDenied');
        Observer.Expect('UC_count_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UC_count_none|code', 'DB:ClientReadDenied');
        Observer.Expect('UC_isempty_none|text', 'REC DnRt ok Yes');
        Observer.Expect('UC_isempty_none|code', 'Dialog');
        Observer.Expect('UC_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UC_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A page with R, opened by RunModal, its handler calls the procedure.
    [Test]
    [HandlerFunctions('HandleUpperR')]
    procedure GrantedRead_Page_UpperR_Opened_Direct()
    begin
        RunCell('UO');
        Observer.Expect('UO_perm', 'No');
        Observer.Expect('UO_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UO_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('UO_findlast_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UO_findlast_none|code', 'DB:ClientReadDenied');
        Observer.Expect('UO_finddash_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UO_finddash_none|code', 'DB:ClientReadDenied');
        Observer.Expect('UO_count_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UO_count_none|code', 'DB:ClientReadDenied');
        Observer.Expect('UO_isempty_none|text', 'REC DnRt ok Yes');
        Observer.Expect('UO_isempty_none|code', 'Dialog');
        Observer.Expect('UO_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UO_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A page with R, opened by a TestPage, an action calls the procedure.
    [Test]
    procedure GrantedRead_Page_UpperR_Opened_Action_FindSetNone()
    begin
        RunOneRead('UA', 'findset_none');
        Observer.Expect('UA_perm', 'No');
        Observer.Expect('UA_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UA_findset_none|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_UpperR_Opened_Action_FindLastNone()
    begin
        RunOneRead('UA', 'findlast_none');
        Observer.Expect('UA_perm', 'No');
        Observer.Expect('UA_findlast_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UA_findlast_none|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_UpperR_Opened_Action_FindDashNone()
    begin
        RunOneRead('UA', 'finddash_none');
        Observer.Expect('UA_perm', 'No');
        Observer.Expect('UA_finddash_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UA_finddash_none|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_UpperR_Opened_Action_CountNone()
    begin
        RunOneRead('UA', 'count_none');
        Observer.Expect('UA_perm', 'No');
        Observer.Expect('UA_count_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UA_count_none|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_UpperR_Opened_Action_IsEmptyNone()
    begin
        RunOneRead('UA', 'isempty_none');
        Observer.Expect('UA_perm', 'No');
        Observer.Expect('UA_isempty_none|text', 'REC DnRt ok Yes');
        Observer.Expect('UA_isempty_none|code', 'TestWrapped:Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_UpperR_Opened_Action_IsEmptyMatch()
    begin
        RunOneRead('UA', 'isempty_match');
        Observer.Expect('UA_perm', 'No');
        Observer.Expect('UA_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('UA_isempty_match|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    // A page with rm, not opened, the test calls its procedure.
    [Test]
    procedure GrantedRead_Page_LowerRm_Closed_Direct()
    begin
        RunCell('MC');
        Observer.Expect('MC_perm', 'No');
        Observer.Expect('MC_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('MC_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('MC_findlast_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('MC_findlast_none|code', 'DB:ClientReadDenied');
        Observer.Expect('MC_finddash_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('MC_finddash_none|code', 'DB:ClientReadDenied');
        Observer.Expect('MC_count_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('MC_count_none|code', 'DB:ClientReadDenied');
        Observer.Expect('MC_isempty_none|text', 'REC DnRt ok Yes');
        Observer.Expect('MC_isempty_none|code', 'Dialog');
        Observer.Expect('MC_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('MC_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A page with rm, opened by RunModal, its handler calls the procedure.
    [Test]
    [HandlerFunctions('HandleLowerRm')]
    procedure GrantedRead_Page_LowerRm_Opened_Direct()
    begin
        RunCell('MO');
        Observer.Expect('MO_perm', 'No');
        Observer.Expect('MO_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('MO_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('MO_findlast_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('MO_findlast_none|code', 'DB:ClientReadDenied');
        Observer.Expect('MO_finddash_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('MO_finddash_none|code', 'DB:ClientReadDenied');
        Observer.Expect('MO_count_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('MO_count_none|code', 'DB:ClientReadDenied');
        Observer.Expect('MO_isempty_none|text', 'REC DnRt ok Yes');
        Observer.Expect('MO_isempty_none|code', 'Dialog');
        Observer.Expect('MO_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('MO_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A page with rm, opened by a TestPage, an action calls the procedure.
    [Test]
    procedure GrantedRead_Page_LowerRm_Opened_Action_FindSetNone()
    begin
        RunOneRead('MA', 'findset_none');
        Observer.Expect('MA_perm', 'No');
        Observer.Expect('MA_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('MA_findset_none|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_LowerRm_Opened_Action_FindLastNone()
    begin
        RunOneRead('MA', 'findlast_none');
        Observer.Expect('MA_perm', 'No');
        Observer.Expect('MA_findlast_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('MA_findlast_none|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_LowerRm_Opened_Action_FindDashNone()
    begin
        RunOneRead('MA', 'finddash_none');
        Observer.Expect('MA_perm', 'No');
        Observer.Expect('MA_finddash_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('MA_finddash_none|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_LowerRm_Opened_Action_CountNone()
    begin
        RunOneRead('MA', 'count_none');
        Observer.Expect('MA_perm', 'No');
        Observer.Expect('MA_count_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('MA_count_none|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_LowerRm_Opened_Action_IsEmptyNone()
    begin
        RunOneRead('MA', 'isempty_none');
        Observer.Expect('MA_perm', 'No');
        Observer.Expect('MA_isempty_none|text', 'REC DnRt ok Yes');
        Observer.Expect('MA_isempty_none|code', 'TestWrapped:Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_LowerRm_Opened_Action_IsEmptyMatch()
    begin
        RunOneRead('MA', 'isempty_match');
        Observer.Expect('MA_perm', 'No');
        Observer.Expect('MA_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('MA_isempty_match|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    // A page with RM, not opened, the test calls its procedure.
    [Test]
    procedure GrantedRead_Page_UpperRm_Closed_Direct()
    begin
        RunCell('NC');
        Observer.Expect('NC_perm', 'No');
        Observer.Expect('NC_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('NC_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('NC_findlast_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('NC_findlast_none|code', 'DB:ClientReadDenied');
        Observer.Expect('NC_finddash_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('NC_finddash_none|code', 'DB:ClientReadDenied');
        Observer.Expect('NC_count_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('NC_count_none|code', 'DB:ClientReadDenied');
        Observer.Expect('NC_isempty_none|text', 'REC DnRt ok Yes');
        Observer.Expect('NC_isempty_none|code', 'Dialog');
        Observer.Expect('NC_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('NC_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A page with RM, opened by RunModal, its handler calls the procedure.
    [Test]
    [HandlerFunctions('HandleUpperRm')]
    procedure GrantedRead_Page_UpperRm_Opened_Direct()
    begin
        RunCell('NO');
        Observer.Expect('NO_perm', 'No');
        Observer.Expect('NO_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('NO_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('NO_findlast_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('NO_findlast_none|code', 'DB:ClientReadDenied');
        Observer.Expect('NO_finddash_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('NO_finddash_none|code', 'DB:ClientReadDenied');
        Observer.Expect('NO_count_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('NO_count_none|code', 'DB:ClientReadDenied');
        Observer.Expect('NO_isempty_none|text', 'REC DnRt ok Yes');
        Observer.Expect('NO_isempty_none|code', 'Dialog');
        Observer.Expect('NO_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('NO_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A page with RM, opened by a TestPage, an action calls the procedure.
    [Test]
    procedure GrantedRead_Page_UpperRm_Opened_Action_FindSetNone()
    begin
        RunOneRead('NA', 'findset_none');
        Observer.Expect('NA_perm', 'No');
        Observer.Expect('NA_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('NA_findset_none|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_UpperRm_Opened_Action_FindLastNone()
    begin
        RunOneRead('NA', 'findlast_none');
        Observer.Expect('NA_perm', 'No');
        Observer.Expect('NA_findlast_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('NA_findlast_none|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_UpperRm_Opened_Action_FindDashNone()
    begin
        RunOneRead('NA', 'finddash_none');
        Observer.Expect('NA_perm', 'No');
        Observer.Expect('NA_finddash_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('NA_finddash_none|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_UpperRm_Opened_Action_CountNone()
    begin
        RunOneRead('NA', 'count_none');
        Observer.Expect('NA_perm', 'No');
        Observer.Expect('NA_count_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('NA_count_none|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_UpperRm_Opened_Action_IsEmptyNone()
    begin
        RunOneRead('NA', 'isempty_none');
        Observer.Expect('NA_perm', 'No');
        Observer.Expect('NA_isempty_none|text', 'REC DnRt ok Yes');
        Observer.Expect('NA_isempty_none|code', 'TestWrapped:Dialog');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_UpperRm_Opened_Action_IsEmptyMatch()
    begin
        RunOneRead('NA', 'isempty_match');
        Observer.Expect('NA_perm', 'No');
        Observer.Expect('NA_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('NA_isempty_match|code', 'TestWrapped:Permission');
        Observer.Verify();
    end;

    // A page with rm, whose source table is the denied one, opened by RunModal, its handler calls the procedure.
    [Test]
    [HandlerFunctions('HandleDeniedSource')]
    procedure GrantedRead_Page_DeniedSource_Opened_Direct()
    begin
        RunCell('SO');
        Observer.Expect('SO_perm', 'No');
        Observer.Expect('SO_findset_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('SO_findset_none|code', 'DB:ClientReadDenied');
        Observer.Expect('SO_findlast_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('SO_findlast_none|code', 'DB:ClientReadDenied');
        Observer.Expect('SO_finddash_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('SO_finddash_none|code', 'DB:ClientReadDenied');
        Observer.Expect('SO_count_none|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('SO_count_none|code', 'DB:ClientReadDenied');
        Observer.Expect('SO_isempty_none|text', 'REC DnRt ok Yes');
        Observer.Expect('SO_isempty_none|code', 'Dialog');
        Observer.Expect('SO_isempty_match|text', 'Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('SO_isempty_match|code', 'DB:ClientReadDenied');
        Observer.Verify();
    end;

    // A page with rm, whose source table is the denied one, opened by a TestPage, an action calls the procedure.
    [Test]
    procedure GrantedRead_Page_DeniedSource_Opened_Action_FindSetNone()
    begin
        RunOneRead('SA', 'findset_none');
        Observer.Expect('SA_perm', 'No');
        Observer.Expect('SA_findset_none|text', 'One or more errors occurred while closing the page.\\Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('SA_findset_none|code', 'TestWrapped');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_DeniedSource_Opened_Action_FindLastNone()
    begin
        RunOneRead('SA', 'findlast_none');
        Observer.Expect('SA_perm', 'No');
        Observer.Expect('SA_findlast_none|text', 'One or more errors occurred while closing the page.\\Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('SA_findlast_none|code', 'TestWrapped');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_DeniedSource_Opened_Action_FindDashNone()
    begin
        RunOneRead('SA', 'finddash_none');
        Observer.Expect('SA_perm', 'No');
        Observer.Expect('SA_finddash_none|text', 'One or more errors occurred while closing the page.\\Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('SA_finddash_none|code', 'TestWrapped');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_DeniedSource_Opened_Action_CountNone()
    begin
        RunOneRead('SA', 'count_none');
        Observer.Expect('SA_perm', 'No');
        Observer.Expect('SA_count_none|text', 'One or more errors occurred while closing the page.\\Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('SA_count_none|code', 'TestWrapped');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_DeniedSource_Opened_Action_IsEmptyNone()
    begin
        RunOneRead('SA', 'isempty_none');
        Observer.Expect('SA_perm', 'No');
        Observer.Expect('SA_isempty_none|text', 'One or more errors occurred while closing the page.\\Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('SA_isempty_none|code', 'TestWrapped');
        Observer.Verify();
    end;

    [Test]
    procedure GrantedRead_Page_DeniedSource_Opened_Action_IsEmptyMatch()
    begin
        RunOneRead('SA', 'isempty_match');
        Observer.Expect('SA_perm', 'No');
        Observer.Expect('SA_isempty_match|text', 'One or more errors occurred while closing the page.\\Sorry, the current permissions prevented the action. (TableData 59284 REC DnRt Row IndirectRead: AL Language Coverage Tests)');
        Observer.Expect('SA_isempty_match|code', 'TestWrapped');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HandleLowerR(var P: Page "REC DnRt Page r"; var Response: Action)
    begin
        Mock.Set('LT PC Only B');
        P.ReadRows(CurrentRead);
    end;

    [ModalPageHandler]
    procedure HandleUpperR(var P: Page "REC DnRt Page R U"; var Response: Action)
    begin
        Mock.Set('LT PC Only B');
        P.ReadRows(CurrentRead);
    end;

    [ModalPageHandler]
    procedure HandleLowerRm(var P: Page "REC DnRt Page rm"; var Response: Action)
    begin
        Mock.Set('LT PC Only B');
        P.ReadRows(CurrentRead);
    end;

    [ModalPageHandler]
    procedure HandleUpperRm(var P: Page "REC DnRt Page RM U"; var Response: Action)
    begin
        Mock.Set('LT PC Only B');
        P.ReadRows(CurrentRead);
    end;

    [ModalPageHandler]
    procedure HandleDeniedSource(var P: Page "REC DnRt Page Source"; var Response: Action)
    begin
        Mock.Set('LT PC Only B');
        P.ReadRows(CurrentRead);
    end;

    local procedure RunCell(Cell: Text)
    var
        Row: Record "REC DnRt Row";
        WasStarted: Boolean;
    begin
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        Prepare();
        Mock.Set('LT PC Only B');
        Observer.Observe(Cell + '_perm', Format(Row.ReadPermission()));
        RunRead(Cell, 'findset_none');
        RunRead(Cell, 'findlast_none');
        RunRead(Cell, 'finddash_none');
        RunRead(Cell, 'count_none');
        RunRead(Cell, 'isempty_none');
        RunRead(Cell, 'isempty_match');
        Helper.RestoreMock(Mock, WasStarted);
    end;

    // One read of a cell in a test of its own, so that a difference hides no other read.
    local procedure RunOneRead(Cell: Text; Read: Text)
    var
        Row: Record "REC DnRt Row";
        WasStarted: Boolean;
    begin
        Observer.Discard();
        WasStarted := Helper.StartMock(Mock);
        Prepare();
        Mock.Set('LT PC Only B');
        Observer.Observe(Cell + '_perm', Format(Row.ReadPermission()));
        RunRead(Cell, Read);
        Helper.RestoreMock(Mock, WasStarted);
    end;

    local procedure RunRead(Cell: Text; Read: Text)
    begin
        Prepare();
        CurrentRead := Read;
        asserterror ReadBy(Cell, Read);
        Observer.ObserveError(Cell + '_' + Read);
        Mock.ClearAssignments();
    end;

    // Two rows, and no set assigned. RunModal of the O cells needs a Commit, so every cell has it.
    local procedure Prepare()
    var
        Row: Record "REC DnRt Row";
        I: Integer;
    begin
        Mock.ClearAssignments();
        Row.DeleteAll();
        for I := 1 to 2 do begin
            Row.Id := I;
            Row.Insert();
        end;
        Commit();
    end;

    // The set is assigned right before the call of ReadRows or the action, in the O cells by the handler.
    local procedure ReadBy(Cell: Text; Read: Text)
    var
        ReaderCM: Codeunit "REC DnRt CU rm";
        ReaderCU: Codeunit "REC DnRt CU RM U";
        ReaderCA: Codeunit "REC DnRt CU RIMD U";
        PageL: Page "REC DnRt Page r";
        TestL: TestPage "REC DnRt Page r";
        PageU: Page "REC DnRt Page R U";
        TestU: TestPage "REC DnRt Page R U";
        PageM: Page "REC DnRt Page rm";
        TestM: TestPage "REC DnRt Page rm";
        PageN: Page "REC DnRt Page RM U";
        TestN: TestPage "REC DnRt Page RM U";
        PageS: Page "REC DnRt Page Source";
        TestS: TestPage "REC DnRt Page Source";
    begin
        case Cell of
            'CM':
                begin
                    Mock.Set('LT PC Only B');
                    ReaderCM.ReadRows(Read);
                end;
            'CU':
                begin
                    Mock.Set('LT PC Only B');
                    ReaderCU.ReadRows(Read);
                end;
            'CA':
                begin
                    Mock.Set('LT PC Only B');
                    ReaderCA.ReadRows(Read);
                end;
            'LC':
                begin
                    Mock.Set('LT PC Only B');
                    PageL.ReadRows(Read);
                end;
            'LO':
                PageL.RunModal();
            'LA':
                begin
                    TestL.OpenView();
                    TestL.ReadName.SetValue(Read);
                    Mock.Set('LT PC Only B');
                    TestL.RunRead.Invoke();
                end;
            'UC':
                begin
                    Mock.Set('LT PC Only B');
                    PageU.ReadRows(Read);
                end;
            'UO':
                PageU.RunModal();
            'UA':
                begin
                    TestU.OpenView();
                    TestU.ReadName.SetValue(Read);
                    Mock.Set('LT PC Only B');
                    TestU.RunRead.Invoke();
                end;
            'MC':
                begin
                    Mock.Set('LT PC Only B');
                    PageM.ReadRows(Read);
                end;
            'MO':
                PageM.RunModal();
            'MA':
                begin
                    TestM.OpenView();
                    TestM.ReadName.SetValue(Read);
                    Mock.Set('LT PC Only B');
                    TestM.RunRead.Invoke();
                end;
            'NC':
                begin
                    Mock.Set('LT PC Only B');
                    PageN.ReadRows(Read);
                end;
            'NO':
                PageN.RunModal();
            'NA':
                begin
                    TestN.OpenView();
                    TestN.ReadName.SetValue(Read);
                    Mock.Set('LT PC Only B');
                    TestN.RunRead.Invoke();
                end;
            'SO':
                PageS.RunModal();
            'SA':
                begin
                    TestS.OpenView();
                    TestS.ReadName.SetValue(Read);
                    Mock.Set('LT PC Only B');
                    TestS.RunRead.Invoke();
                end;
        end;
    end;
}
