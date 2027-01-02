// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 78412 and 78413 and log codeunit 79117 (CloseReadsRowFixtures.al), the pages of CloseReadsRowSheetObjects.al
// local object: the two tables and the log codeunits are in CloseReadsRowFixtures.al and only the close-reads-row tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: a Worksheet host page with a ListPart that has OnFindRecord and OnNextRecord: Next, Last, Previous on the host, then close.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them. G + key = OnAfterGetRecord, C + key = OnAfterGetCurrRecord, Q + key = OnQueryClosePage,
//   X + key = OnClosePage. The first "|" is after the open, the last "|" is before Close() or OK().Invoke(), so the part after the last "|" is the close.
//   _Get_ = the page declares only OnAfterGetRecord, _Curr_ = only OnAfterGetCurrRecord, _Both_ = both. _OK tests close with OK().Invoke().
//   Each test first opens and closes the page once, because the first open of a page in a session reads differently.
//   g + key and c + key = the host page's row triggers, q and x = its OnQueryClosePage and OnClosePage; G, C, F and N = the part.
//   - With only OnAfterGetRecord, the close runs the host's OnAfterGetRecord once more for row H2 and no trigger of the part.
//   - With OnAfterGetCurrRecord, alone or with OnAfterGetRecord, the close runs no row trigger.
//   - OK().Invoke() logs the same calls as Close().
// Observed on BC 28.5 with a standalone app of these files.
// BC versions: 27 to 29 (CI matrix)

codeunit 79112 "CRR Sheet Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "CRR Row";
        Observer: Codeunit "Probe Observer"; // global: a `_More` test reads the rest of a cut observation from it
        Log: Codeunit "CRR Sheet Log";

    [Test]
    procedure HostNextLastPrevious_Get_Close()
    var
        P: TestPage "CRR Sheet Get";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('next', Format(P.Next()));
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        Observer.Observe('previous', Format(P.Previous()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log', 'gH1 gH2 gH3 gH1 F=><:true GA N1:1 GB N1:0 GA N-1:0 | F=><:true GC N1:0 N-1:0 | F=><:true GD N1:0 N-1:0 | F=><:true GC N1:0 N-1:0 | gH2 qH2 xH2');
        Observer.Verify();
    end;

    [Test]
    procedure HostNextLastPrevious_Get_OK()
    var
        P: TestPage "CRR Sheet Get";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('next', Format(P.Next()));
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        Observer.Observe('previous', Format(P.Previous()));
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log', 'gH1 gH2 gH3 gH1 F=><:true GA N1:1 GB N1:0 GA N-1:0 | F=><:true GC N1:0 N-1:0 | F=><:true GD N1:0 N-1:0 | F=><:true GC N1:0 N-1:0 | gH2 qH2 xH2');
        Observer.Verify();
    end;

    [Test]
    procedure HostNextLastPrevious_Curr_Close()
    var
        P: TestPage "CRR Sheet Curr";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('next', Format(P.Next()));
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        Observer.Observe('previous', Format(P.Previous()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log', 'cH1 F=><:true N1:1 N1:0 N-1:0 F=:true CA | cH2 F=><:true N1:0 N-1:0 F=:true CC | c cH3 F=><:true N1:0 N-1:0 F=:true CD | cH2 F=><:true N1:0 N-1:0 F=:true CC | qH2 xH2');
        Observer.Verify();
    end;

    [Test]
    procedure HostNextLastPrevious_Curr_OK()
    var
        P: TestPage "CRR Sheet Curr";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('next', Format(P.Next()));
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        Observer.Observe('previous', Format(P.Previous()));
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log', 'cH1 F=><:true N1:1 N1:0 N-1:0 F=:true CA | cH2 F=><:true N1:0 N-1:0 F=:true CC | c cH3 F=><:true N1:0 N-1:0 F=:true CD | cH2 F=><:true N1:0 N-1:0 F=:true CC | qH2 xH2');
        Observer.Verify();
    end;

    [Test]
    procedure HostNextLastPrevious_Both_Close()
    var
        P: TestPage "CRR Sheet Both";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('next', Format(P.Next()));
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        Observer.Observe('previous', Format(P.Previous()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log', 'gH1 gH2 gH3 gH1 gH1 cH1 F=><:true GA N1:1 GB N1:0 GA N-1:0 F=:true GA CA | gH2 gH2 cH2 F=><:true GC N1:0 N-1:0 F=:true GC CC | c gH3 gH3 cH3 F=><:true GD N1:0 N-1:0 F=:true GD CD | gH2 gH2 cH2 F=><:true GC N1:0 N-1:0 F=:true GC CC | qH2 xH2');
        Observer.Verify();
    end;

    [Test]
    procedure HostNextLastPrevious_Both_OK()
    var
        P: TestPage "CRR Sheet Both";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('next', Format(P.Next()));
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        Observer.Observe('previous', Format(P.Previous()));
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log', 'gH1 gH2 gH3 gH1 gH1 cH1 F=><:true GA N1:1 GB N1:0 GA N-1:0 F=:true GA CA | gH2 gH2 cH2 F=><:true GC N1:0 N-1:0 F=:true GC CC | c gH3 gH3 cH3 F=><:true GD N1:0 N-1:0 F=:true GD CD | gH2 gH2 cH2 F=><:true GC N1:0 N-1:0 F=:true GC CC | qH2 xH2');
        Observer.Verify();
    end;

    local procedure Seed()
    var
        Host: Record "CRR Host";
    begin
        Observer.Discard();
        Row.DeleteAll();
        Host.DeleteAll();
        AddRow('A', 'H1', 0);
        AddRow('B', 'H1', 0);
        AddRow('C', 'H2', 0);
        AddRow('D', 'H3', 0);
        AddHost('H1');
        AddHost('H2');
        AddHost('H3');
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

    local procedure AddHost(No: Code[10])
    var
        Host: Record "CRR Host";
    begin
        Host."No." := No;
        Host.Insert();
    end;
}
