// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 75065 and 75066 and log codeunit 75415 (CloseReadsCellFixtures.al), the pages of CloseReadsCellObjects.al
// local object: the tables and the log codeunit are in CloseReadsCellFixtures.al and only the CloseReadsCell tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: page types with a repeater (Card, Document, ListPlus, NavigatePage, ConfirmationDialog, StandardDialog, List).
// Facts asserted:
//   A test logs the page triggers in the order BC runs them: a letter for the trigger and the page, then the key of Rec.
//   The log taken after Close() or after the closing action holds what the close ran.
//   The close reads the row the page stands on again when OnAfterGetRecord ran last for another row, on each of these page types.
// Observed on BC 28.5 with a standalone app of these cells.
// BC versions: 27 to 29 (CI matrix)

codeunit 75427 "CRN Types Tests"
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
    procedure Dialog_Get_Next_Close()
    var
        P: TestPage "CRN Dialog G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB QB XB');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Dialog_Get_Next_OK_Handler')]
    procedure Dialog_Get_Next_OK()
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
    procedure Dialog_Get_Next_OK_Handler(var P: TestPage "CRN Dialog G")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.OK().Invoke();
    end;

    [Test]
    procedure Dialog_Both_Next_Close()
    var
        P: TestPage "CRN Dialog B";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA GA CA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', 'GB GB CB');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Get_Next_Close()
    var
        P: TestPage "CRN Doc G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB QB XB');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Doc_Get_Next_OK_Handler')]
    procedure Doc_Get_Next_OK()
    var
        P: TestPage "CRN Doc G";
        Pg: Page "CRN Doc G";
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
    procedure Doc_Get_Next_OK_Handler(var P: TestPage "CRN Doc G")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.OK().Invoke();
    end;

    [Test]
    procedure Doc_Both_Next_Close()
    var
        P: TestPage "CRN Doc B";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA GA CA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', 'GB GB CB');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_Get_Next_Close()
    var
        P: TestPage "CRN ListPlus G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB QB XB');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListPlus_Get_Next_OK_Handler')]
    procedure ListPlus_Get_Next_OK()
    var
        P: TestPage "CRN ListPlus G";
        Pg: Page "CRN ListPlus G";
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
    procedure ListPlus_Get_Next_OK_Handler(var P: TestPage "CRN ListPlus G")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.OK().Invoke();
    end;

    [Test]
    procedure ListPlus_Both_Next_Close()
    var
        P: TestPage "CRN ListPlus B";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA GA CA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', 'GB GB CB');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Card_Get_Next_Close()
    var
        P: TestPage "CRN Card G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB QB XB');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Card_Get_Next_OK_Handler')]
    procedure Card_Get_Next_OK()
    var
        P: TestPage "CRN Card G";
        Pg: Page "CRN Card G";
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
    procedure Card_Get_Next_OK_Handler(var P: TestPage "CRN Card G")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.OK().Invoke();
    end;

    [Test]
    procedure Card_Both_Next_Close()
    var
        P: TestPage "CRN Card B";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA GA CA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', 'GB GB CB');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Nav_Get_Next_Close()
    var
        P: TestPage "CRN Nav G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB QB XB');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Nav_Get_Next_OK_Handler')]
    procedure Nav_Get_Next_OK()
    var
        P: TestPage "CRN Nav G";
        Pg: Page "CRN Nav G";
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
    procedure Nav_Get_Next_OK_Handler(var P: TestPage "CRN Nav G")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.OK().Invoke();
    end;

    [Test]
    procedure Nav_Both_Next_Close()
    var
        P: TestPage "CRN Nav B";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA GA CA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', 'GB GB CB');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Confirm_Get_Next_Close()
    var
        P: TestPage "CRN Confirm G";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB QB XB');
        Observer.Verify();
    end;

    [Test]
    procedure Confirm_Both_Next_Close()
    var
        P: TestPage "CRN Confirm B";
    begin
        Seed();
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA GA CA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', 'GB GB CB');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'QB XB');
        Observer.Verify();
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
