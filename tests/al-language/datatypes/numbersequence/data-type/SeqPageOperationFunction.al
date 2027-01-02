// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the helpers of datatypes/numbersequence/range/SeqRangeCommitFunction.al ("SQRC Cell", "SQRC Log"); own table and page.
// Probe (AL Runner issue 10628): what the later tests of a test codeunit read from a number sequence after an earlier test drew from it beside a page or
//   TestPage operation, under Function isolation. SeqRangeCommitFunction.al has a TestPage that the test only opens and closes, with one draw (X9 to Y11),
//   and datatypes/page/run/SeqPageRunFunction.al has Commit(), Next with Page.Run into a trapped TestPage.
// Cells: the digit is the operation, the letter says how test A draws: N = Next, R = Range(3), M = a Commit() before each Next.
//   O1 a TestPage opened to view and closed. O2 a TestPage that changes the description of a row. O5 a TestPage whose action takes a Next.
//   O8 Page.Run into a trapped TestPage. O6 a test that only opens a TestPage, after the test that draws. O7 the same, before the test that draws.
//   O3 Page.Run, closed by a PageHandler. O4 Page.RunModal, closed by a ModalPageHandler.
// Test A draws, does the operation, draws again and inserts a row (O6, O7: two draws, a row). Tests B and C each read the rows and Current, then take a Next
//   and insert a row. Z_Numbers and Z_Rows report, as in SeqRangeCommitFunction.al. In O5 the log shows no line for the Next of the action, only the gap.
//   In O2 test A also reads the description, so the cell fails when the page wrote nothing.
// Which isolation each CI leg gives these codeunits (SeqRangeCommitFunction.al and session-system/QuCommitIsolation.al explain it):
//   - O1, O2, O5 to O8 on 28.5 and 29.0: Function. On 27.5: Codeunit, hence the BC28PLUS guard on the rows.
//   - O3 and O4 have [HandlerFunctions], so every Linux leg runs them under 130450, with Codeunit isolation. Their numbers are no reading of Function
//     isolation, and their rows are not asserted.
// Expected: no draw is undone in any cell. Measured so on BC 28.4 (W1, on Linux) with RequiredTestIsolation = Function for all eight operations, O3 and O4
//   too, with the same steps in an app of its own. The CI run of this file measures BC 27.5, 28.5 and 29.0.
// The sequences and the row of the page: "SQPO Setup" makes them and commits (RequiredTestIsolation = Disabled). O3 and O4 make theirs in OnRun, because they
//   run on another route than the setup, and a Page.RunModal may not follow an insert without a Commit(). EnsureRow inserts the row again where the isolation of the setup took it back (27.5).
// Not measured: a request page; a page under another TransactionModel; a page in OnRun.
// Object ids: table and page 57194, codeunits 57175 (setup), 57195 (helper), 57176-57193 and 86241-86246 (the cells, in the order above).
// BC versions: 27.5, 28.5 and 29.0 by CI
table 57194 "SQPO Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Description; Text[50]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

page 57194 "SQPO Card"
{
    PageType = Card;
    SourceTable = "SQPO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Description; Rec.Description) { }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Draw)
            {
                trigger OnAction()
                var
                    Cell: Codeunit "SQRC Cell";
                    Log: Codeunit "SQRC Log";
                begin
                    Cell.OpenInRun(Log.Cell());
                    Cell.TakeNext();
                end;
            }
        }
    }
}

codeunit 57195 "SQPO Page Row"
{
    procedure EnsureRow()
    var
        Row: Record "SQPO Row";
    begin
        if Row.Get(1) then
            exit;
        Row."Entry No." := 1;
        Row.Insert();
    end;

    procedure Description(): Text
    var
        Row: Record "SQPO Row";
    begin
        Row.Get(1);
        exit(Row.Description);
    end;
}

