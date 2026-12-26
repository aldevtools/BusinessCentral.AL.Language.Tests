// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 78412 and 78413 and log codeunit 79118 (CloseReadsRowFixtures.al), the pages of CloseReadsRowTempObjects.al
// local object: the two tables and the log codeunits are in CloseReadsRowFixtures.al and only the close-reads-row tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: a Worksheet page over a temporary source, run with Page.Run and a trap: a filter control then Last, or an action that refills the rows and then Next until it returns false.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them. G + key = OnAfterGetRecord, C + key = OnAfterGetCurrRecord, Q + key = OnQueryClosePage,
//   X + key = OnClosePage. The first "|" is after the open, the last "|" is before Close() or OK().Invoke(), so the part after the last "|" is the close.
//   _Get_ = the page declares only OnAfterGetRecord, _Curr_ = only OnAfterGetCurrRecord, _Both_ = both. _OK tests close with OK().Invoke().
//   Each test first opens and closes the page once, because the first open of a page in a session reads differently.
//   "+" = one Next of the walk that returned true.
//   - With only OnAfterGetRecord, after the filter control and Last the close runs OnAfterGetRecord once more for row B2.
//   - With OnAfterGetCurrRecord, alone or with OnAfterGetRecord, the close runs no row trigger.
//   - After the action and the walk past the last row, the close runs no row trigger; OnQueryClosePage and OnClosePage see an empty "No.".
//   - OK().Invoke() logs the same calls as Close().
// Observed on BC 28.5 with a standalone app of these files.
// BC versions: 27 to 29 (CI matrix)

