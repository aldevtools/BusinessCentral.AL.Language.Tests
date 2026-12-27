// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the RSL objects of ReportSelectedLayoutFixtures.al; report "Chart of Accounts"
// Which layout Report.SaveAs renders after Design-time Report Selection.SetSelectedLayout, whether the selection is still held after
// the save, and which reporting events run (al-runner 12252). A layout named broken or bad cannot render.
// BC versions: 27 - 29

codeunit 79503 "RSL Pdf Tests"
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
        Observer.Expect('first', 'ok pdf');
        Observer.Expect('first events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslFirstLayout);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok pdf');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslFirstLayout);');
        Observer.Verify();
    end;

    [Test]
    procedure TwoWorking_SelectSecond()
    begin
        Selection.ClearLayoutSelection();
        Select('RslSecondLayout');
        Save(Report::"RSL Two Working");
        Observer.Expect('first', 'ok pdf');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslSecondLayout::{app},None,Yes);OnPreRendering;OnDocumentReady(No,RslSecondLayout);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok pdf');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslFirstLayout);');
        Observer.Verify();
    end;

    [Test]
    procedure BrokenDefault_NoSelection()
    begin
        Selection.ClearLayoutSelection();
        Save(Report::"RSL Broken Default");
        Observer.Expect('first', 'error rendering');
        Observer.Expect('first events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error rendering');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Verify();
    end;

    [Test]
    procedure WorkingDefault_NoSelection()
    begin
        Selection.ClearLayoutSelection();
        Save(Report::"RSL Working Default");
        Observer.Expect('first', 'ok pdf');
        Observer.Expect('first events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok pdf');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectBroken()
    begin
        Selection.ClearLayoutSelection();
        Select('RslBadLayout');
        Save(Report::"RSL Working Default");
        Observer.Expect('first', 'error rendering');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslBadLayout::{app},None,Yes);OnPreRendering;');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok pdf');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectBroken_NoAppId()
    begin
        Selection.ClearLayoutSelection();
        Selection.SetSelectedLayout('RslBadLayout');
        Save(Report::"RSL Working Default");
        Observer.Expect('first', 'error rendering');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslBadLayout,None,Yes);OnPreRendering;');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok pdf');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectBroken_ThenClear()
    begin
        Selection.ClearLayoutSelection();
        Select('RslBadLayout');
        Selection.ClearLayoutSelection();
        Save(Report::"RSL Working Default");
        Observer.Expect('first', 'ok pdf');
        Observer.Expect('first events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok pdf');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectWorking()
    begin
        Selection.ClearLayoutSelection();
        Select('RslWorkingLayout');
        Save(Report::"RSL Broken Default");
        Observer.Expect('first', 'ok pdf');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslWorkingLayout::{app},None,Yes);OnPreRendering;OnDocumentReady(No,RslWorkingLayout);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error rendering');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Verify();
    end;

    [Test]
    procedure SelectWorking_NoAppId()
    begin
        Selection.ClearLayoutSelection();
        Selection.SetSelectedLayout('RslWorkingLayout');
        Save(Report::"RSL Broken Default");
        Observer.Expect('first', 'ok pdf');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslWorkingLayout,None,Yes);OnPreRendering;OnDocumentReady(No,RslWorkingLayout);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error rendering');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Verify();
    end;

    [Test]
    procedure SelectWorking_EmptyAppId()
    var
        NoApp: Guid;
    begin
        Selection.ClearLayoutSelection();
        Selection.SetSelectedLayout('RslWorkingLayout', NoApp);
        Save(Report::"RSL Broken Default");
        Observer.Expect('first', 'ok pdf');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslWorkingLayout,None,Yes);OnPreRendering;OnDocumentReady(No,RslWorkingLayout);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error rendering');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Verify();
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
        Observer.Expect('first', 'error [ReportNoLayout] Report 79401 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslWorkingLayout::{11111111-2222-3333-4444-555555555555},None,Yes);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error rendering');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Verify();
    end;

    [Test]
    procedure SelectWorking_OtherLetterCase()
    begin
        Selection.ClearLayoutSelection();
        Select('rslworkinglayout');
        Save(Report::"RSL Broken Default");
        Observer.Expect('first', 'error [ReportNoLayout] Report 79401 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('first events', 'SelectReportLayoutCode(rslworkinglayout::{app},None,Yes);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error rendering');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Verify();
    end;

    [Test]
    procedure SelectUnknownName()
    begin
        Selection.ClearLayoutSelection();
        Select('RslNoSuchLayout');
        Save(Report::"RSL Working Default");
        Observer.Expect('first', 'error [ReportNoLayout] Report 79402 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslNoSuchLayout::{app},None,Yes);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok pdf');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectUnknownName_NoAppId()
    begin
        Selection.ClearLayoutSelection();
        Selection.SetSelectedLayout('RslNoSuchLayout');
        Save(Report::"RSL Working Default");
        Observer.Expect('first', 'error [ReportNoLayout] Report 79402 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslNoSuchLayout,None,Yes);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok pdf');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectLayoutOfAnotherReport()
    begin
        Selection.ClearLayoutSelection();
        Select('RslSecondLayout');
        Save(Report::"RSL Broken Default");
        Observer.Expect('first', 'error [ReportNoLayout] Report 79401 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslSecondLayout::{app},None,Yes);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error rendering');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Verify();
    end;

    [Test]
    procedure SelectEmptyName()
    begin
        Selection.ClearLayoutSelection();
        Select('');
        Save(Report::"RSL Broken Default");
        Observer.Expect('first', 'error rendering');
        Observer.Expect('first events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error rendering');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Verify();
    end;

    [Test]
    procedure SelectBroken_ThenWorking()
    begin
        Selection.ClearLayoutSelection();
        Select('RslBadLayout');
        Select('RslGoodLayout');
        Save(Report::"RSL Working Default");
        Observer.Expect('first', 'ok pdf');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslGoodLayout::{app},None,Yes);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok pdf');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectBroken_ThenEmptyName()
    begin
        Selection.ClearLayoutSelection();
        Select('RslBadLayout');
        Select('');
        Save(Report::"RSL Working Default");
        Observer.Expect('first', 'ok pdf');
        Observer.Expect('first events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok pdf');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectTheDefaultLayout()
    begin
        Selection.ClearLayoutSelection();
        Select('RslGoodLayout');
        Save(Report::"RSL Working Default");
        Observer.Expect('first', 'ok pdf');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslGoodLayout::{app},None,Yes);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok pdf');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectTheBrokenDefaultLayout()
    begin
        Selection.ClearLayoutSelection();
        Select('RslBrokenLayout');
        Save(Report::"RSL Broken Default");
        Observer.Expect('first', 'error rendering');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslBrokenLayout::{app},None,Yes);OnPreRendering;');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error rendering');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Verify();
    end;

    [Test]
    procedure Extension_NoSelection()
    begin
        Selection.ClearLayoutSelection();
        Save(Report::"Chart of Accounts");
        Observer.Expect('first', 'ok pdf');
        Observer.Expect('first events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnDocumentReady(No,base);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok pdf');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnDocumentReady(No,base);');
        Observer.Verify();
    end;

    [Test]
    procedure Extension_SelectBroken()
    begin
        Selection.ClearLayoutSelection();
        Select('RslExtBroken');
        Save(Report::"Chart of Accounts");
        Observer.Expect('first', 'error rendering');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslExtBroken::{app},None,Yes);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok pdf');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnDocumentReady(No,base);');
        Observer.Verify();
    end;

    [Test]
    procedure Extension_SelectBroken_NoAppId()
    begin
        Selection.ClearLayoutSelection();
        Selection.SetSelectedLayout('RslExtBroken');
        Save(Report::"Chart of Accounts");
        Observer.Expect('first', 'error rendering');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslExtBroken,None,Yes);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok pdf');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnDocumentReady(No,base);');
        Observer.Verify();
    end;

    [Test]
    procedure Extension_SelectWorking()
    begin
        Selection.ClearLayoutSelection();
        Select('RslExtWorking');
        Save(Report::"Chart of Accounts");
        Observer.Expect('first', 'ok pdf');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslExtWorking::{app},None,Yes);OnDocumentReady(No,RslExtWorking);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok pdf');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnDocumentReady(No,base);');
        Observer.Verify();
    end;

    [Test]
    procedure Extension_SelectBroken_ThenClear()
    begin
        Selection.ClearLayoutSelection();
        Select('RslExtBroken');
        Selection.ClearLayoutSelection();
        Save(Report::"Chart of Accounts");
        Observer.Expect('first', 'ok pdf');
        Observer.Expect('first events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnDocumentReady(No,base);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok pdf');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnDocumentReady(No,base);');
        Observer.Verify();
    end;

    [Test]
    procedure ReturnValue_SelectBroken()
    begin
        Selection.ClearLayoutSelection();
        Select('RslBadLayout');
        Saves.ReturnValueSave(Observer, Report::"RSL Working Default", ReportFormat::Pdf);
        Observer.Expect('returned', 'false empty');
        Observer.Expect('error', 'rendering');
        Observer.Expect('events', 'SelectReportLayoutCode(RslBadLayout::{app},None,Yes);OnPreRendering;');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Verify();
    end;

    [Test]
    procedure ReturnValue_SelectUnknownName()
    begin
        Selection.ClearLayoutSelection();
        Select('RslNoSuchLayout');
        Saves.ReturnValueSave(Observer, Report::"RSL Working Default", ReportFormat::Pdf);
        Observer.Expect('returned', 'false empty');
        Observer.Expect('error', '[ReportNoLayout] Report 79402 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('events', 'SelectReportLayoutCode(RslNoSuchLayout::{app},None,Yes);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Verify();
    end;

    [Test]
    procedure ReturnValue_BrokenDefault()
    begin
        Selection.ClearLayoutSelection();
        Saves.ReturnValueSave(Observer, Report::"RSL Broken Default", ReportFormat::Pdf);
        Observer.Expect('returned', 'false empty');
        Observer.Expect('error', 'rendering');
        Observer.Expect('events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Verify();
    end;

    [Test]
    procedure ReturnValue_SelectWorking()
    begin
        Selection.ClearLayoutSelection();
        Select('RslWorkingLayout');
        Saves.ReturnValueSave(Observer, Report::"RSL Broken Default", ReportFormat::Pdf);
        Observer.Expect('returned', 'true pdf');
        Observer.Expect('error', '[] ');
        Observer.Expect('events', 'SelectReportLayoutCode(RslWorkingLayout::{app},None,Yes);OnPreRendering;OnDocumentReady(No,RslWorkingLayout);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSaveThenPdf_SelectBroken()
    begin
        Selection.ClearLayoutSelection();
        Select('RslBadLayout');
        Saves.OneSave(Observer, 'xml', Report::"RSL Working Default", ReportFormat::Xml);
        Saves.Held(Observer);
        Saves.OneSave(Observer, 'pdf', Report::"RSL Working Default", ReportFormat::Pdf);
        Observer.Expect('xml', 'ok xml');
        Observer.Expect('xml events', 'OnPreRendering;OnDocumentReady(No,);');
        Observer.Expect('held', 'RslBadLayout|{app}');
        Observer.Expect('pdf', 'error rendering');
        Observer.Expect('pdf events', 'SelectReportLayoutCode(RslBadLayout::{app},None,Yes);OnPreRendering;');
        Observer.Verify();
    end;
}

codeunit 79504 "RSL Word Tests"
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
    end;

    [Test]
    procedure BrokenDefault_NoSelection()
    begin
        Save('', Report::"RSL Broken Default");
        Observer.Expect('first', 'error rendering');
        Observer.Expect('first events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error rendering');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Verify();
    end;

    [Test]
    procedure WorkingDefault_NoSelection()
    begin
        Save('', Report::"RSL Working Default");
        Observer.Expect('first', 'ok zip');
        Observer.Expect('first events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok zip');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectWorking()
    begin
        Save('RslWorkingLayout', Report::"RSL Broken Default");
        Observer.Expect('first', 'ok zip');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslWorkingLayout::{app},None,Yes);OnPreRendering;OnDocumentReady(No,RslWorkingLayout);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error rendering');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Verify();
    end;

    [Test]
    procedure SelectBroken()
    begin
        Save('RslBadLayout', Report::"RSL Working Default");
        Observer.Expect('first', 'error rendering');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslBadLayout::{app},None,Yes);OnPreRendering;');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok zip');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectUnknownName()
    begin
        Save('RslNoSuchLayout', Report::"RSL Working Default");
        Observer.Expect('first', 'error [ReportNoLayout] Report 79402 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslNoSuchLayout::{app},None,Yes);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok zip');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Verify();
    end;
}

