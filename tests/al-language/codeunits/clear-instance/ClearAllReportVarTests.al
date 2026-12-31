// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the "CTRV..." objects of ClearAllReportVarObjects.al
// Probe: written against BC 28.5 (al-runner issue 11920), observed first, then asserted. BC versions: 27, 28, 29
// Facts: a Test codeunit's global holds a codeunit with a temporary record and a report variable (or an array of two).
//   After ClearAll() in the Test codeunit the report variable is a new one, with or without rows in the store: its
//   globals and temporary rows are gone, a SetTableView filter is gone, a bound subscriber in the report no longer runs
//   and can be bound again, and a record outside that shared its temporary table keeps the table alone. The store's
//   temporary rows stay. A report method that runs during the ClearAll() goes on with the old globals.
// Measured on BC 28.5, not asserted (an unexpected CLR NullReferenceException that AL cannot catch): after such a
//   ClearAll() the running report cannot read its temporary record, and a ClearAll() in OnPreReport makes Run() fail.
// Not measured: RunModal, Execute and SaveAs; UseRequestPage(true) with a handler; a report without a data item or
//   temporary record during ClearAll(); a store reached by several globals of an array store.

codeunit 62035 "CTRVSingle Report Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        S: Codeunit "CTRVStore";

    local procedure Check(WithRows: Boolean; Kind: Text; Before: Text; After: Text)
    var
        O: Codeunit "Probe Observer";
        Log: Codeunit "CTRVLog Mgt";
    begin
        S.Prime(WithRows);
        S.Use(Kind);
        O.Observe('before', S.State());
        ClearAll();
        O.Observe('after', S.State());
        Log.Reset();
        S.RunReport();
        O.Observe('again', Log.Read());
        O.Expect('before', Before);
        O.Expect('after', After);
        O.Expect('again', 'filter[];');
        O.Verify();
    end;

    [Test]
    procedure Rows_Unused()
    begin
        Check(true, '', 'num=3 rows=2 r1=0/0', 'num=0 rows=2 r1=0/0');
    end;

    [Test]
    procedure Rows_Procedure()
    begin
        Check(true, 'proc', 'num=3 rows=2 r1=5/1', 'num=0 rows=2 r1=0/0');
    end;

    [Test]
    procedure Rows_SetTableView()
    begin
        Check(true, 'view', 'num=3 rows=2 r1=5/1', 'num=0 rows=2 r1=0/0');
    end;

    [Test]
    procedure Rows_UseRequestPage()
    begin
        Check(true, 'reqpage', 'num=3 rows=2 r1=5/1', 'num=0 rows=2 r1=0/0');
    end;

    [Test]
    procedure Rows_Run()
    begin
        Check(true, 'run', 'num=3 rows=2 r1=0/0', 'num=0 rows=2 r1=0/0');
    end;

    [Test]
    procedure NoRows_Unused()
    begin
        Check(false, '', 'num=3 rows=0 r1=0/0', 'num=0 rows=0 r1=0/0');
    end;

    [Test]
    procedure NoRows_Procedure()
    begin
        Check(false, 'proc', 'num=3 rows=0 r1=5/1', 'num=0 rows=0 r1=0/0');
    end;

    [Test]
    procedure NoRows_SetTableView()
    begin
        Check(false, 'view', 'num=3 rows=0 r1=5/1', 'num=0 rows=0 r1=0/0');
    end;

    [Test]
    procedure NoRows_UseRequestPage()
    begin
        Check(false, 'reqpage', 'num=3 rows=0 r1=5/1', 'num=0 rows=0 r1=0/0');
    end;

    [Test]
    procedure NoRows_Run()
    begin
        Check(false, 'run', 'num=3 rows=0 r1=0/0', 'num=0 rows=0 r1=0/0');
    end;

    [Test]
    procedure SetTableViewWithoutClearAll()
    var
        O: Codeunit "Probe Observer";
        Log: Codeunit "CTRVLog Mgt";
    begin
        S.Prime(true);
        S.Use('view');
        Log.Reset();
        S.RunReport();
        O.Observe('again', Log.Read());
        O.Expect('again', 'filter[No.: 1..5];');
        O.Verify();
    end;
}

