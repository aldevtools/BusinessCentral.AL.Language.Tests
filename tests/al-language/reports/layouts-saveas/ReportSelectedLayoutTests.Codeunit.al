// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the RSL objects of ReportSelectedLayoutFixtures.al; report "Chart of Accounts"
// Which layout Report.SaveAs renders after Design-time Report Selection.SetSelectedLayout, whether the selection is still held after
// the save, and which reporting events run (al-runner 12252). A layout named broken or bad cannot render.
// BC versions: 27 - 29

codeunit 79403 "RSL Pdf Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Saves: Codeunit "RSL Saves";
        Log: Codeunit "RSL Log";
        Selection: Codeunit "Design-time Report Selection";

    local procedure Save(ReportId: Integer)
    begin
        Saves.TwoSaves(Observer, ReportId, ReportFormat::Pdf);
        Observer.Finish();
    end;

    local procedure Select(LayoutName: Text[250])
    begin
        Selection.SetSelectedLayout(LayoutName, Log.AppId());
    end;

    [Test]
    procedure TwoWorking_NoSelection()
    begin
        Selection.ClearLayoutSelection();
        Save(Report::"RSL Two Working");
    end;

    [Test]
    procedure TwoWorking_SelectSecond()
    begin
        Selection.ClearLayoutSelection();
        Select('RslSecondLayout');
        Save(Report::"RSL Two Working");
    end;

    [Test]
    procedure BrokenDefault_NoSelection()
    begin
        Selection.ClearLayoutSelection();
        Save(Report::"RSL Broken Default");
    end;

    [Test]
    procedure WorkingDefault_NoSelection()
    begin
        Selection.ClearLayoutSelection();
        Save(Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectBroken()
    begin
        Selection.ClearLayoutSelection();
        Select('RslBadLayout');
        Save(Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectBroken_NoAppId()
    begin
        Selection.ClearLayoutSelection();
        Selection.SetSelectedLayout('RslBadLayout');
        Save(Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectBroken_ThenClear()
    begin
        Selection.ClearLayoutSelection();
        Select('RslBadLayout');
        Selection.ClearLayoutSelection();
        Save(Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectWorking()
    begin
        Selection.ClearLayoutSelection();
        Select('RslWorkingLayout');
        Save(Report::"RSL Broken Default");
    end;

    [Test]
    procedure SelectWorking_NoAppId()
    begin
        Selection.ClearLayoutSelection();
        Selection.SetSelectedLayout('RslWorkingLayout');
        Save(Report::"RSL Broken Default");
    end;

    [Test]
    procedure SelectWorking_EmptyAppId()
    var
        NoApp: Guid;
    begin
        Selection.ClearLayoutSelection();
        Selection.SetSelectedLayout('RslWorkingLayout', NoApp);
        Save(Report::"RSL Broken Default");
    end;

    [Test]
    procedure SelectWorking_OtherAppId()
    var
        OtherApp: Guid;
    begin
        Selection.ClearLayoutSelection();
        Evaluate(OtherApp, '{11111111-2222-3333-4444-555555555555}');
        Selection.SetSelectedLayout('RslWorkingLayout', OtherApp);
        Save(Report::"RSL Broken Default");
    end;

    [Test]
    procedure SelectWorking_OtherLetterCase()
    begin
        Selection.ClearLayoutSelection();
        Select('rslworkinglayout');
        Save(Report::"RSL Broken Default");
    end;

    [Test]
    procedure SelectUnknownName()
    begin
        Selection.ClearLayoutSelection();
        Select('RslNoSuchLayout');
        Save(Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectUnknownName_NoAppId()
    begin
        Selection.ClearLayoutSelection();
        Selection.SetSelectedLayout('RslNoSuchLayout');
        Save(Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectLayoutOfAnotherReport()
    begin
        Selection.ClearLayoutSelection();
        Select('RslSecondLayout');
        Save(Report::"RSL Broken Default");
    end;

    [Test]
    procedure SelectEmptyName()
    begin
        Selection.ClearLayoutSelection();
        Select('');
        Save(Report::"RSL Broken Default");
    end;

    [Test]
    procedure SelectBroken_ThenWorking()
    begin
        Selection.ClearLayoutSelection();
        Select('RslBadLayout');
        Select('RslGoodLayout');
        Save(Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectBroken_ThenEmptyName()
    begin
        Selection.ClearLayoutSelection();
        Select('RslBadLayout');
        Select('');
        Save(Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectTheDefaultLayout()
    begin
        Selection.ClearLayoutSelection();
        Select('RslGoodLayout');
        Save(Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectTheBrokenDefaultLayout()
    begin
        Selection.ClearLayoutSelection();
        Select('RslBrokenLayout');
        Save(Report::"RSL Broken Default");
    end;

    [Test]
    procedure Extension_NoSelection()
    begin
        Selection.ClearLayoutSelection();
        Save(Report::"Chart of Accounts");
    end;

    [Test]
    procedure Extension_SelectBroken()
    begin
        Selection.ClearLayoutSelection();
        Select('RslExtBroken');
        Save(Report::"Chart of Accounts");
    end;

    [Test]
    procedure Extension_SelectBroken_NoAppId()
    begin
        Selection.ClearLayoutSelection();
        Selection.SetSelectedLayout('RslExtBroken');
        Save(Report::"Chart of Accounts");
    end;

    [Test]
    procedure Extension_SelectWorking()
    begin
        Selection.ClearLayoutSelection();
        Select('RslExtWorking');
        Save(Report::"Chart of Accounts");
    end;

    [Test]
    procedure Extension_SelectBroken_ThenClear()
    begin
        Selection.ClearLayoutSelection();
        Select('RslExtBroken');
        Selection.ClearLayoutSelection();
        Save(Report::"Chart of Accounts");
    end;

    [Test]
    procedure ReturnValue_SelectBroken()
    begin
        Selection.ClearLayoutSelection();
        Select('RslBadLayout');
        Saves.ReturnValueSave(Observer, Report::"RSL Working Default", ReportFormat::Pdf);
        Observer.Finish();
    end;

    [Test]
    procedure ReturnValue_SelectUnknownName()
    begin
        Selection.ClearLayoutSelection();
        Select('RslNoSuchLayout');
        Saves.ReturnValueSave(Observer, Report::"RSL Working Default", ReportFormat::Pdf);
        Observer.Finish();
    end;

    [Test]
    procedure ReturnValue_BrokenDefault()
    begin
        Selection.ClearLayoutSelection();
        Saves.ReturnValueSave(Observer, Report::"RSL Broken Default", ReportFormat::Pdf);
        Observer.Finish();
    end;

    [Test]
    procedure ReturnValue_SelectWorking()
    begin
        Selection.ClearLayoutSelection();
        Select('RslWorkingLayout');
        Saves.ReturnValueSave(Observer, Report::"RSL Broken Default", ReportFormat::Pdf);
        Observer.Finish();
    end;

    [Test]
    procedure XmlSaveThenPdf_SelectBroken()
    begin
        Selection.ClearLayoutSelection();
        Select('RslBadLayout');
        Saves.OneSave(Observer, 'xml', Report::"RSL Working Default", ReportFormat::Xml);
        Saves.Held(Observer);
        Saves.OneSave(Observer, 'pdf', Report::"RSL Working Default", ReportFormat::Pdf);
        Observer.Finish();
    end;
}

codeunit 79404 "RSL Word Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Saves: Codeunit "RSL Saves";
        Log: Codeunit "RSL Log";
        Selection: Codeunit "Design-time Report Selection";

    local procedure Save(LayoutName: Text[250]; ReportId: Integer)
    begin
        Selection.ClearLayoutSelection();
        if LayoutName <> '' then
            Selection.SetSelectedLayout(LayoutName, Log.AppId());
        Saves.TwoSaves(Observer, ReportId, ReportFormat::Word);
        Observer.Finish();
    end;

    [Test]
    procedure BrokenDefault_NoSelection()
    begin
        Save('', Report::"RSL Broken Default");
    end;

    [Test]
    procedure WorkingDefault_NoSelection()
    begin
        Save('', Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectWorking()
    begin
        Save('RslWorkingLayout', Report::"RSL Broken Default");
    end;

    [Test]
    procedure SelectBroken()
    begin
        Save('RslBadLayout', Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectUnknownName()
    begin
        Save('RslNoSuchLayout', Report::"RSL Working Default");
    end;
}

codeunit 79405 "RSL Excel Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Saves: Codeunit "RSL Saves";
        Log: Codeunit "RSL Log";
        Selection: Codeunit "Design-time Report Selection";

    local procedure Save(LayoutName: Text[250]; ReportId: Integer)
    begin
        Selection.ClearLayoutSelection();
        if LayoutName <> '' then
            Selection.SetSelectedLayout(LayoutName, Log.AppId());
        Saves.TwoSaves(Observer, ReportId, ReportFormat::Excel);
        Observer.Finish();
    end;

    [Test]
    procedure BrokenDefault_NoSelection()
    begin
        Save('', Report::"RSL Broken Default");
    end;

    [Test]
    procedure WorkingDefault_NoSelection()
    begin
        Save('', Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectWorking()
    begin
        Save('RslWorkingLayout', Report::"RSL Broken Default");
    end;

    [Test]
    procedure SelectBroken()
    begin
        Save('RslBadLayout', Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectUnknownName()
    begin
        Save('RslNoSuchLayout', Report::"RSL Working Default");
    end;
}

codeunit 79406 "RSL Xml Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Saves: Codeunit "RSL Saves";
        Log: Codeunit "RSL Log";
        Selection: Codeunit "Design-time Report Selection";

    local procedure Save(LayoutName: Text[250]; ReportId: Integer)
    begin
        Selection.ClearLayoutSelection();
        if LayoutName <> '' then
            Selection.SetSelectedLayout(LayoutName, Log.AppId());
        Saves.TwoSaves(Observer, ReportId, ReportFormat::Xml);
        Observer.Finish();
    end;

    [Test]
    procedure BrokenDefault_NoSelection()
    begin
        Save('', Report::"RSL Broken Default");
    end;

    [Test]
    procedure WorkingDefault_NoSelection()
    begin
        Save('', Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectWorking()
    begin
        Save('RslWorkingLayout', Report::"RSL Broken Default");
    end;

    [Test]
    procedure SelectBroken()
    begin
        Save('RslBadLayout', Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectUnknownName()
    begin
        Save('RslNoSuchLayout', Report::"RSL Working Default");
    end;
}

codeunit 79407 "RSL Html Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Saves: Codeunit "RSL Saves";
        Log: Codeunit "RSL Log";
        Selection: Codeunit "Design-time Report Selection";

    local procedure Save(LayoutName: Text[250]; ReportId: Integer)
    begin
        Selection.ClearLayoutSelection();
        if LayoutName <> '' then
            Selection.SetSelectedLayout(LayoutName, Log.AppId());
        Saves.TwoSaves(Observer, ReportId, ReportFormat::Html);
        Observer.Finish();
    end;

    [Test]
    procedure BrokenDefault_NoSelection()
    begin
        Save('', Report::"RSL Broken Default");
    end;

    [Test]
    procedure WorkingDefault_NoSelection()
    begin
        Save('', Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectWorking()
    begin
        Save('RslWorkingLayout', Report::"RSL Broken Default");
    end;

    [Test]
    procedure SelectBroken()
    begin
        Save('RslBadLayout', Report::"RSL Working Default");
    end;

    [Test]
    procedure SelectUnknownName()
    begin
        Save('RslNoSuchLayout', Report::"RSL Working Default");
    end;
}