codeunit 79113 "CRR Temp Sheet Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "CRR Row";
        Observer: Codeunit "Probe Observer"; // global: a `_More` test reads the rest of a cut observation from it
        Log: Codeunit "CRR Temp Log";

    [Test]
    procedure FilterLast_Get_Close()
    var
        P: TestPage "CRR Temp Sheet Get";
    begin
        Seed();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Get");
        P.Close();
        Log.Take();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Get");
        Log.Add('|');
        P.GroupFilter.SetValue('H2');
        Log.Add('|');
        P.GroupFilter.SetValue('');
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log', 'GA1 GA2 GA3 GB1 GB2 GA1 | GB1 GB2 GB1 | GB1 GB1 GB2 GB1 GA3 GA2 GA1 | | GB2 QB2 XB2');
        Observer.Verify();
    end;

    [Test]
    procedure ActionPastEnd_Get_Close()
    var
        P: TestPage "CRR Temp Sheet Get";
    begin
        Seed();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Get");
        P.Close();
        Log.Take();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Get");
        Log.Add('|');
        P.Next();
        P.Next();
        Log.Add('|');
        P.Recalculate.Invoke();
        Log.Add('|');
        while P.Next() do
            Log.Add('+');
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'GA1 GA2 GA3 GB1 GB2 GA1 | | GA3 GA3 GA1 GA1 GA2 GA3 GB1 GB2 GA1 | + + + + + | Q X');
        Observer.Verify();
    end;

    [Test]
    procedure FilterLast_Get_OK()
    var
        P: TestPage "CRR Temp Sheet Get";
    begin
        Seed();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Get");
        P.Close();
        Log.Take();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Get");
        Log.Add('|');
        P.GroupFilter.SetValue('H2');
        Log.Add('|');
        P.GroupFilter.SetValue('');
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log', 'GA1 GA2 GA3 GB1 GB2 GA1 | GB1 GB2 GB1 | GB1 GB1 GB2 GB1 GA3 GA2 GA1 | | GB2 QB2 XB2');
        Observer.Verify();
    end;

    [Test]
    procedure ActionPastEnd_Get_OK()
    var
        P: TestPage "CRR Temp Sheet Get";
    begin
        Seed();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Get");
        P.Close();
        Log.Take();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Get");
        Log.Add('|');
        P.Next();
        P.Next();
        Log.Add('|');
        P.Recalculate.Invoke();
        Log.Add('|');
        while P.Next() do
            Log.Add('+');
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'GA1 GA2 GA3 GB1 GB2 GA1 | | GA3 GA3 GA1 GA1 GA2 GA3 GB1 GB2 GA1 | + + + + + | Q X');
        Observer.Verify();
    end;

    [Test]
    procedure FilterLast_Curr_Close()
    var
        P: TestPage "CRR Temp Sheet Curr";
    begin
        Seed();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Curr");
        P.Close();
        Log.Take();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Curr");
        Log.Add('|');
        P.GroupFilter.SetValue('H2');
        Log.Add('|');
        P.GroupFilter.SetValue('');
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log', 'CA1 | CB1 | CB1 | C CB2 | QB2 XB2');
        Observer.Verify();
    end;

    [Test]
    procedure ActionPastEnd_Curr_Close()
    var
        P: TestPage "CRR Temp Sheet Curr";
    begin
        Seed();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Curr");
        P.Close();
        Log.Take();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Curr");
        Log.Add('|');
        P.Next();
        P.Next();
        Log.Add('|');
        P.Recalculate.Invoke();
        Log.Add('|');
        while P.Next() do
            Log.Add('+');
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'CA1 | CA2 CA3 | CA1 | CA2 + CA3 + CB1 + CB2 + C + | Q X');
        Observer.Verify();
    end;

    [Test]
    procedure FilterLast_Curr_OK()
    var
        P: TestPage "CRR Temp Sheet Curr";
    begin
        Seed();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Curr");
        P.Close();
        Log.Take();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Curr");
        Log.Add('|');
        P.GroupFilter.SetValue('H2');
        Log.Add('|');
        P.GroupFilter.SetValue('');
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log', 'CA1 | CB1 | CB1 | C CB2 | QB2 XB2');
        Observer.Verify();
    end;

    [Test]
    procedure ActionPastEnd_Curr_OK()
    var
        P: TestPage "CRR Temp Sheet Curr";
    begin
        Seed();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Curr");
        P.Close();
        Log.Take();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Curr");
        Log.Add('|');
        P.Next();
        P.Next();
        Log.Add('|');
        P.Recalculate.Invoke();
        Log.Add('|');
        while P.Next() do
            Log.Add('+');
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'CA1 | CA2 CA3 | CA1 | CA2 + CA3 + CB1 + CB2 + C + | Q X');
        Observer.Verify();
    end;

    [Test]
    procedure FilterLast_Both_Close()
    var
        P: TestPage "CRR Temp Sheet Both";
    begin
        Seed();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Both");
        P.Close();
        Log.Take();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Both");
        Log.Add('|');
        P.GroupFilter.SetValue('H2');
        Log.Add('|');
        P.GroupFilter.SetValue('');
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log', 'GA1 GA2 GA3 GB1 GB2 GA1 GA1 CA1 | GB1 GB2 GB1 GB1 CB1 | GB1 GB1 GB2 GB1 GA3 GA2 GA1 GB1 GB1 CB1 | C GB2 GB2 CB2 | QB2 XB2');
        Observer.Verify();
    end;

    [Test]
    procedure ActionPastEnd_Both_Close()
    var
        P: TestPage "CRR Temp Sheet Both";
    begin
        Seed();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Both");
        P.Close();
        Log.Take();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Both");
        Log.Add('|');
        P.Next();
        P.Next();
        Log.Add('|');
        P.Recalculate.Invoke();
        Log.Add('|');
        while P.Next() do
            Log.Add('+');
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'GA1 GA2 GA3 GB1 GB2 GA1 GA1 CA1 | GA2 GA2 CA2 GA3 GA3 CA3 | GA3 GA1 GA1 GA2 GA3 GB1 GB2 GA1 GA1 CA1 | GA2 GA2 CA2 + GA3 GA3 CA3 + GB1 GB1 CB1 + GB2 GB2 CB2 + C + | Q X');
        Observer.Verify();
    end;

    [Test]
    procedure FilterLast_Both_OK()
    var
        P: TestPage "CRR Temp Sheet Both";
    begin
        Seed();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Both");
        P.Close();
        Log.Take();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Both");
        Log.Add('|');
        P.GroupFilter.SetValue('H2');
        Log.Add('|');
        P.GroupFilter.SetValue('');
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('last', 'Yes');
        Observer.Expect('log', 'GA1 GA2 GA3 GB1 GB2 GA1 GA1 CA1 | GB1 GB2 GB1 GB1 CB1 | GB1 GB1 GB2 GB1 GA3 GA2 GA1 GB1 GB1 CB1 | C GB2 GB2 CB2 | QB2 XB2');
        Observer.Verify();
    end;

    [Test]
    procedure ActionPastEnd_Both_OK()
    var
        P: TestPage "CRR Temp Sheet Both";
    begin
        Seed();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Both");
        P.Close();
        Log.Take();
        P.Trap();
        Page.Run(Page::"CRR Temp Sheet Both");
        Log.Add('|');
        P.Next();
        P.Next();
        Log.Add('|');
        P.Recalculate.Invoke();
        Log.Add('|');
        while P.Next() do
            Log.Add('+');
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'GA1 GA2 GA3 GB1 GB2 GA1 GA1 CA1 | GA2 GA2 CA2 GA3 GA3 CA3 | GA3 GA1 GA1 GA2 GA3 GB1 GB2 GA1 GA1 CA1 | GA2 GA2 CA2 + GA3 GA3 CA3 + GB1 GB1 CB1 + GB2 GB2 CB2 + C + | Q X');
        Observer.Verify();
    end;

    local procedure Seed()
    begin
        Observer.Discard();
        Row.DeleteAll();
        AddRow('A1', 'H1', 0);
        AddRow('A2', 'H1', 0);
        AddRow('A3', 'H1', 0);
        AddRow('B1', 'H2', 0);
        AddRow('B2', 'H2', 0);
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
