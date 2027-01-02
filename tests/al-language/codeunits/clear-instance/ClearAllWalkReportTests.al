// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the "CTZ Walk ..." objects of ClearAllWalkReportObjects.al
// Probe: written against BC 28.5 (al-runner issue 11920), observed first, then asserted. BC versions: 27, 28, 29
// Facts: two globals of a Test codeunit hold the same codeunit, which has a report variable (or an array of two), an
//   Integer and no temporary record. After ClearAll() in that Test codeunit both globals read the Integer 0 and the
//   report's global 0, whether the report variable was unused, used by its own procedure, got UseRequestPage(false) or
//   was run. After Run() the report's global reads 0 already before the ClearAll().
// Not measured: a page variable in such a store; RunModal, SetTableView and Execute on the report.

codeunit 62002 "CTZ Walk Unused Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        First: Codeunit "CTZ Walk Report Store";
        Second: Codeunit "CTZ Walk Report Store";

    [Test]
    procedure SingleUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Second := First;
        First.Prime();
        O.Observe('before', Second.State());
        ClearAll();
        O.Observe('first', First.State());
        O.Observe('second', Second.State());
        O.Expect('before', 'num=3 report=0');
        O.Expect('first', 'num=0 report=0');
        O.Expect('second', 'num=0 report=0');
        O.Verify();
    end;
}

codeunit 62003 "CTZ Walk Procedure Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        First: Codeunit "CTZ Walk Report Store";
        Second: Codeunit "CTZ Walk Report Store";

    [Test]
    procedure SingleProcedure()
    var
        O: Codeunit "Probe Observer";
    begin
        Second := First;
        First.Prime();
        First.UseProcedure();
        O.Observe('before', Second.State());
        ClearAll();
        O.Observe('first', First.State());
        O.Observe('second', Second.State());
        O.Expect('before', 'num=3 report=5');
        O.Expect('first', 'num=0 report=0');
        O.Expect('second', 'num=0 report=0');
        O.Verify();
    end;
}

codeunit 62004 "CTZ Walk ReqPage Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        First: Codeunit "CTZ Walk Report Store";
        Second: Codeunit "CTZ Walk Report Store";

    [Test]
    procedure SingleReqPage()
    var
        O: Codeunit "Probe Observer";
    begin
        Second := First;
        First.Prime();
        First.UseRequestPage();
        O.Observe('before', Second.State());
        ClearAll();
        O.Observe('first', First.State());
        O.Observe('second', Second.State());
        O.Expect('before', 'num=3 report=5');
        O.Expect('first', 'num=0 report=0');
        O.Expect('second', 'num=0 report=0');
        O.Verify();
    end;
}

codeunit 62005 "CTZ Walk Run Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        First: Codeunit "CTZ Walk Report Store";
        Second: Codeunit "CTZ Walk Report Store";

    [Test]
    procedure SingleRun()
    var
        O: Codeunit "Probe Observer";
    begin
        Second := First;
        First.Prime();
        First.UseRun();
        O.Observe('before', Second.State());
        ClearAll();
        O.Observe('first', First.State());
        O.Observe('second', Second.State());
        O.Expect('before', 'num=3 report=0');
        O.Expect('first', 'num=0 report=0');
        O.Expect('second', 'num=0 report=0');
        O.Verify();
    end;
}

codeunit 62006 "CTZ Walk Array Unused Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        First: Codeunit "CTZ Walk Report Array Store";
        Second: Codeunit "CTZ Walk Report Array Store";

    [Test]
    procedure ArrayUnused()
    var
        O: Codeunit "Probe Observer";
    begin
        Second := First;
        First.Prime();
        O.Observe('before', Second.State());
        ClearAll();
        O.Observe('first', First.State());
        O.Observe('second', Second.State());
        O.Expect('before', 'num=3 first=0 second=0');
        O.Expect('first', 'num=0 first=0 second=0');
        O.Expect('second', 'num=0 first=0 second=0');
        O.Verify();
    end;
}

codeunit 62007 "CTZ Walk Array Procedure Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        First: Codeunit "CTZ Walk Report Array Store";
        Second: Codeunit "CTZ Walk Report Array Store";

    [Test]
    procedure ArrayProcedure()
    var
        O: Codeunit "Probe Observer";
    begin
        Second := First;
        First.Prime();
        First.UseProcedure();
        O.Observe('before', Second.State());
        ClearAll();
        O.Observe('first', First.State());
        O.Observe('second', Second.State());
        O.Expect('before', 'num=3 first=5 second=6');
        O.Expect('first', 'num=0 first=0 second=0');
        O.Expect('second', 'num=0 first=0 second=0');
        O.Verify();
    end;
}

codeunit 62008 "CTZ Walk Array ReqPage Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        First: Codeunit "CTZ Walk Report Array Store";
        Second: Codeunit "CTZ Walk Report Array Store";

    [Test]
    procedure ArrayReqPage()
    var
        O: Codeunit "Probe Observer";
    begin
        Second := First;
        First.Prime();
        First.UseRequestPage();
        O.Observe('before', Second.State());
        ClearAll();
        O.Observe('first', First.State());
        O.Observe('second', Second.State());
        O.Expect('before', 'num=3 first=5 second=6');
        O.Expect('first', 'num=0 first=0 second=0');
        O.Expect('second', 'num=0 first=0 second=0');
        O.Verify();
    end;
}

codeunit 62009 "CTZ Walk Array Run Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        First: Codeunit "CTZ Walk Report Array Store";
        Second: Codeunit "CTZ Walk Report Array Store";

    [Test]
    procedure ArrayRun()
    var
        O: Codeunit "Probe Observer";
    begin
        Second := First;
        First.Prime();
        First.UseRun();
        O.Observe('before', Second.State());
        ClearAll();
        O.Observe('first', First.State());
        O.Observe('second', Second.State());
        O.Expect('before', 'num=3 first=0 second=0');
        O.Expect('first', 'num=0 first=0 second=0');
        O.Expect('second', 'num=0 first=0 second=0');
        O.Verify();
    end;
}
