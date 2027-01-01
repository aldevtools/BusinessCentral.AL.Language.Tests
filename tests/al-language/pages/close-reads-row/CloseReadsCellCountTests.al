// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables 75065 and 75066 and log codeunit 75415 (CloseReadsCellFixtures.al), the pages of CloseReadsCellObjects.al
// local object: the tables and the log codeunit are in CloseReadsCellFixtures.al and only the CloseReadsCell tests use them.
// local object: the trigger declarations of the pages are what the tests check.
// Probe: views with 2, 3, 41, 61 and 100 rows.
// Facts asserted:
//   A test logs the page triggers in the order BC runs them: a letter for the trigger and the page, then the key of Rec.
//   The log taken after Close() or after the closing action holds what the close ran.
//   At close BC reads the row the page stands on again when OnAfterGetRecord ran last for another row, and not when it
//   ran last for that row (Rows3_Last reads G003, Rows41_Last reads none). This holds for 2 to 100 rows.
// Observed on BC 28.5 with a standalone app of these cells.
// BC versions: 27 to 29 (CI matrix)

codeunit 75418 "CRN Count Tests"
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
    procedure Rows2_Next()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(2);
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
        Observer.Expect('open', 'G001 G002 G001');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', '002');
        Observer.Expect('close', 'G002 Q002 X002');
        Observer.Verify();
    end;

    [Test]
    procedure Rows2_Last()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(2);
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'G001 G002 G001');
        Observer.Expect('last', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', '002');
        Observer.Expect('close', 'G002 Q002 X002');
        Observer.Verify();
    end;

    [Test]
    procedure Rows2_LastPrevious()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(2);
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('previous', Format(P.Previous()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'G001 G002 G001');
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', '001');
        Observer.Expect('close', 'Q001 X001');
        Observer.Verify();
    end;

    [Test]
    procedure Rows3_Next()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(3);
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
        Observer.Expect('open', 'G001 G002 G003 G001');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', '002');
        Observer.Expect('close', 'G002 Q002 X002');
        Observer.Verify();
    end;

    [Test]
    procedure Rows3_Last()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(3);
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'G001 G002 G003 G001');
        Observer.Expect('last', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', '003');
        Observer.Expect('close', 'G003 Q003 X003');
        Observer.Verify();
    end;

    [Test]
    procedure Rows3_LastPrevious()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(3);
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('previous', Format(P.Previous()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'G001 G002 G003 G001');
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', '002');
        Observer.Expect('close', 'G002 Q002 X002');
        Observer.Verify();
    end;

    [Test]
    procedure Rows41_Next()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(41);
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
        Observer.Expect('open', '21: G001 G002 G003 G019 G020 G001');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', '002');
        Observer.Expect('close', 'G002 Q002 X002');
        Observer.Verify();
    end;

    [Test]
    procedure Rows61_Next()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(61);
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
        Observer.Expect('open', '21: G001 G002 G003 G019 G020 G001');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', '002');
        Observer.Expect('close', 'G002 Q002 X002');
        Observer.Verify();
    end;

    [Test]
    procedure Rows100_Next()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(100);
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
        Observer.Expect('open', '21: G001 G002 G003 G019 G020 G001');
        Observer.Expect('next', 'Yes');
        Observer.Expect('calls', '');
        Observer.Expect('at', '002');
        Observer.Expect('close', 'G002 Q002 X002');
        Observer.Verify();
    end;

    [Test]
    procedure Rows100_Next30()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(100);
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        for i := 1 to 30 do
            P.Next();
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '21: G001 G002 G003 G019 G020 G001');
        Observer.Expect('calls', '22: G019 G020 G021 G038 G039 G040');
        Observer.Expect('at', '031');
        Observer.Expect('close', 'G031 Q031 X031');
        Observer.Verify();
    end;

    [Test]
    procedure Rows41_Last()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(41);
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '21: G001 G002 G003 G019 G020 G001');
        Observer.Expect('last', 'Yes');
        Observer.Expect('calls', '22: G020 G021 G022 G039 G040 G041');
        Observer.Expect('at', '041');
        Observer.Expect('close', 'Q041 X041');
        Observer.Verify();
    end;

    [Test]
    procedure Rows41_LastPrevious()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(41);
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('previous', Format(P.Previous()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '21: G001 G002 G003 G019 G020 G001');
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('calls', '22: G020 G021 G022 G039 G040 G041');
        Observer.Expect('at', '040');
        Observer.Expect('close', 'G040 Q040 X040');
        Observer.Verify();
    end;

    [Test]
    procedure Rows61_Last()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(61);
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '21: G001 G002 G003 G019 G020 G001');
        Observer.Expect('last', 'Yes');
        Observer.Expect('calls', '42: G020 G021 G022 G059 G060 G061');
        Observer.Expect('at', '061');
        Observer.Expect('close', 'Q061 X061');
        Observer.Verify();
    end;

    [Test]
    procedure Rows61_LastPrevious()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(61);
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('previous', Format(P.Previous()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '21: G001 G002 G003 G019 G020 G001');
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('calls', '42: G020 G021 G022 G059 G060 G061');
        Observer.Expect('at', '060');
        Observer.Expect('close', 'G060 Q060 X060');
        Observer.Verify();
    end;

    [Test]
    procedure Rows100_Last()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(100);
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '21: G001 G002 G003 G019 G020 G001');
        Observer.Expect('last', 'Yes');
        Observer.Expect('calls', '81: G020 G021 G022 G098 G099 G100');
        Observer.Expect('at', '100');
        Observer.Expect('close', 'Q100 X100');
        Observer.Verify();
    end;

    [Test]
    procedure Rows100_LastPrevious()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(100);
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('previous', Format(P.Previous()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '21: G001 G002 G003 G019 G020 G001');
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('calls', '81: G020 G021 G022 G098 G099 G100');
        Observer.Expect('at', '099');
        Observer.Expect('close', 'G099 Q099 X099');
        Observer.Verify();
    end;

    [Test]
    procedure Rows100_LastFirst()
    var
        P: TestPage "CRN List G";
    begin
        Seed();
        SeedCount(100);
        P.OpenView();
        P.Close();
        Log.Take();
        P.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('last', Format(P.Last()));
        Observer.Observe('first', Format(P.First()));
        Observer.Observe('calls', Log.Take());
        Observer.Observe('at', P."No.".Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '21: G001 G002 G003 G019 G020 G001');
        Observer.Expect('last', 'Yes');
        Observer.Expect('first', 'Yes');
        Observer.Expect('calls', '81: G020 G021 G022 G098 G099 G100');
        Observer.Expect('at', '001');
        Observer.Expect('close', 'G001 Q001 X001');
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

    local procedure SeedCount(Rows: Integer)
    begin
        Row.DeleteAll();
        for i := 1 to Rows do
            AddRow(CopyStr(Format(1000 + i), 2), '');
    end;
}
