// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); objects 68761-68764 below (self-contained)
// Probe: al-runner issue 9715. Which object the missing-object error names as the caller ("from the object X"), for a
// codeunit, report, page, xmlport and query id that no app declares, run from the test method itself, from a local
// procedure of the test codeunit, from a helper codeunit, from a codeunit a helper calls (nested), and from the OnRun of
// a codeunit the test runs. The Observer masks the emit version ("n").
// BC versions: 27, 28, 29

codeunit 68761 "MOC Inner"
{
    procedure RunMissingCodeunit(Id: Integer)
    begin
        Codeunit.Run(Id);
    end;

    procedure RunMissingCodeunitGuarded(Id: Integer): Boolean
    begin
        exit(Codeunit.Run(Id));
    end;

    procedure RunMissingReport(Id: Integer)
    begin
        Report.Run(Id);
    end;

    procedure RunMissingPage(Id: Integer)
    begin
        Page.Run(Id);
    end;

    procedure RunMissingXmlPort(Id: Integer)
    begin
        Xmlport.Run(Id);
    end;

    procedure SaveMissingQuery(Id: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Query.SaveAsXml(Id, OutS);
    end;
}

codeunit 68762 "MOC Outer"
{
    procedure RunMissingCodeunit(Id: Integer)
    var
        Inner: Codeunit "MOC Inner";
    begin
        Inner.RunMissingCodeunit(Id);
    end;

    procedure RunMissingCodeunitGuarded(Id: Integer): Boolean
    var
        Inner: Codeunit "MOC Inner";
    begin
        exit(Inner.RunMissingCodeunitGuarded(Id));
    end;

    procedure RunMissingReport(Id: Integer)
    var
        Inner: Codeunit "MOC Inner";
    begin
        Inner.RunMissingReport(Id);
    end;

    procedure RunMissingPage(Id: Integer)
    var
        Inner: Codeunit "MOC Inner";
    begin
        Inner.RunMissingPage(Id);
    end;

    procedure RunMissingXmlPort(Id: Integer)
    var
        Inner: Codeunit "MOC Inner";
    begin
        Inner.RunMissingXmlPort(Id);
    end;

    procedure SaveMissingQuery(Id: Integer)
    var
        Inner: Codeunit "MOC Inner";
    begin
        Inner.SaveMissingQuery(Id);
    end;
}

codeunit 68763 "MOC Run Missing OnRun"
{
    trigger OnRun()
    begin
        Codeunit.Run(99999999);
    end;
}

codeunit 68764 "MOC Missing Caller Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // ---- the test method itself makes the call ----

    [Test]
    procedure Direct_Codeunit_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        asserterror Codeunit.Run(99999999);
        Observer.ObserveError('direct codeunit statement');
        Observer.Finish();
    end;

    [Test]
    procedure Direct_Codeunit_Guarded()
    var
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        ClearLastError();
        asserterror Ok := Codeunit.Run(99999999);
        Observer.ObserveError('direct codeunit guarded');
        Observer.Finish();
    end;

    [Test]
    procedure Direct_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        asserterror Report.Run(99999999);
        Observer.ObserveError('direct report');
        Observer.Finish();
    end;

    [Test]
    procedure Direct_Page()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        asserterror Page.Run(99999999);
        Observer.ObserveError('direct page');
        Observer.Finish();
    end;

    [Test]
    procedure Direct_XmlPort()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        asserterror Xmlport.Run(99999999);
        Observer.ObserveError('direct xmlport');
        Observer.Finish();
    end;

    [Test]
    procedure Direct_Query()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        ClearLastError();
        TempBlob.CreateOutStream(OutS);
        asserterror Query.SaveAsXml(99999999, OutS);
        Observer.ObserveError('direct query');
        Observer.Finish();
    end;

    // OBSERVE ONLY (dropped before the assert round): the error leaves the test method, as in al-runner issue 9715.
    [Test]
    procedure Direct_Codeunit_Escapes()
    begin
        Codeunit.Run(99999999);
    end;

    // ---- a local procedure of the test codeunit makes the call ----

    [Test]
    procedure Local_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        asserterror LocalRunMissingCodeunit(99999999);
        Observer.ObserveError('local codeunit');
        Observer.Finish();
    end;

    [Test]
    procedure Local_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        asserterror LocalRunMissingReport(99999999);
        Observer.ObserveError('local report');
        Observer.Finish();
    end;

    // ---- a helper codeunit makes the call ----

    [Test]
    procedure Helper_All()
    var
        Observer: Codeunit "Probe Observer";
        Inner: Codeunit "MOC Inner";
        Ok: Boolean;
    begin
        ClearLastError();
        asserterror Inner.RunMissingCodeunit(99999999);
        Observer.ObserveError('helper codeunit statement');
        ClearLastError();
        asserterror Ok := Inner.RunMissingCodeunitGuarded(99999999);
        Observer.ObserveError('helper codeunit guarded');
        ClearLastError();
        asserterror Inner.RunMissingReport(99999999);
        Observer.ObserveError('helper report');
        ClearLastError();
        asserterror Inner.RunMissingPage(99999999);
        Observer.ObserveError('helper page');
        ClearLastError();
        asserterror Inner.RunMissingXmlPort(99999999);
        Observer.ObserveError('helper xmlport');
        ClearLastError();
        asserterror Inner.SaveMissingQuery(99999999);
        Observer.ObserveError('helper query');
        Observer.Finish();
    end;

    // ---- nested: the test calls Outer, Outer calls Inner, Inner makes the call ----

    [Test]
    procedure Nested_All()
    var
        Observer: Codeunit "Probe Observer";
        Outer: Codeunit "MOC Outer";
        Ok: Boolean;
    begin
        ClearLastError();
        asserterror Outer.RunMissingCodeunit(99999999);
        Observer.ObserveError('nested codeunit statement');
        ClearLastError();
        asserterror Ok := Outer.RunMissingCodeunitGuarded(99999999);
        Observer.ObserveError('nested codeunit guarded');
        ClearLastError();
        asserterror Outer.RunMissingReport(99999999);
        Observer.ObserveError('nested report');
        ClearLastError();
        asserterror Outer.RunMissingPage(99999999);
        Observer.ObserveError('nested page');
        ClearLastError();
        asserterror Outer.RunMissingXmlPort(99999999);
        Observer.ObserveError('nested xmlport');
        ClearLastError();
        asserterror Outer.SaveMissingQuery(99999999);
        Observer.ObserveError('nested query');
        Observer.Finish();
    end;

    // ---- the OnRun of a codeunit the test runs makes the call ----

    [Test]
    procedure OnRun_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        asserterror Codeunit.Run(Codeunit::"MOC Run Missing OnRun");
        Observer.ObserveError('onrun codeunit');
        Observer.Finish();
    end;

    local procedure LocalRunMissingCodeunit(Id: Integer)
    begin
        Codeunit.Run(Id);
    end;

    local procedure LocalRunMissingReport(Id: Integer)
    begin
        Report.Run(Id);
    end;
}