codeunit 79505 "RSL Excel Tests"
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
    end;

    [Test]
    procedure BrokenDefault_NoSelection()
    begin
        Save('', Report::"RSL Broken Default");
        Observer.Expect('first', 'error rendering');
        Observer.Expect('first events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error rendering');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Verify();
    end;

    [Test]
    procedure WorkingDefault_NoSelection()
    begin
        Save('', Report::"RSL Working Default");
        Observer.Expect('first', 'ok zip');
        Observer.Expect('first events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok zip');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectWorking()
    begin
        Save('RslWorkingLayout', Report::"RSL Broken Default");
        Observer.Expect('first', 'ok zip');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslWorkingLayout::{app},None,Yes);OnPreRendering;OnDocumentReady(No,RslWorkingLayout);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error rendering');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;');
        Observer.Verify();
    end;

    [Test]
    procedure SelectBroken()
    begin
        Save('RslBadLayout', Report::"RSL Working Default");
        Observer.Expect('first', 'error rendering');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslBadLayout::{app},None,Yes);OnPreRendering;');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok zip');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectUnknownName()
    begin
        Save('RslNoSuchLayout', Report::"RSL Working Default");
        Observer.Expect('first', 'error [ReportNoLayout] Report 79402 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslNoSuchLayout::{app},None,Yes);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok zip');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);OnPreRendering;OnDocumentReady(No,RslGoodLayout);');
        Observer.Verify();
    end;
}

