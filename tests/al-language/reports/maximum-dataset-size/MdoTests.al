// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-maximumdatasetsize-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects of MdoReports.al, MdsObjects.al and MdsReports.al
// Probe: al-runner issue 10589 (report properties). Measured in a standalone app on BC 28.5; 27.5 and 29.0 by the corpus CI.
// Facts:
//   - a trigger of an outer report that runs a report over its MaximumDatasetSize (Report.Run, or Report.SaveAs as a statement) passes
//     the cancel on: Report.SaveAs of the outer report with its result used answers false with the limit error as the last error, as a
//     statement it raises it. The same for every trigger, no layout, an RDLC and a Word layout, a reportextension, Xml, Pdf and Word.
//     An inner SaveAs with its result used answers false and the outer report goes on;
//   - a row that the outer report's trigger wrote before the cancel stays;
//   - OnInitReport: Report.SaveAs(Id, ..) with its result used answers false, SaveAs on a report variable raises, also with its result
//     used. The same for the limit error and for Error('text');
//   - OnPostReport, of the report or of a reportextension: the stream holds the whole output, the same as after a save without an
//     error; after an error in any earlier trigger it holds nothing. The same for the limit error and for Error('text').
// BC versions: 27 - 29

codeunit 61975 "LT MDO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT MDO Log";
        ControlBlob: Codeunit "Temp Blob";
        HasControl: Boolean;
        LimitTxt: Label 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.', Locked = true;

    [Test]
    procedure MDO_None_Xml_Init()
    begin
        Start(Report::"LT MDO Outer None", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Run', false, 'Run statement');
        SaveVariableRaises(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'SaveSt', false, 'SaveAs statement statement');
        SaveVariableRaises(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'SaveSt', false, 'SaveAs statement variable');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'SaveUsed', false, 'SaveAs used statement');
        SaveVariable(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'SaveUsed', false, 'SaveAs used variable');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Err', false, 'Error statement');
        SaveVariableRaises(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=same side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_Pre()
    begin
        Start(Report::"LT MDO Outer None", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Pre', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Pre', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Pre', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Pre', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Pre', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Pre', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_PreDI()
    begin
        Start(Report::"LT MDO Outer None", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'PreDI', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'PreDI', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'PreDI', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'PreDI', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'PreDI', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'PreDI', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_AG1()
    begin
        Start(Report::"LT MDO Outer None", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG1', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG1', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG1', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG1', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG1', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG1', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_AG2()
    begin
        Start(Report::"LT MDO Outer None", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG2', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG2', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG2', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG2', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG2', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG2', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_PostDI()
    begin
        Start(Report::"LT MDO Outer None", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'PostDI', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'PostDI', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'PostDI', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'PostDI', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'PostDI', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'PostDI', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_Post()
    begin
        Start(Report::"LT MDO Outer None", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Run', false, 'Run statement');
        SaveVariable(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'SaveSt', false, 'SaveAs statement statement');
        SaveVariable(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'SaveSt', false, 'SaveAs statement variable');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'SaveUsed', false, 'SaveAs used statement');
        SaveVariable(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'SaveUsed', false, 'SaveAs used variable');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', false, 'Error statement');
        SaveVariable(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=0 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=0 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error variable', 'answer=0 error=plain content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_PreW()
    begin
        Start(Report::"LT MDO Outer None", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Pre', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Pre', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Pre', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Pre', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Pre', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Pre', 'SaveUsed', true, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_AG2W()
    begin
        Start(Report::"LT MDO Outer None", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG2', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG2', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG2', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG2', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG2', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'AG2', 'SaveUsed', true, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_Init()
    begin
        Start(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Init', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Init', 'Run', false, 'Run statement');
        SaveVariableRaises(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Init', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Init', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Init', 'SaveSt', false, 'SaveAs statement statement');
        SaveVariableRaises(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Init', 'SaveSt', false, 'SaveAs statement variable');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Init', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Init', 'SaveUsed', false, 'SaveAs used statement');
        SaveVariable(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Init', 'SaveUsed', false, 'SaveAs used variable');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Init', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Init', 'Err', false, 'Error statement');
        SaveVariableRaises(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Init', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=same side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_Pre()
    begin
        Start(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Pre', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Pre', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Pre', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Pre', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Pre', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Pre', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_PreDI()
    begin
        Start(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'PreDI', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'PreDI', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'PreDI', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'PreDI', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'PreDI', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'PreDI', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre xPre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre xPre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_AG1()
    begin
        Start(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG1', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG1', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG1', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG1', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG1', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG1', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre xPre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre xPre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_AG2()
    begin
        Start(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG2', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG2', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG2', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG2', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG2', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG2', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_PostDI()
    begin
        Start(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'PostDI', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'PostDI', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'PostDI', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'PostDI', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'PostDI', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'PostDI', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_Post()
    begin
        Start(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Run', false, 'Run statement');
        SaveVariable(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'SaveSt', false, 'SaveAs statement statement');
        SaveVariable(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'SaveSt', false, 'SaveAs statement variable');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'SaveUsed', false, 'SaveAs used statement');
        SaveVariable(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'SaveUsed', false, 'SaveAs used variable');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Err', false, 'Error statement');
        SaveVariable(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=0 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=0 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('Error used', 'answer=0 error=plain content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error variable', 'answer=0 error=plain content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_PreW()
    begin
        Start(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Pre', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Pre', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Pre', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Pre', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Pre', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Pre', 'SaveUsed', true, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_AG2W()
    begin
        Start(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG2', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG2', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG2', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG2', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG2', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'AG2', 'SaveUsed', true, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=1 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=1 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=1 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_Init()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Init', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Init', 'Run', false, 'Run statement');
        SaveVariableRaises(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Init', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Init', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Init', 'SaveSt', false, 'SaveAs statement statement');
        SaveVariableRaises(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Init', 'SaveSt', false, 'SaveAs statement variable');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Init', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Init', 'SaveUsed', false, 'SaveAs used statement');
        SaveVariable(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Init', 'SaveUsed', false, 'SaveAs used variable');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Init', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Init', 'Err', false, 'Error statement');
        SaveVariableRaises(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Init', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=same side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_Pre()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Pre', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Pre', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Pre', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Pre', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Pre', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Pre', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_PreDI()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'PreDI', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'PreDI', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'PreDI', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'PreDI', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'PreDI', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'PreDI', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_AG1()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG1', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG1', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG1', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG1', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG1', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG1', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_AG2()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG2', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG2', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG2', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG2', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG2', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG2', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_PostDI()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'PostDI', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'PostDI', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'PostDI', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'PostDI', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'PostDI', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'PostDI', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_Post()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'Run', false, 'Run statement');
        SaveVariable(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'SaveSt', false, 'SaveAs statement statement');
        SaveVariable(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'SaveSt', false, 'SaveAs statement variable');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'SaveUsed', false, 'SaveAs used statement');
        SaveVariable(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'SaveUsed', false, 'SaveAs used variable');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'Err', false, 'Error statement');
        SaveVariable(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=0 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=0 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error variable', 'answer=0 error=plain content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_PreW()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Pre', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Pre', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Pre', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Pre', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Pre', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Pre', 'SaveUsed', true, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_AG2W()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG2', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG2', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG2', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG2', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG2', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'AG2', 'SaveUsed', true, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Pdf_Init()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, false);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Init', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Init', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Init', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Init', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Init', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Init', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Pdf_Pre()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, false);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Pre', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Pre', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Pre', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Pre', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Pre', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Pre', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Pdf_PreDI()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, false);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'PreDI', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'PreDI', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'PreDI', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'PreDI', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'PreDI', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'PreDI', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Pdf_AG1()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, false);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG1', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG1', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG1', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG1', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG1', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG1', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Pdf_AG2()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, false);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG2', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG2', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG2', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG2', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG2', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG2', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Pdf_PostDI()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, false);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'PostDI', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'PostDI', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'PostDI', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'PostDI', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'PostDI', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'PostDI', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Pdf_Post()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, false);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Post', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Post', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Post', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Post', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Post', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Post', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Pdf_PreW()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, false);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Pre', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Pre', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Pre', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Pre', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Pre', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'Pre', 'SaveUsed', true, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Pdf_AG2W()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, false);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG2', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG2', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG2', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG2', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG2', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Pdf, 'AG2', 'SaveUsed', true, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_Init()
    begin
        Start(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Init', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Init', 'Run', false, 'Run statement');
        SaveVariableRaises(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Init', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Init', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Init', 'SaveSt', false, 'SaveAs statement statement');
        SaveVariableRaises(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Init', 'SaveSt', false, 'SaveAs statement variable');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Init', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Init', 'SaveUsed', false, 'SaveAs used statement');
        SaveVariable(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Init', 'SaveUsed', false, 'SaveAs used variable');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Init', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Init', 'Err', false, 'Error statement');
        SaveVariableRaises(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Init', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=same side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_Pre()
    begin
        Start(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Pre', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Pre', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Pre', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Pre', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Pre', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Pre', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_PreDI()
    begin
        Start(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'PreDI', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'PreDI', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'PreDI', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'PreDI', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'PreDI', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'PreDI', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre xPre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre xPre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_AG1()
    begin
        Start(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG1', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG1', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG1', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG1', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG1', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG1', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre xPre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre xPre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_AG2()
    begin
        Start(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG2', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG2', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG2', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG2', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG2', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG2', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_PostDI()
    begin
        Start(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'PostDI', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'PostDI', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'PostDI', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'PostDI', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'PostDI', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'PostDI', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_Post()
    begin
        Start(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'Run', false, 'Run statement');
        SaveVariable(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'SaveSt', false, 'SaveAs statement statement');
        SaveVariable(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'SaveSt', false, 'SaveAs statement variable');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'SaveUsed', false, 'SaveAs used statement');
        SaveVariable(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'SaveUsed', false, 'SaveAs used variable');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'Err', false, 'Error statement');
        SaveVariable(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=0 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=0 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('Error used', 'answer=0 error=plain content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error variable', 'answer=0 error=plain content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_PreW()
    begin
        Start(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Pre', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Pre', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Pre', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Pre', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Pre', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Pre', 'SaveUsed', true, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_AG2W()
    begin
        Start(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG2', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG2', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG2', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG2', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG2', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'AG2', 'SaveUsed', true, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=1 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=1 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=1 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_Init()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Init', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Init', 'Run', false, 'Run statement');
        SaveVariableRaises(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Init', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Init', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Init', 'SaveSt', false, 'SaveAs statement statement');
        SaveVariableRaises(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Init', 'SaveSt', false, 'SaveAs statement variable');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Init', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Init', 'SaveUsed', false, 'SaveAs used statement');
        SaveVariable(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Init', 'SaveUsed', false, 'SaveAs used variable');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Init', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Init', 'Err', false, 'Error statement');
        SaveVariableRaises(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Init', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=same side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_Pre()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Pre', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Pre', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Pre', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Pre', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Pre', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Pre', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_PreDI()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'PreDI', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'PreDI', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'PreDI', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'PreDI', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'PreDI', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'PreDI', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_AG1()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG1', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG1', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG1', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG1', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG1', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG1', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_AG2()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG2', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG2', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG2', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG2', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG2', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG2', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_PostDI()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'PostDI', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'PostDI', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'PostDI', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'PostDI', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'PostDI', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'PostDI', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_Post()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'Run', false, 'Run statement');
        SaveVariable(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'SaveSt', false, 'SaveAs statement statement');
        SaveVariable(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'SaveSt', false, 'SaveAs statement variable');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'SaveUsed', false, 'SaveAs used statement');
        SaveVariable(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'SaveUsed', false, 'SaveAs used variable');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'Err', false, 'Error statement');
        SaveVariable(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=0 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=0 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error variable', 'answer=0 error=plain content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_PreW()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Pre', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Pre', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Pre', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Pre', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Pre', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Pre', 'SaveUsed', true, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_AG2W()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Xml, false);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG2', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG2', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG2', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG2', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG2', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'AG2', 'SaveUsed', true, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Word_Init()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Word, true);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Init', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Init', 'Run', false, 'Run statement');
        SaveVariableRaises(Report::"LT MDO Outer Word", ReportFormat::Word, 'Init', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Init', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Init', 'SaveSt', false, 'SaveAs statement statement');
        SaveVariableRaises(Report::"LT MDO Outer Word", ReportFormat::Word, 'Init', 'SaveSt', false, 'SaveAs statement variable');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Init', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Init', 'SaveUsed', false, 'SaveAs used statement');
        SaveVariable(Report::"LT MDO Outer Word", ReportFormat::Word, 'Init', 'SaveUsed', false, 'SaveAs used variable');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Init', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Init', 'Err', false, 'Error statement');
        SaveVariableRaises(Report::"LT MDO Outer Word", ReportFormat::Word, 'Init', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=same side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Word_Pre()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Word, false);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Pre', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Pre', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Pre', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Pre', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Pre', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Pre', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Word_PreDI()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Word, false);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'PreDI', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'PreDI', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'PreDI', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'PreDI', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'PreDI', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'PreDI', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Word_AG1()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Word, false);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG1', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG1', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG1', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG1', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG1', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG1', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Word_AG2()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Word, false);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG2', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG2', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG2', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG2', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG2', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG2', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Word_PostDI()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Word, false);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'PostDI', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'PostDI', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'PostDI', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'PostDI', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'PostDI', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'PostDI', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Word_Post()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Word, true);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Run', false, 'Run statement');
        SaveVariable(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'SaveSt', false, 'SaveAs statement statement');
        SaveVariable(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'SaveSt', false, 'SaveAs statement variable');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'SaveUsed', false, 'SaveAs used statement');
        SaveVariable(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'SaveUsed', false, 'SaveAs used variable');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Err', false, 'Error statement');
        SaveVariable(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=0 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=0 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error variable', 'answer=0 error=plain content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Word_PreW()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Word, false);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Pre', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Pre', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Pre', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Pre', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Pre', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Pre', 'SaveUsed', true, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Word_AG2W()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Word, false);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG2', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG2', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG2', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG2', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG2', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'AG2', 'SaveUsed', true, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_PostW()
    begin
        Start(Report::"LT MDO Outer None", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', true, 'Error used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', true, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=same side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=same side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=same side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=same side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_PostW()
    begin
        Start(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Err', true, 'Error used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Err', true, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=same side=1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=same side=1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=same side=1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('Error used', 'answer=0 error=plain content=same side=1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_xPre()
    begin
        Start(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPre', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPre', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPre', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPre', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPre', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPre', 'SaveUsed', false, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPre', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPre', 'Err', false, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=same side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=same side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init Pre xPre ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init Pre xPre ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_xPost()
    begin
        Start(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'SaveUsed', false, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'Err', false, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_PostW()
    begin
        Start(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'Err', true, 'Error used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'Err', true, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=same side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=same side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=same side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=same side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_PostW()
    begin
        Start(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'Err', true, 'Error used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'Err', true, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=same side=1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=same side=1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=same side=1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('Error used', 'answer=0 error=plain content=same side=1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_xPre()
    begin
        Start(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPre', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPre', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPre', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPre', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPre', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPre', 'SaveUsed', false, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPre', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPre', 'Err', false, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=same side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=same side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init Pre xPre ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init Pre xPre ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_xPost()
    begin
        Start(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPost', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPost', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPost', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPost', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPost', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPost', 'SaveUsed', false, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPost', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPost', 'Err', false, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=same side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_PostW()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Xml, true);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'Err', true, 'Error used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'Err', true, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=same side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=same side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=same side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=same side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Word_PostW()
    begin
        Start(Report::"LT MDO Outer Word", ReportFormat::Word, true);
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'SaveUsed', true, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Err', true, 'Error used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Err', true, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=same side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=same side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=same side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=same side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=same side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    local procedure Start(ReportId: Integer; Fmt: ReportFormat; Control: Boolean)
    var
        OutS: OutStream;
    begin
        Prepare('', '', false);
        Clear(ControlBlob);
        HasControl := Control;
        if not Control then
            exit;
        ControlBlob.CreateOutStream(OutS);
        if not Report.SaveAs(ReportId, '', Fmt, OutS) then
            Error('the control save failed: %1', GetLastErrorText());
    end;

    local procedure Prepare(At: Text; Act: Text; Write: Boolean)
    var
        Row: Record "LT MDS Row";
        Side: Record "LT MDS Side";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Tries: Integer;
        i: Integer;
    begin
        Row.DeleteAll();
        Side.DeleteAll();
        for i := 1 to 3 do begin
            Row.Id := i;
            Row.Insert();
        end;
        Commit();
        // The report run after a limit error can fail with the same error once more (LT MDS Tests).
        TempBlob.CreateOutStream(OutS);
        while (not Report.SaveAs(Report::"LT MDS None", '', ReportFormat::Xml, OutS)) and (Tries < 9) do
            Tries += 1;
        Log.Plan(At, Act, Write);
        ClearLastError();
    end;

    local procedure SaveUsed(ReportId: Integer; Fmt: ReportFormat; At: Text; Act: Text; Write: Boolean; Name: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Ok: Boolean;
    begin
        Prepare(At, Act, Write);
        TempBlob.CreateOutStream(OutS);
        Ok := Report.SaveAs(ReportId, '', Fmt, OutS);
        Note(Name, Format(Ok, 0, 2), TempBlob);
    end;

    local procedure SaveStatement(ReportId: Integer; Fmt: ReportFormat; At: Text; Act: Text; Write: Boolean; Name: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Prepare(At, Act, Write);
        TempBlob.CreateOutStream(OutS);
        asserterror SaveThenStop(ReportId, Fmt, OutS);
        Note(Name, 'raised', TempBlob);
    end;

    local procedure SaveThenStop(ReportId: Integer; Fmt: ReportFormat; var OutS: OutStream)
    begin
        Report.SaveAs(ReportId, '', Fmt, OutS);
        Error('no error');
    end;

    local procedure SaveVariable(ReportId: Integer; Fmt: ReportFormat; At: Text; Act: Text; Write: Boolean; Name: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Ok: Boolean;
    begin
        Prepare(At, Act, Write);
        TempBlob.CreateOutStream(OutS);
        Ok := SaveByVariable(ReportId, Fmt, OutS);
        Note(Name, Format(Ok, 0, 2), TempBlob);
    end;

    local procedure SaveVariableRaises(ReportId: Integer; Fmt: ReportFormat; At: Text; Act: Text; Write: Boolean; Name: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Prepare(At, Act, Write);
        TempBlob.CreateOutStream(OutS);
        asserterror SaveVariableThenStop(ReportId, Fmt, OutS);
        Note(Name, 'raised', TempBlob);
    end;

    local procedure SaveVariableThenStop(ReportId: Integer; Fmt: ReportFormat; var OutS: OutStream)
    begin
        if SaveByVariable(ReportId, Fmt, OutS) then
            Error('no error');
        Error('no error, answer false');
    end;

    local procedure SaveByVariable(ReportId: Integer; Fmt: ReportFormat; var OutS: OutStream): Boolean
    var
        Rep0: Report "LT MDO Outer None";
        Rep1: Report "LT MDO Outer NoneExt";
        Rep2: Report "LT MDO Outer Rdlc";
        Rep3: Report "LT MDO Outer RdlcExt";
        Rep4: Report "LT MDO Outer Word";
    begin
        case ReportId of
            Report::"LT MDO Outer None":
                exit(Rep0.SaveAs('', Fmt, OutS));
            Report::"LT MDO Outer NoneExt":
                exit(Rep1.SaveAs('', Fmt, OutS));
            Report::"LT MDO Outer Rdlc":
                exit(Rep2.SaveAs('', Fmt, OutS));
            Report::"LT MDO Outer RdlcExt":
                exit(Rep3.SaveAs('', Fmt, OutS));
            Report::"LT MDO Outer Word":
                exit(Rep4.SaveAs('', Fmt, OutS));
        end;
    end;

    local procedure Note(Name: Text; Answer: Text; var TempBlob: Codeunit "Temp Blob")
    var
        Side: Record "LT MDS Side";
        ErrorText: Text;
        Content: Text;
    begin
        ErrorText := GetLastErrorText();
        case true of
            (ErrorText = LimitTxt) and (GetLastErrorCode() = 'AL:OperationCanceled'):
                ErrorText := 'limit';
            ErrorText = '':
                ErrorText := '-';
            (ErrorText = 'no error') and (Answer = 'raised'):
                begin
                    ErrorText := '-';
                    Answer := '1';
                end;
        end;
        Content := '-';
        if TempBlob.HasValue() then
            Content := 'value';
        if TempBlob.HasValue() and HasControl then
            if AsBase64(TempBlob) = AsBase64(ControlBlob) then
                Content := 'same';
        Observer.Observe(Name, 'answer=' + Answer + ' error=' + ErrorText + ' content=' + Content + ' side=' + Format(Side.Count()) + ' log=' + Log.Take());
    end;

    local procedure AsBase64(var TempBlob: Codeunit "Temp Blob"): Text
    var
        Base64Convert: Codeunit "Base64 Convert";
        InS: InStream;
    begin
        TempBlob.CreateInStream(InS);
        exit(Base64Convert.ToBase64(InS));
    end;
}
