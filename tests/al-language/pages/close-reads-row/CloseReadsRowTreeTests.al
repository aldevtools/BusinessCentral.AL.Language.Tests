// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 78412 and 78413 and log codeunit 79115 (CloseReadsRowFixtures.al), the pages of CloseReadsRowTreeObjects.al
// local object: the two tables and the log codeunits are in CloseReadsRowFixtures.al and only the close-reads-row tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: a List page with ShowAsTree over a stored and over a temporary source: Expand, Next until it returns false, then close.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them. G + key = OnAfterGetRecord, C + key = OnAfterGetCurrRecord, Q + key = OnQueryClosePage,
//   X + key = OnClosePage. The first "|" is after the open, the last "|" is before Close() or OK().Invoke(), so the part after the last "|" is the close.
//   _Get_ = the page declares only OnAfterGetRecord, _Curr_ = only OnAfterGetCurrRecord, _Both_ = both. _OK tests close with OK().Invoke().
//   Each test first opens and closes the page once, because the first open of a page in a session reads differently.
//   "+" = one Next of the walk that returned true.
//   - With only OnAfterGetRecord, the close runs OnAfterGetRecord once more for row C.
//   - With OnAfterGetCurrRecord, alone or with OnAfterGetRecord, the close runs no row trigger.
//   - On the stored source, OK().Invoke() logs the same calls as Close(). The temporary source is measured with Close() only.
// Observed on BC 28.5 with a standalone app of these files.
// BC versions: 27 to 29 (CI matrix)

codeunit 79110 "CRR Tree Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "CRR Row";
        Observer: Codeunit "Probe Observer"; // global: a `_More` test reads the rest of a cut observation from it
        Log: Codeunit "CRR Tree Log";

    [Test]
    procedure ExpandWalk_Get_Close()
    var
        P: TestPage "CRR Tree List Get";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        P.Expand(true);
        Log.Add('|');
        while P.Next() do
            Log.Add('+');
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'GA GB GC GA | | + + | GC QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure TempExpandWalk_Get_Close()
    var
        P: TestPage "CRR Temp Tree Get";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        P.Expand(true);
        Log.Add('|');
        while P.Next() do
            Log.Add('+');
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'GA GB GC GA | | + + | GC QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure ExpandWalk_Get_OK()
    var
        P: TestPage "CRR Tree List Get";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        P.Expand(true);
        Log.Add('|');
        while P.Next() do
            Log.Add('+');
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'GA GB GC GA | | + + | GC QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure ExpandWalk_Curr_Close()
    var
        P: TestPage "CRR Tree List Curr";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        P.Expand(true);
        Log.Add('|');
        while P.Next() do
            Log.Add('+');
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'CA | | CB + CC + | QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure TempExpandWalk_Curr_Close()
    var
        P: TestPage "CRR Temp Tree Curr";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        P.Expand(true);
        Log.Add('|');
        while P.Next() do
            Log.Add('+');
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'CA | | CB + CC + | QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure ExpandWalk_Curr_OK()
    var
        P: TestPage "CRR Tree List Curr";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        P.Expand(true);
        Log.Add('|');
        while P.Next() do
            Log.Add('+');
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'CA | | CB + CC + | QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure ExpandWalk_Both_Close()
    var
        P: TestPage "CRR Tree List Both";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        P.Expand(true);
        Log.Add('|');
        while P.Next() do
            Log.Add('+');
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'GA GB GC GA GA CA | | GB GB CB + GC GC CC + | QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure TempExpandWalk_Both_Close()
    var
        P: TestPage "CRR Temp Tree Both";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        P.Expand(true);
        Log.Add('|');
        while P.Next() do
            Log.Add('+');
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'GA GB GC GA GA CA | | GB GB CB + GC GC CC + | QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure ExpandWalk_Both_OK()
    var
        P: TestPage "CRR Tree List Both";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        P.Expand(true);
        Log.Add('|');
        while P.Next() do
            Log.Add('+');
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'GA GB GC GA GA CA | | GB GB CB + GC GC CC + | QC XC');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Observer.Discard();
        Row.DeleteAll();
        AddRow('A', 'H1', 0);
        AddRow('B', 'H1', 1);
        AddRow('C', 'H2', 0);
        Log.Reset();
    end;

    local procedure AddRow(No: Code[10]; HostNo: Code[10]; Indent: Integer)
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := 'n' + No;
        Row."Host No." := HostNo;
        Row.Qty := Indent;
        Row.Insert();
    end;
}