codeunit 79506 "RSL Xml Tests"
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
    end;

    [Test]
    procedure BrokenDefault_NoSelection()
    begin
        Save('', Report::"RSL Broken Default");
        Observer.Expect('first', 'ok xml');
        Observer.Expect('first events', 'OnPreRendering;OnDocumentReady(No,);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok xml');
        Observer.Expect('second events', 'OnPreRendering;OnDocumentReady(No,);');
        Observer.Verify();
    end;

    [Test]
    procedure WorkingDefault_NoSelection()
    begin
        Save('', Report::"RSL Working Default");
        Observer.Expect('first', 'ok xml');
        Observer.Expect('first events', 'OnPreRendering;OnDocumentReady(No,);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'ok xml');
        Observer.Expect('second events', 'OnPreRendering;OnDocumentReady(No,);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectWorking()
    begin
        Save('RslWorkingLayout', Report::"RSL Broken Default");
        Observer.Expect('first', 'ok xml');
        Observer.Expect('first events', 'OnPreRendering;OnDocumentReady(No,);');
        Observer.Expect('held', 'RslWorkingLayout|{app}');
        Observer.Expect('second', 'ok xml');
        Observer.Expect('second events', 'OnPreRendering;OnDocumentReady(No,);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectBroken()
    begin
        Save('RslBadLayout', Report::"RSL Working Default");
        Observer.Expect('first', 'ok xml');
        Observer.Expect('first events', 'OnPreRendering;OnDocumentReady(No,);');
        Observer.Expect('held', 'RslBadLayout|{app}');
        Observer.Expect('second', 'ok xml');
        Observer.Expect('second events', 'OnPreRendering;OnDocumentReady(No,);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectUnknownName()
    begin
        Save('RslNoSuchLayout', Report::"RSL Working Default");
        Observer.Expect('first', 'ok xml');
        Observer.Expect('first events', 'OnPreRendering;OnDocumentReady(No,);');
        Observer.Expect('held', 'RslNoSuchLayout|{app}');
        Observer.Expect('second', 'ok xml');
        Observer.Expect('second events', 'OnPreRendering;OnDocumentReady(No,);');
        Observer.Verify();
    end;
}

codeunit 79507 "RSL Html Tests"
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
    end;

    [Test]
    procedure BrokenDefault_NoSelection()
    begin
        Save('', Report::"RSL Broken Default");
        Observer.Expect('first', 'error [ReportUnsupportedFormat] The Html output format is not supported by the current report layout format.');
        Observer.Expect('first events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error [ReportUnsupportedFormat] The Html output format is not supported by the current report layout format.');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);');
        Observer.Verify();
    end;

    [Test]
    procedure WorkingDefault_NoSelection()
    begin
        Save('', Report::"RSL Working Default");
        Observer.Expect('first', 'error [ReportUnsupportedFormat] The Html output format is not supported by the current report layout format.');
        Observer.Expect('first events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error [ReportUnsupportedFormat] The Html output format is not supported by the current report layout format.');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectWorking()
    begin
        Save('RslWorkingLayout', Report::"RSL Broken Default");
        Observer.Expect('first', 'error [ReportUnsupportedFormat] The Html output format is not supported by the current report layout format.');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslWorkingLayout::{app},None,Yes);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error [ReportUnsupportedFormat] The Html output format is not supported by the current report layout format.');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectBroken()
    begin
        Save('RslBadLayout', Report::"RSL Working Default");
        Observer.Expect('first', 'error [ReportUnsupportedFormat] The Html output format is not supported by the current report layout format.');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslBadLayout::{app},None,Yes);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error [ReportUnsupportedFormat] The Html output format is not supported by the current report layout format.');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);');
        Observer.Verify();
    end;

    [Test]
    procedure SelectUnknownName()
    begin
        Save('RslNoSuchLayout', Report::"RSL Working Default");
        Observer.Expect('first', 'error [ReportNoLayout] Report 79402 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('first events', 'SelectReportLayoutCode(RslNoSuchLayout::{app},None,Yes);');
        Observer.Expect('held', '|{00000000-0000-0000-0000-000000000000}');
        Observer.Expect('second', 'error [ReportUnsupportedFormat] The Html output format is not supported by the current report layout format.');
        Observer.Expect('second events', 'SelectReportLayoutCode(,None,No);SelectedBuiltinLayoutType(None);');
        Observer.Verify();
    end;
}
