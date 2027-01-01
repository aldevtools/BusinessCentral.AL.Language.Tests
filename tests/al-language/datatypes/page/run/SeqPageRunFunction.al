// BC Documentation:
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-trap-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the helpers of SeqRangeCommitFunction.al ("SQRC Cell", "SQRC Log", "SQRC Row", "SQRC Quiet Page").
// Probe (AL Runner issue 10628): what the later tests of a test codeunit read from a number sequence after an earlier test took Next twice, a
//   Commit() before each, and then ran a page with Page.Run that a trapped TestPage caught, under Function isolation.
//   SeqRangeCommitFunction.al has a TestPage that the test opens and closes (X9 to X11, Y9 to Y11), not Page.Run.
//   No PageHandler here on purpose: the Linux legs run a codeunit with [HandlerFunctions] under 130450 (TestIsolation = Codeunit), so it could
//   not be read under Function isolation (see SeqRangeCommitFunction.al and QuCommitIsolation.al).
//
// The form of a cell is that of SeqRangeCommitFunction.al: "SQPH Setup" makes the sequence and commits, test A does the steps, tests B and C
//   each read the rows, Exists and Current, then take a Next, and Z_Numbers and Z_Rows report. PH1C is company-specific.
// Measured by CI run 51012561923: no draw is undone; the numbers line is the same on BC 27.5, 28.5 and 29.0. The Function reading (rows a=1 b=0
//   c=0 z=0) is that of 28.5 and 29.0; 27.5 does not apply RequiredTestIsolation there and reads a=1 b=1 c=2 z=3, hence the BC28PLUS guard on
//   'rows', as in SeqRangeCommitFunction.al.
// BC versions: 27.5, 28.5 and 29.0 by CI
codeunit 99514 "SQPH Setup"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        Cell: Codeunit "SQRC Cell";
    begin
        Cell.Make('PH1C');
        Commit();
    end;

    [Test]
    procedure Setup_SequenceExists()
    var
        Cell: Codeunit "SQRC Cell";
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Make('PH1C');
        Observer.Observe('exists', Format(Cell.ExistsNow('PH1C'), 0, 9));
        Observer.Expect('exists', 'true');
        Observer.Verify();
    end;
}

codeunit 99515 "SQPH PH1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    // Commit(), Next, Commit(), Next, then Page.Run into a trapped TestPage.
    [Test]
    procedure A_Draw()
    var
        QuietPage: TestPage "SQRC Quiet Page";
    begin
        Cell.Open('PH1C', 'a');
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        QuietPage.Trap();
        Page.Run(Page::"SQRC Quiet Page");
        QuietPage.Close();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('PH1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('PH1C', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    // CLAIM: the numbers of the cell read a: the first draw is the seed, Next gives S+0, Next gives S+1, Current is S+1; b: Current is S+1,
    //   Next gives S+2; c: Current is S+2, Next gives S+3; z: Current is S+3, on every version: the Page.Run into the trapped TestPage undoes
    //   no draw.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('PH1C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    // CLAIM: under Function isolation (BC 28 and later) only the row of test a is left (a=1 b=0 c=0 z=0); BC 27 does not apply it and leaves
    //   a=1 b=1 c=2 z=3.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('PH1C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}
