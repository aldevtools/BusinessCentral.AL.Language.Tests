// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Probe: every expected string below is what a local BC 28.5 tier answered. BC 27.5 and 29.0 are checked by the corpus CI matrix.
// Facts: on a request page with SourceTable, what a value typed into Rec leaves in the temporary buffer or the table, and what
// the controls show on a page without a row, before and after a SetValue.
// Handler actions: 2 set Descr, 3 set Code, 10 read, 11 read and set the variables, 12 read and a caught SetValue on Rec.
// Fixtures used: RpsFixtures.al (reports 83181-83183, codeunit 83171)

codeunit 83174 "RPS Typed Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RPS Log B";

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure TempRows1_SetDescr_LeftOpen()
    begin
        Check(1, false, 1, 0, 1, 2, 'qCancel A/typed/1/v1 [A:d1:1,];c A/typed/1/v1 [A:d1:1,]; => ok');
        Check(1, false, 1, 0, 2, 2, 'qCancel A/typed/1/v1 [A:d1:1,];RUN A/typed/1/v1 [A:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 0, 3, 2, 'qCancel A/typed/1/v1 [A:d1:1,];msg boom;RUN A/typed/1/v1 [A:d1:1,];lec Dialog; => ok');
        Check(1, false, 1, 0, 4, 2, 'qCancel A/typed/1/v1 [A:d1:1,];RUN A/typed/1/v1 [A:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 0, 5, 2, 'qCancel A/typed/1/v1 [A:d1:1,];mod;RUN A/typed/11/v1 [A:typed:11,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 0, 6, 2, 'qCancel A/typed/1/v1 [A:d1:1,];mod;c A/typed/11/v1 [A:typed:11,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure TempRows1_SetDescr_OK()
    begin
        Check(1, false, 1, 1, 1, 2, 'qOK A/typed/1/v1 [A:typed:1,];c A/typed/1/v1 [A:typed:1,];RUN A/typed/1/v1 [A:typed:1,]; => ok');
        Check(1, false, 1, 1, 2, 2, 'qOK A/typed/1/v1 [A:typed:1,];qCancel A/typed/1/v1 [A:typed:1,];RUN A/typed/1/v1 [A:typed:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 1, 3, 2, 'qOK A/typed/1/v1 [A:typed:1,];msg boom;qCancel A/typed/1/v1 [A:typed:1,];msg boom;RUN A/typed/1/v1 [A:typed:1,];lec Dialog; => ok');
        Check(1, false, 1, 1, 4, 2, 'qOK A/typed/1/v1 [A:typed:1,];qCancel A/typed/1/v1 [A:typed:1,];c A/typed/1/v1 [A:typed:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 1, 5, 2, 'qOK A/typed/1/v1 [A:typed:1,];mod;qCancel A/typed/1/v1 [A:typed:11,];mod;RUN A/typed/11/v1 [A:typed:11,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 1, 6, 2, 'qOK A/typed/1/v1 [A:typed:1,];mod;c A/typed/11/v1 [A:typed:11,];RUN A/typed/11/v1 [A:typed:11,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure TempRows1_SetDescr_Cancel()
    begin
        Check(1, false, 1, 2, 1, 2, 'qCancel A/typed/1/v1 [A:typed:1,];c A/typed/1/v1 [A:typed:1,]; => ok');
        Check(1, false, 1, 2, 2, 2, 'qCancel A/typed/1/v1 [A:typed:1,];qCancel A/typed/1/v1 [A:typed:1,];RUN A/typed/1/v1 [A:typed:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 2, 3, 2, 'qCancel A/typed/1/v1 [A:typed:1,];msg boom;qCancel A/typed/1/v1 [A:typed:1,];msg boom;RUN A/typed/1/v1 [A:typed:1,];lec Dialog; => ok');
        Check(1, false, 1, 2, 4, 2, 'qCancel A/typed/1/v1 [A:typed:1,];qCancel A/typed/1/v1 [A:typed:1,];c A/typed/1/v1 [A:typed:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 2, 5, 2, 'qCancel A/typed/1/v1 [A:typed:1,];mod;qCancel A/typed/1/v1 [A:typed:11,];mod;RUN A/typed/11/v1 [A:typed:11,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 2, 6, 2, 'qCancel A/typed/1/v1 [A:typed:1,];mod;c A/typed/11/v1 [A:typed:11,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure TempRows1_SetKey_LeftOpen()
    begin
        Check(1, false, 1, 0, 1, 3, 'qCancel Z/d1/1/v1 [A:d1:1,];c Z/d1/1/v1 [A:d1:1,]; => ok');
        Check(1, false, 1, 0, 2, 3, 'qCancel Z/d1/1/v1 [A:d1:1,];RUN Z/d1/1/v1 [A:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 0, 3, 3, 'qCancel Z/d1/1/v1 [A:d1:1,];msg boom;RUN Z/d1/1/v1 [A:d1:1,];lec Dialog; => ok');
        Check(1, false, 1, 0, 4, 3, 'qCancel Z/d1/1/v1 [A:d1:1,];RUN Z/d1/1/v1 [A:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 0, 5, 3, 'qCancel Z/d1/1/v1 [A:d1:1,];RUN Z/d1/11/v1 [A:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 0, 6, 3, 'qCancel Z/d1/1/v1 [A:d1:1,];c Z/d1/11/v1 [A:d1:1,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure TempRows1_SetKey_OK()
    begin
        Check(1, false, 1, 1, 1, 3, 'qOK Z/d1/1/v1 [Z:d1:1,];c Z/d1/1/v1 [Z:d1:1,];RUN Z/d1/1/v1 [Z:d1:1,]; => ok');
        Check(1, false, 1, 1, 2, 3, 'qOK Z/d1/1/v1 [Z:d1:1,];qCancel Z/d1/1/v1 [Z:d1:1,];RUN Z/d1/1/v1 [Z:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 1, 3, 3, 'qOK Z/d1/1/v1 [Z:d1:1,];msg boom;qCancel Z/d1/1/v1 [Z:d1:1,];msg boom;RUN Z/d1/1/v1 [Z:d1:1,];lec Dialog; => ok');
        Check(1, false, 1, 1, 4, 3, 'qOK Z/d1/1/v1 [Z:d1:1,];qCancel Z/d1/1/v1 [Z:d1:1,];c Z/d1/1/v1 [Z:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 1, 5, 3, 'qOK Z/d1/1/v1 [Z:d1:1,];mod;qCancel Z/d1/1/v1 [Z:d1:11,];mod;RUN Z/d1/11/v1 [Z:d1:11,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 1, 6, 3, 'qOK Z/d1/1/v1 [Z:d1:1,];mod;c Z/d1/11/v1 [Z:d1:11,];RUN Z/d1/11/v1 [Z:d1:11,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure TempRows1_SetKey_Cancel()
    begin
        Check(1, false, 1, 2, 1, 3, 'qCancel Z/d1/1/v1 [Z:d1:1,];c Z/d1/1/v1 [Z:d1:1,]; => ok');
        Check(1, false, 1, 2, 2, 3, 'qCancel Z/d1/1/v1 [Z:d1:1,];qCancel Z/d1/1/v1 [Z:d1:1,];RUN Z/d1/1/v1 [Z:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 2, 3, 3, 'qCancel Z/d1/1/v1 [Z:d1:1,];msg boom;qCancel Z/d1/1/v1 [Z:d1:1,];msg boom;RUN Z/d1/1/v1 [Z:d1:1,];lec Dialog; => ok');
        Check(1, false, 1, 2, 4, 3, 'qCancel Z/d1/1/v1 [Z:d1:1,];qCancel Z/d1/1/v1 [Z:d1:1,];c Z/d1/1/v1 [Z:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 2, 5, 3, 'qCancel Z/d1/1/v1 [Z:d1:1,];mod;qCancel Z/d1/1/v1 [Z:d1:11,];mod;RUN Z/d1/11/v1 [Z:d1:11,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 2, 6, 3, 'qCancel Z/d1/1/v1 [Z:d1:1,];mod;c Z/d1/11/v1 [Z:d1:11,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure TempRows3_SetDescr_LeftOpen()
    begin
        Check(1, false, 3, 0, 1, 2, 'qCancel A/typed/1/v1 [A:d1:1,B:d2:2,C:d3:3,];c A/typed/1/v1 [A:d1:1,B:d2:2,C:d3:3,]; => ok');
        Check(1, false, 3, 0, 2, 2, 'qCancel A/typed/1/v1 [A:d1:1,B:d2:2,C:d3:3,];RUN A/typed/1/v1 [A:d1:1,B:d2:2,C:d3:3,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 3, 0, 3, 2, 'qCancel A/typed/1/v1 [A:d1:1,B:d2:2,C:d3:3,];msg boom;RUN A/typed/1/v1 [A:d1:1,B:d2:2,C:d3:3,];lec Dialog; => ok');
        Check(1, false, 3, 0, 4, 2, 'qCancel A/typed/1/v1 [A:d1:1,B:d2:2,C:d3:3,];RUN A/typed/1/v1 [A:d1:1,B:d2:2,C:d3:3,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 3, 0, 5, 2, 'qCancel A/typed/1/v1 [A:d1:1,B:d2:2,C:d3:3,];mod;RUN A/typed/11/v1 [A:typed:11,B:d2:2,C:d3:3,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 3, 0, 6, 2, 'qCancel A/typed/1/v1 [A:d1:1,B:d2:2,C:d3:3,];mod;c A/typed/11/v1 [A:typed:11,B:d2:2,C:d3:3,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure TempRows3_SetDescr_OK()
    begin
        Check(1, false, 3, 1, 1, 2, 'qOK A/typed/1/v1 [A:typed:1,B:d2:2,C:d3:3,];c A/typed/1/v1 [A:typed:1,B:d2:2,C:d3:3,];RUN A/typed/1/v1 [A:typed:1,B:d2:2,C:d3:3,]; => ok');
        Check(1, false, 3, 1, 2, 2, 'qOK A/typed/1/v1 [A:typed:1,B:d2:2,C:d3:3,];qCancel A/typed/1/v1 [A:typed:1,B:d2:2,C:d3:3,];RUN A/typed/1/v1 [A:typed:1,B:d2:2,C:d3:3,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 3, 1, 3, 2, 'qOK A/typed/1/v1 [A:typed:1,B:d2:2,C:d3:3,];msg boom;qCancel A/typed/1/v1 [A:typed:1,B:d2:2,C:d3:3,];msg boom;RUN A/typed/1/v1 [A:typed:1,B:d2:2,C:d3:3,];lec Dialog; => ok');
        Check(1, false, 3, 1, 4, 2, 'qOK A/typed/1/v1 [A:typed:1,B:d2:2,C:d3:3,];qCancel A/typed/1/v1 [A:typed:1,B:d2:2,C:d3:3,];c A/typed/1/v1 [A:typed:1,B:d2:2,C:d3:3,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 3, 1, 5, 2, 'qOK A/typed/1/v1 [A:typed:1,B:d2:2,C:d3:3,];mod;qCancel A/typed/1/v1 [A:typed:11,B:d2:2,C:d3:3,];mod;RUN A/typed/11/v1 [A:typed:11,B:d2:2,C:d3:3,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 3, 1, 6, 2, 'qOK A/typed/1/v1 [A:typed:1,B:d2:2,C:d3:3,];mod;c A/typed/11/v1 [A:typed:11,B:d2:2,C:d3:3,];RUN A/typed/11/v1 [A:typed:11,B:d2:2,C:d3:3,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure TempRows3_SetKey_LeftOpen()
    begin
        Check(1, false, 3, 0, 1, 3, 'qCancel Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];c Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,]; => ok');
        Check(1, false, 3, 0, 2, 3, 'qCancel Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];RUN Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 3, 0, 3, 3, 'qCancel Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];msg boom;RUN Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];lec Dialog; => ok');
        Check(1, false, 3, 0, 4, 3, 'qCancel Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];RUN Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 3, 0, 5, 3, 'qCancel Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];RUN Z/d1/11/v1 [A:d1:1,B:d2:2,C:d3:3,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 3, 0, 6, 3, 'qCancel Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];c Z/d1/11/v1 [A:d1:1,B:d2:2,C:d3:3,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure TempRows3_SetKey_OK()
    begin
        Check(1, false, 3, 1, 1, 3, 'qOK Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];c Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];RUN Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,]; => ok');
        Check(1, false, 3, 1, 2, 3, 'qOK Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];RUN Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 3, 1, 3, 3, 'qOK Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];msg boom;qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];msg boom;RUN Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];lec Dialog; => ok');
        Check(1, false, 3, 1, 4, 3, 'qOK Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];c Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 3, 1, 5, 3, 'qOK Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];mod;qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:11,];mod;RUN Z/d1/11/v1 [B:d2:2,C:d3:3,Z:d1:11,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 3, 1, 6, 3, 'qOK Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];mod;c Z/d1/11/v1 [B:d2:2,C:d3:3,Z:d1:11,];RUN Z/d1/11/v1 [B:d2:2,C:d3:3,Z:d1:11,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HT')]
    procedure TempRows3_SetKey_Cancel()
    begin
        Check(1, false, 3, 2, 1, 3, 'qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];c Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,]; => ok');
        Check(1, false, 3, 2, 2, 3, 'qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];RUN Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 3, 2, 3, 3, 'qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];msg boom;qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];msg boom;RUN Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];lec Dialog; => ok');
        Check(1, false, 3, 2, 4, 3, 'qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];c Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 3, 2, 5, 3, 'qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];mod;qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:11,];mod;RUN Z/d1/11/v1 [B:d2:2,C:d3:3,Z:d1:11,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 3, 2, 6, 3, 'qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];mod;c Z/d1/11/v1 [B:d2:2,C:d3:3,Z:d1:11,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure StoredRows1_SetDescr_LeftOpen()
    begin
        Check(2, false, 1, 0, 1, 2, 'qCancel A/typed/1/v1 [A:d1:1,];c A/typed/1/v1 [A:d1:1,]; => ok');
        Check(2, false, 1, 0, 2, 2, 'qCancel A/typed/1/v1 [A:d1:1,];RUN A/typed/1/v1 [A:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 1, 0, 3, 2, 'qCancel A/typed/1/v1 [A:d1:1,];msg boom;RUN A/typed/1/v1 [A:d1:1,];lec Dialog; => ok');
        Check(2, false, 1, 0, 4, 2, 'qCancel A/typed/1/v1 [A:d1:1,];RUN A/typed/1/v1 [A:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 1, 0, 5, 2, 'qCancel A/typed/1/v1 [A:d1:1,];mod;RUN A/typed/11/v1 [A:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 1, 0, 6, 2, 'qCancel A/typed/1/v1 [A:d1:1,];mod;c A/typed/11/v1 [A:typed:11,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure StoredRows1_SetDescr_OK()
    begin
        Check(2, false, 1, 1, 1, 2, 'qOK A/typed/1/v1 [A:typed:1,];c A/typed/1/v1 [A:typed:1,];RUN A/typed/1/v1 [A:typed:1,]; => ok');
        Check(2, false, 1, 1, 2, 2, 'qOK A/typed/1/v1 [A:typed:1,];qCancel A/typed/1/v1 [A:typed:1,];RUN A/typed/1/v1 [A:typed:1,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 1, 1, 3, 2, 'qOK A/typed/1/v1 [A:typed:1,];msg boom;qCancel A/typed/1/v1 [A:typed:1,];msg boom;RUN A/typed/1/v1 [A:typed:1,];lec Dialog; => ok');
        Check(2, false, 1, 1, 4, 2, 'qOK A/typed/1/v1 [A:typed:1,];qCancel A/typed/1/v1 [A:typed:1,];c A/typed/1/v1 [A:typed:1,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 1, 1, 5, 2, 'qOK A/typed/1/v1 [A:typed:1,];mod;qCancel A/typed/1/v1 [A:typed:1,];mod;RUN A/typed/11/v1 [A:typed:1,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 1, 1, 6, 2, 'qOK A/typed/1/v1 [A:typed:1,];mod;c A/typed/11/v1 [A:typed:11,];RUN A/typed/11/v1 [A:typed:11,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure StoredRows1_SetDescr_Cancel()
    begin
        Check(2, false, 1, 2, 1, 2, 'qCancel A/typed/1/v1 [A:typed:1,];c A/typed/1/v1 [A:typed:1,]; => ok');
        Check(2, false, 1, 2, 2, 2, 'qCancel A/typed/1/v1 [A:typed:1,];qCancel A/typed/1/v1 [A:typed:1,];RUN A/typed/1/v1 [A:typed:1,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 1, 2, 3, 2, 'qCancel A/typed/1/v1 [A:typed:1,];msg boom;qCancel A/typed/1/v1 [A:typed:1,];msg boom;RUN A/typed/1/v1 [A:typed:1,];lec Dialog; => ok');
        Check(2, false, 1, 2, 4, 2, 'qCancel A/typed/1/v1 [A:typed:1,];qCancel A/typed/1/v1 [A:typed:1,];c A/typed/1/v1 [A:typed:1,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 1, 2, 5, 2, 'qCancel A/typed/1/v1 [A:typed:1,];mod;qCancel A/typed/1/v1 [A:typed:1,];mod;RUN A/typed/11/v1 [A:typed:1,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 1, 2, 6, 2, 'qCancel A/typed/1/v1 [A:typed:1,];mod;c A/typed/11/v1 [A:typed:11,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure StoredRows3_SetKey_LeftOpen()
    begin
        Check(2, false, 3, 0, 1, 3, 'qCancel Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];c Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,]; => ok');
        Check(2, false, 3, 0, 2, 3, 'qCancel Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];RUN Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 3, 0, 3, 3, 'qCancel Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];msg boom;RUN Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];lec Dialog; => ok');
        Check(2, false, 3, 0, 4, 3, 'qCancel Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];RUN Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 3, 0, 5, 3, 'qCancel Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];RUN Z/d1/11/v1 [A:d1:1,B:d2:2,C:d3:3,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 3, 0, 6, 3, 'qCancel Z/d1/1/v1 [A:d1:1,B:d2:2,C:d3:3,];c Z/d1/11/v1 [A:d1:1,B:d2:2,C:d3:3,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure StoredRows3_SetKey_OK()
    begin
        Check(2, false, 3, 1, 1, 3, 'qOK Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];c Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];RUN Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,]; => ok');
        Check(2, false, 3, 1, 2, 3, 'qOK Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];RUN Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 3, 1, 3, 3, 'qOK Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];msg boom;qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];msg boom;RUN Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];lec Dialog; => ok');
        Check(2, false, 3, 1, 4, 3, 'qOK Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];c Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 3, 1, 5, 3, 'qOK Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];mod;qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];mod;RUN Z/d1/11/v1 [B:d2:2,C:d3:3,Z:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 3, 1, 6, 3, 'qOK Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];mod;c Z/d1/11/v1 [B:d2:2,C:d3:3,Z:d1:11,];RUN Z/d1/11/v1 [B:d2:2,C:d3:3,Z:d1:11,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HM,HS')]
    procedure StoredRows3_SetKey_Cancel()
    begin
        Check(2, false, 3, 2, 1, 3, 'qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];c Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,]; => ok');
        Check(2, false, 3, 2, 2, 3, 'qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];RUN Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 3, 2, 3, 3, 'qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];msg boom;qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];msg boom;RUN Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];lec Dialog; => ok');
        Check(2, false, 3, 2, 4, 3, 'qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];c Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 3, 2, 5, 3, 'qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];mod;qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];mod;RUN Z/d1/11/v1 [B:d2:2,C:d3:3,Z:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(2, false, 3, 2, 6, 3, 'qCancel Z/d1/1/v1 [B:d2:2,C:d3:3,Z:d1:1,];mod;c Z/d1/11/v1 [B:d2:2,C:d3:3,Z:d1:11,]; => ok');
    end;

    [Test]
    [HandlerFunctions('HT')]
    procedure TempRows0_ControlValues()
    begin
        Check(1, false, 0, 0, 1, 10, 'H |||;qCancel //0/v1 [];c //0/v1 []; => ok');
        Check(1, false, 0, 0, 2, 11, 'H |||;G v1|g2||;V v2|g2||;qCancel //0/v2 [];RUN //0/g2 [];lec FormCloseNotAllowed; => ok');
        Check(1, false, 0, 0, 2, 12, 'H |||;E TestRowNotFound |||;qCancel //0/v1 [];RUN //0/v1 [];lec FormCloseNotAllowed; => ok');
        Check(1, false, 0, 1, 1, 10, 'H |||;qOK //0/v1 [];c //0/v1 [];RUN //0/v1 []; => ok');
        Check(1, false, 0, 1, 2, 11, 'H |||;G v1|g2||;V v2|g2||;qOK //0/v2 [];qCancel //0/v2 [];RUN //0/g2 [];lec FormCloseNotAllowed; => ok');
        Check(1, false, 0, 1, 2, 12, 'H |||;E TestRowNotFound |||;qOK //0/v1 [];qCancel //0/v1 [];RUN //0/v1 [];lec FormCloseNotAllowed; => ok');
        Check(1, false, 0, 2, 1, 10, 'H |||;qCancel //0/v1 [];c //0/v1 []; => ok');
        Check(1, false, 0, 2, 2, 11, 'H |||;G v1|g2||;V v2|g2||;qCancel //0/v2 [];qCancel //0/v2 [];RUN //0/g2 [];lec FormCloseNotAllowed; => ok');
        Check(1, false, 0, 2, 2, 12, 'H |||;E TestRowNotFound |||;qCancel //0/v1 [];qCancel //0/v1 [];RUN //0/v1 [];lec FormCloseNotAllowed; => ok');
        Check(1, true, 0, 0, 2, 11, 'H |||;G v1|g2||;V v2|g2||;qCancel //0/v2 [];RUN //0/g2 [];ret Yes;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HT')]
    procedure TempRows1_ControlValues()
    begin
        Check(1, false, 1, 0, 1, 10, 'H v1|v1|A|d1;qCancel A/d1/1/v1 [A:d1:1,];c A/d1/1/v1 [A:d1:1,]; => ok');
        Check(1, false, 1, 0, 2, 11, 'H v1|v1|A|d1;G v1|g2|A|d1;V v2|g2|A|d1;qCancel A/d1/1/v2 [A:d1:1,];RUN A/d1/1/g2 [A:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 0, 2, 12, 'H v1|v1|A|d1;qCancel A/typed/1/v1 [A:d1:1,]; => ERR AssertError An error was expected inside an ASSERTERROR statement.');
        Check(1, false, 1, 1, 1, 10, 'H v1|v1|A|d1;qOK A/d1/1/v1 [A:d1:1,];c A/d1/1/v1 [A:d1:1,];RUN A/d1/1/v1 [A:d1:1,]; => ok');
        Check(1, false, 1, 1, 2, 11, 'H v1|v1|A|d1;G v1|g2|A|d1;V v2|g2|A|d1;qOK A/d1/1/v2 [A:d1:1,];qCancel A/d1/1/v2 [A:d1:1,];RUN A/d1/1/g2 [A:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 1, 2, 12, 'H v1|v1|A|d1;qCancel A/typed/1/v1 [A:d1:1,]; => ERR AssertError An error was expected inside an ASSERTERROR statement.');
        Check(1, false, 1, 2, 1, 10, 'H v1|v1|A|d1;qCancel A/d1/1/v1 [A:d1:1,];c A/d1/1/v1 [A:d1:1,]; => ok');
        Check(1, false, 1, 2, 2, 11, 'H v1|v1|A|d1;G v1|g2|A|d1;V v2|g2|A|d1;qCancel A/d1/1/v2 [A:d1:1,];qCancel A/d1/1/v2 [A:d1:1,];RUN A/d1/1/g2 [A:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(1, false, 1, 2, 2, 12, 'H v1|v1|A|d1;qCancel A/typed/1/v1 [A:d1:1,]; => ERR AssertError An error was expected inside an ASSERTERROR statement.');
        Check(1, true, 1, 0, 2, 11, 'H v1|v1|A|d1;G v1|g2|A|d1;V v2|g2|A|d1;qCancel A/d1/1/v2 [A:d1:1,];RUN A/d1/1/g2 [A:d1:1,];ret Yes;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HS')]
    procedure StoredRows0_ControlValues()
    begin
        Check(2, false, 0, 0, 1, 10, 'H |||;qCancel //0/v1 [];c //0/v1 []; => ok');
        Check(2, false, 0, 0, 2, 11, 'H |||;G v1|g2||;V v2|g2||;qCancel //0/v2 [];RUN //0/g2 [];lec FormCloseNotAllowed; => ok');
        Check(2, false, 0, 0, 2, 12, 'H |||;E TestRowNotFound |||;qCancel //0/v1 [];RUN //0/v1 [];lec FormCloseNotAllowed; => ok');
        Check(2, false, 0, 1, 1, 10, 'H |||;qOK //0/v1 [];c //0/v1 [];RUN //0/v1 []; => ok');
        Check(2, false, 0, 1, 2, 11, 'H |||;G v1|g2||;V v2|g2||;qOK //0/v2 [];qCancel //0/v2 [];RUN //0/g2 [];lec FormCloseNotAllowed; => ok');
        Check(2, false, 0, 1, 2, 12, 'H |||;E TestRowNotFound |||;qOK //0/v1 [];qCancel //0/v1 [];RUN //0/v1 [];lec FormCloseNotAllowed; => ok');
        Check(2, false, 0, 2, 1, 10, 'H |||;qCancel //0/v1 [];c //0/v1 []; => ok');
        Check(2, false, 0, 2, 2, 11, 'H |||;G v1|g2||;V v2|g2||;qCancel //0/v2 [];qCancel //0/v2 [];RUN //0/g2 [];lec FormCloseNotAllowed; => ok');
        Check(2, false, 0, 2, 2, 12, 'H |||;E TestRowNotFound |||;qCancel //0/v1 [];qCancel //0/v1 [];RUN //0/v1 [];lec FormCloseNotAllowed; => ok');
        Check(2, true, 0, 0, 2, 11, 'H |||;G v1|g2||;V v2|g2||;qCancel //0/v2 [];RUN //0/g2 [];ret Yes;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HU')]
    procedure TempNoSectionVarRows0_ControlValues()
    begin
        Check(3, false, 0, 0, 1, 10, 'H |;qCancel //0/v1 [];c //0/v1 []; => ok');
        Check(3, false, 0, 0, 2, 11, 'H |;G g2|;qCancel //0/g2 [];RUN //0/g2 [];lec FormCloseNotAllowed; => ok');
        Check(3, false, 0, 0, 2, 12, 'H |;E TestRowNotFound |;qCancel //0/v1 [];RUN //0/v1 [];lec FormCloseNotAllowed; => ok');
        Check(3, false, 0, 1, 1, 10, 'H |;qOK //0/v1 [];c //0/v1 [];RUN //0/v1 []; => ok');
        Check(3, false, 0, 1, 2, 11, 'H |;G g2|;qOK //0/g2 [];qCancel //0/g2 [];RUN //0/g2 [];lec FormCloseNotAllowed; => ok');
        Check(3, false, 0, 1, 2, 12, 'H |;E TestRowNotFound |;qOK //0/v1 [];qCancel //0/v1 [];RUN //0/v1 [];lec FormCloseNotAllowed; => ok');
        Check(3, false, 0, 2, 1, 10, 'H |;qCancel //0/v1 [];c //0/v1 []; => ok');
        Check(3, false, 0, 2, 2, 11, 'H |;G g2|;qCancel //0/g2 [];qCancel //0/g2 [];RUN //0/g2 [];lec FormCloseNotAllowed; => ok');
        Check(3, false, 0, 2, 2, 12, 'H |;E TestRowNotFound |;qCancel //0/v1 [];qCancel //0/v1 [];RUN //0/v1 [];lec FormCloseNotAllowed; => ok');
        Check(3, true, 0, 0, 2, 11, 'H |;G g2|;qCancel //0/g2 [];RUN //0/g2 [];ret Yes;lec FormCloseNotAllowed; => ok');
    end;

    [Test]
    [HandlerFunctions('HU')]
    procedure TempNoSectionVarRows1_ControlValues()
    begin
        Check(3, false, 1, 0, 1, 10, 'H v1|d1;qCancel A/d1/1/v1 [A:d1:1,];c A/d1/1/v1 [A:d1:1,]; => ok');
        Check(3, false, 1, 0, 2, 11, 'H v1|d1;G g2|d1;qCancel A/d1/1/g2 [A:d1:1,];RUN A/d1/1/g2 [A:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(3, false, 1, 0, 2, 12, 'H v1|d1;qCancel A/typed/1/v1 [A:d1:1,]; => ERR AssertError An error was expected inside an ASSERTERROR statement.');
        Check(3, false, 1, 1, 1, 10, 'H v1|d1;qOK A/d1/1/v1 [A:d1:1,];c A/d1/1/v1 [A:d1:1,];RUN A/d1/1/v1 [A:d1:1,]; => ok');
        Check(3, false, 1, 1, 2, 11, 'H v1|d1;G g2|d1;qOK A/d1/1/g2 [A:d1:1,];qCancel A/d1/1/g2 [A:d1:1,];RUN A/d1/1/g2 [A:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(3, false, 1, 1, 2, 12, 'H v1|d1;qCancel A/typed/1/v1 [A:d1:1,]; => ERR AssertError An error was expected inside an ASSERTERROR statement.');
        Check(3, false, 1, 2, 1, 10, 'H v1|d1;qCancel A/d1/1/v1 [A:d1:1,];c A/d1/1/v1 [A:d1:1,]; => ok');
        Check(3, false, 1, 2, 2, 11, 'H v1|d1;G g2|d1;qCancel A/d1/1/g2 [A:d1:1,];qCancel A/d1/1/g2 [A:d1:1,];RUN A/d1/1/g2 [A:d1:1,];lec FormCloseNotAllowed; => ok');
        Check(3, false, 1, 2, 2, 12, 'H v1|d1;qCancel A/typed/1/v1 [A:d1:1,]; => ERR AssertError An error was expected inside an ASSERTERROR statement.');
        Check(3, true, 1, 0, 2, 11, 'H v1|d1;G g2|d1;qCancel A/d1/1/g2 [A:d1:1,];RUN A/d1/1/g2 [A:d1:1,];ret Yes;lec FormCloseNotAllowed; => ok');
    end;

    local procedure Check(Rep: Integer; Modal: Boolean; Rows: Integer; EndKind: Integer; Ans: Integer; SetKind: Integer; Expected: Text)
    begin
        Assert.AreEqual(Expected, Cell(Rep, Modal, Rows, EndKind, Ans, SetKind), StrSubstNo('report %1, RunRequestPage %2, rows %3, end %4, answer %5, handler action %6', Rep, Modal, Rows, EndKind, Ans, SetKind));
    end;

    local procedure Cell(Rep: Integer; Modal: Boolean; Rows: Integer; EndKind: Integer; Ans: Integer; SetKind: Integer): Text
    var
        Row: Record "RPS Row";
        I: Integer;
        Res: Text;
    begin
        Row.DeleteAll();
        if Rep = 2 then
            for I := 1 to Rows do begin
                Row.Init();
                Row.Code := CopyStr('ABC', I, 1);
                Row.Descr := 'd' + Format(I);
                Row.Amount := I;
                Row.Insert();
            end;
        Commit();
        Log.Reset(Rows, Ans, SetKind, EndKind);
        ClearLastError();
        asserterror begin
            if Modal then
                Log.Add('ret ' + Format(Report.RunRequestPage(83180 + Rep) <> ''))
            else
                Report.Run(83180 + Rep);
            if GetLastErrorCode() <> '' then
                Log.Add('lec ' + GetLastErrorCode());
            Error('NOERR');
        end;
        if GetLastErrorText() = 'NOERR' then
            Res := 'ok'
        else
            Res := 'ERR ' + GetLastErrorCode() + ' ' + CopyStr(GetLastErrorText(), 1, 120);
        exit(Log.Joined() + ' => ' + Res);
    end;

    [MessageHandler]
    procedure HM(M: Text[1024])
    begin
        Log.Add('msg ' + M);
    end;

    // 2 and 3: set Descr or Code. 10: read only. 11: read, set the variables, read. 12: read, a caught SetValue on Rec, read.
    [RequestPageHandler]
    procedure HT(var P: TestRequestPage "RPS Typed Temp")
    begin
        if Log.SetKind() >= 10 then
            Log.Add('H ' + P.VarCtl.Value() + '|' + P.GCtl.Value() + '|' + P.CodeCtl.Value() + '|' + P.DescrCtl.Value());
        case Log.SetKind() of
            2:
                P.DescrCtl.SetValue('typed');
            3:
                P.CodeCtl.SetValue('Z');
            11:
                begin
                    P.GCtl.SetValue('g2');
                    Log.Add('G ' + P.VarCtl.Value() + '|' + P.GCtl.Value() + '|' + P.CodeCtl.Value() + '|' + P.DescrCtl.Value());
                    P.VarCtl.SetValue('v2');
                    Log.Add('V ' + P.VarCtl.Value() + '|' + P.GCtl.Value() + '|' + P.CodeCtl.Value() + '|' + P.DescrCtl.Value());
                end;
            12:
                begin
                    asserterror P.DescrCtl.SetValue('typed');
                    Log.Add('E ' + GetLastErrorCode() + ' ' + P.VarCtl.Value() + '|' + P.GCtl.Value() + '|' + P.CodeCtl.Value() + '|' + P.DescrCtl.Value());
                end;
        end;
        case Log.EndKind() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure HS(var P: TestRequestPage "RPS Typed Stored")
    begin
        if Log.SetKind() >= 10 then
            Log.Add('H ' + P.VarCtl.Value() + '|' + P.GCtl.Value() + '|' + P.CodeCtl.Value() + '|' + P.DescrCtl.Value());
        case Log.SetKind() of
            2:
                P.DescrCtl.SetValue('typed');
            3:
                P.CodeCtl.SetValue('Z');
            11:
                begin
                    P.GCtl.SetValue('g2');
                    Log.Add('G ' + P.VarCtl.Value() + '|' + P.GCtl.Value() + '|' + P.CodeCtl.Value() + '|' + P.DescrCtl.Value());
                    P.VarCtl.SetValue('v2');
                    Log.Add('V ' + P.VarCtl.Value() + '|' + P.GCtl.Value() + '|' + P.CodeCtl.Value() + '|' + P.DescrCtl.Value());
                end;
            12:
                begin
                    asserterror P.DescrCtl.SetValue('typed');
                    Log.Add('E ' + GetLastErrorCode() + ' ' + P.VarCtl.Value() + '|' + P.GCtl.Value() + '|' + P.CodeCtl.Value() + '|' + P.DescrCtl.Value());
                end;
        end;
        case Log.EndKind() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure HU(var P: TestRequestPage "RPS Typed NoVar")
    begin
        Log.Add('H ' + P.GCtl.Value() + '|' + P.DescrCtl.Value());
        case Log.SetKind() of
            11:
                begin
                    P.GCtl.SetValue('g2');
                    Log.Add('G ' + P.GCtl.Value() + '|' + P.DescrCtl.Value());
                end;
            12:
                begin
                    asserterror P.DescrCtl.SetValue('typed');
                    Log.Add('E ' + GetLastErrorCode() + ' ' + P.GCtl.Value() + '|' + P.DescrCtl.Value());
                end;
        end;
        case Log.EndKind() of
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
        end;
    end;
}
