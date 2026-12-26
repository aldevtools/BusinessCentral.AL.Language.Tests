// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-maximumdatasetsize-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects of MdoReports.al, MdsObjects.al and MdsReports.al
// Probe: al-runner issue 10589 (report properties). Measured in a standalone app on BC 28.5; the corpus CI legs run BC 27, 28 and 29.
// Facts:
//   - a trigger of an outer report that runs a report over its MaximumDatasetSize (Report.Run, or Report.SaveAs as a statement) passes
//     the cancel on: Report.SaveAs of the outer report with its result used answers false with the limit error as the last error, as a
//     statement it raises it. The same for every trigger, no layout, an RDLC and a Word layout, a reportextension, Xml, Pdf and Word.
//     An inner SaveAs with its result used answers false and the outer report goes on;
//   - a row that the outer report's trigger wrote before the cancel stays;
//   - OnInitReport: Report.SaveAs(Id, ..) with its result used answers false, SaveAs on a report variable raises, also with its result
//     used. The same for the limit error and for Error('text').
//     A report without a layout saved as Pdf, Word, Excel or Html and a processing-only report saved as Xml answer the same.
//   - OnPostReport, of the report or of a reportextension: the stream holds the output: as Xml every row of the dataset (the Id column
//     of each data item, read out of the Xml), in the other formats it is not empty. After an error in any earlier trigger it is empty.
//     The same for the limit error and for Error('text').
//   Two saves of one report without an error differ in the bytes of Xml (date and time, SystemId of a row), Word and Pdf, so the rest of
//   the content is not asserted.
//   - a trigger's Error('text') under a used result (not on a report variable in OnInitReport, which raises) rolls nothing back:
//     a row that the trigger or the caller inserted and did not commit is still there and the write transaction is still open;
//     the next error rolls both back. A SaveAs statement raises and rolls both back. A row that the trigger committed stays;
//   - an Excel default layout saved as Xml answers as the other layouts: the stream holds every row after an OnPostReport error.
// BC versions: 27 - 29

