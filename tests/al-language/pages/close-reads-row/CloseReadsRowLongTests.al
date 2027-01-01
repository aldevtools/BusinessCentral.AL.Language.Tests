// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 78412 and 78413 and log codeunit 79114 (CloseReadsRowFixtures.al), the pages of CloseReadsRowLongObjects.al
// local object: the two tables and the log codeunits are in CloseReadsRowFixtures.al and only the close-reads-row tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: a List page over 41 rows: Last, Previous, then close.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them. G + key = OnAfterGetRecord, C + key = OnAfterGetCurrRecord, Q + key = OnQueryClosePage,
//   X + key = OnClosePage. The first "|" is after the open, the last "|" is before Close() or OK().Invoke(), so the part after the last "|" is the close.
//   _Get_ = the page declares only OnAfterGetRecord, _Curr_ = only OnAfterGetCurrRecord, _Both_ = both. _OK tests close with OK().Invoke().
//   Each test first opens and closes the page once, because the first open of a page in a session reads differently.
//   - With only OnAfterGetRecord, the close runs OnAfterGetRecord once more for row 40.
//   - With OnAfterGetCurrRecord only, or both, the close runs no row trigger.
//   - OK().Invoke() logs the same calls as Close().
// Observed on BC 28.5 with a standalone app of these files.
// BC versions: 27 to 29 (CI matrix)

codeunit 79109 "CRR Long List Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "CRR Row";
        Observer: Codeunit "Probe Observer"; // global: a `_More` test reads the rest of a cut observation from it
        Log: Codeunit "CRR Long Log";

    [Test]
    procedure LastPrevious_Get_Close()
    var
        P: TestPage "CRR Long List Get";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        Observer.Observe('previous', Format(P.Previous()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log', 'G01 G02 G03 G04 G05 G06 G07 G08 G09 G10 G11 G12 G13 G14 G15 G16 G17 G18 G19 G20 G01 | G20 G21 G22 G23 G24 G25 G26 G27 G28 G29 G30 G31 G32 G33 G34 G35 G36 G37 G38 G39 G40 G41 | | G40 Q40 X40');
        Observer.Verify();
    end;

    [Test]
    procedure LastPrevious_Get_OK()
    var
        P: TestPage "CRR Long List Get";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        Observer.Observe('previous', Format(P.Previous()));
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log', 'G01 G02 G03 G04 G05 G06 G07 G08 G09 G10 G11 G12 G13 G14 G15 G16 G17 G18 G19 G20 G01 | G20 G21 G22 G23 G24 G25 G26 G27 G28 G29 G30 G31 G32 G33 G34 G35 G36 G37 G38 G39 G40 G41 | | G40 Q40 X40');
        Observer.Verify();
    end;

    [Test]
    procedure LastPrevious_Curr_Close()
    var
        P: TestPage "CRR Long List Curr";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        Observer.Observe('previous', Format(P.Previous()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log', 'C01 | C41 | C40 | Q40 X40');
        Observer.Verify();
    end;

    [Test]
    procedure LastPrevious_Curr_OK()
    var
        P: TestPage "CRR Long List Curr";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        Observer.Observe('previous', Format(P.Previous()));
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log', 'C01 | C41 | C40 | Q40 X40');
        Observer.Verify();
    end;

    [Test]
    procedure LastPrevious_Both_Close()
    var
        P: TestPage "CRR Long List Both";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        Observer.Observe('previous', Format(P.Previous()));
        Log.Add('|');
        P.Close();
        Observer.Observe('log', Log.Take());
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log', 'G01 G02 G03 G04 G05 G06 G07 G08 G09 G10 G11 G12 G13 G14 G15 G16 G17 G18 G19 G20 G01 G01 C01 | G20 G21 G22 G23 G24 G25 G26 G27 G28 G29 G30 G31 G32 G33 G34 G35 G36 G37 G38 G39 G40 G41 G41 C41 | G40 G40 C40 | Q40 X40');
        Observer.Verify();
    end;

    [Test]
    procedure LastPrevious_Both_OK()
    var
        P: TestPage "CRR Long List Both";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Log.Add('|');
        Observer.Observe('last', Format(P.Last()));
        Log.Add('|');
        Observer.Observe('previous', Format(P.Previous()));
        Log.Add('|');
        P.OK().Invoke();
        Observer.Observe('log', Log.Take());
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log', 'G01 G02 G03 G04 G05 G06 G07 G08 G09 G10 G11 G12 G13 G14 G15 G16 G17 G18 G19 G20 G01 G01 C01 | G20 G21 G22 G23 G24 G25 G26 G27 G28 G29 G30 G31 G32 G33 G34 G35 G36 G37 G38 G39 G40 G41 G41 C41 | G40 G40 C40 | Q40 X40');
        Observer.Verify();
    end;

    local procedure Seed()
    var
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        for i := 1 to 41 do
            AddRow(CopyStr(Format(100 + i), 2), '', 0);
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
