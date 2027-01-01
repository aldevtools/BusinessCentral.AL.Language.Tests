// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 75065 and 75066 and log codeunit 75415 (CloseReadsCellFixtures.al), the pages of CloseReadsCellObjects.al
// local object: the tables and the log codeunit are in CloseReadsCellFixtures.al and only the CloseReadsCell tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: a List in lookup mode, closed by OK and Cancel.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them: a letter for the trigger and the page, then the key of Rec.
//   The log taken after Close() or after the closing action holds what the close ran.
//   Cancel in lookup mode reads the row again also without a move; OK does not.
// Observed on BC 28.5 with a standalone app of these cells.
// BC versions: 27 to 29 (CI matrix)

codeunit 75421 "CRN Extra Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "CRN Row";
        Host: Record "CRN Host";
        Observer: Codeunit "Probe Observer"; // global: a `_More` test reads the rest of a cut observation from it
        Log: Codeunit "CRN Log";
        i: Integer;

    [Test]
    [HandlerFunctions('List_Lookup_OpenOnly_Cancel_Handler')]
    procedure List_Lookup_OpenOnly_Cancel()
    var
        P: TestPage "CRN List G";
        Pg: Page "CRN List G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'A');
        Observer.Expect('close', 'GA QA XA');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure List_Lookup_OpenOnly_Cancel_Handler(var P: TestPage "CRN List G")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_Lookup_OpenOnly_OK_Handler')]
    procedure List_Lookup_OpenOnly_OK()
    var
        P: TestPage "CRN List G";
        Pg: Page "CRN List G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'A');
        Observer.Expect('close', 'QA XA');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure List_Lookup_OpenOnly_OK_Handler(var P: TestPage "CRN List G")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_Lookup_Both_OpenOnly_Cancel_Handler')]
    procedure List_Lookup_Both_OpenOnly_Cancel()
    var
        P: TestPage "CRN List B";
        Pg: Page "CRN List B";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA GA CA');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'A');
        Observer.Expect('close', 'GA CA QA XA');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure List_Lookup_Both_OpenOnly_Cancel_Handler(var P: TestPage "CRN List B")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_Lookup_Both_Next_Cancel_Handler')]
    procedure List_Lookup_Both_Next_Cancel()
    var
        P: TestPage "CRN List B";
        Pg: Page "CRN List B";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA GA CA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', 'GB GB CB');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB CB QB XB');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure List_Lookup_Both_Next_Cancel_Handler(var P: TestPage "CRN List B")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Cancel().Invoke();
    end;

    local procedure Seed()
    begin
        Observer.Discard();
        Row.DeleteAll();
        Host.DeleteAll();
        AddRow('A', 'H1');
        AddRow('B', 'H1');
        AddRow('C', 'H1');
        AddHost('H1');
        AddHost('H2');
        Log.Take();
    end;

    local procedure AddRow(No: Code[10]; HostNo: Code[10])
    begin
        Row.Init();
        Row."No." := No;
        Row.Name := 'n' + No;
        Row."Host No." := HostNo;
        Row.Insert();
    end;

    local procedure AddHost(No: Code[10])
    begin
        Host.Init();
        Host."No." := No;
        Host.Insert();
    end;
}
