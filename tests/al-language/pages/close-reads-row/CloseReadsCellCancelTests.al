// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 75065 and 75066 and log codeunit 75415 (CloseReadsCellFixtures.al), the pages of CloseReadsCellObjects.al
// local object: the tables and the log codeunit are in CloseReadsCellFixtures.al and only the CloseReadsCell tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: closes by Cancel, in a modal page, a lookup and a relation lookup.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them: a letter for the trigger and the page, then the key of Rec.
//   The log taken after Close() or after the closing action holds what the close ran.
//   Cancel reads by the same rule. On a list or Worksheet run with LookupMode(true) it reads once more than OK;
//   in the relation lookup of a field (Relation_Next_Cancel) it reads once, as Relation_Next_OK does.
// Observed on BC 28.5 with a standalone app of these cells.
// BC versions: 27 to 29 (CI matrix)

codeunit 75417 "CRN Cancel Tests"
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
    [HandlerFunctions('List_Lookup_Next_Cancel_Handler')]
    procedure List_Lookup_Next_Cancel()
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
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB GB QB XB');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure List_Lookup_Next_Cancel_Handler(var P: TestPage "CRN List G")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_Lookup_Next_OK_Handler')]
    procedure List_Lookup_Next_OK()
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
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB QB XB');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure List_Lookup_Next_OK_Handler(var P: TestPage "CRN List G")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('Sheet_Lookup_Next_Cancel_Handler')]
    procedure Sheet_Lookup_Next_Cancel()
    var
        P: TestPage "CRN Sheet G";
        Pg: Page "CRN Sheet G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB GB QB XB');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure Sheet_Lookup_Next_Cancel_Handler(var P: TestPage "CRN Sheet G")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('Sheet_Lookup_Next_OK_Handler')]
    procedure Sheet_Lookup_Next_OK()
    var
        P: TestPage "CRN Sheet G";
        Pg: Page "CRN Sheet G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        Pg.LookupMode(true);
        Pg.RunModal();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB QB XB');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure Sheet_Lookup_Next_OK_Handler(var P: TestPage "CRN Sheet G")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('Dialog_Next_Cancel_Handler')]
    procedure Dialog_Next_Cancel()
    var
        P: TestPage "CRN Dialog G";
        Pg: Page "CRN Dialog G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        Pg.RunModal();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB QB XB');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure Dialog_Next_Cancel_Handler(var P: TestPage "CRN Dialog G")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('List_Modal_Next_OK_Handler')]
    procedure List_Modal_Next_OK()
    var
        P: TestPage "CRN List G";
        Pg: Page "CRN List G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        Pg.RunModal();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB QB XB');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure List_Modal_Next_OK_Handler(var P: TestPage "CRN List G")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('Relation_Next_OK_Handler')]
    procedure Relation_Next_OK()
    var
        L: TestPage "CRN List G";
        P: TestPage "CRN Card Host";
    begin
        Seed();
        L.OpenView();
        L.Close();
        P.OpenEdit();
        Log.Take();
        P."Row No.".Lookup();
        Observer.Observe('close', Log.Take());
        Observer.Observe('value', P."Row No.".Value());
        P.Close();
        Observer.Expect('open', 'GA GB GC');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB QB XB');
        Observer.Expect('value', 'B');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure Relation_Next_OK_Handler(var P: TestPage "CRN List G")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('Relation_Next_Cancel_Handler')]
    procedure Relation_Next_Cancel()
    var
        L: TestPage "CRN List G";
        P: TestPage "CRN Card Host";
    begin
        Seed();
        L.OpenView();
        L.Close();
        P.OpenEdit();
        Log.Take();
        P."Row No.".Lookup();
        Observer.Observe('close', Log.Take());
        Observer.Observe('value', P."Row No.".Value());
        P.Close();
        Observer.Expect('open', 'GA GB GC');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB QB XB');
        Observer.Expect('value', '');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure Relation_Next_Cancel_Handler(var P: TestPage "CRN List G")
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
