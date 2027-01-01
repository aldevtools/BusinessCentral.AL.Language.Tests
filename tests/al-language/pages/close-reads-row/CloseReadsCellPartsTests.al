// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 75065 and 75066 and log codeunit 75415 (CloseReadsCellFixtures.al), the pages of CloseReadsCellObjects.al
// local object: the tables and the log codeunit are in CloseReadsCellFixtures.al and only the CloseReadsCell tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: a host with one and with two parts that have a repeater.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them: a letter for the trigger and the page, then the key of Rec.
//   The log taken after Close() or after the closing action holds what the close ran.
//   Each part reads the row it stands on, the last part first.
// Observed on BC 28.5 with a standalone app of these cells.
// BC versions: 27 to 29 (CI matrix)

codeunit 75424 "CRN Parts Tests"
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
    procedure CardPart_Next()
    var
        P: TestPage "CRN CardPart Host";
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
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure CardPart_Next_OK()
    var
        P: TestPage "CRN CardPart Host";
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
        P.OK().Invoke();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure CardHost_PartNext()
    var
        P: TestPage "CRN Card Host";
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
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure CardHost_PartPastEnd()
    var
        P: TestPage "CRN Card Host";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('part next', Format(P.Lines.Next()));
        Observer.Observe('part next', Format(P.Lines.Next()));
        Observer.Observe('part next', Format(P.Lines.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', '');
        Observer.Expect('close', 'qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure CardHost_PartPastEnd_First()
    var
        P: TestPage "CRN Card Host";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('part next', Format(P.Lines.Next()));
        Observer.Observe('part next', Format(P.Lines.Next()));
        Observer.Observe('part next', Format(P.Lines.Next()));
        P.Lines.First();
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'A');
        Observer.Expect('close', 'GA qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlusHost_PartNext()
    var
        P: TestPage "CRN ListPlus Host";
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
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure SheetHost_PartNext()
    var
        P: TestPage "CRN Sheet Host";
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
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'gH1 gH2 gH1 GA GB GC GA');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'GB qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure SheetHost_HostNext_PartNext()
    var
        P: TestPage "CRN Sheet Host";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('part next', Format(P.Lines.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'gH1 gH2 gH1 GA GB GC GA');
        Observer.Expect('next', 'Yes');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('calls', 'GD GE GD');
        Observer.Expect('at', 'E');
        Observer.Expect('close', 'GE gH2 qH2 xH2');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_FirstNext()
    var
        P: TestPage "CRN Two Parts";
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
        Observer.Expect('open', 'GA GB GC GA HA HB HC HA');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('at', 'A');
        Observer.Expect('close', 'GB qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_SecondNext()
    var
        P: TestPage "CRN Two Parts";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('more next', Format(P.More.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        Observer.Observe('at', P.More."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA HA HB HC HA');
        Observer.Expect('more next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'A');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'HB qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_BothNext()
    var
        P: TestPage "CRN Two Parts";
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
        Observer.Expect('open', 'GA GB GC GA HA HB HC HA');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('more next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'HB GB qH1 xH1');
        Observer.Verify();
    end;

    [Test]
    procedure TwoParts_BothNext_Swapped()
    var
        P: TestPage "CRN Two Parts";
    begin
        Seed();
        P.OpenEdit();
        P.Close();
        Log.Take();
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('more next', Format(P.More.Next()));
        Observer.Observe('part next', Format(P.Lines.Next()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P.Lines."No.".Value());
        Observer.Observe('at', P.More."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'GA GB GC GA HA HB HC HA');
        Observer.Expect('more next', 'Yes');
        Observer.Expect('part next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', 'B');
        Observer.Expect('at', 'B');
        Observer.Expect('close', 'HB GB qH1 xH1');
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
        AddRow('D', 'H2');
        AddRow('E', 'H2');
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
