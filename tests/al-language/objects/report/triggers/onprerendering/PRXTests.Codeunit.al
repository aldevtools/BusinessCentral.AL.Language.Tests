// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: PrxXaObjects.al, PrxX{b,c,d}Objects.al, "Probe Observer"
// Facts: the order of OnPreRendering between reportextensions of different apps: a dependency before its dependent,
// independent apps by app id ascending, inside one app by object id. The rule was observed on a local BC 28.5 with a
// standalone set of apps; this file applies it to the corpus's XApp A, B, C and D.
codeunit 69609 "PRX Order Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "PRX Log";

    [Test]
    procedure DependencyWithHigherObjectId_RunsBeforeDependent()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit System.Utilities."Temp Blob";
        OutStr: OutStream;
    begin
        Log.Init();
        TempBlob.CreateOutStream(OutStr);
        Report.SaveAs(Report::"PRX Dlo", '', ReportFormat::Xml, OutStr);
        Observer.Observe('order', Log.Take());
        Observer.Expect('order', 'base[];D54163["base"];C54140["base","D54163"];');
        Observer.Verify();
    end;

    [Test]
    procedure DependencyWithLowerObjectId_RunsBeforeDependent()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit System.Utilities."Temp Blob";
        OutStr: OutStream;
    begin
        Log.Init();
        TempBlob.CreateOutStream(OutStr);
        Report.SaveAs(Report::"PRX Dhi", '', ReportFormat::Xml, OutStr);
        Observer.Observe('order', Log.Take());
        Observer.Expect('order', 'base[];D54164["base"];C79960["base","D54164"];');
        Observer.Verify();
    end;

    [Test]
    procedure IndependentApps_LowerAppIdFirst_LowerObjectId()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit System.Utilities."Temp Blob";
        OutStr: OutStream;
    begin
        Log.Init();
        TempBlob.CreateOutStream(OutStr);
        Report.SaveAs(Report::"PRX Ind1", '', ReportFormat::Xml, OutStr);
        Observer.Observe('order', Log.Take());
        Observer.Expect('order', 'base[];B54122["base"];D54165["base","B54122"];');
        Observer.Verify();
    end;

    [Test]
    procedure IndependentApps_LowerAppIdFirst_HigherObjectId()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit System.Utilities."Temp Blob";
        OutStr: OutStream;
    begin
        Log.Init();
        TempBlob.CreateOutStream(OutStr);
        Report.SaveAs(Report::"PRX Ind2", '', ReportFormat::Xml, OutStr);
        Observer.Observe('order', Log.Take());
        Observer.Expect('order', 'base[];B93982["base"];D54166["base","B93982"];');
        Observer.Verify();
    end;

    [Test]
    procedure TwoExtensionsInTwoApps_ByAppThenObjectId()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit System.Utilities."Temp Blob";
        OutStr: OutStream;
    begin
        Log.Init();
        TempBlob.CreateOutStream(OutStr);
        Report.SaveAs(Report::"PRX Mix", '', ReportFormat::Xml, OutStr);
        Observer.Observe('order', Log.Take());
        Observer.Expect('order', 'base[];B54121["base"];B93981["base","B54121"];D54161["base","B54121","B93981"];D56308["base","B54121","B93981","D54161"];');
        Observer.Verify();
    end;
}