codeunit 57175 "SQPO Setup"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    begin
        MakeAll();
        Commit();
    end;

    local procedure MakeAll()
    var
        Cell: Codeunit "SQRC Cell";
        PageRow: Codeunit "SQPO Page Row";
        Name: Text;
    begin
        foreach Name in CellNames() do
            Cell.Make(Name);
        PageRow.EnsureRow();
    end;

    local procedure CellNames() Names: List of [Text]
    begin
        Names.AddRange('O1NC', 'O1RC', 'O1MC');
        Names.AddRange('O2NC', 'O2RC', 'O2MC');
        Names.AddRange('O5NC', 'O5RC', 'O5MC');
        Names.AddRange('O8NC', 'O8RC', 'O8MC');
        Names.AddRange('O6NC', 'O6RC', 'O6MC');
        Names.AddRange('O7NC', 'O7RC', 'O7MC');
    end;

    [Test]
    procedure Setup_SequencesExist()
    var
        Cell: Codeunit "SQRC Cell";
        Observer: Codeunit "Probe Observer";
        Name: Text;
        Missing: Text;
    begin
        MakeAll();
        foreach Name in CellNames() do
            if not Cell.ExistsNow(Name) then
                Missing += Name + ' ';
        Observer.Observe('missing', Missing);
        Observer.Expect('missing', '');
        Observer.Verify();
    end;
}

// O1N: Next, twice, beside a TestPage opened to view and closed.
codeunit 57176 "SQPO O1 N"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A_Draw()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
    begin
        PageRow.EnsureRow();
        Cell.Open('O1NC', 'a');
        Cell.TakeNext();
        Card.OpenView();
        Card.First();
        Card.Close();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O1NC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O1NC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside a TestPage opened to view and closed.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O1NC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('O1NC'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

// O1R: Range(3), twice, beside a TestPage opened to view and closed.
codeunit 57177 "SQPO O1 R"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A_Draw()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
    begin
        PageRow.EnsureRow();
        Cell.Open('O1RC', 'a');
        Cell.TakeRange(3);
        Card.OpenView();
        Card.First();
        Card.Close();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O1RC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O1RC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside a TestPage opened to view and closed.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O1RC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('O1RC'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

// O1M: Commit(), then Next, twice, beside a TestPage opened to view and closed.
codeunit 57178 "SQPO O1 M"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A_Draw()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
    begin
        PageRow.EnsureRow();
        Cell.Open('O1MC', 'a');
        Commit();
        Cell.TakeNext();
        Card.OpenView();
        Card.First();
        Card.Close();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O1MC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O1MC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside a TestPage opened to view and closed.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O1MC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('O1MC'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

// O2N: Next, twice, beside a TestPage that changes the description of the row.
codeunit 57179 "SQPO O2 N"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A_Draw()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
    begin
        PageRow.EnsureRow();
        Cell.Open('O2NC', 'a');
        Cell.TakeNext();
        Card.OpenEdit();
        Card.First();
        Card.Description.SetValue('changed');
        Card.Close();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
        if PageRow.Description() <> 'changed' then
            Error('the page did not change the row');
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O2NC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O2NC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside a TestPage that changes the description of the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O2NC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back, the change that the page made too; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
        PageRow: Codeunit "SQPO Page Row";
    begin
        Observer.Observe('rows', Cell.RowsOf('O2NC'));
        Observer.Observe('description', PageRow.Description());
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
        Observer.Expect('description', '');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
        Observer.Expect('description', 'changed');
#endif
        Observer.Verify();
    end;
}

// O2R: Range(3), twice, beside a TestPage that changes the description of the row.
codeunit 57180 "SQPO O2 R"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A_Draw()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
    begin
        PageRow.EnsureRow();
        Cell.Open('O2RC', 'a');
        Cell.TakeRange(3);
        Card.OpenEdit();
        Card.First();
        Card.Description.SetValue('changed');
        Card.Close();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
        if PageRow.Description() <> 'changed' then
            Error('the page did not change the row');
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O2RC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O2RC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside a TestPage that changes the description of the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O2RC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back, the change that the page made too; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
        PageRow: Codeunit "SQPO Page Row";
    begin
        Observer.Observe('rows', Cell.RowsOf('O2RC'));
        Observer.Observe('description', PageRow.Description());
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
        Observer.Expect('description', '');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
        Observer.Expect('description', 'changed');
#endif
        Observer.Verify();
    end;
}

// O2M: Commit(), then Next, twice, beside a TestPage that changes the description of the row.
codeunit 57181 "SQPO O2 M"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A_Draw()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
    begin
        PageRow.EnsureRow();
        Cell.Open('O2MC', 'a');
        Commit();
        Cell.TakeNext();
        Card.OpenEdit();
        Card.First();
        Card.Description.SetValue('changed');
        Card.Close();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
        if PageRow.Description() <> 'changed' then
            Error('the page did not change the row');
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O2MC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O2MC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside a TestPage that changes the description of the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O2MC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back, the change that the page made too; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
        PageRow: Codeunit "SQPO Page Row";
    begin
        Observer.Observe('rows', Cell.RowsOf('O2MC'));
        Observer.Observe('description', PageRow.Description());
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
        Observer.Expect('description', '');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
        Observer.Expect('description', 'changed');
#endif
        Observer.Verify();
    end;
}

