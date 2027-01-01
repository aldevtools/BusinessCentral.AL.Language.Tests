// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 78412 and 78413 and log codeunit 79116 (CloseReadsRowFixtures.al), the pages of CloseReadsRowDocObjects.al
// local object: the two tables and the log codeunits are in CloseReadsRowFixtures.al and only the close-reads-row tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: a Document page with a ListPart: Next or Last on the part, or Next on the host and then Next on the part past the end, then close.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them. G + key = OnAfterGetRecord, C + key = OnAfterGetCurrRecord, Q + key = OnQueryClosePage,
//   X + key = OnClosePage. The first "|" is after the open, the last "|" is before Close() or OK().Invoke(), so the part after the last "|" is the close.
//   _Get_ = the page declares only OnAfterGetRecord, _Curr_ = only OnAfterGetCurrRecord, _Both_ = both. _OK tests close with OK().Invoke().
//   Each test first opens and closes the page once, because the first open of a page in a session reads differently.
//   The row triggers are the part's, Q and X are the host page's.
//   - After Next or Last on a part that declares only OnAfterGetRecord, closing the host runs the part's OnAfterGetRecord once more for row B.
//   - After host Next and a part Next past the one row of the part, the close runs no row trigger.
//   - With OnAfterGetCurrRecord on the part, alone or with OnAfterGetRecord, the close runs no row trigger.
//   - For PartNext, OK().Invoke() logs the same calls as Close(). The other two are measured with Close() only.
// Observed on BC 28.5 with a standalone app of these files.
// BC versions: 27 to 29 (CI matrix)

codeunit 79111 "CRR Document Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "CRR Row";
        Observer: Codeunit "Probe Observer"; // global: a `_More` test reads the rest of a cut observation from it
        Log: Codeunit "CRR Doc Log";

    [Test]
    procedure PartNext_Get_Close()
    var
        P: TestPage "CRR Document Get";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('next', Format(P.Lines.Next()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('log', 'GA GB GA | | GB QH1 XH1');
        Observer.Verify();
    end;

    [Test]
    procedure PartLast_Get_Close()
    var
        P: TestPage "CRR Document Get";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('last', Format(P.Lines.Last()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log', 'GA GB GA | | GB QH1 XH1');
        Observer.Verify();
    end;

    [Test]
    procedure HostNextPartPastEnd_Get_Close()
    var
        P: TestPage "CRR Document Get";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('host next', Format(P.Next()));
        Log.Add('|');
        Observer.Observe('part next', Format(P.Lines.Next()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('host next', 'Yes');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('log', 'GA GB GA | GC | | QH2 XH2');
        Observer.Verify();
    end;

    [Test]
    procedure PartNext_Get_OK()
    var
        P: TestPage "CRR Document Get";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('next', Format(P.Lines.Next()));
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('log', 'GA GB GA | | GB QH1 XH1');
        Observer.Verify();
    end;

    [Test]
    procedure PartNext_Curr_Close()
    var
        P: TestPage "CRR Document Curr";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('next', Format(P.Lines.Next()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('log', 'CA | CB | QH1 XH1');
        Observer.Verify();
    end;

    [Test]
    procedure PartLast_Curr_Close()
    var
        P: TestPage "CRR Document Curr";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('last', Format(P.Lines.Last()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log', 'CA | C CB | QH1 XH1');
        Observer.Verify();
    end;

    [Test]
    procedure HostNextPartPastEnd_Curr_Close()
    var
        P: TestPage "CRR Document Curr";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('host next', Format(P.Next()));
        Log.Add('|');
        Observer.Observe('part next', Format(P.Lines.Next()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('host next', 'Yes');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('log', 'CA | CC | C | QH2 XH2');
        Observer.Verify();
    end;

    [Test]
    procedure PartNext_Curr_OK()
    var
        P: TestPage "CRR Document Curr";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('next', Format(P.Lines.Next()));
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('log', 'CA | CB | QH1 XH1');
        Observer.Verify();
    end;

    [Test]
    procedure PartNext_Both_Close()
    var
        P: TestPage "CRR Document Both";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('next', Format(P.Lines.Next()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('log', 'GA GB GA GA CA | GB GB CB | QH1 XH1');
        Observer.Verify();
    end;

    [Test]
    procedure PartLast_Both_Close()
    var
        P: TestPage "CRR Document Both";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('last', Format(P.Lines.Last()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log', 'GA GB GA GA CA | C GB GB CB | QH1 XH1');
        Observer.Verify();
    end;

    [Test]
    procedure HostNextPartPastEnd_Both_Close()
    var
        P: TestPage "CRR Document Both";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('host next', Format(P.Next()));
        Log.Add('|');
        Observer.Observe('part next', Format(P.Lines.Next()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('host next', 'Yes');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('log', 'GA GB GA GA CA | GC GC CC | C | QH2 XH2');
        Observer.Verify();
    end;

    [Test]
    procedure PartNext_Both_OK()
    var
        P: TestPage "CRR Document Both";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Log.Add('|');
        Observer.Observe('next', Format(P.Lines.Next()));
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('next', 'Yes');
        Observer.Expect('log', 'GA GB GA GA CA | GB GB CB | QH1 XH1');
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
        AddRow('B', 'H1', 1);
        AddRow('C', 'H2', 0);
        AddHost('H1');
        AddHost('H2');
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
