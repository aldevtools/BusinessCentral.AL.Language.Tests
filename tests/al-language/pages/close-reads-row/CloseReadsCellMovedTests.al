// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 75065 and 75066 and log codeunit 75415 (CloseReadsCellFixtures.al), the pages of CloseReadsCellObjects.al
// local object: the tables and the log codeunit are in CloseReadsCellFixtures.al and only the CloseReadsCell tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: Rec moved by code of the page before the close.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them: a letter for the trigger and the page, then the key of Rec.
//   The log taken after Close() or after the closing action holds what the close ran.
//   The close reads the row the page stands on again after code of the page moved Rec.
// Observed on BC 28.5 with a standalone app of these cells.
// BC versions: 27 to 29 (CI matrix)

codeunit 75423 "CRN Moved Tests"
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
    procedure Moved_OpenOnly()
    var
        P: TestPage "CRN Moved Host";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GB GC GB GA');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_HostAction()
    var
        P: TestPage "CRN Moved Host";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.Nop.Invoke();
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GB GC GB GA');
        Observer.Expect('calls', 'GB GB GC GB GA');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_PartAction()
    var
        P: TestPage "CRN Moved Host";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.Lines.Nop.Invoke();
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GB GC GB GA');
        Observer.Expect('calls', 'GB GB GB GB GC GB GA');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_PartAction_PartNext()
    var
        P: TestPage "CRN Moved Host";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.Lines.Nop.Invoke();
        Observer.Observe('part next', Format(P.Lines.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GB GC GB GA');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('calls', 'GB GB GB GB GC GB GA');
        Observer.Expect('at', 'C');
        Observer.Expect('close', 'GC qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_PartNext_HostAction()
    var
        P: TestPage "CRN Moved Host";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('part next', Format(P.Lines.Next()));
        P.Nop.Invoke();
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GB GC GB GA');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('calls', 'GC GC GB GA');
        Observer.Expect('at', 'C');
        Observer.Expect('close', 'GC qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure Moved_PartGoToKeyMissing()
    var
        P: TestPage "CRN Moved Host";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('key', Format(P.Lines.GoToKey('Z')));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GB GC GB GA');
        Observer.Expect('key', 'No');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure MovedTwo_OpenOnly()
    var
        P: TestPage "CRN Moved Two";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        Observer.Observe('at', P.More."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GB GC GB GA HB HC HB HA');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'HB GB qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure MovedTwo_FirstNext()
    var
        P: TestPage "CRN Moved Two";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('part next', Format(P.Lines.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        Observer.Observe('at', P.More."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GB GC GB GA HB HC HB HA');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'C');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'HB GC qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure MovedTwo_BothNext()
    var
        P: TestPage "CRN Moved Two";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('part next', Format(P.Lines.Next()));
        Observer.Observe('more next', Format(P.More.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        Observer.Observe('at', P.More."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GB GC GB GA HB HC HB HA');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('more next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'C');
        Observer.Expect('at', 'C');
        Observer.Expect('close', 'HC GC qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure Free_NextNext()
    var
        P: TestPage "CRN Free Host";
    begin
        Seed();
        Host.DeleteAll();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('part next', Format(P.Lines.Next()));
        Observer.Observe('part next', Format(P.Lines.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'C');
        Observer.Expect('close', 'GC q x');
        Observer.Verify();
    end;

    [Test]
    procedure Free_LastPreviousPrevious()
    var
        P: TestPage "CRN Free Host";
    begin
        Seed();
        Host.DeleteAll();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.Lines.Last();
        P.Lines.Previous();
        P.Lines.Previous();
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'A');
        Observer.Expect('close', 'GA q x');
        Observer.Verify();
    end;

    [Test]
    procedure Free_GoToKey()
    var
        P: TestPage "CRN Free Host";
    begin
        Seed();
        Host.DeleteAll();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('key', Format(P.Lines.GoToKey('B')));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('key', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB q x');
        Observer.Verify();
    end;

    [Test]
    procedure Free_Next_HostAction()
    var
        P: TestPage "CRN Free Host";
    begin
        Seed();
        Host.DeleteAll();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('part next', Format(P.Lines.Next()));
        P.Nop.Invoke();
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('calls', 'GB GB GC GB GA');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB q x');
        Observer.Verify();
    end;

    [Test]
    procedure Free_Next_PartAction()
    var
        P: TestPage "CRN Free Host";
    begin
        Seed();
        Host.DeleteAll();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('part next', Format(P.Lines.Next()));
        P.Lines.Nop.Invoke();
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('calls', 'GB GB GB GB GC GB GA');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB q x');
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