codeunit 61979 "LT MDO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT MDO Log";
        LimitTxt: Label 'The operation has been canceled because the number of processed rows exceeded the maximum allowed number of rows (2). Refine your filters to include less data and try again.', Locked = true;

    [Test]
    procedure MDO_None_Xml_Init()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_Pre()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_PreDI()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_AG1()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_AG2()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_PostDI()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_Post()
    begin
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
        Observer.Expect('Run used', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error variable', 'answer=0 error=plain content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_PreW()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_AG2W()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_Init()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_Pre()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_PreDI()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_AG1()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_AG2()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_PostDI()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_Post()
    begin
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
        Observer.Expect('Run used', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error variable', 'answer=0 error=plain content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_PreW()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_AG2W()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=1 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_Init()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_Pre()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_PreDI()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_AG1()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_AG2()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_PostDI()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_Post()
    begin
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
        Observer.Expect('Run used', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error variable', 'answer=0 error=plain content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_PreW()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_AG2W()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Pdf_Init()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_Pre()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_PreDI()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_AG1()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_AG2()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_PostDI()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_Post()
    begin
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
        Observer.Expect('Run used', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error variable', 'answer=0 error=plain content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_PreW()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_AG2W()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=1 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_Init()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_Pre()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_PreDI()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_AG1()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_AG2()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_PostDI()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_Post()
    begin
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
        Observer.Expect('Run used', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error variable', 'answer=0 error=plain content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_PreW()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=1 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_AG2W()
    begin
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
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=1 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Word_Init()
    begin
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
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=value side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Word_Pre()
    begin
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
        Observer.Expect('Run used', 'answer=0 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=0 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=0 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used variable', 'answer=1 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error variable', 'answer=0 error=plain content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Word_PreW()
    begin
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
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', true, 'Error used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', true, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=rows 1 2 3 side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=rows 1 2 3 side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_PostW()
    begin
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Err', true, 'Error used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Err', true, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=rows 1 2 3 side=1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=rows 1 2 3 side=1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 side=1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_xPre()
    begin
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPre', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPre', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPre', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPre', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPre', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPre', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_xPre_Error()
    begin
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPre', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPre', 'Err', false, 'Error statement');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init Pre xPre ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init Pre xPre ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_xPost()
    begin
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'SaveUsed', false, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'Err', false, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Rdlc_Xml_PostW()
    begin
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'Err', true, 'Error used');
        SaveStatement(Report::"LT MDO Outer Rdlc", ReportFormat::Xml, 'Post', 'Err', true, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=rows 1 2 3 side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=rows 1 2 3 side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_PostW()
    begin
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'Err', true, 'Error used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'Post', 'Err', true, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=rows 1 2 3 side=1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=rows 1 2 3 side=1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after xPost ');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 side=1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_xPre()
    begin
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPre', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPre', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPre', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPre', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPre', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPre', 'SaveUsed', false, 'SaveAs used statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_xPre_Error()
    begin
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPre', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPre', 'Err', false, 'Error statement');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init Pre xPre ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init Pre xPre ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_RdlcExt_Xml_xPost()
    begin
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPost', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPost', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPost', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPost', 'SaveSt', false, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPost', 'SaveUsed', false, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPost', 'SaveUsed', false, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPost', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer RdlcExt", ReportFormat::Xml, 'xPost', 'Err', false, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=rows 1 2 3 side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Xml_PostW()
    begin
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'SaveUsed', true, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'Err', true, 'Error used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Xml, 'Post', 'Err', true, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=rows 1 2 3 side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=rows 1 2 3 side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=rows 1 2 3 side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=rows 1 2 3 side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Word_PostW()
    begin
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Run', true, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Run', true, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'SaveSt', true, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'SaveSt', true, 'SaveAs statement statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'SaveUsed', true, 'SaveAs used used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'SaveUsed', true, 'SaveAs used statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Err', true, 'Error used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Err', true, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=value side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=value side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs used used', 'answer=1 error=limit content=value side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('SaveAs used statement', 'answer=1 error=- content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 inner=0[AL:OperationCanceled] after ');
        Observer.Expect('Error used', 'answer=0 error=plain content=value side=1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Proc_Xml_Init()
    begin
        SaveUsed(Report::"LT MDO Outer Proc", ReportFormat::Xml, 'Init', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Proc", ReportFormat::Xml, 'Init', 'Run', false, 'Run statement');
        SaveVariableRaises(Report::"LT MDO Outer Proc", ReportFormat::Xml, 'Init', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer Proc", ReportFormat::Xml, 'Init', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer Proc", ReportFormat::Xml, 'Init', 'Err', false, 'Error statement');
        SaveVariableRaises(Report::"LT MDO Outer Proc", ReportFormat::Xml, 'Init', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Pdf_Init()
    begin
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Pdf, 'Init', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Pdf, 'Init', 'Run', false, 'Run statement');
        SaveVariableRaises(Report::"LT MDO Outer None", ReportFormat::Pdf, 'Init', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Pdf, 'Init', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Pdf, 'Init', 'SaveSt', false, 'SaveAs statement statement');
        SaveVariableRaises(Report::"LT MDO Outer None", ReportFormat::Pdf, 'Init', 'SaveSt', false, 'SaveAs statement variable');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Pdf, 'Init', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Pdf, 'Init', 'Err', false, 'Error statement');
        SaveVariableRaises(Report::"LT MDO Outer None", ReportFormat::Pdf, 'Init', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Word_Init()
    begin
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Word, 'Init', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Word, 'Init', 'Run', false, 'Run statement');
        SaveVariableRaises(Report::"LT MDO Outer None", ReportFormat::Word, 'Init', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Word, 'Init', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Word, 'Init', 'SaveSt', false, 'SaveAs statement statement');
        SaveVariableRaises(Report::"LT MDO Outer None", ReportFormat::Word, 'Init', 'SaveSt', false, 'SaveAs statement variable');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Word, 'Init', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Word, 'Init', 'Err', false, 'Error statement');
        SaveVariableRaises(Report::"LT MDO Outer None", ReportFormat::Word, 'Init', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Excel_Init()
    begin
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Excel, 'Init', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Excel, 'Init', 'Run', false, 'Run statement');
        SaveVariableRaises(Report::"LT MDO Outer None", ReportFormat::Excel, 'Init', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Excel, 'Init', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Excel, 'Init', 'SaveSt', false, 'SaveAs statement statement');
        SaveVariableRaises(Report::"LT MDO Outer None", ReportFormat::Excel, 'Init', 'SaveSt', false, 'SaveAs statement variable');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Excel, 'Init', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Excel, 'Init', 'Err', false, 'Error statement');
        SaveVariableRaises(Report::"LT MDO Outer None", ReportFormat::Excel, 'Init', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Html_Init()
    begin
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Html, 'Init', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Html, 'Init', 'Run', false, 'Run statement');
        SaveVariableRaises(Report::"LT MDO Outer None", ReportFormat::Html, 'Init', 'Run', false, 'Run variable');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Html, 'Init', 'SaveSt', false, 'SaveAs statement used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Html, 'Init', 'SaveSt', false, 'SaveAs statement statement');
        SaveVariableRaises(Report::"LT MDO Outer None", ReportFormat::Html, 'Init', 'SaveSt', false, 'SaveAs statement variable');
        SaveUsed(Report::"LT MDO Outer None", ReportFormat::Html, 'Init', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer None", ReportFormat::Html, 'Init', 'Err', false, 'Error statement');
        SaveVariableRaises(Report::"LT MDO Outer None", ReportFormat::Html, 'Init', 'Err', false, 'Error variable');
        Observer.Expect('Run used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement used', 'answer=0 error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement statement', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('SaveAs statement variable', 'answer=raised error=limit content=- side=0 log=Init iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=- side=0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- side=0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Pdf_Post()
    begin
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Pdf, 'Post', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Pdf, 'Post', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Pdf, 'Post', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Pdf, 'Post', 'Err', false, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Html_Post()
    begin
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Html, 'Post', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Html, 'Post', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Word", ReportFormat::Html, 'Post', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer Word", ReportFormat::Html, 'Post', 'Err', false, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=value side=0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_WordExt_Word_Post()
    begin
        SaveUsed(Report::"LT MDO Outer WordExt", ReportFormat::Word, 'Post', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer WordExt", ReportFormat::Word, 'Post', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer WordExt", ReportFormat::Word, 'Post', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer WordExt", ReportFormat::Word, 'Post', 'Err', false, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=value side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=value side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=value side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=value side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_WordExt_Word_xPost()
    begin
        SaveUsed(Report::"LT MDO Outer WordExt", ReportFormat::Word, 'xPost', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer WordExt", ReportFormat::Word, 'xPost', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer WordExt", ReportFormat::Word, 'xPost', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer WordExt", ReportFormat::Word, 'xPost', 'Err', false, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=value side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=value side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=value side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=value side=0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Zero_Xml_Post()
    begin
        SaveUsed(Report::"LT MDO Outer Zero", ReportFormat::Xml, 'Post', 'Run', false, 'Run used');
        SaveStatement(Report::"LT MDO Outer Zero", ReportFormat::Xml, 'Post', 'Run', false, 'Run statement');
        SaveUsed(Report::"LT MDO Outer Zero", ReportFormat::Xml, 'Post', 'Err', false, 'Error used');
        SaveStatement(Report::"LT MDO Outer Zero", ReportFormat::Xml, 'Post', 'Err', false, 'Error statement');
        Observer.Expect('Run used', 'answer=0 error=limit content=rows side=0 log=Init Pre PreDI PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run statement', 'answer=raised error=limit content=rows side=0 log=Init Pre PreDI PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows side=0 log=Init Pre PreDI PostDI Post ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=rows side=0 log=Init Pre PreDI PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_InitIns()
    begin
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Err', 1, false, 'used', 'Error used');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Err', 1, false, 'stmt', 'Error statement');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Err', 1, false, 'vstmt', 'Error variable');
        Observer.Expect('Error used', 'answer=0 error=plain content=- caller=0 trigger=1 writing=1 rolledback=0,0 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- caller=0 trigger=0 writing=0 rolledback=0,0 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- caller=0 trigger=0 writing=0 rolledback=0,0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_InitCom()
    begin
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Err', 2, false, 'used', 'Error used');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Err', 2, false, 'stmt', 'Error statement');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Err', 2, false, 'vstmt', 'Error variable');
        Observer.Expect('Error used', 'answer=0 error=plain content=- caller=0 trigger=1 writing=0 rolledback=0,1 log=Init ');
        Observer.Expect('Error statement', 'answer=raised error=plain content=- caller=0 trigger=1 writing=0 rolledback=0,1 log=Init ');
        Observer.Expect('Error variable', 'answer=raised error=plain content=- caller=0 trigger=1 writing=0 rolledback=0,1 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Pdf_InitIns()
    begin
        SaveState(Report::"LT MDO Outer None", ReportFormat::Pdf, 'Init', 'Err', 1, false, 'used', 'Insert used');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Pdf, 'Init', 'Err', 2, false, 'used', 'Insert Commit used');
        Observer.Expect('Insert used', 'answer=0 error=plain content=- caller=0 trigger=1 writing=1 rolledback=0,0 log=Init ');
        Observer.Expect('Insert Commit used', 'answer=0 error=plain content=- caller=0 trigger=1 writing=0 rolledback=0,1 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Word_InitIns()
    begin
        SaveState(Report::"LT MDO Outer None", ReportFormat::Word, 'Init', 'Err', 1, false, 'used', 'Insert used');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Word, 'Init', 'Err', 2, false, 'used', 'Insert Commit used');
        Observer.Expect('Insert used', 'answer=0 error=plain content=- caller=0 trigger=1 writing=1 rolledback=0,0 log=Init ');
        Observer.Expect('Insert Commit used', 'answer=0 error=plain content=- caller=0 trigger=1 writing=0 rolledback=0,1 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Html_InitIns()
    begin
        SaveState(Report::"LT MDO Outer None", ReportFormat::Html, 'Init', 'Err', 1, false, 'used', 'Insert used');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Html, 'Init', 'Err', 2, false, 'used', 'Insert Commit used');
        Observer.Expect('Insert used', 'answer=0 error=plain content=- caller=0 trigger=1 writing=1 rolledback=0,0 log=Init ');
        Observer.Expect('Insert Commit used', 'answer=0 error=plain content=- caller=0 trigger=1 writing=0 rolledback=0,1 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Excel_InitIns()
    begin
        SaveState(Report::"LT MDO Outer None", ReportFormat::Excel, 'Init', 'Err', 1, false, 'used', 'Insert used');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Excel, 'Init', 'Err', 2, false, 'used', 'Insert Commit used');
        Observer.Expect('Insert used', 'answer=0 error=plain content=- caller=0 trigger=1 writing=1 rolledback=0,0 log=Init ');
        Observer.Expect('Insert Commit used', 'answer=0 error=plain content=- caller=0 trigger=1 writing=0 rolledback=0,1 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_InitPend()
    begin
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Err', 0, true, 'used', 'none used');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Err', 0, true, 'stmt', 'none stmt');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Err', 0, true, 'vstmt', 'none vstmt');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Err', 0, true, 'try', 'none try');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Err', 1, true, 'used', 'Insert used');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Err', 1, true, 'stmt', 'Insert stmt');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Init', 'Err', 1, true, 'vstmt', 'Insert vstmt');
        Observer.Expect('none used', 'answer=0 error=plain content=- caller=1 trigger=0 writing=1 rolledback=0,0 log=Init ');
        Observer.Expect('none stmt', 'answer=raised error=plain content=- caller=0 trigger=0 writing=0 rolledback=0,0 log=Init ');
        Observer.Expect('none vstmt', 'answer=raised error=plain content=- caller=0 trigger=0 writing=0 rolledback=0,0 log=Init ');
        Observer.Expect('none try', 'answer=0 error=plain content=- caller=1 trigger=0 writing=1 rolledback=0,0 log=Init ');
        Observer.Expect('Insert used', 'answer=0 error=plain content=- caller=1 trigger=1 writing=1 rolledback=0,0 log=Init ');
        Observer.Expect('Insert stmt', 'answer=raised error=plain content=- caller=0 trigger=0 writing=0 rolledback=0,0 log=Init ');
        Observer.Expect('Insert vstmt', 'answer=raised error=plain content=- caller=0 trigger=0 writing=0 rolledback=0,0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_PostPend()
    begin
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', 0, true, 'used', 'none used');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', 0, true, 'var', 'none var');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', 0, true, 'stmt', 'none stmt');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', 0, true, 'try', 'none try');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', 1, true, 'used', 'Insert used');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', 1, true, 'var', 'Insert var');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', 1, true, 'stmt', 'Insert stmt');
        Observer.Expect('none used', 'answer=0 error=plain content=rows 1 2 3 caller=1 trigger=0 writing=1 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('none var', 'answer=0 error=plain content=rows 1 2 3 caller=1 trigger=0 writing=1 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('none stmt', 'answer=raised error=plain content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('none try', 'answer=0 error=plain content=rows 1 2 3 caller=1 trigger=0 writing=1 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Insert used', 'answer=0 error=plain content=rows 1 2 3 caller=1 trigger=1 writing=1 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Insert var', 'answer=0 error=plain content=rows 1 2 3 caller=1 trigger=1 writing=1 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Insert stmt', 'answer=raised error=plain content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Pdf_InitPend()
    begin
        SaveState(Report::"LT MDO Outer None", ReportFormat::Pdf, 'Init', 'Err', 0, true, 'used', 'none used');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Pdf, 'Init', 'Err', 1, true, 'used', 'Insert used');
        Observer.Expect('none used', 'answer=0 error=plain content=- caller=1 trigger=0 writing=1 rolledback=0,0 log=Init ');
        Observer.Expect('Insert used', 'answer=0 error=plain content=- caller=1 trigger=1 writing=1 rolledback=0,0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Word_InitPend()
    begin
        SaveState(Report::"LT MDO Outer None", ReportFormat::Word, 'Init', 'Err', 0, true, 'used', 'none used');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Word, 'Init', 'Err', 1, true, 'used', 'Insert used');
        Observer.Expect('none used', 'answer=0 error=plain content=- caller=1 trigger=0 writing=1 rolledback=0,0 log=Init ');
        Observer.Expect('Insert used', 'answer=0 error=plain content=- caller=1 trigger=1 writing=1 rolledback=0,0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Html_InitPend()
    begin
        SaveState(Report::"LT MDO Outer None", ReportFormat::Html, 'Init', 'Err', 0, true, 'used', 'none used');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Html, 'Init', 'Err', 1, true, 'used', 'Insert used');
        Observer.Expect('none used', 'answer=0 error=plain content=- caller=1 trigger=0 writing=1 rolledback=0,0 log=Init ');
        Observer.Expect('Insert used', 'answer=0 error=plain content=- caller=1 trigger=1 writing=1 rolledback=0,0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Excel_InitPend()
    begin
        SaveState(Report::"LT MDO Outer None", ReportFormat::Excel, 'Init', 'Err', 0, true, 'used', 'none used');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Excel, 'Init', 'Err', 1, true, 'used', 'Insert used');
        Observer.Expect('none used', 'answer=0 error=plain content=- caller=1 trigger=0 writing=1 rolledback=0,0 log=Init ');
        Observer.Expect('Insert used', 'answer=0 error=plain content=- caller=1 trigger=1 writing=1 rolledback=0,0 log=Init ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Word_PostPend()
    begin
        SaveState(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Err', 0, true, 'used', 'none used');
        SaveState(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Err', 0, true, 'stmt', 'none stmt');
        SaveState(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Err', 1, true, 'used', 'Insert used');
        SaveState(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Err', 1, true, 'stmt', 'Insert stmt');
        Observer.Expect('none used', 'answer=0 error=plain content=value caller=1 trigger=0 writing=1 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('none stmt', 'answer=raised error=plain content=value caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Insert used', 'answer=0 error=plain content=value caller=1 trigger=1 writing=1 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Insert stmt', 'answer=raised error=plain content=value caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Pdf_PostPend()
    begin
        SaveState(Report::"LT MDO Outer Word", ReportFormat::Pdf, 'Post', 'Err', 0, true, 'used', 'none used');
        SaveState(Report::"LT MDO Outer Word", ReportFormat::Pdf, 'Post', 'Err', 1, true, 'used', 'Insert used');
        Observer.Expect('none used', 'answer=0 error=plain content=value caller=1 trigger=0 writing=1 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Insert used', 'answer=0 error=plain content=value caller=1 trigger=1 writing=1 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Html_PostPend()
    begin
        SaveState(Report::"LT MDO Outer Word", ReportFormat::Html, 'Post', 'Err', 0, true, 'used', 'none used');
        SaveState(Report::"LT MDO Outer Word", ReportFormat::Html, 'Post', 'Err', 1, true, 'used', 'Insert used');
        Observer.Expect('none used', 'answer=0 error=plain content=value caller=1 trigger=0 writing=1 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Insert used', 'answer=0 error=plain content=value caller=1 trigger=1 writing=1 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_PostPend()
    begin
        SaveState(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Err', 0, true, 'used', 'none used');
        SaveState(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Err', 1, true, 'used', 'Insert used');
        Observer.Expect('none used', 'answer=0 error=plain content=rows 1 2 3 caller=1 trigger=0 writing=1 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Insert used', 'answer=0 error=plain content=rows 1 2 3 caller=1 trigger=1 writing=1 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_xPostPend()
    begin
        SaveState(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'Err', 0, true, 'used', 'none used');
        SaveState(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'Err', 1, true, 'used', 'Insert used');
        Observer.Expect('none used', 'answer=0 error=plain content=rows 1 2 3 caller=1 trigger=0 writing=1 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Insert used', 'answer=0 error=plain content=rows 1 2 3 caller=1 trigger=1 writing=1 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_None_Xml_PostCom()
    begin
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', 2, false, 'used', 'Error used');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', 2, false, 'var', 'Error var');
        SaveState(Report::"LT MDO Outer None", ReportFormat::Xml, 'Post', 'Err', 2, false, 'stmt', 'Error stmt');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 caller=0 trigger=1 writing=0 rolledback=0,1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error var', 'answer=0 error=plain content=rows 1 2 3 caller=0 trigger=1 writing=0 rolledback=0,1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error stmt', 'answer=raised error=plain content=rows 1 2 3 caller=0 trigger=1 writing=0 rolledback=0,1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_PostCom()
    begin
        SaveState(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Err', 2, false, 'used', 'Error used');
        SaveState(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Err', 2, false, 'var', 'Error var');
        SaveState(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'Post', 'Err', 2, false, 'stmt', 'Error stmt');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 caller=0 trigger=1 writing=0 rolledback=0,1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error var', 'answer=0 error=plain content=rows 1 2 3 caller=0 trigger=1 writing=0 rolledback=0,1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error stmt', 'answer=raised error=plain content=rows 1 2 3 caller=0 trigger=1 writing=0 rolledback=0,1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_NoneExt_Xml_xPostCom()
    begin
        SaveState(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'Err', 2, false, 'used', 'Error used');
        SaveState(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'Err', 2, false, 'var', 'Error var');
        SaveState(Report::"LT MDO Outer NoneExt", ReportFormat::Xml, 'xPost', 'Err', 2, false, 'stmt', 'Error stmt');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 caller=0 trigger=1 writing=0 rolledback=0,1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Error var', 'answer=0 error=plain content=rows 1 2 3 caller=0 trigger=1 writing=0 rolledback=0,1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Error stmt', 'answer=raised error=plain content=rows 1 2 3 caller=0 trigger=1 writing=0 rolledback=0,1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Word_PostCom()
    begin
        SaveState(Report::"LT MDO Outer Word", ReportFormat::Word, 'Post', 'Err', 2, false, 'used', 'Error used');
        Observer.Expect('Error used', 'answer=0 error=plain content=value caller=0 trigger=1 writing=0 rolledback=0,1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Pdf_PostCom()
    begin
        SaveState(Report::"LT MDO Outer Word", ReportFormat::Pdf, 'Post', 'Err', 2, false, 'used', 'Error used');
        Observer.Expect('Error used', 'answer=0 error=plain content=value caller=0 trigger=1 writing=0 rolledback=0,1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Word_Html_PostCom()
    begin
        SaveState(Report::"LT MDO Outer Word", ReportFormat::Html, 'Post', 'Err', 2, false, 'used', 'Error used');
        Observer.Expect('Error used', 'answer=0 error=plain content=value caller=0 trigger=1 writing=0 rolledback=0,1 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_WordExt_Word_PostCom()
    begin
        SaveState(Report::"LT MDO Outer WordExt", ReportFormat::Word, 'Post', 'Err', 2, false, 'used', 'Error used');
        Observer.Expect('Error used', 'answer=0 error=plain content=value caller=0 trigger=1 writing=0 rolledback=0,1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_WordExt_Word_xPostCom()
    begin
        SaveState(Report::"LT MDO Outer WordExt", ReportFormat::Word, 'xPost', 'Err', 2, false, 'used', 'Error used');
        Observer.Expect('Error used', 'answer=0 error=plain content=value caller=0 trigger=1 writing=0 rolledback=0,1 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Excel_Xml_Post()
    begin
        SaveState(Report::"LT MDO Outer Excel", ReportFormat::Xml, 'Post', 'Err', 0, false, 'used', 'Error used');
        SaveState(Report::"LT MDO Outer Excel", ReportFormat::Xml, 'Post', 'Err', 0, false, 'var', 'Error var');
        SaveState(Report::"LT MDO Outer Excel", ReportFormat::Xml, 'Post', 'Err', 0, false, 'stmt', 'Error stmt');
        SaveState(Report::"LT MDO Outer Excel", ReportFormat::Xml, 'Post', 'Err', 0, false, 'try', 'Error try');
        SaveState(Report::"LT MDO Outer Excel", ReportFormat::Xml, 'Post', 'Run', 0, false, 'used', 'Run used');
        SaveState(Report::"LT MDO Outer Excel", ReportFormat::Xml, 'Post', 'Run', 0, false, 'var', 'Run var');
        SaveState(Report::"LT MDO Outer Excel", ReportFormat::Xml, 'Post', 'Run', 0, false, 'stmt', 'Run stmt');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error var', 'answer=0 error=plain content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error stmt', 'answer=raised error=plain content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error try', 'answer=0 error=plain content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Run used', 'answer=0 error=limit content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run var', 'answer=0 error=limit content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run stmt', 'answer=raised error=limit content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_ExcelExt_Xml_Post()
    begin
        SaveState(Report::"LT MDO Outer ExcelExt", ReportFormat::Xml, 'Post', 'Err', 0, false, 'used', 'Error used');
        SaveState(Report::"LT MDO Outer ExcelExt", ReportFormat::Xml, 'Post', 'Err', 0, false, 'var', 'Error var');
        SaveState(Report::"LT MDO Outer ExcelExt", ReportFormat::Xml, 'Post', 'Err', 0, false, 'stmt', 'Error stmt');
        SaveState(Report::"LT MDO Outer ExcelExt", ReportFormat::Xml, 'Post', 'Err', 0, false, 'try', 'Error try');
        SaveState(Report::"LT MDO Outer ExcelExt", ReportFormat::Xml, 'Post', 'Run', 0, false, 'used', 'Run used');
        SaveState(Report::"LT MDO Outer ExcelExt", ReportFormat::Xml, 'Post', 'Run', 0, false, 'var', 'Run var');
        SaveState(Report::"LT MDO Outer ExcelExt", ReportFormat::Xml, 'Post', 'Run', 0, false, 'stmt', 'Run stmt');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error var', 'answer=0 error=plain content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error stmt', 'answer=raised error=plain content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Error try', 'answer=0 error=plain content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Expect('Run used', 'answer=0 error=limit content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run var', 'answer=0 error=limit content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run stmt', 'answer=raised error=limit content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_ExcelExt_Xml_xPost()
    begin
        SaveState(Report::"LT MDO Outer ExcelExt", ReportFormat::Xml, 'xPost', 'Err', 0, false, 'used', 'Error used');
        SaveState(Report::"LT MDO Outer ExcelExt", ReportFormat::Xml, 'xPost', 'Err', 0, false, 'var', 'Error var');
        SaveState(Report::"LT MDO Outer ExcelExt", ReportFormat::Xml, 'xPost', 'Err', 0, false, 'stmt', 'Error stmt');
        SaveState(Report::"LT MDO Outer ExcelExt", ReportFormat::Xml, 'xPost', 'Err', 0, false, 'try', 'Error try');
        SaveState(Report::"LT MDO Outer ExcelExt", ReportFormat::Xml, 'xPost', 'Run', 0, false, 'used', 'Run used');
        SaveState(Report::"LT MDO Outer ExcelExt", ReportFormat::Xml, 'xPost', 'Run', 0, false, 'var', 'Run var');
        SaveState(Report::"LT MDO Outer ExcelExt", ReportFormat::Xml, 'xPost', 'Run', 0, false, 'stmt', 'Run stmt');
        Observer.Expect('Error used', 'answer=0 error=plain content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Error var', 'answer=0 error=plain content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Error stmt', 'answer=raised error=plain content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Error try', 'answer=0 error=plain content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Expect('Run used', 'answer=0 error=limit content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run var', 'answer=0 error=limit content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Expect('Run stmt', 'answer=raised error=limit content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost iInit iPre iPreDI iAG1 iAG2 iAG3 ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_Excel_Xml_None()
    begin
        SaveState(Report::"LT MDO Outer Excel", ReportFormat::Xml, 'none', 'Err', 0, false, 'used', 'no error used');
        Observer.Expect('no error used', 'answer=1 error=- content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre PreDI AG1 AG2 AG3 PostDI Post ');
        Observer.Verify();
    end;

    [Test]
    procedure MDO_ExcelExt_Xml_None()
    begin
        SaveState(Report::"LT MDO Outer ExcelExt", ReportFormat::Xml, 'none', 'Err', 0, false, 'used', 'no error used');
        Observer.Expect('no error used', 'answer=1 error=- content=rows 1 2 3 caller=0 trigger=0 writing=0 rolledback=0,0 log=Init Pre xPre PreDI AG1 AG2 AG3 PostDI Post xPost ');
        Observer.Verify();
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
        Note(Name, Format(Ok, 0, 2), Fmt, TempBlob);
    end;

    local procedure SaveStatement(ReportId: Integer; Fmt: ReportFormat; At: Text; Act: Text; Write: Boolean; Name: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Prepare(At, Act, Write);
        TempBlob.CreateOutStream(OutS);
        asserterror SaveThenStop(ReportId, Fmt, OutS);
        Note(Name, 'raised', Fmt, TempBlob);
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
        Note(Name, Format(Ok, 0, 2), Fmt, TempBlob);
    end;

    local procedure SaveVariableRaises(ReportId: Integer; Fmt: ReportFormat; At: Text; Act: Text; Write: Boolean; Name: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Prepare(At, Act, Write);
        TempBlob.CreateOutStream(OutS);
        asserterror SaveVariableThenStop(ReportId, Fmt, OutS);
        Note(Name, 'raised', Fmt, TempBlob);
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
        Rep5: Report "LT MDO Outer Proc";
        Rep6: Report "LT MDO Outer Zero";
        Rep7: Report "LT MDO Outer WordExt";
        Rep8: Report "LT MDO Outer Excel";
        Rep9: Report "LT MDO Outer ExcelExt";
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
            Report::"LT MDO Outer Proc":
                exit(Rep5.SaveAs('', Fmt, OutS));
            Report::"LT MDO Outer Zero":
                exit(Rep6.SaveAs('', Fmt, OutS));
            Report::"LT MDO Outer WordExt":
                exit(Rep7.SaveAs('', Fmt, OutS));
            Report::"LT MDO Outer Excel":
                exit(Rep8.SaveAs('', Fmt, OutS));
            Report::"LT MDO Outer ExcelExt":
                exit(Rep9.SaveAs('', Fmt, OutS));
        end;
    end;

    // Write: 0 none, 1 the trigger inserts row 7, 2 it inserts and calls Commit. Pending: the caller inserts row 1 before the
    // SaveAs and does not commit. After the answer: the rows, whether a write transaction is open, and the rows again after
    // an error rolled the transaction back.
    local procedure SaveState(ReportId: Integer; Fmt: ReportFormat; At: Text; Act: Text; Write: Integer; Pending: Boolean; Form: Text; Name: Text)
    var
        Side: Record "LT MDS Side";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Answer: Text;
        ErrorText: Text;
        Content: Text;
        Kept: Text;
        Ok: Boolean;
    begin
        Prepare(At, Act, Write > 0);
        if Write = 2 then
            Log.CommitWrite();
        if Pending then begin
            Side.Id := 1;
            Side.Insert();
        end;
        TempBlob.CreateOutStream(OutS);
        case Form of
            'used':
                begin
                    Ok := Report.SaveAs(ReportId, '', Fmt, OutS);
                    Answer := Format(Ok, 0, 2);
                end;
            'var':
                begin
                    Ok := SaveByVariable(ReportId, Fmt, OutS);
                    Answer := Format(Ok, 0, 2);
                end;
            'try':
                begin
                    Ok := TrySave(ReportId, Fmt, OutS);
                    Answer := Format(Ok, 0, 2);
                end;
            'stmt':
                begin
                    asserterror SaveThenStop(ReportId, Fmt, OutS);
                    Answer := 'raised';
                end;
            'vstmt':
                begin
                    asserterror SaveVariableThenStop(ReportId, Fmt, OutS);
                    Answer := 'raised';
                end;
        end;
        ErrorText := GetLastErrorText();
        case true of
            (ErrorText = LimitTxt) and (GetLastErrorCode() = 'AL:OperationCanceled'):
                ErrorText := 'limit';
            ErrorText = '':
                ErrorText := '-';
        end;
        Content := '-';
        if TempBlob.HasValue() then
            Content := 'value';
        if TempBlob.HasValue() and (Fmt = ReportFormat::Xml) then
            Content := Rows(TempBlob);
        Kept := 'caller=' + Format(Side.Get(1), 0, 2) + ' trigger=' + Format(Side.Get(7), 0, 2) + ' writing=' + Format(Database.IsInWriteTransaction(), 0, 2);
        asserterror Error('roll back');
        Kept += ' rolledback=' + Format(Side.Get(1), 0, 2) + ',' + Format(Side.Get(7), 0, 2);
        Observer.Observe(Name, 'answer=' + Answer + ' error=' + ErrorText + ' content=' + Content + ' ' + Kept + ' log=' + Log.Take());
    end;

    [TryFunction]
    local procedure TrySave(ReportId: Integer; Fmt: ReportFormat; var OutS: OutStream)
    begin
        Report.SaveAs(ReportId, '', Fmt, OutS);
    end;

    local procedure Note(Name: Text; Answer: Text; Fmt: ReportFormat; var TempBlob: Codeunit "Temp Blob")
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
        if TempBlob.HasValue() and (Fmt = ReportFormat::Xml) then
            Content := Rows(TempBlob);
        Observer.Observe(Name, 'answer=' + Answer + ' error=' + ErrorText + ' content=' + Content + ' side=' + Format(Side.Count()) + ' log=' + Log.Take());
    end;

    /// The Id column of every data item of the saved dataset, in the order of the Xml.
    local procedure Rows(var TempBlob: Codeunit "Temp Blob") Result: Text
    var
        Doc: XmlDocument;
        Found: XmlNodeList;
        Node: XmlNode;
        InS: InStream;
    begin
        TempBlob.CreateInStream(InS);
        XmlDocument.ReadFrom(InS, Doc);
        Doc.SelectNodes('//DataItem/Columns/Column[@name="Id"]', Found);
        Result := 'rows';
        foreach Node in Found do
            Result += ' ' + Node.AsXmlElement().InnerText();
    end;
}
