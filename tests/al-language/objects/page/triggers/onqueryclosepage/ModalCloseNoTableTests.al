// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: Assert; objects of ModalCloseNoTablePages.al
// Probe: al-runner issue 6924. Close code of a modal page without a SourceTable after a handler error, over run forms (Page variable, lookup mode on / off, static Page.RunModal). Measured on BC 28.5 (standalone); the pull request run covers 27.5 and 29.0.
// Each row is: err=<code>:<text>|t=<trace>|rows=<rows left>|g=<global of the Page variable afterwards, -1 without a variable>.

codeunit 70145 "LT MCN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "LT MCN Cfg";

    [Test]
    [HandlerFunctions('Hdl_M0')]
    procedure M0_V_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunV_M0(''), 'M0_V_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunV_M0('H.q=F'), 'M0_V_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0', RunV_M0('H.q=E'), 'M0_V_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0', RunV_M0('H.c=E'), 'M0_V_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_M0')]
    procedure M0_VT_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunVT_M0(''), 'M0_VT_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=0', RunVT_M0('H.q=F'), 'M0_VT_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=0', RunVT_M0('H.q=E'), 'M0_VT_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=0', RunVT_M0('H.c=E'), 'M0_VT_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_M0')]
    procedure M0_VF_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunVF_M0(''), 'M0_VF_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunVF_M0('H.q=F'), 'M0_VF_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0', RunVF_M0('H.q=E'), 'M0_VF_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0', RunVF_M0('H.c=E'), 'M0_VF_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_M0')]
    procedure M0_S_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=-1', RunS_M0(''), 'M0_S_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1', RunS_M0('H.q=F'), 'M0_S_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=-1', RunS_M0('H.q=E'), 'M0_S_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=-1', RunS_M0('H.c=E'), 'M0_S_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_M0')]
    procedure M0_SA_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=-1', RunSA_M0(''), 'M0_SA_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=-1', RunSA_M0('H.q=F'), 'M0_SA_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=-1', RunSA_M0('H.q=E'), 'M0_SA_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=-1', RunSA_M0('H.c=E'), 'M0_SA_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_M2')]
    procedure M2_V_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunV_M2(''), 'M2_V_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunV_M2('H.q=F'), 'M2_V_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0', RunV_M2('H.q=E'), 'M2_V_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunV_M2('H.c=E'), 'M2_V_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunV_M2('B.q=F'), 'M2_V_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunV_M2('B.c=E'), 'M2_V_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_M2')]
    procedure M2_VT_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVT_M2(''), 'M2_VT_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=0', RunVT_M2('H.q=F'), 'M2_VT_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=0', RunVT_M2('H.q=E'), 'M2_VT_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunVT_M2('H.c=E'), 'M2_VT_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunVT_M2('B.q=F'), 'M2_VT_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVT_M2('B.c=E'), 'M2_VT_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_M2')]
    procedure M2_VF_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVF_M2(''), 'M2_VF_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunVF_M2('H.q=F'), 'M2_VF_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0', RunVF_M2('H.q=E'), 'M2_VF_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunVF_M2('H.c=E'), 'M2_VF_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunVF_M2('B.q=F'), 'M2_VF_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVF_M2('B.c=E'), 'M2_VF_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_M2')]
    procedure M2_S_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunS_M2(''), 'M2_S_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1', RunS_M2('H.q=F'), 'M2_S_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=-1', RunS_M2('H.q=E'), 'M2_S_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1', RunS_M2('H.c=E'), 'M2_S_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1', RunS_M2('B.q=F'), 'M2_S_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunS_M2('B.c=E'), 'M2_S_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_M2')]
    procedure M2_SA_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunSA_M2(''), 'M2_SA_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=-1', RunSA_M2('H.q=F'), 'M2_SA_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=-1', RunSA_M2('H.q=E'), 'M2_SA_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1', RunSA_M2('H.c=E'), 'M2_SA_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1', RunSA_M2('B.q=F'), 'M2_SA_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunSA_M2('B.c=E'), 'M2_SA_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_X0')]
    procedure X0_V_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunV_X0(''), 'X0_V_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunV_X0('H.q=F'), 'X0_V_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0', RunV_X0('H.q=E'), 'X0_V_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0', RunV_X0('H.c=E'), 'X0_V_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_X0')]
    procedure X0_VT_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunVT_X0(''), 'X0_VT_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=0', RunVT_X0('H.q=F'), 'X0_VT_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=0', RunVT_X0('H.q=E'), 'X0_VT_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=0', RunVT_X0('H.c=E'), 'X0_VT_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_X0')]
    procedure X0_VF_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunVF_X0(''), 'X0_VF_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunVF_X0('H.q=F'), 'X0_VF_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0', RunVF_X0('H.q=E'), 'X0_VF_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0', RunVF_X0('H.c=E'), 'X0_VF_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_X0')]
    procedure X0_S_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=-1', RunS_X0(''), 'X0_S_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1', RunS_X0('H.q=F'), 'X0_S_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=-1', RunS_X0('H.q=E'), 'X0_S_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=-1', RunS_X0('H.c=E'), 'X0_S_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_X0')]
    procedure X0_SA_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=-1', RunSA_X0(''), 'X0_SA_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=-1', RunSA_X0('H.q=F'), 'X0_SA_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=-1', RunSA_X0('H.q=E'), 'X0_SA_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=-1', RunSA_X0('H.c=E'), 'X0_SA_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_X2')]
    procedure X2_V_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunV_X2(''), 'X2_V_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunV_X2('H.q=F'), 'X2_V_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0', RunV_X2('H.q=E'), 'X2_V_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunV_X2('H.c=E'), 'X2_V_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunV_X2('B.q=F'), 'X2_V_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunV_X2('B.c=E'), 'X2_V_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_X2')]
    procedure X2_VT_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVT_X2(''), 'X2_VT_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=0', RunVT_X2('H.q=F'), 'X2_VT_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=0', RunVT_X2('H.q=E'), 'X2_VT_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunVT_X2('H.c=E'), 'X2_VT_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunVT_X2('B.q=F'), 'X2_VT_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVT_X2('B.c=E'), 'X2_VT_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_X2')]
    procedure X2_VF_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVF_X2(''), 'X2_VF_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunVF_X2('H.q=F'), 'X2_VF_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0', RunVF_X2('H.q=E'), 'X2_VF_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunVF_X2('H.c=E'), 'X2_VF_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunVF_X2('B.q=F'), 'X2_VF_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVF_X2('B.c=E'), 'X2_VF_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_X2')]
    procedure X2_S_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunS_X2(''), 'X2_S_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1', RunS_X2('H.q=F'), 'X2_S_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=-1', RunS_X2('H.q=E'), 'X2_S_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1', RunS_X2('H.c=E'), 'X2_S_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1', RunS_X2('B.q=F'), 'X2_S_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunS_X2('B.c=E'), 'X2_S_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_X2')]
    procedure X2_SA_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunSA_X2(''), 'X2_SA_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=-1', RunSA_X2('H.q=F'), 'X2_SA_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=-1', RunSA_X2('H.q=E'), 'X2_SA_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1', RunSA_X2('H.c=E'), 'X2_SA_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1', RunSA_X2('B.q=F'), 'X2_SA_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunSA_X2('B.c=E'), 'X2_SA_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_Y0')]
    procedure Y0_V_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunV_Y0(''), 'Y0_V_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunV_Y0('H.q=F'), 'Y0_V_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0', RunV_Y0('H.q=E'), 'Y0_V_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0', RunV_Y0('H.c=E'), 'Y0_V_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_Y0')]
    procedure Y0_VT_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunVT_Y0(''), 'Y0_VT_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=0', RunVT_Y0('H.q=F'), 'Y0_VT_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=0', RunVT_Y0('H.q=E'), 'Y0_VT_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=0', RunVT_Y0('H.c=E'), 'Y0_VT_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_Y0')]
    procedure Y0_VF_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunVF_Y0(''), 'Y0_VF_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunVF_Y0('H.q=F'), 'Y0_VF_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0', RunVF_Y0('H.q=E'), 'Y0_VF_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0', RunVF_Y0('H.c=E'), 'Y0_VF_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_Y0')]
    procedure Y0_S_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=-1', RunS_Y0(''), 'Y0_S_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1', RunS_Y0('H.q=F'), 'Y0_S_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=-1', RunS_Y0('H.q=E'), 'Y0_S_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=-1', RunS_Y0('H.c=E'), 'Y0_S_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_Y0')]
    procedure Y0_SA_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=-1', RunSA_Y0(''), 'Y0_SA_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=-1', RunSA_Y0('H.q=F'), 'Y0_SA_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=-1', RunSA_Y0('H.q=E'), 'Y0_SA_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=-1', RunSA_Y0('H.c=E'), 'Y0_SA_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_Y2')]
    procedure Y2_V_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunV_Y2(''), 'Y2_V_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunV_Y2('H.q=F'), 'Y2_V_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0', RunV_Y2('H.q=E'), 'Y2_V_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunV_Y2('H.c=E'), 'Y2_V_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunV_Y2('B.q=F'), 'Y2_V_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunV_Y2('B.c=E'), 'Y2_V_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_Y2')]
    procedure Y2_VT_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVT_Y2(''), 'Y2_VT_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=0', RunVT_Y2('H.q=F'), 'Y2_VT_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=0', RunVT_Y2('H.q=E'), 'Y2_VT_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunVT_Y2('H.c=E'), 'Y2_VT_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunVT_Y2('B.q=F'), 'Y2_VT_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVT_Y2('B.c=E'), 'Y2_VT_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_Y2')]
    procedure Y2_VF_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVF_Y2(''), 'Y2_VF_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunVF_Y2('H.q=F'), 'Y2_VF_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0', RunVF_Y2('H.q=E'), 'Y2_VF_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunVF_Y2('H.c=E'), 'Y2_VF_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunVF_Y2('B.q=F'), 'Y2_VF_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVF_Y2('B.c=E'), 'Y2_VF_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_Y2')]
    procedure Y2_S_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunS_Y2(''), 'Y2_S_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1', RunS_Y2('H.q=F'), 'Y2_S_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=-1', RunS_Y2('H.q=E'), 'Y2_S_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1', RunS_Y2('H.c=E'), 'Y2_S_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1', RunS_Y2('B.q=F'), 'Y2_S_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunS_Y2('B.c=E'), 'Y2_S_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_Y2')]
    procedure Y2_SA_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunSA_Y2(''), 'Y2_SA_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=-1', RunSA_Y2('H.q=F'), 'Y2_SA_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=-1', RunSA_Y2('H.q=E'), 'Y2_SA_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1', RunSA_Y2('H.c=E'), 'Y2_SA_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1', RunSA_Y2('B.q=F'), 'Y2_SA_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunSA_Y2('B.c=E'), 'Y2_SA_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_R0')]
    procedure R0_V_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunV_R0(''), 'R0_V_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunV_R0('H.q=F'), 'R0_V_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0', RunV_R0('H.q=E'), 'R0_V_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0', RunV_R0('H.c=E'), 'R0_V_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_R0')]
    procedure R0_VT_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunVT_R0(''), 'R0_VT_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=0', RunVT_R0('H.q=F'), 'R0_VT_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=0', RunVT_R0('H.q=E'), 'R0_VT_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=0', RunVT_R0('H.c=E'), 'R0_VT_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_R0')]
    procedure R0_VF_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunVF_R0(''), 'R0_VF_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunVF_R0('H.q=F'), 'R0_VF_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0', RunVF_R0('H.q=E'), 'R0_VF_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0', RunVF_R0('H.c=E'), 'R0_VF_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_R0')]
    procedure R0_S_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=-1', RunS_R0(''), 'R0_S_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1', RunS_R0('H.q=F'), 'R0_S_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=-1', RunS_R0('H.q=E'), 'R0_S_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=-1', RunS_R0('H.c=E'), 'R0_S_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_R0')]
    procedure R0_SA_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=-1', RunSA_R0(''), 'R0_SA_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=-1', RunSA_R0('H.q=F'), 'R0_SA_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=-1', RunSA_R0('H.q=E'), 'R0_SA_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=-1', RunSA_R0('H.c=E'), 'R0_SA_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_R2')]
    procedure R2_V_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunV_R2(''), 'R2_V_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunV_R2('H.q=F'), 'R2_V_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0', RunV_R2('H.q=E'), 'R2_V_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunV_R2('H.c=E'), 'R2_V_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunV_R2('B.q=F'), 'R2_V_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunV_R2('B.c=E'), 'R2_V_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_R2')]
    procedure R2_VT_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVT_R2(''), 'R2_VT_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=0', RunVT_R2('H.q=F'), 'R2_VT_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=0', RunVT_R2('H.q=E'), 'R2_VT_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunVT_R2('H.c=E'), 'R2_VT_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunVT_R2('B.q=F'), 'R2_VT_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVT_R2('B.c=E'), 'R2_VT_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_R2')]
    procedure R2_VF_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVF_R2(''), 'R2_VF_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunVF_R2('H.q=F'), 'R2_VF_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0', RunVF_R2('H.q=E'), 'R2_VF_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunVF_R2('H.c=E'), 'R2_VF_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunVF_R2('B.q=F'), 'R2_VF_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVF_R2('B.c=E'), 'R2_VF_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_R2')]
    procedure R2_S_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunS_R2(''), 'R2_S_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1', RunS_R2('H.q=F'), 'R2_S_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=-1', RunS_R2('H.q=E'), 'R2_S_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1', RunS_R2('H.c=E'), 'R2_S_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1', RunS_R2('B.q=F'), 'R2_S_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunS_R2('B.c=E'), 'R2_S_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl_R2')]
    procedure R2_SA_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunSA_R2(''), 'R2_SA_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=-1', RunSA_R2('H.q=F'), 'R2_SA_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=-1', RunSA_R2('H.q=E'), 'R2_SA_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1', RunSA_R2('H.c=E'), 'R2_SA_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1', RunSA_R2('B.q=F'), 'R2_SA_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunSA_R2('B.c=E'), 'R2_SA_Herr_Bc_E');
    end;

    local procedure RunV_M0(Plan: Text): Text
    var
        P: Page "LT MCN M0";
    begin
        Cfg.Start(Plan, '');
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVT_M0(Plan: Text): Text
    var
        P: Page "LT MCN M0";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVF_M0(Plan: Text): Text
    var
        P: Page "LT MCN M0";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(false);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunS_M0(Plan: Text): Text
    begin
        Cfg.Start(Plan, '');
        asserterror Page.RunModal(Page::"LT MCN M0");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunSA_M0(Plan: Text): Text
    var
        Act: Action;
    begin
        Cfg.Start(Plan, '');
        asserterror Act := Page.RunModal(Page::"LT MCN M0");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunV_M2(Plan: Text): Text
    var
        P: Page "LT MCN M2";
    begin
        Cfg.Start(Plan, '');
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVT_M2(Plan: Text): Text
    var
        P: Page "LT MCN M2";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVF_M2(Plan: Text): Text
    var
        P: Page "LT MCN M2";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(false);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunS_M2(Plan: Text): Text
    begin
        Cfg.Start(Plan, '');
        asserterror Page.RunModal(Page::"LT MCN M2");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunSA_M2(Plan: Text): Text
    var
        Act: Action;
    begin
        Cfg.Start(Plan, '');
        asserterror Act := Page.RunModal(Page::"LT MCN M2");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunV_X0(Plan: Text): Text
    var
        P: Page "LT MCN X0";
    begin
        Cfg.Start(Plan, '');
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVT_X0(Plan: Text): Text
    var
        P: Page "LT MCN X0";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVF_X0(Plan: Text): Text
    var
        P: Page "LT MCN X0";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(false);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunS_X0(Plan: Text): Text
    begin
        Cfg.Start(Plan, '');
        asserterror Page.RunModal(Page::"LT MCN X0");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunSA_X0(Plan: Text): Text
    var
        Act: Action;
    begin
        Cfg.Start(Plan, '');
        asserterror Act := Page.RunModal(Page::"LT MCN X0");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunV_X2(Plan: Text): Text
    var
        P: Page "LT MCN X2";
    begin
        Cfg.Start(Plan, '');
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVT_X2(Plan: Text): Text
    var
        P: Page "LT MCN X2";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVF_X2(Plan: Text): Text
    var
        P: Page "LT MCN X2";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(false);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunS_X2(Plan: Text): Text
    begin
        Cfg.Start(Plan, '');
        asserterror Page.RunModal(Page::"LT MCN X2");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunSA_X2(Plan: Text): Text
    var
        Act: Action;
    begin
        Cfg.Start(Plan, '');
        asserterror Act := Page.RunModal(Page::"LT MCN X2");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunV_Y0(Plan: Text): Text
    var
        P: Page "LT MCN Y0";
    begin
        Cfg.Start(Plan, '');
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVT_Y0(Plan: Text): Text
    var
        P: Page "LT MCN Y0";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVF_Y0(Plan: Text): Text
    var
        P: Page "LT MCN Y0";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(false);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunS_Y0(Plan: Text): Text
    begin
        Cfg.Start(Plan, '');
        asserterror Page.RunModal(Page::"LT MCN Y0");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunSA_Y0(Plan: Text): Text
    var
        Act: Action;
    begin
        Cfg.Start(Plan, '');
        asserterror Act := Page.RunModal(Page::"LT MCN Y0");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunV_Y2(Plan: Text): Text
    var
        P: Page "LT MCN Y2";
    begin
        Cfg.Start(Plan, '');
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVT_Y2(Plan: Text): Text
    var
        P: Page "LT MCN Y2";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVF_Y2(Plan: Text): Text
    var
        P: Page "LT MCN Y2";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(false);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunS_Y2(Plan: Text): Text
    begin
        Cfg.Start(Plan, '');
        asserterror Page.RunModal(Page::"LT MCN Y2");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunSA_Y2(Plan: Text): Text
    var
        Act: Action;
    begin
        Cfg.Start(Plan, '');
        asserterror Act := Page.RunModal(Page::"LT MCN Y2");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunV_R0(Plan: Text): Text
    var
        P: Page "LT MCN R0";
    begin
        Cfg.Start(Plan, '');
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVT_R0(Plan: Text): Text
    var
        P: Page "LT MCN R0";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVF_R0(Plan: Text): Text
    var
        P: Page "LT MCN R0";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(false);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunS_R0(Plan: Text): Text
    begin
        Cfg.Start(Plan, '');
        asserterror Page.RunModal(Page::"LT MCN R0");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunSA_R0(Plan: Text): Text
    var
        Act: Action;
    begin
        Cfg.Start(Plan, '');
        asserterror Act := Page.RunModal(Page::"LT MCN R0");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunV_R2(Plan: Text): Text
    var
        P: Page "LT MCN R2";
    begin
        Cfg.Start(Plan, '');
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVT_R2(Plan: Text): Text
    var
        P: Page "LT MCN R2";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVF_R2(Plan: Text): Text
    var
        P: Page "LT MCN R2";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(false);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunS_R2(Plan: Text): Text
    begin
        Cfg.Start(Plan, '');
        asserterror Page.RunModal(Page::"LT MCN R2");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunSA_R2(Plan: Text): Text
    var
        Act: Action;
    begin
        Cfg.Start(Plan, '');
        asserterror Act := Page.RunModal(Page::"LT MCN R2");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    [ModalPageHandler]
    procedure Hdl_M0(var TP: TestPage "LT MCN M0")
    begin
        Cfg.Note('hd');
        if Cfg.InActionMode() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_M2(var TP: TestPage "LT MCN M2")
    begin
        Cfg.Note('hd');
        if Cfg.InActionMode() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_X0(var TP: TestPage "LT MCN X0")
    begin
        Cfg.Note('hd');
        if Cfg.InActionMode() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_X2(var TP: TestPage "LT MCN X2")
    begin
        Cfg.Note('hd');
        if Cfg.InActionMode() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_Y0(var TP: TestPage "LT MCN Y0")
    begin
        Cfg.Note('hd');
        if Cfg.InActionMode() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_Y2(var TP: TestPage "LT MCN Y2")
    begin
        Cfg.Note('hd');
        if Cfg.InActionMode() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_R0(var TP: TestPage "LT MCN R0")
    begin
        Cfg.Note('hd');
        if Cfg.InActionMode() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_R2(var TP: TestPage "LT MCN R2")
    begin
        Cfg.Note('hd');
        if Cfg.InActionMode() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;
}
