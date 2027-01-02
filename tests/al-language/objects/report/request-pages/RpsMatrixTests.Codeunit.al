// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Probe: every expected string below is what a local BC 28.5 tier answered. BC 27.5 and 29.0 are checked by the corpus CI matrix.
// Facts: a report requestpage with SourceTable. Which triggers run, what Rec and the page variables hold, whether the report runs,
// what is written to the table and which error the caller sees, per report shape, start form, row count, handler action and filter.
// Log tokens: o OnOpenPage, H handler, ret-h the OK or Cancel invoke returned, q<action> OnQueryClosePage, c OnClosePage,
// RUN OnPreReport, state Code/Descr/variable/n<Rec.Count>/db<stored rows>, lec last error code after the run.
// Answers: 0 no OnQueryClosePage, 1 true, 2 false, 3 Error, 4 false then true, 5 Modify and false, 6 Modify and true.
// Fixtures used: RpsFixtures.al (reports 83087-83097, codeunit 83078)

codeunit 83081 "RQS Matrix Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RQS Log A";

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_Run_LeftOpen()
    begin
        Check(2, 1, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(1, 1, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(1, 1, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 0, 5, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;mod;RUN A/d1/v1/n1/db0/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 0, 6, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;mod;c A/d1/v1/n1/db0; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_Run_OK()
    begin
        Check(2, 1, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 1, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h;RUN A/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 1, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 1, 5, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;mod;ret-h;qCancel A/d1/v1/n1/db0;mod;RUN A/d1/v1/n1/db0/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 1, 6, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;mod;c A/d1/v1/n1/db0;ret-h;RUN A/d1/v1/n1/db0/a11;post; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_Run_Cancel()
    begin
        Check(2, 1, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(1, 1, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h; => ok');
        Check(1, 1, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 2, 5, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;mod;ret-h;qCancel A/d1/v1/n1/db0;mod;RUN A/d1/v1/n1/db0/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 2, 6, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;mod;c A/d1/v1/n1/db0;ret-h; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_RunWindowTrue_LeftOpen()
    begin
        Check(2, 2, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(1, 2, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(1, 2, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 2, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 2, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_RunWindowTrue_OK()
    begin
        Check(2, 2, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 2, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h;RUN A/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 2, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 2, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 2, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_RunWindowTrue_Cancel()
    begin
        Check(2, 2, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(1, 2, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h; => ok');
        Check(1, 2, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 2, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 2, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    procedure TempRows1_RunWindowFalse_LeftOpen()
    begin
        Check(2, 3, 1, 0, 0, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 3, 1, 0, 1, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 3, 1, 0, 2, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 3, 1, 0, 3, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 3, 1, 0, 4, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
    end;

    [Test]
    procedure TempRows1_RunWindowFalse_OK()
    begin
        Check(2, 3, 1, 1, 0, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 3, 1, 1, 1, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 3, 1, 1, 2, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 3, 1, 1, 3, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 3, 1, 1, 4, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
    end;

    [Test]
    procedure TempRows1_RunWindowFalse_Cancel()
    begin
        Check(2, 3, 1, 2, 0, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 3, 1, 2, 1, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 3, 1, 2, 2, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 3, 1, 2, 3, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 3, 1, 2, 4, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
    end;

    [Test]
    procedure TempRows1_RunRecord_LeftOpen()
    begin
        Check(2, 4, 1, 0, 0, 0, 0, ' => ERR ReportNoDataItem "The NB TN report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 4, 1, 0, 1, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 4, 1, 0, 2, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 4, 1, 0, 3, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 4, 1, 0, 4, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
    end;

    [Test]
    procedure TempRows1_RunRecord_OK()
    begin
        Check(2, 4, 1, 1, 0, 0, 0, ' => ERR ReportNoDataItem "The NB TN report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 4, 1, 1, 1, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 4, 1, 1, 2, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 4, 1, 1, 3, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 4, 1, 1, 4, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
    end;

    [Test]
    procedure TempRows1_RunRecord_Cancel()
    begin
        Check(2, 4, 1, 2, 0, 0, 0, ' => ERR ReportNoDataItem "The NB TN report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 4, 1, 2, 1, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 4, 1, 2, 2, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 4, 1, 2, 3, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 4, 1, 2, 4, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_RunModal_LeftOpen()
    begin
        Check(2, 5, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(1, 5, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(1, 5, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 5, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 5, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_RunModal_OK()
    begin
        Check(2, 5, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 5, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h;RUN A/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 5, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 5, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 5, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_RunModal_Cancel()
    begin
        Check(2, 5, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(1, 5, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h; => ok');
        Check(1, 5, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 5, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 5, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_ModalWindowTrue_LeftOpen()
    begin
        Check(2, 6, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(1, 6, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(1, 6, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 6, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 6, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_ModalWindowTrue_OK()
    begin
        Check(2, 6, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 6, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h;RUN A/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 6, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 6, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 6, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_ModalWindowTrue_Cancel()
    begin
        Check(2, 6, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(1, 6, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h; => ok');
        Check(1, 6, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 6, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 6, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    procedure TempRows1_ModalWindowFalse_LeftOpen()
    begin
        Check(2, 7, 1, 0, 0, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 7, 1, 0, 1, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 7, 1, 0, 2, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 7, 1, 0, 3, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 7, 1, 0, 4, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
    end;

    [Test]
    procedure TempRows1_ModalWindowFalse_OK()
    begin
        Check(2, 7, 1, 1, 0, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 7, 1, 1, 1, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 7, 1, 1, 2, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 7, 1, 1, 3, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 7, 1, 1, 4, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
    end;

    [Test]
    procedure TempRows1_ModalWindowFalse_Cancel()
    begin
        Check(2, 7, 1, 2, 0, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 7, 1, 2, 1, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 7, 1, 2, 2, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 7, 1, 2, 3, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 7, 1, 2, 4, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
    end;

    [Test]
    procedure TempRows1_ModalRecord_LeftOpen()
    begin
        Check(2, 8, 1, 0, 0, 0, 0, ' => ERR ReportNoDataItem "The NB TN report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 8, 1, 0, 1, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 8, 1, 0, 2, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 8, 1, 0, 3, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 8, 1, 0, 4, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
    end;

    [Test]
    procedure TempRows1_ModalRecord_OK()
    begin
        Check(2, 8, 1, 1, 0, 0, 0, ' => ERR ReportNoDataItem "The NB TN report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 8, 1, 1, 1, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 8, 1, 1, 2, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 8, 1, 1, 3, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 8, 1, 1, 4, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
    end;

    [Test]
    procedure TempRows1_ModalRecord_Cancel()
    begin
        Check(2, 8, 1, 2, 0, 0, 0, ' => ERR ReportNoDataItem "The NB TN report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 8, 1, 2, 1, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 8, 1, 2, 2, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 8, 1, 2, 3, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
        Check(1, 8, 1, 2, 4, 0, 0, ' => ERR ReportNoDataItem "The NB TQ report does not have a DataItem that uses the table (Table 50100 NB Row) specified in the function SetTableVie"');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRun_LeftOpen()
    begin
        Check(2, 9, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(1, 9, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(1, 9, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 0, 5, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;mod;RUN A/d1/v1/n1/db0/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 0, 6, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;mod;c A/d1/v1/n1/db0; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRun_OK()
    begin
        Check(2, 9, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 9, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h;RUN A/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 9, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 1, 5, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;mod;ret-h;qCancel A/d1/v1/n1/db0;mod;RUN A/d1/v1/n1/db0/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 1, 6, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;mod;c A/d1/v1/n1/db0;ret-h;RUN A/d1/v1/n1/db0/a11;post; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRun_Cancel()
    begin
        Check(2, 9, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(1, 9, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h; => ok');
        Check(1, 9, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 2, 5, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;mod;ret-h;qCancel A/d1/v1/n1/db0;mod;RUN A/d1/v1/n1/db0/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 2, 6, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;mod;c A/d1/v1/n1/db0;ret-h; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRunModal_LeftOpen()
    begin
        Check(2, 10, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(1, 10, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(1, 10, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 10, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 10, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRunModal_OK()
    begin
        Check(2, 10, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 10, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h;RUN A/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 10, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 10, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 10, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRunModal_Cancel()
    begin
        Check(2, 10, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(1, 10, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h; => ok');
        Check(1, 10, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 10, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 10, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    procedure TempRows1_VarRunNoPage_LeftOpen()
    begin
        Check(2, 11, 1, 0, 0, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 11, 1, 0, 1, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 11, 1, 0, 2, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 11, 1, 0, 3, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 11, 1, 0, 4, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
    end;

    [Test]
    procedure TempRows1_VarRunNoPage_OK()
    begin
        Check(2, 11, 1, 1, 0, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 11, 1, 1, 1, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 11, 1, 1, 2, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 11, 1, 1, 3, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 11, 1, 1, 4, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
    end;

    [Test]
    procedure TempRows1_VarRunNoPage_Cancel()
    begin
        Check(2, 11, 1, 2, 0, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 11, 1, 2, 1, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 11, 1, 2, 2, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 11, 1, 2, 3, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 11, 1, 2, 4, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
    end;

    [Test]
    procedure TempRows1_VarModalNoPage_LeftOpen()
    begin
        Check(2, 12, 1, 0, 0, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 12, 1, 0, 1, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 12, 1, 0, 2, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 12, 1, 0, 3, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 12, 1, 0, 4, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
    end;

    [Test]
    procedure TempRows1_VarModalNoPage_OK()
    begin
        Check(2, 12, 1, 1, 0, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 12, 1, 1, 1, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 12, 1, 1, 2, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 12, 1, 1, 3, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 12, 1, 1, 4, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
    end;

    [Test]
    procedure TempRows1_VarModalNoPage_Cancel()
    begin
        Check(2, 12, 1, 2, 0, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 12, 1, 2, 1, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 12, 1, 2, 2, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 12, 1, 2, 3, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
        Check(1, 12, 1, 2, 4, 0, 0, 'RUN ///n0/db0/a0;post; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRunUsePage_LeftOpen()
    begin
        Check(2, 13, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(1, 13, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(1, 13, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 13, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 13, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRunUsePage_OK()
    begin
        Check(2, 13, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 13, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h;RUN A/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 13, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 13, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 13, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRunUsePage_Cancel()
    begin
        Check(2, 13, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(1, 13, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h; => ok');
        Check(1, 13, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 13, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 13, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_RunReqPage_LeftOpen()
    begin
        Check(2, 16, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;ret No; => ok');
        Check(1, 16, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret No; => ok');
        Check(1, 16, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 16, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec Dialog boom; => ok');
        Check(1, 16, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_RunReqPage_OK()
    begin
        Check(2, 16, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;ret Yes; => ok');
        Check(1, 16, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h;ret Yes; => ok');
        Check(1, 16, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 16, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec Dialog boom; => ok');
        Check(1, 16, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret No;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_RunReqPage_Cancel()
    begin
        Check(2, 16, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;ret No; => ok');
        Check(1, 16, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h;ret No; => ok');
        Check(1, 16, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 16, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec Dialog boom; => ok');
        Check(1, 16, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret No;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_RunReqPageParams_LeftOpen()
    begin
        Check(2, 17, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;ret No; => ok');
        Check(1, 17, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret No; => ok');
        Check(1, 17, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 17, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec Dialog boom; => ok');
        Check(1, 17, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_RunReqPageParams_OK()
    begin
        Check(2, 17, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;ret Yes; => ok');
        Check(1, 17, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h;ret Yes; => ok');
        Check(1, 17, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 17, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec Dialog boom; => ok');
        Check(1, 17, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret No;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_RunReqPageParams_Cancel()
    begin
        Check(2, 17, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;ret No; => ok');
        Check(1, 17, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h;ret No; => ok');
        Check(1, 17, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 17, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec Dialog boom; => ok');
        Check(1, 17, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret No;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    procedure TempRows1_Execute_LeftOpen()
    begin
        Check(2, 18, 1, 0, 0, 0, 0, 'RUN ///n0/db0/a0;post;exec; => ok');
        Check(1, 18, 1, 0, 1, 0, 0, 'RUN ///n0/db0/a0;post;exec; => ok');
        Check(1, 18, 1, 0, 2, 0, 0, 'RUN ///n0/db0/a0;post;exec; => ok');
        Check(1, 18, 1, 0, 3, 0, 0, 'RUN ///n0/db0/a0;post;exec; => ok');
        Check(1, 18, 1, 0, 4, 0, 0, 'RUN ///n0/db0/a0;post;exec; => ok');
    end;

    [Test]
    procedure TempRows1_Execute_OK()
    begin
        Check(2, 18, 1, 1, 0, 0, 0, 'RUN ///n0/db0/a0;post;exec; => ok');
        Check(1, 18, 1, 1, 1, 0, 0, 'RUN ///n0/db0/a0;post;exec; => ok');
        Check(1, 18, 1, 1, 2, 0, 0, 'RUN ///n0/db0/a0;post;exec; => ok');
        Check(1, 18, 1, 1, 3, 0, 0, 'RUN ///n0/db0/a0;post;exec; => ok');
        Check(1, 18, 1, 1, 4, 0, 0, 'RUN ///n0/db0/a0;post;exec; => ok');
    end;

    [Test]
    procedure TempRows1_Execute_Cancel()
    begin
        Check(2, 18, 1, 2, 0, 0, 0, 'RUN ///n0/db0/a0;post;exec; => ok');
        Check(1, 18, 1, 2, 1, 0, 0, 'RUN ///n0/db0/a0;post;exec; => ok');
        Check(1, 18, 1, 2, 2, 0, 0, 'RUN ///n0/db0/a0;post;exec; => ok');
        Check(1, 18, 1, 2, 3, 0, 0, 'RUN ///n0/db0/a0;post;exec; => ok');
        Check(1, 18, 1, 2, 4, 0, 0, 'RUN ///n0/db0/a0;post;exec; => ok');
    end;

    [Test]
    procedure TempRows1_SaveAs_LeftOpen()
    begin
        Check(2, 19, 1, 0, 0, 0, 0, 'saveas No;lec ReportProcessingOnly Report 50101 is a processing-only report; => ok');
        Check(1, 19, 1, 0, 1, 0, 0, 'saveas No;lec ReportProcessingOnly Report 50100 is a processing-only report; => ok');
        Check(1, 19, 1, 0, 2, 0, 0, 'saveas No;lec ReportProcessingOnly Report 50100 is a processing-only report; => ok');
        Check(1, 19, 1, 0, 3, 0, 0, 'saveas No;lec ReportProcessingOnly Report 50100 is a processing-only report; => ok');
        Check(1, 19, 1, 0, 4, 0, 0, 'saveas No;lec ReportProcessingOnly Report 50100 is a processing-only report; => ok');
    end;

    [Test]
    procedure TempRows1_SaveAs_OK()
    begin
        Check(2, 19, 1, 1, 0, 0, 0, 'saveas No;lec ReportProcessingOnly Report 50101 is a processing-only report; => ok');
        Check(1, 19, 1, 1, 1, 0, 0, 'saveas No;lec ReportProcessingOnly Report 50100 is a processing-only report; => ok');
        Check(1, 19, 1, 1, 2, 0, 0, 'saveas No;lec ReportProcessingOnly Report 50100 is a processing-only report; => ok');
        Check(1, 19, 1, 1, 3, 0, 0, 'saveas No;lec ReportProcessingOnly Report 50100 is a processing-only report; => ok');
        Check(1, 19, 1, 1, 4, 0, 0, 'saveas No;lec ReportProcessingOnly Report 50100 is a processing-only report; => ok');
    end;

    [Test]
    procedure TempRows1_SaveAs_Cancel()
    begin
        Check(2, 19, 1, 2, 0, 0, 0, 'saveas No;lec ReportProcessingOnly Report 50101 is a processing-only report; => ok');
        Check(1, 19, 1, 2, 1, 0, 0, 'saveas No;lec ReportProcessingOnly Report 50100 is a processing-only report; => ok');
        Check(1, 19, 1, 2, 2, 0, 0, 'saveas No;lec ReportProcessingOnly Report 50100 is a processing-only report; => ok');
        Check(1, 19, 1, 2, 3, 0, 0, 'saveas No;lec ReportProcessingOnly Report 50100 is a processing-only report; => ok');
        Check(1, 19, 1, 2, 4, 0, 0, 'saveas No;lec ReportProcessingOnly Report 50100 is a processing-only report; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRunReqPage_LeftOpen()
    begin
        Check(2, 20, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;ret No; => ok');
        Check(1, 20, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret No; => ok');
        Check(1, 20, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 20, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec Dialog boom; => ok');
        Check(1, 20, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRunReqPage_OK()
    begin
        Check(2, 20, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;ret Yes; => ok');
        Check(1, 20, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h;ret Yes; => ok');
        Check(1, 20, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 20, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec Dialog boom; => ok');
        Check(1, 20, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret No;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRunReqPage_Cancel()
    begin
        Check(2, 20, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;ret No; => ok');
        Check(1, 20, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret-h;ret No; => ok');
        Check(1, 20, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 20, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;ret-h;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;post;ret Yes;lec Dialog boom; => ok');
        Check(1, 20, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;ret-h;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;ret No;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HDQ,HDN')]
    procedure DataitemRows1_Run_LeftOpen()
    begin
        Check(6, 1, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(5, 1, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(5, 1, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(5, 1, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;item ;lec Dialog boom; => ok');
        Check(5, 1, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HDQ,HDN')]
    procedure DataitemRows1_Run_OK()
    begin
        Check(6, 1, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ; => ok');
        Check(5, 1, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ; => ok');
        Check(5, 1, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(5, 1, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;msg boom;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;item ;lec Dialog boom; => ok');
        Check(5, 1, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HDQ,HDN')]
    procedure DataitemRows1_Run_Cancel()
    begin
        Check(6, 1, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(5, 1, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(5, 1, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(5, 1, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;item ;lec Dialog boom; => ok');
        Check(5, 1, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HDQ,HDN')]
    procedure DataitemRows1_RunRecord_LeftOpen()
    begin
        Check(6, 4, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(5, 4, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(5, 4, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(5, 4, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;item ;lec Dialog boom; => ok');
        Check(5, 4, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HDQ,HDN')]
    procedure DataitemRows1_RunRecord_OK()
    begin
        Check(6, 4, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ; => ok');
        Check(5, 4, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ; => ok');
        Check(5, 4, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(5, 4, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;msg boom;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;item ;lec Dialog boom; => ok');
        Check(5, 4, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HDQ,HDN')]
    procedure DataitemRows1_RunRecord_Cancel()
    begin
        Check(6, 4, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(5, 4, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(5, 4, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(5, 4, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;item ;lec Dialog boom; => ok');
        Check(5, 4, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HDQ,HDN')]
    procedure DataitemRows1_ModalRecord_LeftOpen()
    begin
        Check(6, 8, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(5, 8, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(5, 8, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(5, 8, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;item ;lec Dialog boom; => ok');
        Check(5, 8, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HDQ,HDN')]
    procedure DataitemRows1_ModalRecord_OK()
    begin
        Check(6, 8, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ; => ok');
        Check(5, 8, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ; => ok');
        Check(5, 8, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(5, 8, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;msg boom;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;item ;lec Dialog boom; => ok');
        Check(5, 8, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HDQ,HDN')]
    procedure DataitemRows1_ModalRecord_Cancel()
    begin
        Check(6, 8, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(5, 8, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(5, 8, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item ;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(5, 8, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;item ;lec Dialog boom; => ok');
        Check(5, 8, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HDQ,HDN')]
    procedure DataitemRows1_ViewRun_LeftOpen()
    begin
        Check(6, 14, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(5, 14, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(5, 14, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item No: 1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(5, 14, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;item No: 1;lec Dialog boom; => ok');
        Check(5, 14, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item No: 1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HDQ,HDN')]
    procedure DataitemRows1_ViewRun_OK()
    begin
        Check(6, 14, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item No: 1; => ok');
        Check(5, 14, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item No: 1; => ok');
        Check(5, 14, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item No: 1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(5, 14, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;msg boom;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;item No: 1;lec Dialog boom; => ok');
        Check(5, 14, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HDQ,HDN')]
    procedure DataitemRows1_ViewRun_Cancel()
    begin
        Check(6, 14, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(5, 14, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(5, 14, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item No: 1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(5, 14, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;item No: 1;lec Dialog boom; => ok');
        Check(5, 14, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HDQ,HDN')]
    procedure DataitemRows1_ViewRunModal_LeftOpen()
    begin
        Check(6, 15, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(5, 15, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(5, 15, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item No: 1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(5, 15, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;item No: 1;lec Dialog boom; => ok');
        Check(5, 15, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item No: 1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HDQ,HDN')]
    procedure DataitemRows1_ViewRunModal_OK()
    begin
        Check(6, 15, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item No: 1; => ok');
        Check(5, 15, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item No: 1; => ok');
        Check(5, 15, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item No: 1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(5, 15, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;msg boom;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;item No: 1;lec Dialog boom; => ok');
        Check(5, 15, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HDQ,HDN')]
    procedure DataitemRows1_ViewRunModal_Cancel()
    begin
        Check(6, 15, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db0; => ok');
        Check(5, 15, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(5, 15, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;item No: 1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(5, 15, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;msg boom;qCancel A/d1/v1/n1/db0;msg boom;RUN A/d1/v1/n1/db0/a1;item No: 1;lec Dialog boom; => ok');
        Check(5, 15, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_Run_LeftOpen()
    begin
        Check(2, 1, 0, 0, 0, 0, 0, 'o;H;c //v1/n0/db0; => ok');
        Check(1, 1, 0, 0, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
        Check(1, 1, 0, 0, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 0, 0, 3, 0, 0, 'o;H;qCancel //v1/n0/db0;msg boom;RUN //v1/n0/db0/a0;post;lec Dialog boom; => ok');
        Check(1, 1, 0, 0, 4, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 0, 0, 5, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 0, 0, 6, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_Run_OK()
    begin
        Check(2, 1, 0, 1, 0, 0, 0, 'o;H;c //v1/n0/db0;RUN //v1/n0/db0/a0;post; => ok');
        Check(1, 1, 0, 1, 1, 0, 0, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a0;post; => ok');
        Check(1, 1, 0, 1, 2, 0, 0, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 0, 1, 3, 0, 0, 'o;H;qOK //v1/n0/db0;msg boom;ret-h;qCancel //v1/n0/db0;msg boom;RUN //v1/n0/db0/a0;post;lec Dialog boom; => ok');
        Check(1, 1, 0, 1, 4, 0, 0, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;c //v1/n0/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 0, 1, 5, 0, 0, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 0, 1, 6, 0, 0, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a0;post; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_Run_Cancel()
    begin
        Check(2, 1, 0, 2, 0, 0, 0, 'o;H;c //v1/n0/db0; => ok');
        Check(1, 1, 0, 2, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h; => ok');
        Check(1, 1, 0, 2, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 0, 2, 3, 0, 0, 'o;H;qCancel //v1/n0/db0;msg boom;ret-h;qCancel //v1/n0/db0;msg boom;RUN //v1/n0/db0/a0;post;lec Dialog boom; => ok');
        Check(1, 1, 0, 2, 4, 0, 0, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;c //v1/n0/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 0, 2, 5, 0, 0, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 0, 2, 6, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_Run_SetVar_LeftOpen()
    begin
        Check(2, 1, 0, 0, 0, 1, 0, 'o;H;c //v2/n0/db0; => ok');
        Check(1, 1, 0, 0, 1, 1, 0, 'o;H;qCancel //v2/n0/db0;c //v2/n0/db0; => ok');
        Check(1, 1, 0, 0, 2, 1, 0, 'o;H;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 0, 0, 3, 1, 0, 'o;H;qCancel //v2/n0/db0;msg boom;RUN //g2/n0/db0/a0;post;lec Dialog boom; => ok');
        Check(1, 1, 0, 0, 4, 1, 0, 'o;H;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_Run_SetVar_OK()
    begin
        Check(2, 1, 0, 1, 0, 1, 0, 'o;H;c //v2/n0/db0;RUN //g2/n0/db0/a0;post; => ok');
        Check(1, 1, 0, 1, 1, 1, 0, 'o;H;qOK //v2/n0/db0;c //v2/n0/db0;ret-h;RUN //g2/n0/db0/a0;post; => ok');
        Check(1, 1, 0, 1, 2, 1, 0, 'o;H;qOK //v2/n0/db0;ret-h;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 0, 1, 3, 1, 0, 'o;H;qOK //v2/n0/db0;msg boom;ret-h;qCancel //v2/n0/db0;msg boom;RUN //g2/n0/db0/a0;post;lec Dialog boom; => ok');
        Check(1, 1, 0, 1, 4, 1, 0, 'o;H;qOK //v2/n0/db0;ret-h;qCancel //v2/n0/db0;c //v2/n0/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_Run_SetVar_Cancel()
    begin
        Check(2, 1, 0, 2, 0, 1, 0, 'o;H;c //v2/n0/db0; => ok');
        Check(1, 1, 0, 2, 1, 1, 0, 'o;H;qCancel //v2/n0/db0;c //v2/n0/db0;ret-h; => ok');
        Check(1, 1, 0, 2, 2, 1, 0, 'o;H;qCancel //v2/n0/db0;ret-h;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 0, 2, 3, 1, 0, 'o;H;qCancel //v2/n0/db0;msg boom;ret-h;qCancel //v2/n0/db0;msg boom;RUN //g2/n0/db0/a0;post;lec Dialog boom; => ok');
        Check(1, 1, 0, 2, 4, 1, 0, 'o;H;qCancel //v2/n0/db0;ret-h;qCancel //v2/n0/db0;c //v2/n0/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_Run_SetDescr_LeftOpen()
    begin
        Check(2, 1, 0, 0, 0, 2, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 0, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 0, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 0, 3, 2, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 0, 4, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_Run_SetDescr_OK()
    begin
        Check(2, 1, 0, 1, 0, 2, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 1, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 1, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 1, 3, 2, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 1, 4, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_Run_SetDescr_Cancel()
    begin
        Check(2, 1, 0, 2, 0, 2, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 2, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 2, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 2, 3, 2, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 2, 4, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_Run_SetKey_LeftOpen()
    begin
        Check(2, 1, 0, 0, 0, 3, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 0, 1, 3, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 0, 2, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 0, 3, 3, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 0, 4, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_Run_SetKey_OK()
    begin
        Check(2, 1, 0, 1, 0, 3, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 1, 1, 3, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 1, 2, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 1, 3, 3, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 1, 4, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_Run_SetKey_Cancel()
    begin
        Check(2, 1, 0, 2, 0, 3, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 2, 1, 3, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 2, 2, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 2, 3, 3, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 1, 0, 2, 4, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_Run_SetVar_LeftOpen()
    begin
        Check(2, 1, 1, 0, 0, 1, 0, 'o;H;c A/d1/v2/n1/db0; => ok');
        Check(1, 1, 1, 0, 1, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;c A/d1/v2/n1/db0; => ok');
        Check(1, 1, 1, 0, 2, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;RUN A/d1/g2/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 0, 3, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;msg boom;RUN A/d1/g2/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 1, 0, 4, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;RUN A/d1/g2/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_Run_SetVar_OK()
    begin
        Check(2, 1, 1, 1, 0, 1, 0, 'o;H;c A/d1/v2/n1/db0;RUN A/d1/g2/n1/db0/a1;post; => ok');
        Check(1, 1, 1, 1, 1, 1, 0, 'o;H;qOK A/d1/v2/n1/db0;c A/d1/v2/n1/db0;ret-h;RUN A/d1/g2/n1/db0/a1;post; => ok');
        Check(1, 1, 1, 1, 2, 1, 0, 'o;H;qOK A/d1/v2/n1/db0;ret-h;qCancel A/d1/v2/n1/db0;RUN A/d1/g2/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 1, 3, 1, 0, 'o;H;qOK A/d1/v2/n1/db0;msg boom;ret-h;qCancel A/d1/v2/n1/db0;msg boom;RUN A/d1/g2/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 1, 1, 4, 1, 0, 'o;H;qOK A/d1/v2/n1/db0;ret-h;qCancel A/d1/v2/n1/db0;c A/d1/v2/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_Run_SetVar_Cancel()
    begin
        Check(2, 1, 1, 2, 0, 1, 0, 'o;H;c A/d1/v2/n1/db0; => ok');
        Check(1, 1, 1, 2, 1, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;c A/d1/v2/n1/db0;ret-h; => ok');
        Check(1, 1, 1, 2, 2, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;ret-h;qCancel A/d1/v2/n1/db0;RUN A/d1/g2/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 2, 3, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;msg boom;ret-h;qCancel A/d1/v2/n1/db0;msg boom;RUN A/d1/g2/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 1, 2, 4, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;ret-h;qCancel A/d1/v2/n1/db0;c A/d1/v2/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_Run_SetDescr_LeftOpen()
    begin
        Check(2, 1, 1, 0, 0, 2, 0, 'o;H;c A/typed/v1/n1/db0; => ok');
        Check(1, 1, 1, 0, 1, 2, 0, 'o;H;qCancel A/typed/v1/n1/db0;c A/typed/v1/n1/db0; => ok');
        Check(1, 1, 1, 0, 2, 2, 0, 'o;H;qCancel A/typed/v1/n1/db0;RUN A/typed/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 0, 3, 2, 0, 'o;H;qCancel A/typed/v1/n1/db0;msg boom;RUN A/typed/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 1, 0, 4, 2, 0, 'o;H;qCancel A/typed/v1/n1/db0;RUN A/typed/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_Run_SetDescr_OK()
    begin
        Check(2, 1, 1, 1, 0, 2, 0, 'o;H;c A/typed/v1/n1/db0;RUN A/typed/v1/n1/db0/a1;post; => ok');
        Check(1, 1, 1, 1, 1, 2, 0, 'o;H;qOK A/typed/v1/n1/db0;c A/typed/v1/n1/db0;ret-h;RUN A/typed/v1/n1/db0/a1;post; => ok');
        Check(1, 1, 1, 1, 2, 2, 0, 'o;H;qOK A/typed/v1/n1/db0;ret-h;qCancel A/typed/v1/n1/db0;RUN A/typed/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 1, 3, 2, 0, 'o;H;qOK A/typed/v1/n1/db0;msg boom;ret-h;qCancel A/typed/v1/n1/db0;msg boom;RUN A/typed/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 1, 1, 4, 2, 0, 'o;H;qOK A/typed/v1/n1/db0;ret-h;qCancel A/typed/v1/n1/db0;c A/typed/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_Run_SetDescr_Cancel()
    begin
        Check(2, 1, 1, 2, 0, 2, 0, 'o;H;c A/typed/v1/n1/db0; => ok');
        Check(1, 1, 1, 2, 1, 2, 0, 'o;H;qCancel A/typed/v1/n1/db0;c A/typed/v1/n1/db0;ret-h; => ok');
        Check(1, 1, 1, 2, 2, 2, 0, 'o;H;qCancel A/typed/v1/n1/db0;ret-h;qCancel A/typed/v1/n1/db0;RUN A/typed/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 2, 3, 2, 0, 'o;H;qCancel A/typed/v1/n1/db0;msg boom;ret-h;qCancel A/typed/v1/n1/db0;msg boom;RUN A/typed/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 1, 2, 4, 2, 0, 'o;H;qCancel A/typed/v1/n1/db0;ret-h;qCancel A/typed/v1/n1/db0;c A/typed/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_Run_SetKey_LeftOpen()
    begin
        Check(2, 1, 1, 0, 0, 3, 0, 'o;H;c Z/d1/v1/n1/db0; => ok');
        Check(1, 1, 1, 0, 1, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db0;c Z/d1/v1/n1/db0; => ok');
        Check(1, 1, 1, 0, 2, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db0;RUN Z/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 0, 3, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db0;msg boom;RUN Z/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 1, 0, 4, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db0;RUN Z/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_Run_SetKey_OK()
    begin
        Check(2, 1, 1, 1, 0, 3, 0, 'o;H;c Z/d1/v1/n1/db0;RUN Z/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 1, 1, 1, 1, 3, 0, 'o;H;qOK Z/d1/v1/n1/db0;c Z/d1/v1/n1/db0;ret-h;RUN Z/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 1, 1, 1, 2, 3, 0, 'o;H;qOK Z/d1/v1/n1/db0;ret-h;qCancel Z/d1/v1/n1/db0;RUN Z/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 1, 3, 3, 0, 'o;H;qOK Z/d1/v1/n1/db0;msg boom;ret-h;qCancel Z/d1/v1/n1/db0;msg boom;RUN Z/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 1, 1, 4, 3, 0, 'o;H;qOK Z/d1/v1/n1/db0;ret-h;qCancel Z/d1/v1/n1/db0;c Z/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_Run_SetKey_Cancel()
    begin
        Check(2, 1, 1, 2, 0, 3, 0, 'o;H;c Z/d1/v1/n1/db0; => ok');
        Check(1, 1, 1, 2, 1, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db0;c Z/d1/v1/n1/db0;ret-h; => ok');
        Check(1, 1, 1, 2, 2, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db0;ret-h;qCancel Z/d1/v1/n1/db0;RUN Z/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 1, 2, 3, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db0;msg boom;ret-h;qCancel Z/d1/v1/n1/db0;msg boom;RUN Z/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 1, 2, 4, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db0;ret-h;qCancel Z/d1/v1/n1/db0;c Z/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_Run_LeftOpen()
    begin
        Check(2, 1, 3, 0, 0, 0, 0, 'o;H;c A/d1/v1/n3/db0; => ok');
        Check(1, 1, 3, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;c A/d1/v1/n3/db0; => ok');
        Check(1, 1, 3, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;msg boom;RUN A/d1/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 3, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 0, 5, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;mod;RUN A/d1/v1/n3/db0/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 0, 6, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;mod;c A/d1/v1/n3/db0; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_Run_OK()
    begin
        Check(2, 1, 3, 1, 0, 0, 0, 'o;H;c A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1;post; => ok');
        Check(1, 1, 3, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n3/db0;c A/d1/v1/n3/db0;ret-h;RUN A/d1/v1/n3/db0/a1;post; => ok');
        Check(1, 1, 3, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n3/db0;ret-h;qCancel A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n3/db0;msg boom;ret-h;qCancel A/d1/v1/n3/db0;msg boom;RUN A/d1/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 3, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n3/db0;ret-h;qCancel A/d1/v1/n3/db0;c A/d1/v1/n3/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 1, 5, 0, 0, 'o;H;qOK A/d1/v1/n3/db0;mod;ret-h;qCancel A/d1/v1/n3/db0;mod;RUN A/d1/v1/n3/db0/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 1, 6, 0, 0, 'o;H;qOK A/d1/v1/n3/db0;mod;c A/d1/v1/n3/db0;ret-h;RUN A/d1/v1/n3/db0/a11;post; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_Run_Cancel()
    begin
        Check(2, 1, 3, 2, 0, 0, 0, 'o;H;c A/d1/v1/n3/db0; => ok');
        Check(1, 1, 3, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;c A/d1/v1/n3/db0;ret-h; => ok');
        Check(1, 1, 3, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;ret-h;qCancel A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;msg boom;ret-h;qCancel A/d1/v1/n3/db0;msg boom;RUN A/d1/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 3, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;ret-h;qCancel A/d1/v1/n3/db0;c A/d1/v1/n3/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 2, 5, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;mod;ret-h;qCancel A/d1/v1/n3/db0;mod;RUN A/d1/v1/n3/db0/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 2, 6, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;mod;c A/d1/v1/n3/db0;ret-h; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_Run_SetVar_LeftOpen()
    begin
        Check(2, 1, 3, 0, 0, 1, 0, 'o;H;c A/d1/v2/n3/db0; => ok');
        Check(1, 1, 3, 0, 1, 1, 0, 'o;H;qCancel A/d1/v2/n3/db0;c A/d1/v2/n3/db0; => ok');
        Check(1, 1, 3, 0, 2, 1, 0, 'o;H;qCancel A/d1/v2/n3/db0;RUN A/d1/g2/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 0, 3, 1, 0, 'o;H;qCancel A/d1/v2/n3/db0;msg boom;RUN A/d1/g2/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 3, 0, 4, 1, 0, 'o;H;qCancel A/d1/v2/n3/db0;RUN A/d1/g2/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_Run_SetVar_OK()
    begin
        Check(2, 1, 3, 1, 0, 1, 0, 'o;H;c A/d1/v2/n3/db0;RUN A/d1/g2/n3/db0/a1;post; => ok');
        Check(1, 1, 3, 1, 1, 1, 0, 'o;H;qOK A/d1/v2/n3/db0;c A/d1/v2/n3/db0;ret-h;RUN A/d1/g2/n3/db0/a1;post; => ok');
        Check(1, 1, 3, 1, 2, 1, 0, 'o;H;qOK A/d1/v2/n3/db0;ret-h;qCancel A/d1/v2/n3/db0;RUN A/d1/g2/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 1, 3, 1, 0, 'o;H;qOK A/d1/v2/n3/db0;msg boom;ret-h;qCancel A/d1/v2/n3/db0;msg boom;RUN A/d1/g2/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 3, 1, 4, 1, 0, 'o;H;qOK A/d1/v2/n3/db0;ret-h;qCancel A/d1/v2/n3/db0;c A/d1/v2/n3/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_Run_SetVar_Cancel()
    begin
        Check(2, 1, 3, 2, 0, 1, 0, 'o;H;c A/d1/v2/n3/db0; => ok');
        Check(1, 1, 3, 2, 1, 1, 0, 'o;H;qCancel A/d1/v2/n3/db0;c A/d1/v2/n3/db0;ret-h; => ok');
        Check(1, 1, 3, 2, 2, 1, 0, 'o;H;qCancel A/d1/v2/n3/db0;ret-h;qCancel A/d1/v2/n3/db0;RUN A/d1/g2/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 2, 3, 1, 0, 'o;H;qCancel A/d1/v2/n3/db0;msg boom;ret-h;qCancel A/d1/v2/n3/db0;msg boom;RUN A/d1/g2/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 3, 2, 4, 1, 0, 'o;H;qCancel A/d1/v2/n3/db0;ret-h;qCancel A/d1/v2/n3/db0;c A/d1/v2/n3/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_Run_SetDescr_LeftOpen()
    begin
        Check(2, 1, 3, 0, 0, 2, 0, 'o;H;c A/typed/v1/n3/db0; => ok');
        Check(1, 1, 3, 0, 1, 2, 0, 'o;H;qCancel A/typed/v1/n3/db0;c A/typed/v1/n3/db0; => ok');
        Check(1, 1, 3, 0, 2, 2, 0, 'o;H;qCancel A/typed/v1/n3/db0;RUN A/typed/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 0, 3, 2, 0, 'o;H;qCancel A/typed/v1/n3/db0;msg boom;RUN A/typed/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 3, 0, 4, 2, 0, 'o;H;qCancel A/typed/v1/n3/db0;RUN A/typed/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_Run_SetDescr_OK()
    begin
        Check(2, 1, 3, 1, 0, 2, 0, 'o;H;c A/typed/v1/n3/db0;RUN A/typed/v1/n3/db0/a1;post; => ok');
        Check(1, 1, 3, 1, 1, 2, 0, 'o;H;qOK A/typed/v1/n3/db0;c A/typed/v1/n3/db0;ret-h;RUN A/typed/v1/n3/db0/a1;post; => ok');
        Check(1, 1, 3, 1, 2, 2, 0, 'o;H;qOK A/typed/v1/n3/db0;ret-h;qCancel A/typed/v1/n3/db0;RUN A/typed/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 1, 3, 2, 0, 'o;H;qOK A/typed/v1/n3/db0;msg boom;ret-h;qCancel A/typed/v1/n3/db0;msg boom;RUN A/typed/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 3, 1, 4, 2, 0, 'o;H;qOK A/typed/v1/n3/db0;ret-h;qCancel A/typed/v1/n3/db0;c A/typed/v1/n3/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_Run_SetDescr_Cancel()
    begin
        Check(2, 1, 3, 2, 0, 2, 0, 'o;H;c A/typed/v1/n3/db0; => ok');
        Check(1, 1, 3, 2, 1, 2, 0, 'o;H;qCancel A/typed/v1/n3/db0;c A/typed/v1/n3/db0;ret-h; => ok');
        Check(1, 1, 3, 2, 2, 2, 0, 'o;H;qCancel A/typed/v1/n3/db0;ret-h;qCancel A/typed/v1/n3/db0;RUN A/typed/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 2, 3, 2, 0, 'o;H;qCancel A/typed/v1/n3/db0;msg boom;ret-h;qCancel A/typed/v1/n3/db0;msg boom;RUN A/typed/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 3, 2, 4, 2, 0, 'o;H;qCancel A/typed/v1/n3/db0;ret-h;qCancel A/typed/v1/n3/db0;c A/typed/v1/n3/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_Run_SetKey_LeftOpen()
    begin
        Check(2, 1, 3, 0, 0, 3, 0, 'o;H;c Z/d1/v1/n3/db0; => ok');
        Check(1, 1, 3, 0, 1, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db0;c Z/d1/v1/n3/db0; => ok');
        Check(1, 1, 3, 0, 2, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db0;RUN Z/d1/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 0, 3, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db0;msg boom;RUN Z/d1/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 3, 0, 4, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db0;RUN Z/d1/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_Run_SetKey_OK()
    begin
        Check(2, 1, 3, 1, 0, 3, 0, 'o;H;c Z/d1/v1/n3/db0;RUN Z/d1/v1/n3/db0/a1;post; => ok');
        Check(1, 1, 3, 1, 1, 3, 0, 'o;H;qOK Z/d1/v1/n3/db0;c Z/d1/v1/n3/db0;ret-h;RUN Z/d1/v1/n3/db0/a1;post; => ok');
        Check(1, 1, 3, 1, 2, 3, 0, 'o;H;qOK Z/d1/v1/n3/db0;ret-h;qCancel Z/d1/v1/n3/db0;RUN Z/d1/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 1, 3, 3, 0, 'o;H;qOK Z/d1/v1/n3/db0;msg boom;ret-h;qCancel Z/d1/v1/n3/db0;msg boom;RUN Z/d1/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 3, 1, 4, 3, 0, 'o;H;qOK Z/d1/v1/n3/db0;ret-h;qCancel Z/d1/v1/n3/db0;c Z/d1/v1/n3/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_Run_SetKey_Cancel()
    begin
        Check(2, 1, 3, 2, 0, 3, 0, 'o;H;c Z/d1/v1/n3/db0; => ok');
        Check(1, 1, 3, 2, 1, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db0;c Z/d1/v1/n3/db0;ret-h; => ok');
        Check(1, 1, 3, 2, 2, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db0;ret-h;qCancel Z/d1/v1/n3/db0;RUN Z/d1/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 1, 3, 2, 3, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db0;msg boom;ret-h;qCancel Z/d1/v1/n3/db0;msg boom;RUN Z/d1/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 1, 3, 2, 4, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db0;ret-h;qCancel Z/d1/v1/n3/db0;c Z/d1/v1/n3/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_VarRun_LeftOpen()
    begin
        Check(2, 9, 0, 0, 0, 0, 0, 'o;H;c //v1/n0/db0; => ok');
        Check(1, 9, 0, 0, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
        Check(1, 9, 0, 0, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 0, 0, 3, 0, 0, 'o;H;qCancel //v1/n0/db0;msg boom;RUN //v1/n0/db0/a0;post;lec Dialog boom; => ok');
        Check(1, 9, 0, 0, 4, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 0, 0, 5, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 0, 0, 6, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_VarRun_OK()
    begin
        Check(2, 9, 0, 1, 0, 0, 0, 'o;H;c //v1/n0/db0;RUN //v1/n0/db0/a0;post; => ok');
        Check(1, 9, 0, 1, 1, 0, 0, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a0;post; => ok');
        Check(1, 9, 0, 1, 2, 0, 0, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 0, 1, 3, 0, 0, 'o;H;qOK //v1/n0/db0;msg boom;ret-h;qCancel //v1/n0/db0;msg boom;RUN //v1/n0/db0/a0;post;lec Dialog boom; => ok');
        Check(1, 9, 0, 1, 4, 0, 0, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;c //v1/n0/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 0, 1, 5, 0, 0, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 0, 1, 6, 0, 0, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a0;post; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_VarRun_Cancel()
    begin
        Check(2, 9, 0, 2, 0, 0, 0, 'o;H;c //v1/n0/db0; => ok');
        Check(1, 9, 0, 2, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h; => ok');
        Check(1, 9, 0, 2, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 0, 2, 3, 0, 0, 'o;H;qCancel //v1/n0/db0;msg boom;ret-h;qCancel //v1/n0/db0;msg boom;RUN //v1/n0/db0/a0;post;lec Dialog boom; => ok');
        Check(1, 9, 0, 2, 4, 0, 0, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;c //v1/n0/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 0, 2, 5, 0, 0, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 0, 2, 6, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_VarRun_SetVar_LeftOpen()
    begin
        Check(2, 9, 0, 0, 0, 1, 0, 'o;H;c //v2/n0/db0; => ok');
        Check(1, 9, 0, 0, 1, 1, 0, 'o;H;qCancel //v2/n0/db0;c //v2/n0/db0; => ok');
        Check(1, 9, 0, 0, 2, 1, 0, 'o;H;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 0, 0, 3, 1, 0, 'o;H;qCancel //v2/n0/db0;msg boom;RUN //g2/n0/db0/a0;post;lec Dialog boom; => ok');
        Check(1, 9, 0, 0, 4, 1, 0, 'o;H;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_VarRun_SetVar_OK()
    begin
        Check(2, 9, 0, 1, 0, 1, 0, 'o;H;c //v2/n0/db0;RUN //g2/n0/db0/a0;post; => ok');
        Check(1, 9, 0, 1, 1, 1, 0, 'o;H;qOK //v2/n0/db0;c //v2/n0/db0;ret-h;RUN //g2/n0/db0/a0;post; => ok');
        Check(1, 9, 0, 1, 2, 1, 0, 'o;H;qOK //v2/n0/db0;ret-h;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 0, 1, 3, 1, 0, 'o;H;qOK //v2/n0/db0;msg boom;ret-h;qCancel //v2/n0/db0;msg boom;RUN //g2/n0/db0/a0;post;lec Dialog boom; => ok');
        Check(1, 9, 0, 1, 4, 1, 0, 'o;H;qOK //v2/n0/db0;ret-h;qCancel //v2/n0/db0;c //v2/n0/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_VarRun_SetVar_Cancel()
    begin
        Check(2, 9, 0, 2, 0, 1, 0, 'o;H;c //v2/n0/db0; => ok');
        Check(1, 9, 0, 2, 1, 1, 0, 'o;H;qCancel //v2/n0/db0;c //v2/n0/db0;ret-h; => ok');
        Check(1, 9, 0, 2, 2, 1, 0, 'o;H;qCancel //v2/n0/db0;ret-h;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 0, 2, 3, 1, 0, 'o;H;qCancel //v2/n0/db0;msg boom;ret-h;qCancel //v2/n0/db0;msg boom;RUN //g2/n0/db0/a0;post;lec Dialog boom; => ok');
        Check(1, 9, 0, 2, 4, 1, 0, 'o;H;qCancel //v2/n0/db0;ret-h;qCancel //v2/n0/db0;c //v2/n0/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_VarRun_SetDescr_LeftOpen()
    begin
        Check(2, 9, 0, 0, 0, 2, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 0, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 0, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 0, 3, 2, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 0, 4, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_VarRun_SetDescr_OK()
    begin
        Check(2, 9, 0, 1, 0, 2, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 1, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 1, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 1, 3, 2, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 1, 4, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_VarRun_SetDescr_Cancel()
    begin
        Check(2, 9, 0, 2, 0, 2, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 2, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 2, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 2, 3, 2, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 2, 4, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_VarRun_SetKey_LeftOpen()
    begin
        Check(2, 9, 0, 0, 0, 3, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 0, 1, 3, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 0, 2, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 0, 3, 3, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 0, 4, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_VarRun_SetKey_OK()
    begin
        Check(2, 9, 0, 1, 0, 3, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 1, 1, 3, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 1, 2, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 1, 3, 3, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 1, 4, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows0_VarRun_SetKey_Cancel()
    begin
        Check(2, 9, 0, 2, 0, 3, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 2, 1, 3, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 2, 2, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 2, 3, 3, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(1, 9, 0, 2, 4, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRun_SetVar_LeftOpen()
    begin
        Check(2, 9, 1, 0, 0, 1, 0, 'o;H;c A/d1/v2/n1/db0; => ok');
        Check(1, 9, 1, 0, 1, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;c A/d1/v2/n1/db0; => ok');
        Check(1, 9, 1, 0, 2, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;RUN A/d1/g2/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 0, 3, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;msg boom;RUN A/d1/g2/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 1, 0, 4, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;RUN A/d1/g2/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRun_SetVar_OK()
    begin
        Check(2, 9, 1, 1, 0, 1, 0, 'o;H;c A/d1/v2/n1/db0;RUN A/d1/g2/n1/db0/a1;post; => ok');
        Check(1, 9, 1, 1, 1, 1, 0, 'o;H;qOK A/d1/v2/n1/db0;c A/d1/v2/n1/db0;ret-h;RUN A/d1/g2/n1/db0/a1;post; => ok');
        Check(1, 9, 1, 1, 2, 1, 0, 'o;H;qOK A/d1/v2/n1/db0;ret-h;qCancel A/d1/v2/n1/db0;RUN A/d1/g2/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 1, 3, 1, 0, 'o;H;qOK A/d1/v2/n1/db0;msg boom;ret-h;qCancel A/d1/v2/n1/db0;msg boom;RUN A/d1/g2/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 1, 1, 4, 1, 0, 'o;H;qOK A/d1/v2/n1/db0;ret-h;qCancel A/d1/v2/n1/db0;c A/d1/v2/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRun_SetVar_Cancel()
    begin
        Check(2, 9, 1, 2, 0, 1, 0, 'o;H;c A/d1/v2/n1/db0; => ok');
        Check(1, 9, 1, 2, 1, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;c A/d1/v2/n1/db0;ret-h; => ok');
        Check(1, 9, 1, 2, 2, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;ret-h;qCancel A/d1/v2/n1/db0;RUN A/d1/g2/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 2, 3, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;msg boom;ret-h;qCancel A/d1/v2/n1/db0;msg boom;RUN A/d1/g2/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 1, 2, 4, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;ret-h;qCancel A/d1/v2/n1/db0;c A/d1/v2/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRun_SetDescr_LeftOpen()
    begin
        Check(2, 9, 1, 0, 0, 2, 0, 'o;H;c A/typed/v1/n1/db0; => ok');
        Check(1, 9, 1, 0, 1, 2, 0, 'o;H;qCancel A/typed/v1/n1/db0;c A/typed/v1/n1/db0; => ok');
        Check(1, 9, 1, 0, 2, 2, 0, 'o;H;qCancel A/typed/v1/n1/db0;RUN A/typed/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 0, 3, 2, 0, 'o;H;qCancel A/typed/v1/n1/db0;msg boom;RUN A/typed/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 1, 0, 4, 2, 0, 'o;H;qCancel A/typed/v1/n1/db0;RUN A/typed/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRun_SetDescr_OK()
    begin
        Check(2, 9, 1, 1, 0, 2, 0, 'o;H;c A/typed/v1/n1/db0;RUN A/typed/v1/n1/db0/a1;post; => ok');
        Check(1, 9, 1, 1, 1, 2, 0, 'o;H;qOK A/typed/v1/n1/db0;c A/typed/v1/n1/db0;ret-h;RUN A/typed/v1/n1/db0/a1;post; => ok');
        Check(1, 9, 1, 1, 2, 2, 0, 'o;H;qOK A/typed/v1/n1/db0;ret-h;qCancel A/typed/v1/n1/db0;RUN A/typed/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 1, 3, 2, 0, 'o;H;qOK A/typed/v1/n1/db0;msg boom;ret-h;qCancel A/typed/v1/n1/db0;msg boom;RUN A/typed/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 1, 1, 4, 2, 0, 'o;H;qOK A/typed/v1/n1/db0;ret-h;qCancel A/typed/v1/n1/db0;c A/typed/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRun_SetDescr_Cancel()
    begin
        Check(2, 9, 1, 2, 0, 2, 0, 'o;H;c A/typed/v1/n1/db0; => ok');
        Check(1, 9, 1, 2, 1, 2, 0, 'o;H;qCancel A/typed/v1/n1/db0;c A/typed/v1/n1/db0;ret-h; => ok');
        Check(1, 9, 1, 2, 2, 2, 0, 'o;H;qCancel A/typed/v1/n1/db0;ret-h;qCancel A/typed/v1/n1/db0;RUN A/typed/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 2, 3, 2, 0, 'o;H;qCancel A/typed/v1/n1/db0;msg boom;ret-h;qCancel A/typed/v1/n1/db0;msg boom;RUN A/typed/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 1, 2, 4, 2, 0, 'o;H;qCancel A/typed/v1/n1/db0;ret-h;qCancel A/typed/v1/n1/db0;c A/typed/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRun_SetKey_LeftOpen()
    begin
        Check(2, 9, 1, 0, 0, 3, 0, 'o;H;c Z/d1/v1/n1/db0; => ok');
        Check(1, 9, 1, 0, 1, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db0;c Z/d1/v1/n1/db0; => ok');
        Check(1, 9, 1, 0, 2, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db0;RUN Z/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 0, 3, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db0;msg boom;RUN Z/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 1, 0, 4, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db0;RUN Z/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRun_SetKey_OK()
    begin
        Check(2, 9, 1, 1, 0, 3, 0, 'o;H;c Z/d1/v1/n1/db0;RUN Z/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 9, 1, 1, 1, 3, 0, 'o;H;qOK Z/d1/v1/n1/db0;c Z/d1/v1/n1/db0;ret-h;RUN Z/d1/v1/n1/db0/a1;post; => ok');
        Check(1, 9, 1, 1, 2, 3, 0, 'o;H;qOK Z/d1/v1/n1/db0;ret-h;qCancel Z/d1/v1/n1/db0;RUN Z/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 1, 3, 3, 0, 'o;H;qOK Z/d1/v1/n1/db0;msg boom;ret-h;qCancel Z/d1/v1/n1/db0;msg boom;RUN Z/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 1, 1, 4, 3, 0, 'o;H;qOK Z/d1/v1/n1/db0;ret-h;qCancel Z/d1/v1/n1/db0;c Z/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows1_VarRun_SetKey_Cancel()
    begin
        Check(2, 9, 1, 2, 0, 3, 0, 'o;H;c Z/d1/v1/n1/db0; => ok');
        Check(1, 9, 1, 2, 1, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db0;c Z/d1/v1/n1/db0;ret-h; => ok');
        Check(1, 9, 1, 2, 2, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db0;ret-h;qCancel Z/d1/v1/n1/db0;RUN Z/d1/v1/n1/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 1, 2, 3, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db0;msg boom;ret-h;qCancel Z/d1/v1/n1/db0;msg boom;RUN Z/d1/v1/n1/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 1, 2, 4, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db0;ret-h;qCancel Z/d1/v1/n1/db0;c Z/d1/v1/n1/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_VarRun_LeftOpen()
    begin
        Check(2, 9, 3, 0, 0, 0, 0, 'o;H;c A/d1/v1/n3/db0; => ok');
        Check(1, 9, 3, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;c A/d1/v1/n3/db0; => ok');
        Check(1, 9, 3, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;msg boom;RUN A/d1/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 3, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 0, 5, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;mod;RUN A/d1/v1/n3/db0/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 0, 6, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;mod;c A/d1/v1/n3/db0; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_VarRun_OK()
    begin
        Check(2, 9, 3, 1, 0, 0, 0, 'o;H;c A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1;post; => ok');
        Check(1, 9, 3, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n3/db0;c A/d1/v1/n3/db0;ret-h;RUN A/d1/v1/n3/db0/a1;post; => ok');
        Check(1, 9, 3, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n3/db0;ret-h;qCancel A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n3/db0;msg boom;ret-h;qCancel A/d1/v1/n3/db0;msg boom;RUN A/d1/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 3, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n3/db0;ret-h;qCancel A/d1/v1/n3/db0;c A/d1/v1/n3/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 1, 5, 0, 0, 'o;H;qOK A/d1/v1/n3/db0;mod;ret-h;qCancel A/d1/v1/n3/db0;mod;RUN A/d1/v1/n3/db0/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 1, 6, 0, 0, 'o;H;qOK A/d1/v1/n3/db0;mod;c A/d1/v1/n3/db0;ret-h;RUN A/d1/v1/n3/db0/a11;post; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_VarRun_Cancel()
    begin
        Check(2, 9, 3, 2, 0, 0, 0, 'o;H;c A/d1/v1/n3/db0; => ok');
        Check(1, 9, 3, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;c A/d1/v1/n3/db0;ret-h; => ok');
        Check(1, 9, 3, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;ret-h;qCancel A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;msg boom;ret-h;qCancel A/d1/v1/n3/db0;msg boom;RUN A/d1/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 3, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;ret-h;qCancel A/d1/v1/n3/db0;c A/d1/v1/n3/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 2, 5, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;mod;ret-h;qCancel A/d1/v1/n3/db0;mod;RUN A/d1/v1/n3/db0/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 2, 6, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;mod;c A/d1/v1/n3/db0;ret-h; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_VarRun_SetVar_LeftOpen()
    begin
        Check(2, 9, 3, 0, 0, 1, 0, 'o;H;c A/d1/v2/n3/db0; => ok');
        Check(1, 9, 3, 0, 1, 1, 0, 'o;H;qCancel A/d1/v2/n3/db0;c A/d1/v2/n3/db0; => ok');
        Check(1, 9, 3, 0, 2, 1, 0, 'o;H;qCancel A/d1/v2/n3/db0;RUN A/d1/g2/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 0, 3, 1, 0, 'o;H;qCancel A/d1/v2/n3/db0;msg boom;RUN A/d1/g2/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 3, 0, 4, 1, 0, 'o;H;qCancel A/d1/v2/n3/db0;RUN A/d1/g2/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_VarRun_SetVar_OK()
    begin
        Check(2, 9, 3, 1, 0, 1, 0, 'o;H;c A/d1/v2/n3/db0;RUN A/d1/g2/n3/db0/a1;post; => ok');
        Check(1, 9, 3, 1, 1, 1, 0, 'o;H;qOK A/d1/v2/n3/db0;c A/d1/v2/n3/db0;ret-h;RUN A/d1/g2/n3/db0/a1;post; => ok');
        Check(1, 9, 3, 1, 2, 1, 0, 'o;H;qOK A/d1/v2/n3/db0;ret-h;qCancel A/d1/v2/n3/db0;RUN A/d1/g2/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 1, 3, 1, 0, 'o;H;qOK A/d1/v2/n3/db0;msg boom;ret-h;qCancel A/d1/v2/n3/db0;msg boom;RUN A/d1/g2/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 3, 1, 4, 1, 0, 'o;H;qOK A/d1/v2/n3/db0;ret-h;qCancel A/d1/v2/n3/db0;c A/d1/v2/n3/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_VarRun_SetVar_Cancel()
    begin
        Check(2, 9, 3, 2, 0, 1, 0, 'o;H;c A/d1/v2/n3/db0; => ok');
        Check(1, 9, 3, 2, 1, 1, 0, 'o;H;qCancel A/d1/v2/n3/db0;c A/d1/v2/n3/db0;ret-h; => ok');
        Check(1, 9, 3, 2, 2, 1, 0, 'o;H;qCancel A/d1/v2/n3/db0;ret-h;qCancel A/d1/v2/n3/db0;RUN A/d1/g2/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 2, 3, 1, 0, 'o;H;qCancel A/d1/v2/n3/db0;msg boom;ret-h;qCancel A/d1/v2/n3/db0;msg boom;RUN A/d1/g2/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 3, 2, 4, 1, 0, 'o;H;qCancel A/d1/v2/n3/db0;ret-h;qCancel A/d1/v2/n3/db0;c A/d1/v2/n3/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_VarRun_SetDescr_LeftOpen()
    begin
        Check(2, 9, 3, 0, 0, 2, 0, 'o;H;c A/typed/v1/n3/db0; => ok');
        Check(1, 9, 3, 0, 1, 2, 0, 'o;H;qCancel A/typed/v1/n3/db0;c A/typed/v1/n3/db0; => ok');
        Check(1, 9, 3, 0, 2, 2, 0, 'o;H;qCancel A/typed/v1/n3/db0;RUN A/typed/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 0, 3, 2, 0, 'o;H;qCancel A/typed/v1/n3/db0;msg boom;RUN A/typed/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 3, 0, 4, 2, 0, 'o;H;qCancel A/typed/v1/n3/db0;RUN A/typed/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_VarRun_SetDescr_OK()
    begin
        Check(2, 9, 3, 1, 0, 2, 0, 'o;H;c A/typed/v1/n3/db0;RUN A/typed/v1/n3/db0/a1;post; => ok');
        Check(1, 9, 3, 1, 1, 2, 0, 'o;H;qOK A/typed/v1/n3/db0;c A/typed/v1/n3/db0;ret-h;RUN A/typed/v1/n3/db0/a1;post; => ok');
        Check(1, 9, 3, 1, 2, 2, 0, 'o;H;qOK A/typed/v1/n3/db0;ret-h;qCancel A/typed/v1/n3/db0;RUN A/typed/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 1, 3, 2, 0, 'o;H;qOK A/typed/v1/n3/db0;msg boom;ret-h;qCancel A/typed/v1/n3/db0;msg boom;RUN A/typed/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 3, 1, 4, 2, 0, 'o;H;qOK A/typed/v1/n3/db0;ret-h;qCancel A/typed/v1/n3/db0;c A/typed/v1/n3/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_VarRun_SetDescr_Cancel()
    begin
        Check(2, 9, 3, 2, 0, 2, 0, 'o;H;c A/typed/v1/n3/db0; => ok');
        Check(1, 9, 3, 2, 1, 2, 0, 'o;H;qCancel A/typed/v1/n3/db0;c A/typed/v1/n3/db0;ret-h; => ok');
        Check(1, 9, 3, 2, 2, 2, 0, 'o;H;qCancel A/typed/v1/n3/db0;ret-h;qCancel A/typed/v1/n3/db0;RUN A/typed/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 2, 3, 2, 0, 'o;H;qCancel A/typed/v1/n3/db0;msg boom;ret-h;qCancel A/typed/v1/n3/db0;msg boom;RUN A/typed/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 3, 2, 4, 2, 0, 'o;H;qCancel A/typed/v1/n3/db0;ret-h;qCancel A/typed/v1/n3/db0;c A/typed/v1/n3/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_VarRun_SetKey_LeftOpen()
    begin
        Check(2, 9, 3, 0, 0, 3, 0, 'o;H;c Z/d1/v1/n3/db0; => ok');
        Check(1, 9, 3, 0, 1, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db0;c Z/d1/v1/n3/db0; => ok');
        Check(1, 9, 3, 0, 2, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db0;RUN Z/d1/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 0, 3, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db0;msg boom;RUN Z/d1/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 3, 0, 4, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db0;RUN Z/d1/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_VarRun_SetKey_OK()
    begin
        Check(2, 9, 3, 1, 0, 3, 0, 'o;H;c Z/d1/v1/n3/db0;RUN Z/d1/v1/n3/db0/a1;post; => ok');
        Check(1, 9, 3, 1, 1, 3, 0, 'o;H;qOK Z/d1/v1/n3/db0;c Z/d1/v1/n3/db0;ret-h;RUN Z/d1/v1/n3/db0/a1;post; => ok');
        Check(1, 9, 3, 1, 2, 3, 0, 'o;H;qOK Z/d1/v1/n3/db0;ret-h;qCancel Z/d1/v1/n3/db0;RUN Z/d1/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 1, 3, 3, 0, 'o;H;qOK Z/d1/v1/n3/db0;msg boom;ret-h;qCancel Z/d1/v1/n3/db0;msg boom;RUN Z/d1/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 3, 1, 4, 3, 0, 'o;H;qOK Z/d1/v1/n3/db0;ret-h;qCancel Z/d1/v1/n3/db0;c Z/d1/v1/n3/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HTQ,HTN')]
    procedure TempRows3_VarRun_SetKey_Cancel()
    begin
        Check(2, 9, 3, 2, 0, 3, 0, 'o;H;c Z/d1/v1/n3/db0; => ok');
        Check(1, 9, 3, 2, 1, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db0;c Z/d1/v1/n3/db0;ret-h; => ok');
        Check(1, 9, 3, 2, 2, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db0;ret-h;qCancel Z/d1/v1/n3/db0;RUN Z/d1/v1/n3/db0/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
        Check(1, 9, 3, 2, 3, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db0;msg boom;ret-h;qCancel Z/d1/v1/n3/db0;msg boom;RUN Z/d1/v1/n3/db0/a1;post;lec Dialog boom; => ok');
        Check(1, 9, 3, 2, 4, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db0;ret-h;qCancel Z/d1/v1/n3/db0;c Z/d1/v1/n3/db0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_Run_LeftOpen()
    begin
        Check(4, 1, 0, 0, 0, 0, 0, 'o;H;c //v1/n0/db0;after db ; => ok');
        Check(3, 1, 0, 0, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;after db ; => ok');
        Check(3, 1, 0, 0, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 1, 0, 0, 3, 0, 0, 'o;H;qCancel //v1/n0/db0;msg boom;RUN //v1/n0/db0/a0;post;lec Dialog boom;after db ; => ok');
        Check(3, 1, 0, 0, 4, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 1, 0, 0, 5, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 1, 0, 0, 6, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_Run_OK()
    begin
        Check(4, 1, 0, 1, 0, 0, 0, 'o;H;c //v1/n0/db0;RUN //v1/n0/db0/a0;post;after db ; => ok');
        Check(3, 1, 0, 1, 1, 0, 0, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a0;post;after db ; => ok');
        Check(3, 1, 0, 1, 2, 0, 0, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 1, 0, 1, 3, 0, 0, 'o;H;qOK //v1/n0/db0;msg boom;ret-h;qCancel //v1/n0/db0;msg boom;RUN //v1/n0/db0/a0;post;lec Dialog boom;after db ; => ok');
        Check(3, 1, 0, 1, 4, 0, 0, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;c //v1/n0/db0;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 1, 0, 1, 5, 0, 0, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 1, 0, 1, 6, 0, 0, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a0;post;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_Run_Cancel()
    begin
        Check(4, 1, 0, 2, 0, 0, 0, 'o;H;c //v1/n0/db0;after db ; => ok');
        Check(3, 1, 0, 2, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h;after db ; => ok');
        Check(3, 1, 0, 2, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 1, 0, 2, 3, 0, 0, 'o;H;qCancel //v1/n0/db0;msg boom;ret-h;qCancel //v1/n0/db0;msg boom;RUN //v1/n0/db0/a0;post;lec Dialog boom;after db ; => ok');
        Check(3, 1, 0, 2, 4, 0, 0, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;c //v1/n0/db0;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 1, 0, 2, 5, 0, 0, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 1, 0, 2, 6, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_Run_SetVar_LeftOpen()
    begin
        Check(4, 1, 0, 0, 0, 1, 0, 'o;H;c //v2/n0/db0;after db ; => ok');
        Check(3, 1, 0, 0, 1, 1, 0, 'o;H;qCancel //v2/n0/db0;c //v2/n0/db0;after db ; => ok');
        Check(3, 1, 0, 0, 2, 1, 0, 'o;H;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 1, 0, 0, 3, 1, 0, 'o;H;qCancel //v2/n0/db0;msg boom;RUN //g2/n0/db0/a0;post;lec Dialog boom;after db ; => ok');
        Check(3, 1, 0, 0, 4, 1, 0, 'o;H;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_Run_SetVar_OK()
    begin
        Check(4, 1, 0, 1, 0, 1, 0, 'o;H;c //v2/n0/db0;RUN //g2/n0/db0/a0;post;after db ; => ok');
        Check(3, 1, 0, 1, 1, 1, 0, 'o;H;qOK //v2/n0/db0;c //v2/n0/db0;ret-h;RUN //g2/n0/db0/a0;post;after db ; => ok');
        Check(3, 1, 0, 1, 2, 1, 0, 'o;H;qOK //v2/n0/db0;ret-h;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 1, 0, 1, 3, 1, 0, 'o;H;qOK //v2/n0/db0;msg boom;ret-h;qCancel //v2/n0/db0;msg boom;RUN //g2/n0/db0/a0;post;lec Dialog boom;after db ; => ok');
        Check(3, 1, 0, 1, 4, 1, 0, 'o;H;qOK //v2/n0/db0;ret-h;qCancel //v2/n0/db0;c //v2/n0/db0;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_Run_SetVar_Cancel()
    begin
        Check(4, 1, 0, 2, 0, 1, 0, 'o;H;c //v2/n0/db0;after db ; => ok');
        Check(3, 1, 0, 2, 1, 1, 0, 'o;H;qCancel //v2/n0/db0;c //v2/n0/db0;ret-h;after db ; => ok');
        Check(3, 1, 0, 2, 2, 1, 0, 'o;H;qCancel //v2/n0/db0;ret-h;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 1, 0, 2, 3, 1, 0, 'o;H;qCancel //v2/n0/db0;msg boom;ret-h;qCancel //v2/n0/db0;msg boom;RUN //g2/n0/db0/a0;post;lec Dialog boom;after db ; => ok');
        Check(3, 1, 0, 2, 4, 1, 0, 'o;H;qCancel //v2/n0/db0;ret-h;qCancel //v2/n0/db0;c //v2/n0/db0;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_Run_SetDescr_LeftOpen()
    begin
        Check(4, 1, 0, 0, 0, 2, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 0, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 0, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 0, 3, 2, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 0, 4, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_Run_SetDescr_OK()
    begin
        Check(4, 1, 0, 1, 0, 2, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 1, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 1, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 1, 3, 2, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 1, 4, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_Run_SetDescr_Cancel()
    begin
        Check(4, 1, 0, 2, 0, 2, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 2, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 2, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 2, 3, 2, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 2, 4, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_Run_SetKey_LeftOpen()
    begin
        Check(4, 1, 0, 0, 0, 3, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 0, 1, 3, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 0, 2, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 0, 3, 3, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 0, 4, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_Run_SetKey_OK()
    begin
        Check(4, 1, 0, 1, 0, 3, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 1, 1, 3, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 1, 2, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 1, 3, 3, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 1, 4, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_Run_SetKey_Cancel()
    begin
        Check(4, 1, 0, 2, 0, 3, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 2, 1, 3, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 2, 2, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 2, 3, 3, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 1, 0, 2, 4, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_Run_LeftOpen()
    begin
        Check(4, 1, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db1;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;c A/d1/v1/n1/db1;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;msg boom;RUN A/d1/v1/n1/db1/a1;post;lec Dialog boom;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 5, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;mod;RUN A/d1/v1/n1/db1/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 6, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;mod;c A/d1/v1/n1/db1;after db A:d1:11,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_Run_OK()
    begin
        Check(4, 1, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;post;after db A:d1:1,; => ok');
        Check(3, 1, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db1;c A/d1/v1/n1/db1;ret-h;RUN A/d1/v1/n1/db1/a1;post;after db A:d1:1,; => ok');
        Check(3, 1, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db1;ret-h;qCancel A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 1, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db1;msg boom;ret-h;qCancel A/d1/v1/n1/db1;msg boom;RUN A/d1/v1/n1/db1/a1;post;lec Dialog boom;after db A:d1:1,; => ok');
        Check(3, 1, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db1;ret-h;qCancel A/d1/v1/n1/db1;c A/d1/v1/n1/db1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 1, 1, 1, 5, 0, 0, 'o;H;qOK A/d1/v1/n1/db1;mod;ret-h;qCancel A/d1/v1/n1/db1;mod;RUN A/d1/v1/n1/db1/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 1, 1, 1, 6, 0, 0, 'o;H;qOK A/d1/v1/n1/db1;mod;c A/d1/v1/n1/db1;ret-h;RUN A/d1/v1/n1/db1/a11;post;after db A:d1:11,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_Run_Cancel()
    begin
        Check(4, 1, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db1;after db A:d1:1,; => ok');
        Check(3, 1, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;c A/d1/v1/n1/db1;ret-h;after db A:d1:1,; => ok');
        Check(3, 1, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;ret-h;qCancel A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 1, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;msg boom;ret-h;qCancel A/d1/v1/n1/db1;msg boom;RUN A/d1/v1/n1/db1/a1;post;lec Dialog boom;after db A:d1:1,; => ok');
        Check(3, 1, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;ret-h;qCancel A/d1/v1/n1/db1;c A/d1/v1/n1/db1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 1, 1, 2, 5, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;mod;ret-h;qCancel A/d1/v1/n1/db1;mod;RUN A/d1/v1/n1/db1/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 1, 1, 2, 6, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;mod;c A/d1/v1/n1/db1;ret-h;after db A:d1:11,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_Run_SetVar_LeftOpen()
    begin
        Check(4, 1, 1, 0, 0, 1, 0, 'o;H;c A/d1/v2/n1/db1;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 1, 1, 0, 'o;H;qCancel A/d1/v2/n1/db1;c A/d1/v2/n1/db1;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 2, 1, 0, 'o;H;qCancel A/d1/v2/n1/db1;RUN A/d1/g2/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 3, 1, 0, 'o;H;qCancel A/d1/v2/n1/db1;msg boom;RUN A/d1/g2/n1/db1/a1;post;lec Dialog boom;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 4, 1, 0, 'o;H;qCancel A/d1/v2/n1/db1;RUN A/d1/g2/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_Run_SetVar_OK()
    begin
        Check(4, 1, 1, 1, 0, 1, 0, 'o;H;c A/d1/v2/n1/db1;RUN A/d1/g2/n1/db1/a1;post;after db A:d1:1,; => ok');
        Check(3, 1, 1, 1, 1, 1, 0, 'o;H;qOK A/d1/v2/n1/db1;c A/d1/v2/n1/db1;ret-h;RUN A/d1/g2/n1/db1/a1;post;after db A:d1:1,; => ok');
        Check(3, 1, 1, 1, 2, 1, 0, 'o;H;qOK A/d1/v2/n1/db1;ret-h;qCancel A/d1/v2/n1/db1;RUN A/d1/g2/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 1, 1, 1, 3, 1, 0, 'o;H;qOK A/d1/v2/n1/db1;msg boom;ret-h;qCancel A/d1/v2/n1/db1;msg boom;RUN A/d1/g2/n1/db1/a1;post;lec Dialog boom;after db A:d1:1,; => ok');
        Check(3, 1, 1, 1, 4, 1, 0, 'o;H;qOK A/d1/v2/n1/db1;ret-h;qCancel A/d1/v2/n1/db1;c A/d1/v2/n1/db1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_Run_SetVar_Cancel()
    begin
        Check(4, 1, 1, 2, 0, 1, 0, 'o;H;c A/d1/v2/n1/db1;after db A:d1:1,; => ok');
        Check(3, 1, 1, 2, 1, 1, 0, 'o;H;qCancel A/d1/v2/n1/db1;c A/d1/v2/n1/db1;ret-h;after db A:d1:1,; => ok');
        Check(3, 1, 1, 2, 2, 1, 0, 'o;H;qCancel A/d1/v2/n1/db1;ret-h;qCancel A/d1/v2/n1/db1;RUN A/d1/g2/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 1, 1, 2, 3, 1, 0, 'o;H;qCancel A/d1/v2/n1/db1;msg boom;ret-h;qCancel A/d1/v2/n1/db1;msg boom;RUN A/d1/g2/n1/db1/a1;post;lec Dialog boom;after db A:d1:1,; => ok');
        Check(3, 1, 1, 2, 4, 1, 0, 'o;H;qCancel A/d1/v2/n1/db1;ret-h;qCancel A/d1/v2/n1/db1;c A/d1/v2/n1/db1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_Run_SetDescr_LeftOpen()
    begin
        Check(4, 1, 1, 0, 0, 2, 0, 'o;H;c A/typed/v1/n1/db1;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 1, 2, 0, 'o;H;qCancel A/typed/v1/n1/db1;c A/typed/v1/n1/db1;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 2, 2, 0, 'o;H;qCancel A/typed/v1/n1/db1;RUN A/typed/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 3, 2, 0, 'o;H;qCancel A/typed/v1/n1/db1;msg boom;RUN A/typed/v1/n1/db1/a1;post;lec Dialog boom;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 4, 2, 0, 'o;H;qCancel A/typed/v1/n1/db1;RUN A/typed/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_Run_SetDescr_OK()
    begin
        Check(4, 1, 1, 1, 0, 2, 0, 'o;H;c A/typed/v1/n1/db1;RUN A/typed/v1/n1/db1/a1;post;after db A:typed:1,; => ok');
        Check(3, 1, 1, 1, 1, 2, 0, 'o;H;qOK A/typed/v1/n1/db1;c A/typed/v1/n1/db1;ret-h;RUN A/typed/v1/n1/db1/a1;post;after db A:typed:1,; => ok');
        Check(3, 1, 1, 1, 2, 2, 0, 'o;H;qOK A/typed/v1/n1/db1;ret-h;qCancel A/typed/v1/n1/db1;RUN A/typed/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,; => ok');
        Check(3, 1, 1, 1, 3, 2, 0, 'o;H;qOK A/typed/v1/n1/db1;msg boom;ret-h;qCancel A/typed/v1/n1/db1;msg boom;RUN A/typed/v1/n1/db1/a1;post;lec Dialog boom;after db A:typed:1,; => ok');
        Check(3, 1, 1, 1, 4, 2, 0, 'o;H;qOK A/typed/v1/n1/db1;ret-h;qCancel A/typed/v1/n1/db1;c A/typed/v1/n1/db1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_Run_SetDescr_Cancel()
    begin
        Check(4, 1, 1, 2, 0, 2, 0, 'o;H;c A/typed/v1/n1/db1;after db A:typed:1,; => ok');
        Check(3, 1, 1, 2, 1, 2, 0, 'o;H;qCancel A/typed/v1/n1/db1;c A/typed/v1/n1/db1;ret-h;after db A:typed:1,; => ok');
        Check(3, 1, 1, 2, 2, 2, 0, 'o;H;qCancel A/typed/v1/n1/db1;ret-h;qCancel A/typed/v1/n1/db1;RUN A/typed/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,; => ok');
        Check(3, 1, 1, 2, 3, 2, 0, 'o;H;qCancel A/typed/v1/n1/db1;msg boom;ret-h;qCancel A/typed/v1/n1/db1;msg boom;RUN A/typed/v1/n1/db1/a1;post;lec Dialog boom;after db A:typed:1,; => ok');
        Check(3, 1, 1, 2, 4, 2, 0, 'o;H;qCancel A/typed/v1/n1/db1;ret-h;qCancel A/typed/v1/n1/db1;c A/typed/v1/n1/db1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_Run_SetKey_LeftOpen()
    begin
        Check(4, 1, 1, 0, 0, 3, 0, 'o;H;c Z/d1/v1/n1/db1;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 1, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db1;c Z/d1/v1/n1/db1;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 2, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db1;RUN Z/d1/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 3, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db1;msg boom;RUN Z/d1/v1/n1/db1/a1;post;lec Dialog boom;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 4, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db1;RUN Z/d1/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_Run_SetKey_OK()
    begin
        Check(4, 1, 1, 1, 0, 3, 0, 'o;H;c Z/d1/v1/n1/db1;RUN Z/d1/v1/n1/db1/a1;post;after db Z:d1:1,; => ok');
        Check(3, 1, 1, 1, 1, 3, 0, 'o;H;qOK Z/d1/v1/n1/db1;c Z/d1/v1/n1/db1;ret-h;RUN Z/d1/v1/n1/db1/a1;post;after db Z:d1:1,; => ok');
        Check(3, 1, 1, 1, 2, 3, 0, 'o;H;qOK Z/d1/v1/n1/db1;ret-h;qCancel Z/d1/v1/n1/db1;RUN Z/d1/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db Z:d1:1,; => ok');
        Check(3, 1, 1, 1, 3, 3, 0, 'o;H;qOK Z/d1/v1/n1/db1;msg boom;ret-h;qCancel Z/d1/v1/n1/db1;msg boom;RUN Z/d1/v1/n1/db1/a1;post;lec Dialog boom;after db Z:d1:1,; => ok');
        Check(3, 1, 1, 1, 4, 3, 0, 'o;H;qOK Z/d1/v1/n1/db1;ret-h;qCancel Z/d1/v1/n1/db1;c Z/d1/v1/n1/db1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db Z:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_Run_SetKey_Cancel()
    begin
        Check(4, 1, 1, 2, 0, 3, 0, 'o;H;c Z/d1/v1/n1/db1;after db Z:d1:1,; => ok');
        Check(3, 1, 1, 2, 1, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db1;c Z/d1/v1/n1/db1;ret-h;after db Z:d1:1,; => ok');
        Check(3, 1, 1, 2, 2, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db1;ret-h;qCancel Z/d1/v1/n1/db1;RUN Z/d1/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db Z:d1:1,; => ok');
        Check(3, 1, 1, 2, 3, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db1;msg boom;ret-h;qCancel Z/d1/v1/n1/db1;msg boom;RUN Z/d1/v1/n1/db1/a1;post;lec Dialog boom;after db Z:d1:1,; => ok');
        Check(3, 1, 1, 2, 4, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db1;ret-h;qCancel Z/d1/v1/n1/db1;c Z/d1/v1/n1/db1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db Z:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_Run_LeftOpen()
    begin
        Check(4, 1, 3, 0, 0, 0, 0, 'o;H;c A/d1/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;c A/d1/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;msg boom;RUN A/d1/v1/n3/db3/a1;post;lec Dialog boom;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 5, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;mod;RUN A/d1/v1/n3/db3/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 6, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;mod;c A/d1/v1/n3/db3;after db A:d1:11,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_Run_OK()
    begin
        Check(4, 1, 3, 1, 0, 0, 0, 'o;H;c A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;post;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n3/db3;c A/d1/v1/n3/db3;ret-h;RUN A/d1/v1/n3/db3/a1;post;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n3/db3;ret-h;qCancel A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n3/db3;msg boom;ret-h;qCancel A/d1/v1/n3/db3;msg boom;RUN A/d1/v1/n3/db3/a1;post;lec Dialog boom;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n3/db3;ret-h;qCancel A/d1/v1/n3/db3;c A/d1/v1/n3/db3;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 5, 0, 0, 'o;H;qOK A/d1/v1/n3/db3;mod;ret-h;qCancel A/d1/v1/n3/db3;mod;RUN A/d1/v1/n3/db3/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 6, 0, 0, 'o;H;qOK A/d1/v1/n3/db3;mod;c A/d1/v1/n3/db3;ret-h;RUN A/d1/v1/n3/db3/a11;post;after db A:d1:11,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_Run_Cancel()
    begin
        Check(4, 1, 3, 2, 0, 0, 0, 'o;H;c A/d1/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;c A/d1/v1/n3/db3;ret-h;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;ret-h;qCancel A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;msg boom;ret-h;qCancel A/d1/v1/n3/db3;msg boom;RUN A/d1/v1/n3/db3/a1;post;lec Dialog boom;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;ret-h;qCancel A/d1/v1/n3/db3;c A/d1/v1/n3/db3;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 5, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;mod;ret-h;qCancel A/d1/v1/n3/db3;mod;RUN A/d1/v1/n3/db3/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 6, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;mod;c A/d1/v1/n3/db3;ret-h;after db A:d1:11,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_Run_SetVar_LeftOpen()
    begin
        Check(4, 1, 3, 0, 0, 1, 0, 'o;H;c A/d1/v2/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 1, 1, 0, 'o;H;qCancel A/d1/v2/n3/db3;c A/d1/v2/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 2, 1, 0, 'o;H;qCancel A/d1/v2/n3/db3;RUN A/d1/g2/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 3, 1, 0, 'o;H;qCancel A/d1/v2/n3/db3;msg boom;RUN A/d1/g2/n3/db3/a1;post;lec Dialog boom;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 4, 1, 0, 'o;H;qCancel A/d1/v2/n3/db3;RUN A/d1/g2/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_Run_SetVar_OK()
    begin
        Check(4, 1, 3, 1, 0, 1, 0, 'o;H;c A/d1/v2/n3/db3;RUN A/d1/g2/n3/db3/a1;post;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 1, 1, 0, 'o;H;qOK A/d1/v2/n3/db3;c A/d1/v2/n3/db3;ret-h;RUN A/d1/g2/n3/db3/a1;post;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 2, 1, 0, 'o;H;qOK A/d1/v2/n3/db3;ret-h;qCancel A/d1/v2/n3/db3;RUN A/d1/g2/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 3, 1, 0, 'o;H;qOK A/d1/v2/n3/db3;msg boom;ret-h;qCancel A/d1/v2/n3/db3;msg boom;RUN A/d1/g2/n3/db3/a1;post;lec Dialog boom;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 4, 1, 0, 'o;H;qOK A/d1/v2/n3/db3;ret-h;qCancel A/d1/v2/n3/db3;c A/d1/v2/n3/db3;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_Run_SetVar_Cancel()
    begin
        Check(4, 1, 3, 2, 0, 1, 0, 'o;H;c A/d1/v2/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 1, 1, 0, 'o;H;qCancel A/d1/v2/n3/db3;c A/d1/v2/n3/db3;ret-h;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 2, 1, 0, 'o;H;qCancel A/d1/v2/n3/db3;ret-h;qCancel A/d1/v2/n3/db3;RUN A/d1/g2/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 3, 1, 0, 'o;H;qCancel A/d1/v2/n3/db3;msg boom;ret-h;qCancel A/d1/v2/n3/db3;msg boom;RUN A/d1/g2/n3/db3/a1;post;lec Dialog boom;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 4, 1, 0, 'o;H;qCancel A/d1/v2/n3/db3;ret-h;qCancel A/d1/v2/n3/db3;c A/d1/v2/n3/db3;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_Run_SetDescr_LeftOpen()
    begin
        Check(4, 1, 3, 0, 0, 2, 0, 'o;H;c A/typed/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 1, 2, 0, 'o;H;qCancel A/typed/v1/n3/db3;c A/typed/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 2, 2, 0, 'o;H;qCancel A/typed/v1/n3/db3;RUN A/typed/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 3, 2, 0, 'o;H;qCancel A/typed/v1/n3/db3;msg boom;RUN A/typed/v1/n3/db3/a1;post;lec Dialog boom;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 4, 2, 0, 'o;H;qCancel A/typed/v1/n3/db3;RUN A/typed/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_Run_SetDescr_OK()
    begin
        Check(4, 1, 3, 1, 0, 2, 0, 'o;H;c A/typed/v1/n3/db3;RUN A/typed/v1/n3/db3/a1;post;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 1, 2, 0, 'o;H;qOK A/typed/v1/n3/db3;c A/typed/v1/n3/db3;ret-h;RUN A/typed/v1/n3/db3/a1;post;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 2, 2, 0, 'o;H;qOK A/typed/v1/n3/db3;ret-h;qCancel A/typed/v1/n3/db3;RUN A/typed/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 3, 2, 0, 'o;H;qOK A/typed/v1/n3/db3;msg boom;ret-h;qCancel A/typed/v1/n3/db3;msg boom;RUN A/typed/v1/n3/db3/a1;post;lec Dialog boom;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 4, 2, 0, 'o;H;qOK A/typed/v1/n3/db3;ret-h;qCancel A/typed/v1/n3/db3;c A/typed/v1/n3/db3;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_Run_SetDescr_Cancel()
    begin
        Check(4, 1, 3, 2, 0, 2, 0, 'o;H;c A/typed/v1/n3/db3;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 1, 2, 0, 'o;H;qCancel A/typed/v1/n3/db3;c A/typed/v1/n3/db3;ret-h;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 2, 2, 0, 'o;H;qCancel A/typed/v1/n3/db3;ret-h;qCancel A/typed/v1/n3/db3;RUN A/typed/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 3, 2, 0, 'o;H;qCancel A/typed/v1/n3/db3;msg boom;ret-h;qCancel A/typed/v1/n3/db3;msg boom;RUN A/typed/v1/n3/db3/a1;post;lec Dialog boom;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 4, 2, 0, 'o;H;qCancel A/typed/v1/n3/db3;ret-h;qCancel A/typed/v1/n3/db3;c A/typed/v1/n3/db3;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_Run_SetKey_LeftOpen()
    begin
        Check(4, 1, 3, 0, 0, 3, 0, 'o;H;c Z/d1/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 1, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db3;c Z/d1/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 2, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db3;RUN Z/d1/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 3, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db3;msg boom;RUN Z/d1/v1/n3/db3/a1;post;lec Dialog boom;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 4, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db3;RUN Z/d1/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_Run_SetKey_OK()
    begin
        Check(4, 1, 3, 1, 0, 3, 0, 'o;H;c Z/d1/v1/n3/db3;RUN Z/d1/v1/n3/db3/a1;post;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
        Check(3, 1, 3, 1, 1, 3, 0, 'o;H;qOK Z/d1/v1/n3/db3;c Z/d1/v1/n3/db3;ret-h;RUN Z/d1/v1/n3/db3/a1;post;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
        Check(3, 1, 3, 1, 2, 3, 0, 'o;H;qOK Z/d1/v1/n3/db3;ret-h;qCancel Z/d1/v1/n3/db3;RUN Z/d1/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
        Check(3, 1, 3, 1, 3, 3, 0, 'o;H;qOK Z/d1/v1/n3/db3;msg boom;ret-h;qCancel Z/d1/v1/n3/db3;msg boom;RUN Z/d1/v1/n3/db3/a1;post;lec Dialog boom;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
        Check(3, 1, 3, 1, 4, 3, 0, 'o;H;qOK Z/d1/v1/n3/db3;ret-h;qCancel Z/d1/v1/n3/db3;c Z/d1/v1/n3/db3;lec FormCloseNotAllowed The page cannot be closed at this time.;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_Run_SetKey_Cancel()
    begin
        Check(4, 1, 3, 2, 0, 3, 0, 'o;H;c Z/d1/v1/n3/db3;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
        Check(3, 1, 3, 2, 1, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db3;c Z/d1/v1/n3/db3;ret-h;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
        Check(3, 1, 3, 2, 2, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db3;ret-h;qCancel Z/d1/v1/n3/db3;RUN Z/d1/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
        Check(3, 1, 3, 2, 3, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db3;msg boom;ret-h;qCancel Z/d1/v1/n3/db3;msg boom;RUN Z/d1/v1/n3/db3/a1;post;lec Dialog boom;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
        Check(3, 1, 3, 2, 4, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db3;ret-h;qCancel Z/d1/v1/n3/db3;c Z/d1/v1/n3/db3;lec FormCloseNotAllowed The page cannot be closed at this time.;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_VarRun_LeftOpen()
    begin
        Check(4, 9, 0, 0, 0, 0, 0, 'o;H;c //v1/n0/db0;after db ; => ok');
        Check(3, 9, 0, 0, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;after db ; => ok');
        Check(3, 9, 0, 0, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 9, 0, 0, 3, 0, 0, 'o;H;qCancel //v1/n0/db0;msg boom;RUN //v1/n0/db0/a0;post;lec Dialog boom;after db ; => ok');
        Check(3, 9, 0, 0, 4, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 9, 0, 0, 5, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 9, 0, 0, 6, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_VarRun_OK()
    begin
        Check(4, 9, 0, 1, 0, 0, 0, 'o;H;c //v1/n0/db0;RUN //v1/n0/db0/a0;post;after db ; => ok');
        Check(3, 9, 0, 1, 1, 0, 0, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a0;post;after db ; => ok');
        Check(3, 9, 0, 1, 2, 0, 0, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 9, 0, 1, 3, 0, 0, 'o;H;qOK //v1/n0/db0;msg boom;ret-h;qCancel //v1/n0/db0;msg boom;RUN //v1/n0/db0/a0;post;lec Dialog boom;after db ; => ok');
        Check(3, 9, 0, 1, 4, 0, 0, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;c //v1/n0/db0;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 9, 0, 1, 5, 0, 0, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 9, 0, 1, 6, 0, 0, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a0;post;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_VarRun_Cancel()
    begin
        Check(4, 9, 0, 2, 0, 0, 0, 'o;H;c //v1/n0/db0;after db ; => ok');
        Check(3, 9, 0, 2, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h;after db ; => ok');
        Check(3, 9, 0, 2, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 9, 0, 2, 3, 0, 0, 'o;H;qCancel //v1/n0/db0;msg boom;ret-h;qCancel //v1/n0/db0;msg boom;RUN //v1/n0/db0/a0;post;lec Dialog boom;after db ; => ok');
        Check(3, 9, 0, 2, 4, 0, 0, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;c //v1/n0/db0;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 9, 0, 2, 5, 0, 0, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 9, 0, 2, 6, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_VarRun_SetVar_LeftOpen()
    begin
        Check(4, 9, 0, 0, 0, 1, 0, 'o;H;c //v2/n0/db0;after db ; => ok');
        Check(3, 9, 0, 0, 1, 1, 0, 'o;H;qCancel //v2/n0/db0;c //v2/n0/db0;after db ; => ok');
        Check(3, 9, 0, 0, 2, 1, 0, 'o;H;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 9, 0, 0, 3, 1, 0, 'o;H;qCancel //v2/n0/db0;msg boom;RUN //g2/n0/db0/a0;post;lec Dialog boom;after db ; => ok');
        Check(3, 9, 0, 0, 4, 1, 0, 'o;H;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_VarRun_SetVar_OK()
    begin
        Check(4, 9, 0, 1, 0, 1, 0, 'o;H;c //v2/n0/db0;RUN //g2/n0/db0/a0;post;after db ; => ok');
        Check(3, 9, 0, 1, 1, 1, 0, 'o;H;qOK //v2/n0/db0;c //v2/n0/db0;ret-h;RUN //g2/n0/db0/a0;post;after db ; => ok');
        Check(3, 9, 0, 1, 2, 1, 0, 'o;H;qOK //v2/n0/db0;ret-h;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 9, 0, 1, 3, 1, 0, 'o;H;qOK //v2/n0/db0;msg boom;ret-h;qCancel //v2/n0/db0;msg boom;RUN //g2/n0/db0/a0;post;lec Dialog boom;after db ; => ok');
        Check(3, 9, 0, 1, 4, 1, 0, 'o;H;qOK //v2/n0/db0;ret-h;qCancel //v2/n0/db0;c //v2/n0/db0;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_VarRun_SetVar_Cancel()
    begin
        Check(4, 9, 0, 2, 0, 1, 0, 'o;H;c //v2/n0/db0;after db ; => ok');
        Check(3, 9, 0, 2, 1, 1, 0, 'o;H;qCancel //v2/n0/db0;c //v2/n0/db0;ret-h;after db ; => ok');
        Check(3, 9, 0, 2, 2, 1, 0, 'o;H;qCancel //v2/n0/db0;ret-h;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
        Check(3, 9, 0, 2, 3, 1, 0, 'o;H;qCancel //v2/n0/db0;msg boom;ret-h;qCancel //v2/n0/db0;msg boom;RUN //g2/n0/db0/a0;post;lec Dialog boom;after db ; => ok');
        Check(3, 9, 0, 2, 4, 1, 0, 'o;H;qCancel //v2/n0/db0;ret-h;qCancel //v2/n0/db0;c //v2/n0/db0;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_VarRun_SetDescr_LeftOpen()
    begin
        Check(4, 9, 0, 0, 0, 2, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 0, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 0, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 0, 3, 2, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 0, 4, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_VarRun_SetDescr_OK()
    begin
        Check(4, 9, 0, 1, 0, 2, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 1, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 1, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 1, 3, 2, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 1, 4, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_VarRun_SetDescr_Cancel()
    begin
        Check(4, 9, 0, 2, 0, 2, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 2, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 2, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 2, 3, 2, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 2, 4, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_VarRun_SetKey_LeftOpen()
    begin
        Check(4, 9, 0, 0, 0, 3, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 0, 1, 3, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 0, 2, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 0, 3, 3, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 0, 4, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_VarRun_SetKey_OK()
    begin
        Check(4, 9, 0, 1, 0, 3, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 1, 1, 3, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 1, 2, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 1, 3, 3, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 1, 4, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows0_VarRun_SetKey_Cancel()
    begin
        Check(4, 9, 0, 2, 0, 3, 0, 'o;H;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 2, 1, 3, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 2, 2, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 2, 3, 3, 0, 'o;H;qCancel //v1/n0/db0;msg boom; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(3, 9, 0, 2, 4, 3, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_VarRun_LeftOpen()
    begin
        Check(4, 9, 1, 0, 0, 0, 0, 'o;H;c A/d1/v1/n1/db1;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;c A/d1/v1/n1/db1;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;msg boom;RUN A/d1/v1/n1/db1/a1;post;lec Dialog boom;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 5, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;mod;RUN A/d1/v1/n1/db1/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 6, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;mod;c A/d1/v1/n1/db1;after db A:d1:11,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_VarRun_OK()
    begin
        Check(4, 9, 1, 1, 0, 0, 0, 'o;H;c A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;post;after db A:d1:1,; => ok');
        Check(3, 9, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db1;c A/d1/v1/n1/db1;ret-h;RUN A/d1/v1/n1/db1/a1;post;after db A:d1:1,; => ok');
        Check(3, 9, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db1;ret-h;qCancel A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 9, 1, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n1/db1;msg boom;ret-h;qCancel A/d1/v1/n1/db1;msg boom;RUN A/d1/v1/n1/db1/a1;post;lec Dialog boom;after db A:d1:1,; => ok');
        Check(3, 9, 1, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n1/db1;ret-h;qCancel A/d1/v1/n1/db1;c A/d1/v1/n1/db1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 9, 1, 1, 5, 0, 0, 'o;H;qOK A/d1/v1/n1/db1;mod;ret-h;qCancel A/d1/v1/n1/db1;mod;RUN A/d1/v1/n1/db1/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 9, 1, 1, 6, 0, 0, 'o;H;qOK A/d1/v1/n1/db1;mod;c A/d1/v1/n1/db1;ret-h;RUN A/d1/v1/n1/db1/a11;post;after db A:d1:11,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_VarRun_Cancel()
    begin
        Check(4, 9, 1, 2, 0, 0, 0, 'o;H;c A/d1/v1/n1/db1;after db A:d1:1,; => ok');
        Check(3, 9, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;c A/d1/v1/n1/db1;ret-h;after db A:d1:1,; => ok');
        Check(3, 9, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;ret-h;qCancel A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 9, 1, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;msg boom;ret-h;qCancel A/d1/v1/n1/db1;msg boom;RUN A/d1/v1/n1/db1/a1;post;lec Dialog boom;after db A:d1:1,; => ok');
        Check(3, 9, 1, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;ret-h;qCancel A/d1/v1/n1/db1;c A/d1/v1/n1/db1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 9, 1, 2, 5, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;mod;ret-h;qCancel A/d1/v1/n1/db1;mod;RUN A/d1/v1/n1/db1/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 9, 1, 2, 6, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;mod;c A/d1/v1/n1/db1;ret-h;after db A:d1:11,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_VarRun_SetVar_LeftOpen()
    begin
        Check(4, 9, 1, 0, 0, 1, 0, 'o;H;c A/d1/v2/n1/db1;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 1, 1, 0, 'o;H;qCancel A/d1/v2/n1/db1;c A/d1/v2/n1/db1;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 2, 1, 0, 'o;H;qCancel A/d1/v2/n1/db1;RUN A/d1/g2/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 3, 1, 0, 'o;H;qCancel A/d1/v2/n1/db1;msg boom;RUN A/d1/g2/n1/db1/a1;post;lec Dialog boom;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 4, 1, 0, 'o;H;qCancel A/d1/v2/n1/db1;RUN A/d1/g2/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_VarRun_SetVar_OK()
    begin
        Check(4, 9, 1, 1, 0, 1, 0, 'o;H;c A/d1/v2/n1/db1;RUN A/d1/g2/n1/db1/a1;post;after db A:d1:1,; => ok');
        Check(3, 9, 1, 1, 1, 1, 0, 'o;H;qOK A/d1/v2/n1/db1;c A/d1/v2/n1/db1;ret-h;RUN A/d1/g2/n1/db1/a1;post;after db A:d1:1,; => ok');
        Check(3, 9, 1, 1, 2, 1, 0, 'o;H;qOK A/d1/v2/n1/db1;ret-h;qCancel A/d1/v2/n1/db1;RUN A/d1/g2/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 9, 1, 1, 3, 1, 0, 'o;H;qOK A/d1/v2/n1/db1;msg boom;ret-h;qCancel A/d1/v2/n1/db1;msg boom;RUN A/d1/g2/n1/db1/a1;post;lec Dialog boom;after db A:d1:1,; => ok');
        Check(3, 9, 1, 1, 4, 1, 0, 'o;H;qOK A/d1/v2/n1/db1;ret-h;qCancel A/d1/v2/n1/db1;c A/d1/v2/n1/db1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_VarRun_SetVar_Cancel()
    begin
        Check(4, 9, 1, 2, 0, 1, 0, 'o;H;c A/d1/v2/n1/db1;after db A:d1:1,; => ok');
        Check(3, 9, 1, 2, 1, 1, 0, 'o;H;qCancel A/d1/v2/n1/db1;c A/d1/v2/n1/db1;ret-h;after db A:d1:1,; => ok');
        Check(3, 9, 1, 2, 2, 1, 0, 'o;H;qCancel A/d1/v2/n1/db1;ret-h;qCancel A/d1/v2/n1/db1;RUN A/d1/g2/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 9, 1, 2, 3, 1, 0, 'o;H;qCancel A/d1/v2/n1/db1;msg boom;ret-h;qCancel A/d1/v2/n1/db1;msg boom;RUN A/d1/g2/n1/db1/a1;post;lec Dialog boom;after db A:d1:1,; => ok');
        Check(3, 9, 1, 2, 4, 1, 0, 'o;H;qCancel A/d1/v2/n1/db1;ret-h;qCancel A/d1/v2/n1/db1;c A/d1/v2/n1/db1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_VarRun_SetDescr_LeftOpen()
    begin
        Check(4, 9, 1, 0, 0, 2, 0, 'o;H;c A/typed/v1/n1/db1;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 1, 2, 0, 'o;H;qCancel A/typed/v1/n1/db1;c A/typed/v1/n1/db1;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 2, 2, 0, 'o;H;qCancel A/typed/v1/n1/db1;RUN A/typed/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 3, 2, 0, 'o;H;qCancel A/typed/v1/n1/db1;msg boom;RUN A/typed/v1/n1/db1/a1;post;lec Dialog boom;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 4, 2, 0, 'o;H;qCancel A/typed/v1/n1/db1;RUN A/typed/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_VarRun_SetDescr_OK()
    begin
        Check(4, 9, 1, 1, 0, 2, 0, 'o;H;c A/typed/v1/n1/db1;RUN A/typed/v1/n1/db1/a1;post;after db A:typed:1,; => ok');
        Check(3, 9, 1, 1, 1, 2, 0, 'o;H;qOK A/typed/v1/n1/db1;c A/typed/v1/n1/db1;ret-h;RUN A/typed/v1/n1/db1/a1;post;after db A:typed:1,; => ok');
        Check(3, 9, 1, 1, 2, 2, 0, 'o;H;qOK A/typed/v1/n1/db1;ret-h;qCancel A/typed/v1/n1/db1;RUN A/typed/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,; => ok');
        Check(3, 9, 1, 1, 3, 2, 0, 'o;H;qOK A/typed/v1/n1/db1;msg boom;ret-h;qCancel A/typed/v1/n1/db1;msg boom;RUN A/typed/v1/n1/db1/a1;post;lec Dialog boom;after db A:typed:1,; => ok');
        Check(3, 9, 1, 1, 4, 2, 0, 'o;H;qOK A/typed/v1/n1/db1;ret-h;qCancel A/typed/v1/n1/db1;c A/typed/v1/n1/db1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_VarRun_SetDescr_Cancel()
    begin
        Check(4, 9, 1, 2, 0, 2, 0, 'o;H;c A/typed/v1/n1/db1;after db A:typed:1,; => ok');
        Check(3, 9, 1, 2, 1, 2, 0, 'o;H;qCancel A/typed/v1/n1/db1;c A/typed/v1/n1/db1;ret-h;after db A:typed:1,; => ok');
        Check(3, 9, 1, 2, 2, 2, 0, 'o;H;qCancel A/typed/v1/n1/db1;ret-h;qCancel A/typed/v1/n1/db1;RUN A/typed/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,; => ok');
        Check(3, 9, 1, 2, 3, 2, 0, 'o;H;qCancel A/typed/v1/n1/db1;msg boom;ret-h;qCancel A/typed/v1/n1/db1;msg boom;RUN A/typed/v1/n1/db1/a1;post;lec Dialog boom;after db A:typed:1,; => ok');
        Check(3, 9, 1, 2, 4, 2, 0, 'o;H;qCancel A/typed/v1/n1/db1;ret-h;qCancel A/typed/v1/n1/db1;c A/typed/v1/n1/db1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_VarRun_SetKey_LeftOpen()
    begin
        Check(4, 9, 1, 0, 0, 3, 0, 'o;H;c Z/d1/v1/n1/db1;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 1, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db1;c Z/d1/v1/n1/db1;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 2, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db1;RUN Z/d1/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 3, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db1;msg boom;RUN Z/d1/v1/n1/db1/a1;post;lec Dialog boom;after db A:d1:1,; => ok');
        Check(3, 9, 1, 0, 4, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db1;RUN Z/d1/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_VarRun_SetKey_OK()
    begin
        Check(4, 9, 1, 1, 0, 3, 0, 'o;H;c Z/d1/v1/n1/db1;RUN Z/d1/v1/n1/db1/a1;post;after db Z:d1:1,; => ok');
        Check(3, 9, 1, 1, 1, 3, 0, 'o;H;qOK Z/d1/v1/n1/db1;c Z/d1/v1/n1/db1;ret-h;RUN Z/d1/v1/n1/db1/a1;post;after db Z:d1:1,; => ok');
        Check(3, 9, 1, 1, 2, 3, 0, 'o;H;qOK Z/d1/v1/n1/db1;ret-h;qCancel Z/d1/v1/n1/db1;RUN Z/d1/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db Z:d1:1,; => ok');
        Check(3, 9, 1, 1, 3, 3, 0, 'o;H;qOK Z/d1/v1/n1/db1;msg boom;ret-h;qCancel Z/d1/v1/n1/db1;msg boom;RUN Z/d1/v1/n1/db1/a1;post;lec Dialog boom;after db Z:d1:1,; => ok');
        Check(3, 9, 1, 1, 4, 3, 0, 'o;H;qOK Z/d1/v1/n1/db1;ret-h;qCancel Z/d1/v1/n1/db1;c Z/d1/v1/n1/db1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db Z:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows1_VarRun_SetKey_Cancel()
    begin
        Check(4, 9, 1, 2, 0, 3, 0, 'o;H;c Z/d1/v1/n1/db1;after db Z:d1:1,; => ok');
        Check(3, 9, 1, 2, 1, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db1;c Z/d1/v1/n1/db1;ret-h;after db Z:d1:1,; => ok');
        Check(3, 9, 1, 2, 2, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db1;ret-h;qCancel Z/d1/v1/n1/db1;RUN Z/d1/v1/n1/db1/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db Z:d1:1,; => ok');
        Check(3, 9, 1, 2, 3, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db1;msg boom;ret-h;qCancel Z/d1/v1/n1/db1;msg boom;RUN Z/d1/v1/n1/db1/a1;post;lec Dialog boom;after db Z:d1:1,; => ok');
        Check(3, 9, 1, 2, 4, 3, 0, 'o;H;qCancel Z/d1/v1/n1/db1;ret-h;qCancel Z/d1/v1/n1/db1;c Z/d1/v1/n1/db1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db Z:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_VarRun_LeftOpen()
    begin
        Check(4, 9, 3, 0, 0, 0, 0, 'o;H;c A/d1/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;c A/d1/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 3, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;msg boom;RUN A/d1/v1/n3/db3/a1;post;lec Dialog boom;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 4, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 5, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;mod;RUN A/d1/v1/n3/db3/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 6, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;mod;c A/d1/v1/n3/db3;after db A:d1:11,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_VarRun_OK()
    begin
        Check(4, 9, 3, 1, 0, 0, 0, 'o;H;c A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;post;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n3/db3;c A/d1/v1/n3/db3;ret-h;RUN A/d1/v1/n3/db3/a1;post;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n3/db3;ret-h;qCancel A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 1, 3, 0, 0, 'o;H;qOK A/d1/v1/n3/db3;msg boom;ret-h;qCancel A/d1/v1/n3/db3;msg boom;RUN A/d1/v1/n3/db3/a1;post;lec Dialog boom;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 1, 4, 0, 0, 'o;H;qOK A/d1/v1/n3/db3;ret-h;qCancel A/d1/v1/n3/db3;c A/d1/v1/n3/db3;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 1, 5, 0, 0, 'o;H;qOK A/d1/v1/n3/db3;mod;ret-h;qCancel A/d1/v1/n3/db3;mod;RUN A/d1/v1/n3/db3/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 1, 6, 0, 0, 'o;H;qOK A/d1/v1/n3/db3;mod;c A/d1/v1/n3/db3;ret-h;RUN A/d1/v1/n3/db3/a11;post;after db A:d1:11,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_VarRun_Cancel()
    begin
        Check(4, 9, 3, 2, 0, 0, 0, 'o;H;c A/d1/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;c A/d1/v1/n3/db3;ret-h;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;ret-h;qCancel A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 2, 3, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;msg boom;ret-h;qCancel A/d1/v1/n3/db3;msg boom;RUN A/d1/v1/n3/db3/a1;post;lec Dialog boom;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 2, 4, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;ret-h;qCancel A/d1/v1/n3/db3;c A/d1/v1/n3/db3;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 2, 5, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;mod;ret-h;qCancel A/d1/v1/n3/db3;mod;RUN A/d1/v1/n3/db3/a11;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 2, 6, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;mod;c A/d1/v1/n3/db3;ret-h;after db A:d1:11,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_VarRun_SetVar_LeftOpen()
    begin
        Check(4, 9, 3, 0, 0, 1, 0, 'o;H;c A/d1/v2/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 1, 1, 0, 'o;H;qCancel A/d1/v2/n3/db3;c A/d1/v2/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 2, 1, 0, 'o;H;qCancel A/d1/v2/n3/db3;RUN A/d1/g2/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 3, 1, 0, 'o;H;qCancel A/d1/v2/n3/db3;msg boom;RUN A/d1/g2/n3/db3/a1;post;lec Dialog boom;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 4, 1, 0, 'o;H;qCancel A/d1/v2/n3/db3;RUN A/d1/g2/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_VarRun_SetVar_OK()
    begin
        Check(4, 9, 3, 1, 0, 1, 0, 'o;H;c A/d1/v2/n3/db3;RUN A/d1/g2/n3/db3/a1;post;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 1, 1, 1, 0, 'o;H;qOK A/d1/v2/n3/db3;c A/d1/v2/n3/db3;ret-h;RUN A/d1/g2/n3/db3/a1;post;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 1, 2, 1, 0, 'o;H;qOK A/d1/v2/n3/db3;ret-h;qCancel A/d1/v2/n3/db3;RUN A/d1/g2/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 1, 3, 1, 0, 'o;H;qOK A/d1/v2/n3/db3;msg boom;ret-h;qCancel A/d1/v2/n3/db3;msg boom;RUN A/d1/g2/n3/db3/a1;post;lec Dialog boom;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 1, 4, 1, 0, 'o;H;qOK A/d1/v2/n3/db3;ret-h;qCancel A/d1/v2/n3/db3;c A/d1/v2/n3/db3;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_VarRun_SetVar_Cancel()
    begin
        Check(4, 9, 3, 2, 0, 1, 0, 'o;H;c A/d1/v2/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 2, 1, 1, 0, 'o;H;qCancel A/d1/v2/n3/db3;c A/d1/v2/n3/db3;ret-h;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 2, 2, 1, 0, 'o;H;qCancel A/d1/v2/n3/db3;ret-h;qCancel A/d1/v2/n3/db3;RUN A/d1/g2/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 2, 3, 1, 0, 'o;H;qCancel A/d1/v2/n3/db3;msg boom;ret-h;qCancel A/d1/v2/n3/db3;msg boom;RUN A/d1/g2/n3/db3/a1;post;lec Dialog boom;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 2, 4, 1, 0, 'o;H;qCancel A/d1/v2/n3/db3;ret-h;qCancel A/d1/v2/n3/db3;c A/d1/v2/n3/db3;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_VarRun_SetDescr_LeftOpen()
    begin
        Check(4, 9, 3, 0, 0, 2, 0, 'o;H;c A/typed/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 1, 2, 0, 'o;H;qCancel A/typed/v1/n3/db3;c A/typed/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 2, 2, 0, 'o;H;qCancel A/typed/v1/n3/db3;RUN A/typed/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 3, 2, 0, 'o;H;qCancel A/typed/v1/n3/db3;msg boom;RUN A/typed/v1/n3/db3/a1;post;lec Dialog boom;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 4, 2, 0, 'o;H;qCancel A/typed/v1/n3/db3;RUN A/typed/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_VarRun_SetDescr_OK()
    begin
        Check(4, 9, 3, 1, 0, 2, 0, 'o;H;c A/typed/v1/n3/db3;RUN A/typed/v1/n3/db3/a1;post;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 1, 1, 2, 0, 'o;H;qOK A/typed/v1/n3/db3;c A/typed/v1/n3/db3;ret-h;RUN A/typed/v1/n3/db3/a1;post;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 1, 2, 2, 0, 'o;H;qOK A/typed/v1/n3/db3;ret-h;qCancel A/typed/v1/n3/db3;RUN A/typed/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 1, 3, 2, 0, 'o;H;qOK A/typed/v1/n3/db3;msg boom;ret-h;qCancel A/typed/v1/n3/db3;msg boom;RUN A/typed/v1/n3/db3/a1;post;lec Dialog boom;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 1, 4, 2, 0, 'o;H;qOK A/typed/v1/n3/db3;ret-h;qCancel A/typed/v1/n3/db3;c A/typed/v1/n3/db3;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_VarRun_SetDescr_Cancel()
    begin
        Check(4, 9, 3, 2, 0, 2, 0, 'o;H;c A/typed/v1/n3/db3;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 2, 1, 2, 0, 'o;H;qCancel A/typed/v1/n3/db3;c A/typed/v1/n3/db3;ret-h;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 2, 2, 2, 0, 'o;H;qCancel A/typed/v1/n3/db3;ret-h;qCancel A/typed/v1/n3/db3;RUN A/typed/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 2, 3, 2, 0, 'o;H;qCancel A/typed/v1/n3/db3;msg boom;ret-h;qCancel A/typed/v1/n3/db3;msg boom;RUN A/typed/v1/n3/db3/a1;post;lec Dialog boom;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 2, 4, 2, 0, 'o;H;qCancel A/typed/v1/n3/db3;ret-h;qCancel A/typed/v1/n3/db3;c A/typed/v1/n3/db3;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_VarRun_SetKey_LeftOpen()
    begin
        Check(4, 9, 3, 0, 0, 3, 0, 'o;H;c Z/d1/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 1, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db3;c Z/d1/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 2, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db3;RUN Z/d1/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 3, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db3;msg boom;RUN Z/d1/v1/n3/db3/a1;post;lec Dialog boom;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 9, 3, 0, 4, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db3;RUN Z/d1/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_VarRun_SetKey_OK()
    begin
        Check(4, 9, 3, 1, 0, 3, 0, 'o;H;c Z/d1/v1/n3/db3;RUN Z/d1/v1/n3/db3/a1;post;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
        Check(3, 9, 3, 1, 1, 3, 0, 'o;H;qOK Z/d1/v1/n3/db3;c Z/d1/v1/n3/db3;ret-h;RUN Z/d1/v1/n3/db3/a1;post;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
        Check(3, 9, 3, 1, 2, 3, 0, 'o;H;qOK Z/d1/v1/n3/db3;ret-h;qCancel Z/d1/v1/n3/db3;RUN Z/d1/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
        Check(3, 9, 3, 1, 3, 3, 0, 'o;H;qOK Z/d1/v1/n3/db3;msg boom;ret-h;qCancel Z/d1/v1/n3/db3;msg boom;RUN Z/d1/v1/n3/db3/a1;post;lec Dialog boom;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
        Check(3, 9, 3, 1, 4, 3, 0, 'o;H;qOK Z/d1/v1/n3/db3;ret-h;qCancel Z/d1/v1/n3/db3;c Z/d1/v1/n3/db3;lec FormCloseNotAllowed The page cannot be closed at this time.;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HSQ,HSN')]
    procedure StoredRows3_VarRun_SetKey_Cancel()
    begin
        Check(4, 9, 3, 2, 0, 3, 0, 'o;H;c Z/d1/v1/n3/db3;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
        Check(3, 9, 3, 2, 1, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db3;c Z/d1/v1/n3/db3;ret-h;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
        Check(3, 9, 3, 2, 2, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db3;ret-h;qCancel Z/d1/v1/n3/db3;RUN Z/d1/v1/n3/db3/a1;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
        Check(3, 9, 3, 2, 3, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db3;msg boom;ret-h;qCancel Z/d1/v1/n3/db3;msg boom;RUN Z/d1/v1/n3/db3/a1;post;lec Dialog boom;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
        Check(3, 9, 3, 2, 4, 3, 0, 'o;H;qCancel Z/d1/v1/n3/db3;ret-h;qCancel Z/d1/v1/n3/db3;c Z/d1/v1/n3/db3;lec FormCloseNotAllowed The page cannot be closed at this time.;after db B:d2:2,C:d3:3,Z:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows0_Run_FilterSome_LeftOpen()
    begin
        Check(1, 1, 0, 0, 1, 0, 1, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
        Check(1, 1, 0, 0, 2, 0, 1, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows0_Run_FilterSome_OK()
    begin
        Check(1, 1, 0, 1, 1, 0, 1, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a0;post; => ok');
        Check(1, 1, 0, 1, 2, 0, 1, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows0_Run_FilterSome_Cancel()
    begin
        Check(1, 1, 0, 2, 1, 0, 1, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h; => ok');
        Check(1, 1, 0, 2, 2, 0, 1, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows0_Run_FilterAll_LeftOpen()
    begin
        Check(1, 1, 0, 0, 1, 0, 2, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
        Check(1, 1, 0, 0, 2, 0, 2, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows0_Run_FilterAll_OK()
    begin
        Check(1, 1, 0, 1, 1, 0, 2, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a0;post; => ok');
        Check(1, 1, 0, 1, 2, 0, 2, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows0_Run_FilterAll_Cancel()
    begin
        Check(1, 1, 0, 2, 1, 0, 2, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h; => ok');
        Check(1, 1, 0, 2, 2, 0, 2, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows0_Run_Marked_LeftOpen()
    begin
        Check(1, 1, 0, 0, 1, 0, 3, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
        Check(1, 1, 0, 0, 2, 0, 3, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows0_Run_Marked_OK()
    begin
        Check(1, 1, 0, 1, 1, 0, 3, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a0;post; => ok');
        Check(1, 1, 0, 1, 2, 0, 3, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows0_Run_Marked_Cancel()
    begin
        Check(1, 1, 0, 2, 1, 0, 3, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h; => ok');
        Check(1, 1, 0, 2, 2, 0, 3, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows1_Run_FilterSome_LeftOpen()
    begin
        Check(1, 1, 1, 0, 1, 0, 1, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
        Check(1, 1, 1, 0, 2, 0, 1, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows1_Run_FilterSome_OK()
    begin
        Check(1, 1, 1, 1, 1, 0, 1, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a0;post; => ok');
        Check(1, 1, 1, 1, 2, 0, 1, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows1_Run_FilterSome_Cancel()
    begin
        Check(1, 1, 1, 2, 1, 0, 1, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h; => ok');
        Check(1, 1, 1, 2, 2, 0, 1, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows1_Run_FilterAll_LeftOpen()
    begin
        Check(1, 1, 1, 0, 1, 0, 2, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
        Check(1, 1, 1, 0, 2, 0, 2, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a99;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows1_Run_FilterAll_OK()
    begin
        Check(1, 1, 1, 1, 1, 0, 2, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a99;post; => ok');
        Check(1, 1, 1, 1, 2, 0, 2, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a99;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows1_Run_FilterAll_Cancel()
    begin
        Check(1, 1, 1, 2, 1, 0, 2, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h; => ok');
        Check(1, 1, 1, 2, 2, 0, 2, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a99;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows1_Run_Marked_LeftOpen()
    begin
        Check(1, 1, 1, 0, 1, 0, 3, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
        Check(1, 1, 1, 0, 2, 0, 3, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows1_Run_Marked_OK()
    begin
        Check(1, 1, 1, 1, 1, 0, 3, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a0;post; => ok');
        Check(1, 1, 1, 1, 2, 0, 3, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows1_Run_Marked_Cancel()
    begin
        Check(1, 1, 1, 2, 1, 0, 3, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h; => ok');
        Check(1, 1, 1, 2, 2, 0, 3, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows3_Run_FilterSome_LeftOpen()
    begin
        Check(1, 1, 3, 0, 1, 0, 1, 'o;H;qCancel B/d2/v1/n2/db0;c B/d2/v1/n2/db0; => ok');
        Check(1, 1, 3, 0, 2, 0, 1, 'o;H;qCancel B/d2/v1/n2/db0;RUN B/d2/v1/n2/db0/a2;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows3_Run_FilterSome_OK()
    begin
        Check(1, 1, 3, 1, 1, 0, 1, 'o;H;qOK B/d2/v1/n2/db0;c B/d2/v1/n2/db0;ret-h;RUN B/d2/v1/n2/db0/a2;post; => ok');
        Check(1, 1, 3, 1, 2, 0, 1, 'o;H;qOK B/d2/v1/n2/db0;ret-h;qCancel B/d2/v1/n2/db0;RUN B/d2/v1/n2/db0/a2;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows3_Run_FilterSome_Cancel()
    begin
        Check(1, 1, 3, 2, 1, 0, 1, 'o;H;qCancel B/d2/v1/n2/db0;c B/d2/v1/n2/db0;ret-h; => ok');
        Check(1, 1, 3, 2, 2, 0, 1, 'o;H;qCancel B/d2/v1/n2/db0;ret-h;qCancel B/d2/v1/n2/db0;RUN B/d2/v1/n2/db0/a2;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows3_Run_FilterAll_LeftOpen()
    begin
        Check(1, 1, 3, 0, 1, 0, 2, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
        Check(1, 1, 3, 0, 2, 0, 2, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a99;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows3_Run_FilterAll_OK()
    begin
        Check(1, 1, 3, 1, 1, 0, 2, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a99;post; => ok');
        Check(1, 1, 3, 1, 2, 0, 2, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a99;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows3_Run_FilterAll_Cancel()
    begin
        Check(1, 1, 3, 2, 1, 0, 2, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h; => ok');
        Check(1, 1, 3, 2, 2, 0, 2, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a99;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows3_Run_Marked_LeftOpen()
    begin
        Check(1, 1, 3, 0, 1, 0, 3, 'o;H;qCancel B/d2/v1/n1/db0;c B/d2/v1/n1/db0; => ok');
        Check(1, 1, 3, 0, 2, 0, 3, 'o;H;qCancel B/d2/v1/n1/db0;RUN B/d2/v1/n1/db0/a2;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows3_Run_Marked_OK()
    begin
        Check(1, 1, 3, 1, 1, 0, 3, 'o;H;qOK B/d2/v1/n1/db0;c B/d2/v1/n1/db0;ret-h;RUN B/d2/v1/n1/db0/a2;post; => ok');
        Check(1, 1, 3, 1, 2, 0, 3, 'o;H;qOK B/d2/v1/n1/db0;ret-h;qCancel B/d2/v1/n1/db0;RUN B/d2/v1/n1/db0/a2;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTQ')]
    procedure TempRows3_Run_Marked_Cancel()
    begin
        Check(1, 1, 3, 2, 1, 0, 3, 'o;H;qCancel B/d2/v1/n1/db0;c B/d2/v1/n1/db0;ret-h; => ok');
        Check(1, 1, 3, 2, 2, 0, 3, 'o;H;qCancel B/d2/v1/n1/db0;ret-h;qCancel B/d2/v1/n1/db0;RUN B/d2/v1/n1/db0/a2;post;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows0_Run_FilterSome_LeftOpen()
    begin
        Check(3, 1, 0, 0, 1, 0, 1, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;after db ; => ok');
        Check(3, 1, 0, 0, 2, 0, 1, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows0_Run_FilterSome_OK()
    begin
        Check(3, 1, 0, 1, 1, 0, 1, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a0;post;after db ; => ok');
        Check(3, 1, 0, 1, 2, 0, 1, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows0_Run_FilterSome_Cancel()
    begin
        Check(3, 1, 0, 2, 1, 0, 1, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h;after db ; => ok');
        Check(3, 1, 0, 2, 2, 0, 1, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows0_Run_FilterAll_LeftOpen()
    begin
        Check(3, 1, 0, 0, 1, 0, 2, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;after db ; => ok');
        Check(3, 1, 0, 0, 2, 0, 2, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows0_Run_FilterAll_OK()
    begin
        Check(3, 1, 0, 1, 1, 0, 2, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a0;post;after db ; => ok');
        Check(3, 1, 0, 1, 2, 0, 2, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows0_Run_FilterAll_Cancel()
    begin
        Check(3, 1, 0, 2, 1, 0, 2, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h;after db ; => ok');
        Check(3, 1, 0, 2, 2, 0, 2, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows0_Run_Marked_LeftOpen()
    begin
        Check(3, 1, 0, 0, 1, 0, 3, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;after db ; => ok');
        Check(3, 1, 0, 0, 2, 0, 3, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows0_Run_Marked_OK()
    begin
        Check(3, 1, 0, 1, 1, 0, 3, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;ret-h;RUN //v1/n0/db0/a0;post;after db ; => ok');
        Check(3, 1, 0, 1, 2, 0, 3, 'o;H;qOK //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows0_Run_Marked_Cancel()
    begin
        Check(3, 1, 0, 2, 1, 0, 3, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;ret-h;after db ; => ok');
        Check(3, 1, 0, 2, 2, 0, 3, 'o;H;qCancel //v1/n0/db0;ret-h;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows1_Run_FilterSome_LeftOpen()
    begin
        Check(3, 1, 1, 0, 1, 0, 1, 'o;H;qCancel //v1/n0/db1;c //v1/n0/db1;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 2, 0, 1, 'o;H;qCancel //v1/n0/db1;RUN //v1/n0/db1/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows1_Run_FilterSome_OK()
    begin
        Check(3, 1, 1, 1, 1, 0, 1, 'o;H;qOK //v1/n0/db1;c //v1/n0/db1;ret-h;RUN //v1/n0/db1/a0;post;after db A:d1:1,; => ok');
        Check(3, 1, 1, 1, 2, 0, 1, 'o;H;qOK //v1/n0/db1;ret-h;qCancel //v1/n0/db1;RUN //v1/n0/db1/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows1_Run_FilterSome_Cancel()
    begin
        Check(3, 1, 1, 2, 1, 0, 1, 'o;H;qCancel //v1/n0/db1;c //v1/n0/db1;ret-h;after db A:d1:1,; => ok');
        Check(3, 1, 1, 2, 2, 0, 1, 'o;H;qCancel //v1/n0/db1;ret-h;qCancel //v1/n0/db1;RUN //v1/n0/db1/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows1_Run_FilterAll_LeftOpen()
    begin
        Check(3, 1, 1, 0, 1, 0, 2, 'o;H;qCancel //v1/n0/db1;c //v1/n0/db1;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 2, 0, 2, 'o;H;qCancel //v1/n0/db1;RUN //v1/n0/db1/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows1_Run_FilterAll_OK()
    begin
        Check(3, 1, 1, 1, 1, 0, 2, 'o;H;qOK //v1/n0/db1;c //v1/n0/db1;ret-h;RUN //v1/n0/db1/a0;post;after db A:d1:1,; => ok');
        Check(3, 1, 1, 1, 2, 0, 2, 'o;H;qOK //v1/n0/db1;ret-h;qCancel //v1/n0/db1;RUN //v1/n0/db1/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows1_Run_FilterAll_Cancel()
    begin
        Check(3, 1, 1, 2, 1, 0, 2, 'o;H;qCancel //v1/n0/db1;c //v1/n0/db1;ret-h;after db A:d1:1,; => ok');
        Check(3, 1, 1, 2, 2, 0, 2, 'o;H;qCancel //v1/n0/db1;ret-h;qCancel //v1/n0/db1;RUN //v1/n0/db1/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows1_Run_Marked_LeftOpen()
    begin
        Check(3, 1, 1, 0, 1, 0, 3, 'o;H;qCancel //v1/n0/db1;c //v1/n0/db1;after db A:d1:1,; => ok');
        Check(3, 1, 1, 0, 2, 0, 3, 'o;H;qCancel //v1/n0/db1;RUN //v1/n0/db1/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows1_Run_Marked_OK()
    begin
        Check(3, 1, 1, 1, 1, 0, 3, 'o;H;qOK //v1/n0/db1;c //v1/n0/db1;ret-h;RUN //v1/n0/db1/a0;post;after db A:d1:1,; => ok');
        Check(3, 1, 1, 1, 2, 0, 3, 'o;H;qOK //v1/n0/db1;ret-h;qCancel //v1/n0/db1;RUN //v1/n0/db1/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows1_Run_Marked_Cancel()
    begin
        Check(3, 1, 1, 2, 1, 0, 3, 'o;H;qCancel //v1/n0/db1;c //v1/n0/db1;ret-h;after db A:d1:1,; => ok');
        Check(3, 1, 1, 2, 2, 0, 3, 'o;H;qCancel //v1/n0/db1;ret-h;qCancel //v1/n0/db1;RUN //v1/n0/db1/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows3_Run_FilterSome_LeftOpen()
    begin
        Check(3, 1, 3, 0, 1, 0, 1, 'o;H;qCancel B/d2/v1/n2/db3;c B/d2/v1/n2/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 2, 0, 1, 'o;H;qCancel B/d2/v1/n2/db3;RUN B/d2/v1/n2/db3/a2;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows3_Run_FilterSome_OK()
    begin
        Check(3, 1, 3, 1, 1, 0, 1, 'o;H;qOK B/d2/v1/n2/db3;c B/d2/v1/n2/db3;ret-h;RUN B/d2/v1/n2/db3/a2;post;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 2, 0, 1, 'o;H;qOK B/d2/v1/n2/db3;ret-h;qCancel B/d2/v1/n2/db3;RUN B/d2/v1/n2/db3/a2;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows3_Run_FilterSome_Cancel()
    begin
        Check(3, 1, 3, 2, 1, 0, 1, 'o;H;qCancel B/d2/v1/n2/db3;c B/d2/v1/n2/db3;ret-h;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 2, 0, 1, 'o;H;qCancel B/d2/v1/n2/db3;ret-h;qCancel B/d2/v1/n2/db3;RUN B/d2/v1/n2/db3/a2;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows3_Run_FilterAll_LeftOpen()
    begin
        Check(3, 1, 3, 0, 1, 0, 2, 'o;H;qCancel //v1/n0/db3;c //v1/n0/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 2, 0, 2, 'o;H;qCancel //v1/n0/db3;RUN //v1/n0/db3/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows3_Run_FilterAll_OK()
    begin
        Check(3, 1, 3, 1, 1, 0, 2, 'o;H;qOK //v1/n0/db3;c //v1/n0/db3;ret-h;RUN //v1/n0/db3/a0;post;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 2, 0, 2, 'o;H;qOK //v1/n0/db3;ret-h;qCancel //v1/n0/db3;RUN //v1/n0/db3/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows3_Run_FilterAll_Cancel()
    begin
        Check(3, 1, 3, 2, 1, 0, 2, 'o;H;qCancel //v1/n0/db3;c //v1/n0/db3;ret-h;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 2, 0, 2, 'o;H;qCancel //v1/n0/db3;ret-h;qCancel //v1/n0/db3;RUN //v1/n0/db3/a0;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows3_Run_Marked_LeftOpen()
    begin
        Check(3, 1, 3, 0, 1, 0, 3, 'o;H;qCancel B/d2/v1/n1/db3;c B/d2/v1/n1/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 0, 2, 0, 3, 'o;H;qCancel B/d2/v1/n1/db3;RUN B/d2/v1/n1/db3/a2;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows3_Run_Marked_OK()
    begin
        Check(3, 1, 3, 1, 1, 0, 3, 'o;H;qOK B/d2/v1/n1/db3;c B/d2/v1/n1/db3;ret-h;RUN B/d2/v1/n1/db3/a2;post;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 1, 2, 0, 3, 'o;H;qOK B/d2/v1/n1/db3;ret-h;qCancel B/d2/v1/n1/db3;RUN B/d2/v1/n1/db3/a2;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HSQ')]
    procedure StoredRows3_Run_Marked_Cancel()
    begin
        Check(3, 1, 3, 2, 1, 0, 3, 'o;H;qCancel B/d2/v1/n1/db3;c B/d2/v1/n1/db3;ret-h;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(3, 1, 3, 2, 2, 0, 3, 'o;H;qCancel B/d2/v1/n1/db3;ret-h;qCancel B/d2/v1/n1/db3;RUN B/d2/v1/n1/db3/a2;post;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HVQ')]
    procedure TempViewRows0_Run_LeftOpen()
    begin
        Check(7, 1, 0, 0, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
        Check(7, 1, 0, 0, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HVQ')]
    procedure TempViewRows0_Run_OK()
    begin
        Check(7, 1, 0, 1, 1, 0, 0, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;RUN //v1/n0/db0/a0; => ok');
        Check(7, 1, 0, 1, 2, 0, 0, 'o;H;qOK //v1/n0/db0;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HVQ')]
    procedure TempViewRows0_Run_Cancel()
    begin
        Check(7, 1, 0, 2, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
        Check(7, 1, 0, 2, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HVQ')]
    procedure TempViewRows1_Run_LeftOpen()
    begin
        Check(7, 1, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(7, 1, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HVQ')]
    procedure TempViewRows1_Run_OK()
    begin
        Check(7, 1, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1; => ok');
        Check(7, 1, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HVQ')]
    procedure TempViewRows1_Run_Cancel()
    begin
        Check(7, 1, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(7, 1, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HVQ')]
    procedure TempViewRows3_Run_LeftOpen()
    begin
        Check(7, 1, 3, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;c A/d1/v1/n3/db0; => ok');
        Check(7, 1, 3, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HVQ')]
    procedure TempViewRows3_Run_OK()
    begin
        Check(7, 1, 3, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n3/db0;c A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1; => ok');
        Check(7, 1, 3, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n3/db0;qCancel A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HVQ')]
    procedure TempViewRows3_Run_Cancel()
    begin
        Check(7, 1, 3, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;c A/d1/v1/n3/db0; => ok');
        Check(7, 1, 3, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n3/db0;qCancel A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HVS')]
    procedure StoredViewRows0_Run_LeftOpen()
    begin
        Check(8, 1, 0, 0, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;after db ; => ok');
        Check(8, 1, 0, 0, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HVS')]
    procedure StoredViewRows0_Run_OK()
    begin
        Check(8, 1, 0, 1, 1, 0, 0, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;RUN //v1/n0/db0/a0;after db ; => ok');
        Check(8, 1, 0, 1, 2, 0, 0, 'o;H;qOK //v1/n0/db0;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HVS')]
    procedure StoredViewRows0_Run_Cancel()
    begin
        Check(8, 1, 0, 2, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;after db ; => ok');
        Check(8, 1, 0, 2, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HVS')]
    procedure StoredViewRows1_Run_LeftOpen()
    begin
        Check(8, 1, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;c A/d1/v1/n1/db1;after db A:d1:1,; => ok');
        Check(8, 1, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HVS')]
    procedure StoredViewRows1_Run_OK()
    begin
        Check(8, 1, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db1;c A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;after db A:d1:1,; => ok');
        Check(8, 1, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db1;qCancel A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HVS')]
    procedure StoredViewRows1_Run_Cancel()
    begin
        Check(8, 1, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;c A/d1/v1/n1/db1;after db A:d1:1,; => ok');
        Check(8, 1, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db1;qCancel A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HVS')]
    procedure StoredViewRows3_Run_LeftOpen()
    begin
        Check(8, 1, 3, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;c A/d1/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(8, 1, 3, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HVS')]
    procedure StoredViewRows3_Run_OK()
    begin
        Check(8, 1, 3, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n3/db3;c A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(8, 1, 3, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n3/db3;qCancel A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HVS')]
    procedure StoredViewRows3_Run_Cancel()
    begin
        Check(8, 1, 3, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;c A/d1/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(8, 1, 3, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n3/db3;qCancel A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows0_Run_LeftOpen()
    begin
        Check(9, 1, 0, 0, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
        Check(9, 1, 0, 0, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows0_Run_OK()
    begin
        Check(9, 1, 0, 1, 1, 0, 0, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;RUN //v1/n0/db0/a0; => ok');
        Check(9, 1, 0, 1, 2, 0, 0, 'o;H;qOK //v1/n0/db0;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows0_Run_Cancel()
    begin
        Check(9, 1, 0, 2, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
        Check(9, 1, 0, 2, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows0_Run_SetDescr_LeftOpen()
    begin
        Check(9, 1, 0, 0, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(9, 1, 0, 0, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows0_Run_SetDescr_OK()
    begin
        Check(9, 1, 0, 1, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(9, 1, 0, 1, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows0_Run_SetDescr_Cancel()
    begin
        Check(9, 1, 0, 2, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(9, 1, 0, 2, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows1_Run_LeftOpen()
    begin
        Check(9, 1, 1, 0, 1, 0, 0, 'o;agc A;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(9, 1, 1, 0, 2, 0, 0, 'o;agc A;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows1_Run_OK()
    begin
        Check(9, 1, 1, 1, 1, 0, 0, 'o;agc A;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1; => ok');
        Check(9, 1, 1, 1, 2, 0, 0, 'o;agc A;H;qOK A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows1_Run_Cancel()
    begin
        Check(9, 1, 1, 2, 1, 0, 0, 'o;agc A;H;agc A;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(9, 1, 1, 2, 2, 0, 0, 'o;agc A;H;agc A;qCancel A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows1_Run_SetDescr_LeftOpen()
    begin
        Check(9, 1, 1, 0, 1, 2, 0, 'o;agc A;H;qCancel A/typed/v1/n1/db0;c A/typed/v1/n1/db0; => ok');
        Check(9, 1, 1, 0, 2, 2, 0, 'o;agc A;H;qCancel A/typed/v1/n1/db0;RUN A/typed/v1/n1/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows1_Run_SetDescr_OK()
    begin
        Check(9, 1, 1, 1, 1, 2, 0, 'o;agc A;H;qOK A/typed/v1/n1/db0;c A/typed/v1/n1/db0;RUN A/typed/v1/n1/db0/a1; => ok');
        Check(9, 1, 1, 1, 2, 2, 0, 'o;agc A;H;qOK A/typed/v1/n1/db0;qCancel A/typed/v1/n1/db0;RUN A/typed/v1/n1/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows1_Run_SetDescr_Cancel()
    begin
        Check(9, 1, 1, 2, 1, 2, 0, 'o;agc A;H;agc A;qCancel A/typed/v1/n1/db0;c A/typed/v1/n1/db0; => ok');
        Check(9, 1, 1, 2, 2, 2, 0, 'o;agc A;H;agc A;qCancel A/typed/v1/n1/db0;qCancel A/typed/v1/n1/db0;RUN A/typed/v1/n1/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows3_Run_LeftOpen()
    begin
        Check(9, 1, 3, 0, 1, 0, 0, 'o;agc A;H;qCancel A/d1/v1/n3/db0;c A/d1/v1/n3/db0; => ok');
        Check(9, 1, 3, 0, 2, 0, 0, 'o;agc A;H;qCancel A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows3_Run_OK()
    begin
        Check(9, 1, 3, 1, 1, 0, 0, 'o;agc A;H;qOK A/d1/v1/n3/db0;c A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1; => ok');
        Check(9, 1, 3, 1, 2, 0, 0, 'o;agc A;H;qOK A/d1/v1/n3/db0;qCancel A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows3_Run_Cancel()
    begin
        Check(9, 1, 3, 2, 1, 0, 0, 'o;agc A;H;agc A;qCancel A/d1/v1/n3/db0;c A/d1/v1/n3/db0; => ok');
        Check(9, 1, 3, 2, 2, 0, 0, 'o;agc A;H;agc A;qCancel A/d1/v1/n3/db0;qCancel A/d1/v1/n3/db0;RUN A/d1/v1/n3/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows3_Run_SetDescr_LeftOpen()
    begin
        Check(9, 1, 3, 0, 1, 2, 0, 'o;agc A;H;qCancel A/typed/v1/n3/db0;c A/typed/v1/n3/db0; => ok');
        Check(9, 1, 3, 0, 2, 2, 0, 'o;agc A;H;qCancel A/typed/v1/n3/db0;RUN A/typed/v1/n3/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows3_Run_SetDescr_OK()
    begin
        Check(9, 1, 3, 1, 1, 2, 0, 'o;agc A;H;qOK A/typed/v1/n3/db0;c A/typed/v1/n3/db0;RUN A/typed/v1/n3/db0/a1; => ok');
        Check(9, 1, 3, 1, 2, 2, 0, 'o;agc A;H;qOK A/typed/v1/n3/db0;qCancel A/typed/v1/n3/db0;RUN A/typed/v1/n3/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HAT')]
    procedure TempCurrRecRows3_Run_SetDescr_Cancel()
    begin
        Check(9, 1, 3, 2, 1, 2, 0, 'o;agc A;H;agc A;qCancel A/typed/v1/n3/db0;c A/typed/v1/n3/db0; => ok');
        Check(9, 1, 3, 2, 2, 2, 0, 'o;agc A;H;agc A;qCancel A/typed/v1/n3/db0;qCancel A/typed/v1/n3/db0;RUN A/typed/v1/n3/db0/a1;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows0_Run_LeftOpen()
    begin
        Check(10, 1, 0, 0, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;after db ; => ok');
        Check(10, 1, 0, 0, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows0_Run_OK()
    begin
        Check(10, 1, 0, 1, 1, 0, 0, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;RUN //v1/n0/db0/a0;after db ; => ok');
        Check(10, 1, 0, 1, 2, 0, 0, 'o;H;qOK //v1/n0/db0;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows0_Run_Cancel()
    begin
        Check(10, 1, 0, 2, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0;after db ; => ok');
        Check(10, 1, 0, 2, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;lec FormCloseNotAllowed The page cannot be closed at this time.;after db ; => ok');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows0_Run_SetDescr_LeftOpen()
    begin
        Check(10, 1, 0, 0, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(10, 1, 0, 0, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows0_Run_SetDescr_OK()
    begin
        Check(10, 1, 0, 1, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(10, 1, 0, 1, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows0_Run_SetDescr_Cancel()
    begin
        Check(10, 1, 0, 2, 1, 2, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
        Check(10, 1, 0, 2, 2, 2, 0, 'o;H;qCancel //v1/n0/db0; => ERR TestRowNotFound "The row does not exist on the TestPage."');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows1_Run_LeftOpen()
    begin
        Check(10, 1, 1, 0, 1, 0, 0, 'o;agc A;H;qCancel A/d1/v1/n1/db1;c A/d1/v1/n1/db1;after db A:d1:1,; => ok');
        Check(10, 1, 1, 0, 2, 0, 0, 'o;agc A;H;qCancel A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows1_Run_OK()
    begin
        Check(10, 1, 1, 1, 1, 0, 0, 'o;agc A;H;qOK A/d1/v1/n1/db1;c A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;after db A:d1:1,; => ok');
        Check(10, 1, 1, 1, 2, 0, 0, 'o;agc A;H;qOK A/d1/v1/n1/db1;qCancel A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows1_Run_Cancel()
    begin
        Check(10, 1, 1, 2, 1, 0, 0, 'o;agc A;H;agc A;qCancel A/d1/v1/n1/db1;c A/d1/v1/n1/db1;after db A:d1:1,; => ok');
        Check(10, 1, 1, 2, 2, 0, 0, 'o;agc A;H;agc A;qCancel A/d1/v1/n1/db1;qCancel A/d1/v1/n1/db1;RUN A/d1/v1/n1/db1/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows1_Run_SetDescr_LeftOpen()
    begin
        Check(10, 1, 1, 0, 1, 2, 0, 'o;agc A;H;qCancel A/typed/v1/n1/db1;c A/typed/v1/n1/db1;after db A:d1:1,; => ok');
        Check(10, 1, 1, 0, 2, 2, 0, 'o;agc A;H;qCancel A/typed/v1/n1/db1;RUN A/typed/v1/n1/db1/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows1_Run_SetDescr_OK()
    begin
        Check(10, 1, 1, 1, 1, 2, 0, 'o;agc A;H;qOK A/typed/v1/n1/db1;c A/typed/v1/n1/db1;RUN A/typed/v1/n1/db1/a1;after db A:typed:1,; => ok');
        Check(10, 1, 1, 1, 2, 2, 0, 'o;agc A;H;qOK A/typed/v1/n1/db1;qCancel A/typed/v1/n1/db1;RUN A/typed/v1/n1/db1/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows1_Run_SetDescr_Cancel()
    begin
        Check(10, 1, 1, 2, 1, 2, 0, 'o;agc A;H;agc A;qCancel A/typed/v1/n1/db1;c A/typed/v1/n1/db1;after db A:typed:1,; => ok');
        Check(10, 1, 1, 2, 2, 2, 0, 'o;agc A;H;agc A;qCancel A/typed/v1/n1/db1;qCancel A/typed/v1/n1/db1;RUN A/typed/v1/n1/db1/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,; => ok');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows3_Run_LeftOpen()
    begin
        Check(10, 1, 3, 0, 1, 0, 0, 'o;agc A;H;qCancel A/d1/v1/n3/db3;c A/d1/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(10, 1, 3, 0, 2, 0, 0, 'o;agc A;H;qCancel A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows3_Run_OK()
    begin
        Check(10, 1, 3, 1, 1, 0, 0, 'o;agc A;H;qOK A/d1/v1/n3/db3;c A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(10, 1, 3, 1, 2, 0, 0, 'o;agc A;H;qOK A/d1/v1/n3/db3;qCancel A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows3_Run_Cancel()
    begin
        Check(10, 1, 3, 2, 1, 0, 0, 'o;agc A;H;agc A;qCancel A/d1/v1/n3/db3;c A/d1/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(10, 1, 3, 2, 2, 0, 0, 'o;agc A;H;agc A;qCancel A/d1/v1/n3/db3;qCancel A/d1/v1/n3/db3;RUN A/d1/v1/n3/db3/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows3_Run_SetDescr_LeftOpen()
    begin
        Check(10, 1, 3, 0, 1, 2, 0, 'o;agc A;H;qCancel A/typed/v1/n3/db3;c A/typed/v1/n3/db3;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
        Check(10, 1, 3, 0, 2, 2, 0, 'o;agc A;H;qCancel A/typed/v1/n3/db3;RUN A/typed/v1/n3/db3/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:d1:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows3_Run_SetDescr_OK()
    begin
        Check(10, 1, 3, 1, 1, 2, 0, 'o;agc A;H;qOK A/typed/v1/n3/db3;c A/typed/v1/n3/db3;RUN A/typed/v1/n3/db3/a1;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(10, 1, 3, 1, 2, 2, 0, 'o;agc A;H;qOK A/typed/v1/n3/db3;qCancel A/typed/v1/n3/db3;RUN A/typed/v1/n3/db3/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HAS')]
    procedure StoredCurrRecRows3_Run_SetDescr_Cancel()
    begin
        Check(10, 1, 3, 2, 1, 2, 0, 'o;agc A;H;agc A;qCancel A/typed/v1/n3/db3;c A/typed/v1/n3/db3;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
        Check(10, 1, 3, 2, 2, 2, 0, 'o;agc A;H;agc A;qCancel A/typed/v1/n3/db3;qCancel A/typed/v1/n3/db3;RUN A/typed/v1/n3/db3/a1;lec FormCloseNotAllowed The page cannot be closed at this time.;after db A:typed:1,B:d2:2,C:d3:3,; => ok');
    end;

    [Test]
    [HandlerFunctions('HTY')]
    procedure VarTypesRows0_Run_LeftOpen()
    begin
        Check(11, 1, 0, 0, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
        Check(11, 1, 0, 0, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;types true 7 2026-01-02 1.5 01:02:03 OPEN;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTY')]
    procedure VarTypesRows0_Run_OK()
    begin
        Check(11, 1, 0, 1, 1, 0, 0, 'o;H;qOK //v1/n0/db0;c //v1/n0/db0;RUN //v1/n0/db0/a0;types true 7 2026-01-02 1.5 01:02:03 OPEN; => ok');
        Check(11, 1, 0, 1, 2, 0, 0, 'o;H;qOK //v1/n0/db0;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;types true 7 2026-01-02 1.5 01:02:03 OPEN;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTY')]
    procedure VarTypesRows0_Run_Cancel()
    begin
        Check(11, 1, 0, 2, 1, 0, 0, 'o;H;qCancel //v1/n0/db0;c //v1/n0/db0; => ok');
        Check(11, 1, 0, 2, 2, 0, 0, 'o;H;qCancel //v1/n0/db0;qCancel //v1/n0/db0;RUN //v1/n0/db0/a0;types true 7 2026-01-02 1.5 01:02:03 OPEN;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTY')]
    procedure VarTypesRows0_Run_SetVar_LeftOpen()
    begin
        Check(11, 1, 0, 0, 1, 1, 0, 'o;H;qCancel //v2/n0/db0;c //v2/n0/db0; => ok');
        Check(11, 1, 0, 0, 2, 1, 0, 'o;H;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;types false 8 2026-02-03 2.5 04:05:06 TYPED;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTY')]
    procedure VarTypesRows0_Run_SetVar_OK()
    begin
        Check(11, 1, 0, 1, 1, 1, 0, 'o;H;qOK //v2/n0/db0;c //v2/n0/db0;RUN //g2/n0/db0/a0;types false 8 2026-02-03 2.5 04:05:06 TYPED; => ok');
        Check(11, 1, 0, 1, 2, 1, 0, 'o;H;qOK //v2/n0/db0;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;types false 8 2026-02-03 2.5 04:05:06 TYPED;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTY')]
    procedure VarTypesRows0_Run_SetVar_Cancel()
    begin
        Check(11, 1, 0, 2, 1, 1, 0, 'o;H;qCancel //v2/n0/db0;c //v2/n0/db0; => ok');
        Check(11, 1, 0, 2, 2, 1, 0, 'o;H;qCancel //v2/n0/db0;qCancel //v2/n0/db0;RUN //g2/n0/db0/a0;types false 8 2026-02-03 2.5 04:05:06 TYPED;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTY')]
    procedure VarTypesRows1_Run_LeftOpen()
    begin
        Check(11, 1, 1, 0, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(11, 1, 1, 0, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;types true 7 2026-01-02 1.5 01:02:03 OPEN;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTY')]
    procedure VarTypesRows1_Run_OK()
    begin
        Check(11, 1, 1, 1, 1, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;c A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;types true 7 2026-01-02 1.5 01:02:03 OPEN; => ok');
        Check(11, 1, 1, 1, 2, 0, 0, 'o;H;qOK A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;types true 7 2026-01-02 1.5 01:02:03 OPEN;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTY')]
    procedure VarTypesRows1_Run_Cancel()
    begin
        Check(11, 1, 1, 2, 1, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;c A/d1/v1/n1/db0; => ok');
        Check(11, 1, 1, 2, 2, 0, 0, 'o;H;qCancel A/d1/v1/n1/db0;qCancel A/d1/v1/n1/db0;RUN A/d1/v1/n1/db0/a1;types true 7 2026-01-02 1.5 01:02:03 OPEN;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTY')]
    procedure VarTypesRows1_Run_SetVar_LeftOpen()
    begin
        Check(11, 1, 1, 0, 1, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;c A/d1/v2/n1/db0; => ok');
        Check(11, 1, 1, 0, 2, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;RUN A/d1/g2/n1/db0/a1;types false 8 2026-02-03 2.5 04:05:06 TYPED;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTY')]
    procedure VarTypesRows1_Run_SetVar_OK()
    begin
        Check(11, 1, 1, 1, 1, 1, 0, 'o;H;qOK A/d1/v2/n1/db0;c A/d1/v2/n1/db0;RUN A/d1/g2/n1/db0/a1;types false 8 2026-02-03 2.5 04:05:06 TYPED; => ok');
        Check(11, 1, 1, 1, 2, 1, 0, 'o;H;qOK A/d1/v2/n1/db0;qCancel A/d1/v2/n1/db0;RUN A/d1/g2/n1/db0/a1;types false 8 2026-02-03 2.5 04:05:06 TYPED;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    [Test]
    [HandlerFunctions('HTY')]
    procedure VarTypesRows1_Run_SetVar_Cancel()
    begin
        Check(11, 1, 1, 2, 1, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;c A/d1/v2/n1/db0; => ok');
        Check(11, 1, 1, 2, 2, 1, 0, 'o;H;qCancel A/d1/v2/n1/db0;qCancel A/d1/v2/n1/db0;RUN A/d1/g2/n1/db0/a1;types false 8 2026-02-03 2.5 04:05:06 TYPED;lec FormCloseNotAllowed The page cannot be closed at this time.; => ok');
    end;

    local procedure IsStored(Rep: Integer): Boolean
    begin
        exit(Rep in [3, 4, 8, 10]);
    end;

    local procedure RepId(Rep: Integer): Integer
    begin
        exit(83086 + Rep);
    end;

    local procedure Seed(Rep: Integer; Rows: Integer)
    var
        Row: Record "RQS Row";
        Data: Record "RQS Data";
        I: Integer;
    begin
        Row.DeleteAll();
        if IsStored(Rep) then
            for I := 1 to Rows do begin
                Row.Init();
                Row.Code := CopyStr('ABC', I, 1);
                Row.Descr := 'd' + Format(I);
                Row.Amount := I;
                Row.Insert();
            end;
        if not Data.Get(1) then begin
            Data.No := 1;
            Data.Insert();
        end;
        Commit();
    end;

    local procedure DbRows(): Text
    var
        Row: Record "RQS Row";
        T: Text;
    begin
        if Row.FindSet() then
            repeat
                T += Row.Code + ':' + Row.Descr + ':' + Format(Row.Amount) + ',';
            until Row.Next() = 0;
        exit(T);
    end;

    local procedure Check(Rep: Integer; Form: Integer; Rows: Integer; EndKind: Integer; Ans: Integer; SetKind: Integer; Flt: Integer; Expected: Text)
    begin
        Assert.AreEqual(Expected, Cell(Rep, Form, Rows, EndKind, Ans, SetKind, Flt), StrSubstNo('report %1, start form %2, rows %3, end %4, answer %5, handler action %6, filter %7', Rep, Form, Rows, EndKind, Ans, SetKind, Flt));
    end;

    local procedure Cell(Rep: Integer; Form: Integer; Rows: Integer; EndKind: Integer; Ans: Integer; SetKind: Integer; Flt: Integer): Text
    var
        Params: Text;
        Res: Text;
    begin
        Seed(Rep, Rows);
        if Form = 17 then begin
            Log.Reset(Rows, 1, 0, 1, 0);
            Params := Report.RunRequestPage(RepId(Rep));
        end;
        Log.Reset(Rows, Ans, SetKind, EndKind, Flt);
        ClearLastError();
        asserterror begin
            Go(Rep, Form, Params);
            if GetLastErrorCode() <> '' then
                Log.Add('lec ' + GetLastErrorCode() + ' ' + CopyStr(GetLastErrorText(), 1, 40));
            if IsStored(Rep) then
                Log.Add('after db ' + DbRows());
            Error('NOERR');
        end;
        if GetLastErrorText() = 'NOERR' then
            Res := 'ok'
        else
            Res := 'ERR ' + GetLastErrorCode() + ' "' + CopyStr(GetLastErrorText(), 1, 120) + '"';
        exit(Log.Joined() + ' => ' + Res);
    end;

    [MessageHandler]
    procedure HM(M: Text[1024])
    begin
        Log.Add('msg ' + M);
    end;

    local procedure Go(R: Integer; Form: Integer; Params: Text)
    var
        Row: Record "RQS Row";
        Data: Record "RQS Data";
        TQ: Report "RQS TQ";
        TN: Report "RQS TN";
        SQ: Report "RQS SQ";
        SN: Report "RQS SN";
        DQ: Report "RQS DQ";
        DN: Report "RQS DN";
        Blob: Record "RQS Data" temporary;
        OutS: OutStream;
        Id: Integer;
    begin
        Id := RepId(R);
        case Form of
            1:
                Report.Run(Id);
            2:
                Report.Run(Id, true);
            3:
                Report.Run(Id, false);
            4:
                if R in [5, 6] then
                    Report.Run(Id, true, false, Data)
                else
                    Report.Run(Id, true, false, Row);
            5:
                Report.RunModal(Id);
            6:
                Report.RunModal(Id, true);
            7:
                Report.RunModal(Id, false);
            8:
                if R in [5, 6] then
                    Report.RunModal(Id, true, false, Data)
                else
                    Report.RunModal(Id, true, false, Row);
            9:
                case R of
                    1:
                        TQ.Run();
                    2:
                        TN.Run();
                    3:
                        SQ.Run();
                    4:
                        SN.Run();
                end;
            10:
                if R = 1 then
                    TQ.RunModal()
                else
                    TN.RunModal();
            11:
                if R = 1 then begin
                    TQ.UseRequestPage(false);
                    TQ.Run();
                end else begin
                    TN.UseRequestPage(false);
                    TN.Run();
                end;
            12:
                if R = 1 then begin
                    TQ.UseRequestPage(false);
                    TQ.RunModal();
                end else begin
                    TN.UseRequestPage(false);
                    TN.RunModal();
                end;
            13:
                if R = 1 then begin
                    TQ.UseRequestPage(true);
                    TQ.Run();
                end else begin
                    TN.UseRequestPage(true);
                    TN.Run();
                end;
            14, 15:
                begin
                    Data.SetRange(No, 1);
                    if R = 5 then begin
                        DQ.SetTableView(Data);
                        if Form = 14 then
                            DQ.Run()
                        else
                            DQ.RunModal();
                    end else begin
                        DN.SetTableView(Data);
                        if Form = 14 then
                            DN.Run()
                        else
                            DN.RunModal();
                    end;
                end;
            16:
                Log.Add('ret ' + Format(Report.RunRequestPage(Id) <> ''));
            17:
                Log.Add('ret ' + Format(Report.RunRequestPage(Id, Params) <> ''));
            18:
                begin
                    Report.Execute(Id, '');
                    Log.Add('exec');
                end;
            19:
                begin
                    Blob.Data.CreateOutStream(OutS);
                    Log.Add('saveas ' + Format(Report.SaveAs(Id, '', ReportFormat::Xml, OutS)));
                end;
            20:
                if R = 1 then
                    Log.Add('ret ' + Format(TQ.RunRequestPage() <> ''))
                else
                    Log.Add('ret ' + Format(TN.RunRequestPage() <> ''));
        end;
    end;

    [RequestPageHandler]
    procedure HTQ(var P: TestRequestPage "RQS TQ")
    begin
        Log.Add('H');
        case Log.SetKind() of
            1:
                begin P.VarCtl.SetValue('v2'); P.GCtl.SetValue('g2'); end;
            2:
                P.DescrCtl.SetValue('typed');
            3:
                P.CodeCtl.SetValue('Z');
        end;
        case Log.EndKind() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
        end;
        if Log.EndKind() > 0 then
            Log.Add('ret-h');
    end;

    [RequestPageHandler]
    procedure HTN(var P: TestRequestPage "RQS TN")
    begin
        Log.Add('H');
        case Log.SetKind() of
            1:
                begin P.VarCtl.SetValue('v2'); P.GCtl.SetValue('g2'); end;
            2:
                P.DescrCtl.SetValue('typed');
            3:
                P.CodeCtl.SetValue('Z');
        end;
        case Log.EndKind() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure HSQ(var P: TestRequestPage "RQS SQ")
    begin
        Log.Add('H');
        case Log.SetKind() of
            1:
                begin P.VarCtl.SetValue('v2'); P.GCtl.SetValue('g2'); end;
            2:
                P.DescrCtl.SetValue('typed');
            3:
                P.CodeCtl.SetValue('Z');
        end;
        case Log.EndKind() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
        end;
        if Log.EndKind() > 0 then
            Log.Add('ret-h');
    end;

    [RequestPageHandler]
    procedure HSN(var P: TestRequestPage "RQS SN")
    begin
        Log.Add('H');
        case Log.SetKind() of
            1:
                begin P.VarCtl.SetValue('v2'); P.GCtl.SetValue('g2'); end;
            2:
                P.DescrCtl.SetValue('typed');
            3:
                P.CodeCtl.SetValue('Z');
        end;
        case Log.EndKind() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure HDQ(var P: TestRequestPage "RQS DQ")
    begin
        Log.Add('H');
        case Log.EndKind() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure HDN(var P: TestRequestPage "RQS DN")
    begin
        Log.Add('H');
        case Log.EndKind() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure HVQ(var P: TestRequestPage "RQS VQ")
    begin
        Log.Add('H');
        case Log.EndKind() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure HVS(var P: TestRequestPage "RQS VS")
    begin
        Log.Add('H');
        case Log.EndKind() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure HAT(var P: TestRequestPage "RQS AT")
    begin
        Log.Add('H');
        if Log.SetKind() = 2 then
            P.DescrCtl.SetValue('typed');
        case Log.EndKind() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure HAS(var P: TestRequestPage "RQS AS")
    begin
        Log.Add('H');
        if Log.SetKind() = 2 then
            P.DescrCtl.SetValue('typed');
        case Log.EndKind() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure HTY(var P: TestRequestPage "RQS TY")
    begin
        Log.Add('H');
        if Log.SetKind() = 1 then begin
            begin P.VarCtl.SetValue('v2'); P.GCtl.SetValue('g2'); end;
            P.BlCtl.SetValue(false);
            P.InCtl.SetValue(8);
            P.DtCtl.SetValue(20260203D);
            P.DcCtl.SetValue(2.5);
            P.TmCtl.SetValue(040506T);
            P.CdCtl.SetValue('typed');
        end;
        case Log.EndKind() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
        end;
    end;
}
