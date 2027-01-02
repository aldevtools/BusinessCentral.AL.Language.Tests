// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-extension-object
// Scope: in-scope
// Fixtures used: Assert (60021); own reports and extensions below; layout files in ./xlpv.
// local object: the report and report extension definitions are under test.
// Facts: Preview.Visible under Report.Run, Report.RunModal and a report variable where a layout property and a report extension
// meet. H1 own RDLCLayout property and an extension's RDLC rendering layout: shown. H2 own RDLC rendering default and an
// extension's RDLC rendering layout: shown. H3 no own layout, UseRequestPage = false, an extension with a WordLayout property
// and a trigger, the request page asked for by the caller: hidden. M1 no own layout, an extension with the RDLCLayout property
// only: shown.
// Probe: al-runner pull request 12486, measured with a standalone app on a local BC 28.5.
// Not measured: two extending apps; an extension with both layout properties and a rendering layout.
// BC versions: 27, 28, 29

report 87970 "XLP PS H1"
{
    RDLCLayout = './xlpv/a1.rdlc';
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
}

reportextension 87970 "XLP PS H1 x" extends "XLP PS H1"
{
    rendering { layout(PsXa) { Type = RDLC; LayoutFile = './xlpv/c1.rdlc'; } }
}

report 87971 "XLP PS H2"
{
    DefaultRenderingLayout = PsOwn;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
    rendering { layout(PsOwn) { Type = RDLC; LayoutFile = './xlpv/a1.rdlc'; } }
}

reportextension 87971 "XLP PS H2 x" extends "XLP PS H2"
{
    rendering { layout(PsXb) { Type = RDLC; LayoutFile = './xlpv/c1.rdlc'; } }
}

report 87972 "XLP PS H3"
{
    UseRequestPage = false;
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
}

reportextension 87972 "XLP PS H3 x" extends "XLP PS H3"
{
    WordLayout = './xlpv/a5.docx';

    trigger OnPreReport()
    begin
    end;
}

report 87973 "XLP PS M1"
{
    dataset { dataitem(Row; Integer) { DataItemTableView = where(Number = const(1)); column(Number; Number) { } } }
}

reportextension 87973 "XLP PS M1 x" extends "XLP PS M1"
{
    RDLCLayout = './xlpv/c1.rdlc';
}

codeunit 87970 "XLP Preview Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Seen: Text;

    [Test]
    [HandlerFunctions('H1Handler')]
    procedure OwnRdlcPropertyAndExtensionRdlc_Run_PreviewShown()
    begin
        Commit();
        Report.Run(Report::"XLP PS H1");
        Assert.AreEqual('Yes', Seen, 'cell H1_Run');
    end;

    [Test]
    [HandlerFunctions('H1Handler')]
    procedure OwnRdlcPropertyAndExtensionRdlc_RunModal_PreviewShown()
    begin
        Commit();
        Report.RunModal(Report::"XLP PS H1");
        Assert.AreEqual('Yes', Seen, 'cell H1_RunModal');
    end;

    [Test]
    [HandlerFunctions('H2Handler')]
    procedure OwnRenderingRdlcAndExtensionRdlc_Run_PreviewShown()
    begin
        Commit();
        Report.Run(Report::"XLP PS H2");
        Assert.AreEqual('Yes', Seen, 'cell H2_Run');
    end;

    [Test]
    [HandlerFunctions('H2Handler')]
    procedure OwnRenderingRdlcAndExtensionRdlc_RunModal_PreviewShown()
    begin
        Commit();
        Report.RunModal(Report::"XLP PS H2");
        Assert.AreEqual('Yes', Seen, 'cell H2_RunModal');
    end;

    [Test]
    [HandlerFunctions('H3Handler')]
    procedure ExtensionWordPropertyAndTrigger_RunModalWithRequestWindow_PreviewHidden()
    begin
        Commit();
        Report.RunModal(Report::"XLP PS H3", true);
        Assert.AreEqual('No', Seen, 'cell H3_RunModal');
    end;

    [Test]
    [HandlerFunctions('H3Handler')]
    procedure ExtensionWordPropertyAndTrigger_VariableRunModal_PreviewHidden()
    var
        Rep: Report "XLP PS H3";
    begin
        Commit();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Assert.AreEqual('No', Seen, 'cell H3_VariableRunModal');
    end;

    [Test]
    [HandlerFunctions('M1Handler')]
    procedure ExtensionRdlcPropertyOnly_Run_PreviewShown()
    begin
        Commit();
        Report.Run(Report::"XLP PS M1");
        Assert.AreEqual('Yes', Seen, 'cell M1_Run');
    end;

    [Test]
    [HandlerFunctions('M1Handler')]
    procedure ExtensionRdlcPropertyOnly_RunModal_PreviewShown()
    begin
        Commit();
        Report.RunModal(Report::"XLP PS M1");
        Assert.AreEqual('Yes', Seen, 'cell M1_RunModal');
    end;

    [RequestPageHandler]
    procedure H1Handler(var P: TestRequestPage "XLP PS H1")
    begin
        Seen := Format(P.Preview().Visible());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure H2Handler(var P: TestRequestPage "XLP PS H2")
    begin
        Seen := Format(P.Preview().Visible());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure H3Handler(var P: TestRequestPage "XLP PS H3")
    begin
        Seen := Format(P.Preview().Visible());
        P.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure M1Handler(var P: TestRequestPage "XLP PS M1")
    begin
        Seen := Format(P.Preview().Visible());
        P.Cancel().Invoke();
    end;
}
