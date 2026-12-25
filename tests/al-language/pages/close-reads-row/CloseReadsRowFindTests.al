// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 78412 and 78413 and log codeunit 79107 (CloseReadsRowFixtures.al), the pages of CloseReadsRowFindObjects.al
// local object: the two tables and the log codeunits are in CloseReadsRowFixtures.al and only the close-reads-row tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: a List page with OnFindRecord and OnNextRecord, opened on the second row from OnOpenPage: open then close, and Next then close.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them. G + key = OnAfterGetRecord, C + key = OnAfterGetCurrRecord, Q + key = OnQueryClosePage,
//   X + key = OnClosePage. The first "|" is after the open, the last "|" is before Close() or OK().Invoke(), so the part after the last "|" is the close.
//   _Get_ = the page declares only OnAfterGetRecord, _Curr_ = only OnAfterGetCurrRecord, _Both_ = both. _OK tests close with OK().Invoke().
//   Each test first opens and closes the page once, because the first open of a page in a session reads differently.
//   F + Which + ":" + result = OnFindRecord, N + Steps + ":" + result = OnNextRecord.
//   - With only OnAfterGetRecord, the close runs OnAfterGetRecord once more for the current row (GB after open only, GC after Next).
//   - With OnAfterGetCurrRecord, alone or with OnAfterGetRecord, the close runs no row trigger.
//   - OK().Invoke() logs the same calls as Close().
// Observed on BC 28.5 with a standalone app of these files.
// BC versions: 27 to 29 (CI matrix)

codeunit 79108 "CRR Find Next Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "CRR Row";
        Observer: Codeunit "Probe Observer"; // global: a `_More` test reads the rest of a cut observation from it
        Log: Codeunit "CRR Find Log";

    [Test]
    procedure Next_Get_Close()
    var
        P: TestPage "CRR Find List Get";
    begin
        Seed();
        Log.SetStartKey('B');
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Observer.Observe('next', Format(P.Next()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('log', 'F=>:true GB N1:1 GC N1:0 GB N-1:-1 GA N-1:0 | | GC QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure OpenOnly_Get_Close()
    var
        P: TestPage "CRR Find List Get";
    begin
        Seed();
        Log.SetStartKey('B');
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'F=>:true GB N1:1 GC N1:0 GB N-1:-1 GA N-1:0 | | GB QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Next_Get_OK()
    var
        P: TestPage "CRR Find List Get";
    begin
        Seed();
        Log.SetStartKey('B');
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Observer.Observe('next', Format(P.Next()));
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('log', 'F=>:true GB N1:1 GC N1:0 GB N-1:-1 GA N-1:0 | | GC QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure OpenOnly_Get_OK()
    var
        P: TestPage "CRR Find List Get";
    begin
        Seed();
        Log.SetStartKey('B');
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'F=>:true GB N1:1 GC N1:0 GB N-1:-1 GA N-1:0 | | GB QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Next_Curr_Close()
    var
        P: TestPage "CRR Find List Curr";
    begin
        Seed();
        Log.SetStartKey('B');
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Observer.Observe('next', Format(P.Next()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('log', 'F=>:true N1:1 N1:0 N-1:-1 N-1:0 F=:true CB | F=:true CC | QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure OpenOnly_Curr_Close()
    var
        P: TestPage "CRR Find List Curr";
    begin
        Seed();
        Log.SetStartKey('B');
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'F=>:true N1:1 N1:0 N-1:-1 N-1:0 F=:true CB | | QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Next_Curr_OK()
    var
        P: TestPage "CRR Find List Curr";
    begin
        Seed();
        Log.SetStartKey('B');
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Observer.Observe('next', Format(P.Next()));
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('log', 'F=>:true N1:1 N1:0 N-1:-1 N-1:0 F=:true CB | F=:true CC | QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure OpenOnly_Curr_OK()
    var
        P: TestPage "CRR Find List Curr";
    begin
        Seed();
        Log.SetStartKey('B');
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'F=>:true N1:1 N1:0 N-1:-1 N-1:0 F=:true CB | | QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Next_Both_Close()
    var
        P: TestPage "CRR Find List Both";
    begin
        Seed();
        Log.SetStartKey('B');
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Observer.Observe('next', Format(P.Next()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('log', 'F=>:true GB N1:1 GC N1:0 GB N-1:-1 GA N-1:0 GB F=:true GB CB | GC F=:true GC CC | QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure OpenOnly_Both_Close()
    var
        P: TestPage "CRR Find List Both";
    begin
        Seed();
        Log.SetStartKey('B');
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'F=>:true GB N1:1 GC N1:0 GB N-1:-1 GA N-1:0 GB F=:true GB CB | | QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Next_Both_OK()
    var
        P: TestPage "CRR Find List Both";
    begin
        Seed();
        Log.SetStartKey('B');
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Observer.Observe('next', Format(P.Next()));
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('log', 'F=>:true GB N1:1 GC N1:0 GB N-1:-1 GA N-1:0 GB F=:true GB CB | GC F=:true GC CC | QC XC');
        Observer.Verify();
    end;

    [Test]
    procedure OpenOnly_Both_OK()
    var
        P: TestPage "CRR Find List Both";
    begin
        Seed();
        Log.SetStartKey('B');
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'F=>:true GB N1:1 GC N1:0 GB N-1:-1 GA N-1:0 GB F=:true GB CB | | QB XB');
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