codeunit 62075 "CTRVArray Report Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        S: Codeunit "CTRVArray Store";

    local procedure Check(WithRows: Boolean; Kind: Text; Before: Text; After: Text)
    var
        O: Codeunit "Probe Observer";
        Log: Codeunit "CTRVLog Mgt";
    begin
        S.Prime(WithRows);
        S.Use(Kind);
        O.Observe('before', S.State());
        ClearAll();
        O.Observe('after', S.State());
        Log.Reset();
        S.RunReport();
        O.Observe('again', Log.Read());
        O.Expect('before', Before);
        O.Expect('after', After);
        O.Expect('again', 'filter[];filter[];');
        O.Verify();
    end;

    [Test]
    procedure Rows_Unused()
    begin
        Check(true, '', 'num=3 rows=2 r1=0/0 r2=0/0', 'num=0 rows=2 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure Rows_Procedure()
    begin
        Check(true, 'proc', 'num=3 rows=2 r1=5/1 r2=6/1', 'num=0 rows=2 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure Rows_SetTableView()
    begin
        Check(true, 'view', 'num=3 rows=2 r1=5/1 r2=6/1', 'num=0 rows=2 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure Rows_UseRequestPage()
    begin
        Check(true, 'reqpage', 'num=3 rows=2 r1=5/1 r2=6/1', 'num=0 rows=2 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure Rows_Run()
    begin
        Check(true, 'run', 'num=3 rows=2 r1=0/0 r2=0/0', 'num=0 rows=2 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure NoRows_Unused()
    begin
        Check(false, '', 'num=3 rows=0 r1=0/0 r2=0/0', 'num=0 rows=0 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure NoRows_Procedure()
    begin
        Check(false, 'proc', 'num=3 rows=0 r1=5/1 r2=6/1', 'num=0 rows=0 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure NoRows_SetTableView()
    begin
        Check(false, 'view', 'num=3 rows=0 r1=5/1 r2=6/1', 'num=0 rows=0 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure NoRows_UseRequestPage()
    begin
        Check(false, 'reqpage', 'num=3 rows=0 r1=5/1 r2=6/1', 'num=0 rows=0 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure NoRows_Run()
    begin
        Check(false, 'run', 'num=3 rows=0 r1=0/0 r2=0/0', 'num=0 rows=0 r1=0/0 r2=0/0');
    end;

    [Test]
    procedure SetTableViewWithoutClearAll()
    var
        O: Codeunit "Probe Observer";
        Log: Codeunit "CTRVLog Mgt";
    begin
        S.Prime(true);
        S.Use('view');
        Log.Reset();
        S.RunReport();
        O.Observe('again', Log.Read());
        O.Expect('again', 'filter[No.: 1..5];filter[No.: 1..5];');
        O.Verify();
    end;
}

codeunit 62076 "CTRVShared Table Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        S: Codeunit "CTRVStore";

    local procedure Check(WithRows: Boolean; RunFirst: Boolean; Before: Text; After: Text; Inserted: Text)
    var
        Outside: Record "CTRVRow" temporary;
        O: Codeunit "Probe Observer";
    begin
        S.Prime(WithRows);
        S.Use('proc');
        S.Give(Outside);
        if RunFirst then
            S.RunReport();
        O.Observe('before', S.State() + ' out=' + Format(Outside.Count()));
        ClearAll();
        O.Observe('after', S.State() + ' out=' + Format(Outside.Count()));
        Outside."No." := 9;
        Outside.Insert();
        O.Observe('insert', S.State() + ' out=' + Format(Outside.Count()));
        O.Expect('before', Before);
        O.Expect('after', After);
        O.Expect('insert', Inserted);
        O.Verify();
    end;

    [Test]
    procedure Rows_Shared()
    begin
        Check(true, false, 'num=3 rows=2 r1=5/1 out=1', 'num=0 rows=2 r1=0/0 out=1', 'num=0 rows=2 r1=0/0 out=2');
    end;

    [Test]
    procedure NoRows_Shared()
    begin
        Check(false, false, 'num=3 rows=0 r1=5/1 out=1', 'num=0 rows=0 r1=0/0 out=1', 'num=0 rows=0 r1=0/0 out=2');
    end;

    [Test]
    procedure Rows_SharedThenRun()
    begin
        Check(true, true, 'num=3 rows=2 r1=0/0 out=1', 'num=0 rows=2 r1=0/0 out=1', 'num=0 rows=2 r1=0/0 out=2');
    end;

    [Test]
    procedure NoRows_SharedThenRun()
    begin
        Check(false, true, 'num=3 rows=0 r1=0/0 out=1', 'num=0 rows=0 r1=0/0 out=1', 'num=0 rows=0 r1=0/0 out=2');
    end;

    [Test]
    procedure SharedWithoutClearAll()
    var
        Outside: Record "CTRVRow" temporary;
        O: Codeunit "Probe Observer";
    begin
        S.Prime(true);
        S.Use('proc');
        S.Give(Outside);
        Outside."No." := 9;
        Outside.Insert();
        O.Observe('insert', S.State() + ' out=' + Format(Outside.Count()));
        O.Expect('insert', 'num=3 rows=2 r1=5/2 out=2');
        O.Verify();
    end;
}

codeunit 62038 "CTRVArray Shared Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        S: Codeunit "CTRVArray Store";

    local procedure Check(WithRows: Boolean; Before: Text; After: Text; Inserted: Text)
    var
        Outside: Record "CTRVRow" temporary;
        O: Codeunit "Probe Observer";
    begin
        S.Prime(WithRows);
        S.Use('proc');
        S.Give(Outside);
        O.Observe('before', S.State() + ' out=' + Format(Outside.Count()));
        ClearAll();
        O.Observe('after', S.State() + ' out=' + Format(Outside.Count()));
        Outside."No." := 9;
        Outside.Insert();
        O.Observe('insert', S.State() + ' out=' + Format(Outside.Count()));
        O.Expect('before', Before);
        O.Expect('after', After);
        O.Expect('insert', Inserted);
        O.Verify();
    end;

    [Test]
    procedure Rows_Shared()
    begin
        Check(true, 'num=3 rows=2 r1=5/1 r2=6/1 out=1', 'num=0 rows=2 r1=0/0 r2=0/0 out=1', 'num=0 rows=2 r1=0/0 r2=0/0 out=2');
    end;

    [Test]
    procedure NoRows_Shared()
    begin
        Check(false, 'num=3 rows=0 r1=5/1 r2=6/1 out=1', 'num=0 rows=0 r1=0/0 r2=0/0 out=1', 'num=0 rows=0 r1=0/0 r2=0/0 out=2');
    end;
}

codeunit 62039 "CTRVShared Global Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        S: Codeunit "CTRVStore";
        Outside: Record "CTRVRow" temporary;

    [Test]
    procedure Rows_SharedWithTestGlobal()
    var
        O: Codeunit "Probe Observer";
    begin
        S.Prime(true);
        S.Use('proc');
        S.Give(Outside);
        O.Observe('before', S.State() + ' out=' + Format(Outside.Count()));
        ClearAll();
        O.Observe('after', S.State() + ' out=' + Format(Outside.Count()));
        Outside."No." := 9;
        Outside.Insert();
        O.Observe('insert', S.State() + ' out=' + Format(Outside.Count()));
        O.Expect('before', 'num=3 rows=2 r1=5/1 out=1');
        O.Expect('after', 'num=0 rows=2 r1=0/0 out=1');
        O.Expect('insert', 'num=0 rows=2 r1=0/0 out=2');
        O.Verify();
    end;
}

codeunit 62040 "CTRVBound Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        S: Codeunit "CTRVStore";

    local procedure Check(WithRows: Boolean; RunFirst: Boolean; Before: Text; After: Text)
    var
        O: Codeunit "Probe Observer";
        Log: Codeunit "CTRVLog Mgt";
        Pub: Codeunit "CTRVPublisher";
    begin
        S.Prime(WithRows);
        S.Use('proc');
        S.Bind();
        if RunFirst then
            S.RunReport();
        Log.Reset();
        Pub.Raise();
        O.Observe('before', S.State() + ' ' + S.Hits() + ' ' + Log.Read());
        ClearAll();
        Log.Reset();
        Pub.Raise();
        O.Observe('raise', Log.Read());
        O.Observe('after', S.State() + ' ' + S.Hits());
        O.Observe('rebind', S.Rebind());
        O.Expect('before', Before);
        O.Expect('raise', '');
        O.Expect('after', After);
        O.Expect('rebind', 'b1=Yes');
        O.Verify();
    end;

    [Test]
    procedure Rows_Bound()
    begin
        Check(true, false, 'num=3 rows=2 r1=5/1 h1=1 hit1;', 'num=0 rows=2 r1=0/0 h1=0');
    end;

    [Test]
    procedure NoRows_Bound()
    begin
        Check(false, false, 'num=3 rows=0 r1=5/1 h1=1 hit1;', 'num=0 rows=0 r1=0/0 h1=0');
    end;

    [Test]
    procedure Rows_BoundThenRun()
    begin
        Check(true, true, 'num=3 rows=2 r1=0/0 h1=0 ', 'num=0 rows=2 r1=0/0 h1=0');
    end;
}

codeunit 62041 "CTRVArray Bound Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        S: Codeunit "CTRVArray Store";

    local procedure Check(WithRows: Boolean; Before: Text; After: Text)
    var
        O: Codeunit "Probe Observer";
        Log: Codeunit "CTRVLog Mgt";
        Pub: Codeunit "CTRVPublisher";
    begin
        S.Prime(WithRows);
        S.Use('proc');
        S.Bind();
        Log.Reset();
        Pub.Raise();
        O.Observe('before', S.State() + ' ' + S.Hits() + ' ' + Log.Read());
        ClearAll();
        Log.Reset();
        Pub.Raise();
        O.Observe('raise', Log.Read());
        O.Observe('after', S.State() + ' ' + S.Hits());
        O.Observe('rebind', S.Rebind());
        O.Expect('before', Before);
        O.Expect('raise', '');
        O.Expect('after', After);
        O.Expect('rebind', 'b1=Yes b2=Yes');
        O.Verify();
    end;

    [Test]
    procedure Rows_Bound()
    begin
        Check(true, 'num=3 rows=2 r1=5/1 r2=6/1 h1=1 h2=1 hit1;hit1;', 'num=0 rows=2 r1=0/0 r2=0/0 h1=0 h2=0');
    end;

    [Test]
    procedure NoRows_Bound()
    begin
        Check(false, 'num=3 rows=0 r1=5/1 r2=6/1 h1=1 h2=1 hit1;hit1;', 'num=0 rows=0 r1=0/0 r2=0/0 h1=0 h2=0');
    end;
}

codeunit 62042 "CTRVRunning Method Tests" implements "CTRVClearer"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        S: Codeunit "CTRVStore";

    procedure DoClear()
    begin
        ClearAll();
    end;

    local procedure Check(WithRows: Boolean; Nums: Text)
    var
        O: Codeunit "Probe Observer";
        Log: Codeunit "CTRVLog Mgt";
    begin
        S.Prime(WithRows);
        Log.Reset();
        S.CallBack(this);
        O.Observe('in', Log.Read());
        O.Observe('nums', S.Nums());
        Log.Reset();
        S.RunReport();
        O.Observe('again', Log.Read());
        O.Expect('in', 'inproc[7];inproc+1[8];store[' + Nums + '];');
        O.Expect('nums', Nums);
        O.Expect('again', 'filter[];');
        O.Verify();
    end;

    [Test]
    procedure Rows_InProcedure()
    begin
        Check(true, 'num=0 rows=2 n1=0');
    end;

    [Test]
    procedure NoRows_InProcedure()
    begin
        Check(false, 'num=0 rows=0 n1=0');
    end;

    [Test]
    procedure Rows_ReportStateAfterwards()
    var
        O: Codeunit "Probe Observer";
    begin
        S.Prime(true);
        S.CallBack(this);
        O.Observe('state', S.State());
        O.Expect('state', 'num=0 rows=2 r1=0/0');
        O.Verify();
    end;
}

codeunit 62043 "CTRVArray Running Tests" implements "CTRVClearer"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        S: Codeunit "CTRVArray Store";

    procedure DoClear()
    begin
        ClearAll();
    end;

    local procedure Check(WithRows: Boolean; Nums: Text)
    var
        O: Codeunit "Probe Observer";
        Log: Codeunit "CTRVLog Mgt";
    begin
        S.Prime(WithRows);
        Log.Reset();
        S.CallBack(this);
        O.Observe('in', Log.Read());
        O.Observe('nums', S.Nums());
        Log.Reset();
        S.RunReport();
        O.Observe('again', Log.Read());
        O.Expect('in', 'inproc[7];inproc+1[8];store[' + Nums + '];');
        O.Expect('nums', Nums);
        O.Expect('again', 'filter[];filter[];');
        O.Verify();
    end;

    [Test]
    procedure Rows_InProcedure()
    begin
        Check(true, 'num=0 rows=2 n1=0 n2=0');
    end;

    [Test]
    procedure NoRows_InProcedure()
    begin
        Check(false, 'num=0 rows=0 n1=0 n2=0');
    end;

    [Test]
    procedure Rows_ReportStateAfterwards()
    var
        O: Codeunit "Probe Observer";
    begin
        S.Prime(true);
        S.CallBack(this);
        O.Observe('state', S.State());
        O.Expect('state', 'num=0 rows=2 r1=0/0 r2=0/0');
        O.Verify();
    end;
}

codeunit 62077 "CTRVTwo Globals Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        First: Codeunit "CTRVStore";
        Second: Codeunit "CTRVStore";

    [Test]
    procedure Rows_TwoGlobals_Procedure()
    var
        O: Codeunit "Probe Observer";
        Log: Codeunit "CTRVLog Mgt";
    begin
        Second := First;
        First.Prime(true);
        First.Use('proc');
        O.Observe('before', Second.State());
        ClearAll();
        O.Observe('first', First.State());
        O.Observe('second', Second.State());
        Log.Reset();
        First.RunReport();
        O.Observe('again', Log.Read());
        O.Expect('before', 'num=3 rows=2 r1=5/1');
        O.Expect('first', 'num=0 rows=2 r1=0/0');
        O.Expect('second', 'num=0 rows=2 r1=0/0');
        O.Expect('again', 'filter[];');
        O.Verify();
    end;
}