// O5N: Next, twice, beside a TestPage whose action takes a Next.
codeunit 57182 "SQPO O5 N"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A_Draw()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
        Log: Codeunit "SQRC Log";
    begin
        PageRow.EnsureRow();
        Cell.Open('O5NC', 'a');
        Cell.TakeNext();
        Log.StartMarks('O5NC', '');
        Card.OpenEdit();
        Card.Draw.Invoke();
        Card.Close();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O5NC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O5NC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside a TestPage whose action takes a Next.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O5NC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('O5NC'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

// O5R: Range(3), twice, beside a TestPage whose action takes a Next.
codeunit 57183 "SQPO O5 R"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A_Draw()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
        Log: Codeunit "SQRC Log";
    begin
        PageRow.EnsureRow();
        Cell.Open('O5RC', 'a');
        Cell.TakeRange(3);
        Log.StartMarks('O5RC', '');
        Card.OpenEdit();
        Card.Draw.Invoke();
        Card.Close();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O5RC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O5RC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside a TestPage whose action takes a Next.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O5RC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;range(3)=S+4;cur=S+6; | b:cur=S+6;next=S+7; | c:cur=S+7;next=S+8; | z:cur=S+8;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('O5RC'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

// O5M: Commit(), then Next, twice, beside a TestPage whose action takes a Next.
codeunit 57184 "SQPO O5 M"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A_Draw()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
        Log: Codeunit "SQRC Log";
    begin
        PageRow.EnsureRow();
        Cell.Open('O5MC', 'a');
        Commit();
        Cell.TakeNext();
        Log.StartMarks('O5MC', '');
        Card.OpenEdit();
        Card.Draw.Invoke();
        Card.Close();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O5MC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O5MC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside a TestPage whose action takes a Next.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O5MC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('O5MC'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

// O8N: Next, twice, beside Page.Run into a trapped TestPage.
codeunit 57185 "SQPO O8 N"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A_Draw()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
    begin
        PageRow.EnsureRow();
        Cell.Open('O8NC', 'a');
        Cell.TakeNext();
        Card.Trap();
        Page.Run(Page::"SQPO Card");
        Card.Close();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O8NC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O8NC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside Page.Run into a trapped TestPage.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O8NC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('O8NC'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

// O8R: Range(3), twice, beside Page.Run into a trapped TestPage.
codeunit 57186 "SQPO O8 R"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A_Draw()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
    begin
        PageRow.EnsureRow();
        Cell.Open('O8RC', 'a');
        Cell.TakeRange(3);
        Card.Trap();
        Page.Run(Page::"SQPO Card");
        Card.Close();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O8RC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O8RC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside Page.Run into a trapped TestPage.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O8RC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('O8RC'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

// O8M: Commit(), then Next, twice, beside Page.Run into a trapped TestPage.
codeunit 57187 "SQPO O8 M"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A_Draw()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
    begin
        PageRow.EnsureRow();
        Cell.Open('O8MC', 'a');
        Commit();
        Cell.TakeNext();
        Card.Trap();
        Page.Run(Page::"SQPO Card");
        Card.Close();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O8MC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O8MC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside Page.Run into a trapped TestPage.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O8MC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('O8MC'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

// O6N: Next, twice, beside a test that only opens a TestPage, after the test that draws.
codeunit 57188 "SQPO O6 N"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('O6NC', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure A2_OnlyAPage()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
    begin
        PageRow.EnsureRow();
        Card.OpenView();
        Card.First();
        Card.Close();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O6NC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O6NC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside a test that only opens a TestPage, after the test that draws.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O6NC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('O6NC'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

// O6R: Range(3), twice, beside a test that only opens a TestPage, after the test that draws.
codeunit 57189 "SQPO O6 R"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('O6RC', 'a');
        Cell.TakeRange(3);
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure A2_OnlyAPage()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
    begin
        PageRow.EnsureRow();
        Card.OpenView();
        Card.First();
        Card.Close();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O6RC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O6RC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside a test that only opens a TestPage, after the test that draws.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O6RC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('O6RC'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

// O6M: Commit(), then Next, twice, beside a test that only opens a TestPage, after the test that draws.
codeunit 57190 "SQPO O6 M"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('O6MC', 'a');
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure A2_OnlyAPage()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
    begin
        PageRow.EnsureRow();
        Card.OpenView();
        Card.First();
        Card.Close();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O6MC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O6MC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside a test that only opens a TestPage, after the test that draws.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O6MC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('O6MC'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

// O7N: Next, twice, beside a test that only opens a TestPage, before the test that draws.
codeunit 57191 "SQPO O7 N"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A0_OnlyAPage()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
    begin
        PageRow.EnsureRow();
        Card.OpenView();
        Card.First();
        Card.Close();
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('O7NC', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O7NC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O7NC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside a test that only opens a TestPage, before the test that draws.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O7NC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('O7NC'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

// O7R: Range(3), twice, beside a test that only opens a TestPage, before the test that draws.
codeunit 57192 "SQPO O7 R"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A0_OnlyAPage()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
    begin
        PageRow.EnsureRow();
        Card.OpenView();
        Card.First();
        Card.Close();
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('O7RC', 'a');
        Cell.TakeRange(3);
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O7RC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O7RC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside a test that only opens a TestPage, before the test that draws.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O7RC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('O7RC'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

// O7M: Commit(), then Next, twice, beside a test that only opens a TestPage, before the test that draws.
codeunit 57193 "SQPO O7 M"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    [Test]
    procedure A0_OnlyAPage()
    var
        PageRow: Codeunit "SQPO Page Row";
        Card: TestPage "SQPO Card";
    begin
        PageRow.EnsureRow();
        Card.OpenView();
        Card.First();
        Card.Close();
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('O7MC', 'a');
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O7MC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O7MC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside a test that only opens a TestPage, before the test that draws.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O7MC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) each test end takes its rows back; BC 27 does not apply it here.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('O7MC'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

// O3N: Next, twice, beside Page.Run, closed by a PageHandler.
codeunit 86241 "SQPO O3 N"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    trigger OnRun()
    var
        PageRow: Codeunit "SQPO Page Row";
    begin
        PageRow.EnsureRow();
        Cell.Make('O3NC');
        Commit();
    end;

    [Test]
    [HandlerFunctions('CloseCard')]
    procedure A_Draw()
    begin
        Cell.Open('O3NC', 'a');
        Cell.TakeNext();
        Page.Run(Page::"SQPO Card");
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O3NC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O3NC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside Page.Run, closed by a PageHandler, under Codeunit isolation in CI.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O3NC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [PageHandler]
    procedure CloseCard(var Card: TestPage "SQPO Card")
    begin
        Card.Close();
    end;
}

// O3R: Range(3), twice, beside Page.Run, closed by a PageHandler.
codeunit 86242 "SQPO O3 R"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    trigger OnRun()
    var
        PageRow: Codeunit "SQPO Page Row";
    begin
        PageRow.EnsureRow();
        Cell.Make('O3RC');
        Commit();
    end;

    [Test]
    [HandlerFunctions('CloseCard')]
    procedure A_Draw()
    begin
        Cell.Open('O3RC', 'a');
        Cell.TakeRange(3);
        Page.Run(Page::"SQPO Card");
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O3RC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O3RC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside Page.Run, closed by a PageHandler, under Codeunit isolation in CI.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O3RC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7;');
        Observer.Verify();
    end;

    [PageHandler]
    procedure CloseCard(var Card: TestPage "SQPO Card")
    begin
        Card.Close();
    end;
}

// O3M: Commit(), then Next, twice, beside Page.Run, closed by a PageHandler.
codeunit 86243 "SQPO O3 M"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    trigger OnRun()
    var
        PageRow: Codeunit "SQPO Page Row";
    begin
        PageRow.EnsureRow();
        Cell.Make('O3MC');
        Commit();
    end;

    [Test]
    [HandlerFunctions('CloseCard')]
    procedure A_Draw()
    begin
        Cell.Open('O3MC', 'a');
        Commit();
        Cell.TakeNext();
        Page.Run(Page::"SQPO Card");
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O3MC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O3MC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside Page.Run, closed by a PageHandler, under Codeunit isolation in CI.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O3MC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [PageHandler]
    procedure CloseCard(var Card: TestPage "SQPO Card")
    begin
        Card.Close();
    end;
}

// O4N: Next, twice, beside Page.RunModal, closed by a ModalPageHandler.
codeunit 86244 "SQPO O4 N"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    trigger OnRun()
    var
        PageRow: Codeunit "SQPO Page Row";
    begin
        PageRow.EnsureRow();
        Cell.Make('O4NC');
        Commit();
    end;

    [Test]
    [HandlerFunctions('CloseCard')]
    procedure A_Draw()
    begin
        Cell.Open('O4NC', 'a');
        Cell.TakeNext();
        Page.RunModal(Page::"SQPO Card");
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O4NC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O4NC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside Page.RunModal, closed by a ModalPageHandler, under Codeunit isolation in CI.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O4NC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure CloseCard(var Card: TestPage "SQPO Card")
    begin
        Card.OK().Invoke();
    end;
}

// O4R: Range(3), twice, beside Page.RunModal, closed by a ModalPageHandler.
codeunit 86245 "SQPO O4 R"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    trigger OnRun()
    var
        PageRow: Codeunit "SQPO Page Row";
    begin
        PageRow.EnsureRow();
        Cell.Make('O4RC');
        Commit();
    end;

    [Test]
    [HandlerFunctions('CloseCard')]
    procedure A_Draw()
    begin
        Cell.Open('O4RC', 'a');
        Cell.TakeRange(3);
        Page.RunModal(Page::"SQPO Card");
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O4RC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O4RC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside Page.RunModal, closed by a ModalPageHandler, under Codeunit isolation in CI.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O4RC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure CloseCard(var Card: TestPage "SQPO Card")
    begin
        Card.OK().Invoke();
    end;
}

// O4M: Commit(), then Next, twice, beside Page.RunModal, closed by a ModalPageHandler.
codeunit 86246 "SQPO O4 M"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    trigger OnRun()
    var
        PageRow: Codeunit "SQPO Page Row";
    begin
        PageRow.EnsureRow();
        Cell.Make('O4MC');
        Commit();
    end;

    [Test]
    [HandlerFunctions('CloseCard')]
    procedure A_Draw()
    begin
        Cell.Open('O4MC', 'a');
        Commit();
        Cell.TakeNext();
        Page.RunModal(Page::"SQPO Card");
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('O4MC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('O4MC', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: no draw of an earlier test is undone beside Page.RunModal, closed by a ModalPageHandler, under Codeunit isolation in CI.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('O4MC');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure CloseCard(var Card: TestPage "SQPO Card")
    begin
        Card.OK().Invoke();
    end;
}
