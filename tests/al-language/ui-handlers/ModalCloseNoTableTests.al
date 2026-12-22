// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: Assert; objects of ModalCloseNoTablePages.al
// Probe: al-runner issue 6924. Close code of a modal page without a SourceTable after a handler error, over run forms (Page variable, lookup mode on / off, static Page.RunModal). Measured on BC 28.5 (standalone); the pull request run covers 27.5 and 29.0.
// Each row is: err=<code>:<text>|t=<trace>|rows=<rows left>|g=<global of the Page variable afterwards, -1 without a variable>.

codeunit 70143 "LT MCN T M0"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "LT MCN Cfg";

    [Test]
    [HandlerFunctions('Hdl')]
    procedure M0_V_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunV(''), 'M0_V_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunV('H.q=F'), 'M0_V_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0', RunV('H.q=E'), 'M0_V_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0', RunV('H.c=E'), 'M0_V_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure M0_VT_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunVT(''), 'M0_VT_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=0', RunVT('H.q=F'), 'M0_VT_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=0', RunVT('H.q=E'), 'M0_VT_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=0', RunVT('H.c=E'), 'M0_VT_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure M0_VF_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunVF(''), 'M0_VF_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunVF('H.q=F'), 'M0_VF_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0', RunVF('H.q=E'), 'M0_VF_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0', RunVF('H.c=E'), 'M0_VF_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure M0_S_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=-1', RunS(''), 'M0_S_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1', RunS('H.q=F'), 'M0_S_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=-1', RunS('H.q=E'), 'M0_S_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=-1', RunS('H.c=E'), 'M0_S_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure M0_SA_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=-1', RunSA(''), 'M0_SA_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=-1', RunSA('H.q=F'), 'M0_SA_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=-1', RunSA('H.q=E'), 'M0_SA_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=-1', RunSA('H.c=E'), 'M0_SA_Herr_Hc_E');
    end;

    local procedure RunV(Plan: Text): Text
    var
        P: Page "LT MCN M0";
    begin
        Cfg.Start(Plan, '');
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVT(Plan: Text): Text
    var
        P: Page "LT MCN M0";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVF(Plan: Text): Text
    var
        P: Page "LT MCN M0";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(false);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunS(Plan: Text): Text
    begin
        Cfg.Start(Plan, '');
        asserterror Page.RunModal(Page::"LT MCN M0");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunSA(Plan: Text): Text
    var
        Act: Action;
    begin
        Cfg.Start(Plan, '');
        asserterror Act := Page.RunModal(Page::"LT MCN M0");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    [ModalPageHandler]
    procedure Hdl(var TP: TestPage "LT MCN M0")
    begin
        Cfg.Note('hd');
        if Cfg.InActionMode() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;
}

codeunit 70144 "LT MCN T M2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "LT MCN Cfg";

    [Test]
    [HandlerFunctions('Hdl')]
    procedure M2_V_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunV(''), 'M2_V_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunV('H.q=F'), 'M2_V_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0', RunV('H.q=E'), 'M2_V_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunV('H.c=E'), 'M2_V_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunV('B.q=F'), 'M2_V_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunV('B.c=E'), 'M2_V_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure M2_VT_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVT(''), 'M2_VT_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=0', RunVT('H.q=F'), 'M2_VT_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=0', RunVT('H.q=E'), 'M2_VT_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunVT('H.c=E'), 'M2_VT_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunVT('B.q=F'), 'M2_VT_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVT('B.c=E'), 'M2_VT_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure M2_VF_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVF(''), 'M2_VF_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunVF('H.q=F'), 'M2_VF_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0', RunVF('H.q=E'), 'M2_VF_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunVF('H.c=E'), 'M2_VF_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunVF('B.q=F'), 'M2_VF_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVF('B.c=E'), 'M2_VF_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure M2_S_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunS(''), 'M2_S_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1', RunS('H.q=F'), 'M2_S_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=-1', RunS('H.q=E'), 'M2_S_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1', RunS('H.c=E'), 'M2_S_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1', RunS('B.q=F'), 'M2_S_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunS('B.c=E'), 'M2_S_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure M2_SA_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunSA(''), 'M2_SA_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=-1', RunSA('H.q=F'), 'M2_SA_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=-1', RunSA('H.q=E'), 'M2_SA_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1', RunSA('H.c=E'), 'M2_SA_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1', RunSA('B.q=F'), 'M2_SA_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunSA('B.c=E'), 'M2_SA_Herr_Bc_E');
    end;

    local procedure RunV(Plan: Text): Text
    var
        P: Page "LT MCN M2";
    begin
        Cfg.Start(Plan, '');
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVT(Plan: Text): Text
    var
        P: Page "LT MCN M2";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVF(Plan: Text): Text
    var
        P: Page "LT MCN M2";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(false);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunS(Plan: Text): Text
    begin
        Cfg.Start(Plan, '');
        asserterror Page.RunModal(Page::"LT MCN M2");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunSA(Plan: Text): Text
    var
        Act: Action;
    begin
        Cfg.Start(Plan, '');
        asserterror Act := Page.RunModal(Page::"LT MCN M2");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    [ModalPageHandler]
    procedure Hdl(var TP: TestPage "LT MCN M2")
    begin
        Cfg.Note('hd');
        if Cfg.InActionMode() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;
}

codeunit 70145 "LT MCN T X0"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "LT MCN Cfg";

    [Test]
    [HandlerFunctions('Hdl')]
    procedure X0_V_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunV(''), 'X0_V_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunV('H.q=F'), 'X0_V_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0', RunV('H.q=E'), 'X0_V_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0', RunV('H.c=E'), 'X0_V_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure X0_VT_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunVT(''), 'X0_VT_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=0', RunVT('H.q=F'), 'X0_VT_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=0', RunVT('H.q=E'), 'X0_VT_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=0', RunVT('H.c=E'), 'X0_VT_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure X0_VF_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunVF(''), 'X0_VF_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunVF('H.q=F'), 'X0_VF_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0', RunVF('H.q=E'), 'X0_VF_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0', RunVF('H.c=E'), 'X0_VF_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure X0_S_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=-1', RunS(''), 'X0_S_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1', RunS('H.q=F'), 'X0_S_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=-1', RunS('H.q=E'), 'X0_S_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=-1', RunS('H.c=E'), 'X0_S_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure X0_SA_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=-1', RunSA(''), 'X0_SA_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=-1', RunSA('H.q=F'), 'X0_SA_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=-1', RunSA('H.q=E'), 'X0_SA_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=-1', RunSA('H.c=E'), 'X0_SA_Herr_Hc_E');
    end;

    local procedure RunV(Plan: Text): Text
    var
        P: Page "LT MCN X0";
    begin
        Cfg.Start(Plan, '');
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVT(Plan: Text): Text
    var
        P: Page "LT MCN X0";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVF(Plan: Text): Text
    var
        P: Page "LT MCN X0";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(false);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunS(Plan: Text): Text
    begin
        Cfg.Start(Plan, '');
        asserterror Page.RunModal(Page::"LT MCN X0");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunSA(Plan: Text): Text
    var
        Act: Action;
    begin
        Cfg.Start(Plan, '');
        asserterror Act := Page.RunModal(Page::"LT MCN X0");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    [ModalPageHandler]
    procedure Hdl(var TP: TestPage "LT MCN X0")
    begin
        Cfg.Note('hd');
        if Cfg.InActionMode() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;
}

codeunit 70146 "LT MCN T X2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "LT MCN Cfg";

    [Test]
    [HandlerFunctions('Hdl')]
    procedure X2_V_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunV(''), 'X2_V_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunV('H.q=F'), 'X2_V_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0', RunV('H.q=E'), 'X2_V_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunV('H.c=E'), 'X2_V_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunV('B.q=F'), 'X2_V_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunV('B.c=E'), 'X2_V_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure X2_VT_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVT(''), 'X2_VT_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=0', RunVT('H.q=F'), 'X2_VT_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=0', RunVT('H.q=E'), 'X2_VT_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunVT('H.c=E'), 'X2_VT_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunVT('B.q=F'), 'X2_VT_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVT('B.c=E'), 'X2_VT_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure X2_VF_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVF(''), 'X2_VF_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunVF('H.q=F'), 'X2_VF_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0', RunVF('H.q=E'), 'X2_VF_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunVF('H.c=E'), 'X2_VF_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunVF('B.q=F'), 'X2_VF_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVF('B.c=E'), 'X2_VF_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure X2_S_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunS(''), 'X2_S_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1', RunS('H.q=F'), 'X2_S_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=-1', RunS('H.q=E'), 'X2_S_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1', RunS('H.c=E'), 'X2_S_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1', RunS('B.q=F'), 'X2_S_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunS('B.c=E'), 'X2_S_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure X2_SA_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunSA(''), 'X2_SA_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=-1', RunSA('H.q=F'), 'X2_SA_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=-1', RunSA('H.q=E'), 'X2_SA_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1', RunSA('H.c=E'), 'X2_SA_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1', RunSA('B.q=F'), 'X2_SA_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunSA('B.c=E'), 'X2_SA_Herr_Bc_E');
    end;

    local procedure RunV(Plan: Text): Text
    var
        P: Page "LT MCN X2";
    begin
        Cfg.Start(Plan, '');
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVT(Plan: Text): Text
    var
        P: Page "LT MCN X2";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVF(Plan: Text): Text
    var
        P: Page "LT MCN X2";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(false);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunS(Plan: Text): Text
    begin
        Cfg.Start(Plan, '');
        asserterror Page.RunModal(Page::"LT MCN X2");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunSA(Plan: Text): Text
    var
        Act: Action;
    begin
        Cfg.Start(Plan, '');
        asserterror Act := Page.RunModal(Page::"LT MCN X2");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    [ModalPageHandler]
    procedure Hdl(var TP: TestPage "LT MCN X2")
    begin
        Cfg.Note('hd');
        if Cfg.InActionMode() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;
}

codeunit 70147 "LT MCN T Y0"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "LT MCN Cfg";

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Y0_V_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunV(''), 'Y0_V_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunV('H.q=F'), 'Y0_V_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0', RunV('H.q=E'), 'Y0_V_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0', RunV('H.c=E'), 'Y0_V_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Y0_VT_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunVT(''), 'Y0_VT_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=0', RunVT('H.q=F'), 'Y0_VT_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=0', RunVT('H.q=E'), 'Y0_VT_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=0', RunVT('H.c=E'), 'Y0_VT_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Y0_VF_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunVF(''), 'Y0_VF_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunVF('H.q=F'), 'Y0_VF_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0', RunVF('H.q=E'), 'Y0_VF_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0', RunVF('H.c=E'), 'Y0_VF_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Y0_S_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=-1', RunS(''), 'Y0_S_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1', RunS('H.q=F'), 'Y0_S_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=-1', RunS('H.q=E'), 'Y0_S_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=-1', RunS('H.c=E'), 'Y0_S_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Y0_SA_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=-1', RunSA(''), 'Y0_SA_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=-1', RunSA('H.q=F'), 'Y0_SA_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=-1', RunSA('H.q=E'), 'Y0_SA_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=-1', RunSA('H.c=E'), 'Y0_SA_Herr_Hc_E');
    end;

    local procedure RunV(Plan: Text): Text
    var
        P: Page "LT MCN Y0";
    begin
        Cfg.Start(Plan, '');
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVT(Plan: Text): Text
    var
        P: Page "LT MCN Y0";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVF(Plan: Text): Text
    var
        P: Page "LT MCN Y0";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(false);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunS(Plan: Text): Text
    begin
        Cfg.Start(Plan, '');
        asserterror Page.RunModal(Page::"LT MCN Y0");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunSA(Plan: Text): Text
    var
        Act: Action;
    begin
        Cfg.Start(Plan, '');
        asserterror Act := Page.RunModal(Page::"LT MCN Y0");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    [ModalPageHandler]
    procedure Hdl(var TP: TestPage "LT MCN Y0")
    begin
        Cfg.Note('hd');
        if Cfg.InActionMode() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;
}

codeunit 70148 "LT MCN T Y2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "LT MCN Cfg";

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Y2_V_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunV(''), 'Y2_V_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunV('H.q=F'), 'Y2_V_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0', RunV('H.q=E'), 'Y2_V_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunV('H.c=E'), 'Y2_V_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunV('B.q=F'), 'Y2_V_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunV('B.c=E'), 'Y2_V_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Y2_VT_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVT(''), 'Y2_VT_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=0', RunVT('H.q=F'), 'Y2_VT_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=0', RunVT('H.q=E'), 'Y2_VT_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunVT('H.c=E'), 'Y2_VT_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunVT('B.q=F'), 'Y2_VT_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVT('B.c=E'), 'Y2_VT_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Y2_VF_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVF(''), 'Y2_VF_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunVF('H.q=F'), 'Y2_VF_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0', RunVF('H.q=E'), 'Y2_VF_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunVF('H.c=E'), 'Y2_VF_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunVF('B.q=F'), 'Y2_VF_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVF('B.c=E'), 'Y2_VF_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Y2_S_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunS(''), 'Y2_S_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1', RunS('H.q=F'), 'Y2_S_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=-1', RunS('H.q=E'), 'Y2_S_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1', RunS('H.c=E'), 'Y2_S_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1', RunS('B.q=F'), 'Y2_S_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunS('B.c=E'), 'Y2_S_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure Y2_SA_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunSA(''), 'Y2_SA_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=-1', RunSA('H.q=F'), 'Y2_SA_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=-1', RunSA('H.q=E'), 'Y2_SA_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1', RunSA('H.c=E'), 'Y2_SA_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1', RunSA('B.q=F'), 'Y2_SA_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunSA('B.c=E'), 'Y2_SA_Herr_Bc_E');
    end;

    local procedure RunV(Plan: Text): Text
    var
        P: Page "LT MCN Y2";
    begin
        Cfg.Start(Plan, '');
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVT(Plan: Text): Text
    var
        P: Page "LT MCN Y2";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVF(Plan: Text): Text
    var
        P: Page "LT MCN Y2";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(false);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunS(Plan: Text): Text
    begin
        Cfg.Start(Plan, '');
        asserterror Page.RunModal(Page::"LT MCN Y2");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunSA(Plan: Text): Text
    var
        Act: Action;
    begin
        Cfg.Start(Plan, '');
        asserterror Act := Page.RunModal(Page::"LT MCN Y2");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    [ModalPageHandler]
    procedure Hdl(var TP: TestPage "LT MCN Y2")
    begin
        Cfg.Note('hd');
        if Cfg.InActionMode() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;
}

codeunit 70149 "LT MCN T R0"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "LT MCN Cfg";

    [Test]
    [HandlerFunctions('Hdl')]
    procedure R0_V_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunV(''), 'R0_V_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunV('H.q=F'), 'R0_V_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0', RunV('H.q=E'), 'R0_V_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0', RunV('H.c=E'), 'R0_V_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure R0_VT_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunVT(''), 'R0_VT_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=0', RunVT('H.q=F'), 'R0_VT_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=0', RunVT('H.q=E'), 'R0_VT_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=0', RunVT('H.c=E'), 'R0_VT_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure R0_VF_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=0', RunVF(''), 'R0_VF_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunVF('H.q=F'), 'R0_VF_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0', RunVF('H.q=E'), 'R0_VF_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0', RunVF('H.c=E'), 'R0_VF_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure R0_S_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=-1', RunS(''), 'R0_S_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1', RunS('H.q=F'), 'R0_S_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=-1', RunS('H.q=E'), 'R0_S_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=-1', RunS('H.c=E'), 'R0_S_Herr_Hc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure R0_SA_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c H.cx H.ce H.cf|rows=|g=-1', RunSA(''), 'R0_SA_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=-1', RunSA('H.q=F'), 'R0_SA_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=-1', RunSA('H.q=E'), 'R0_SA_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=-1', RunSA('H.c=E'), 'R0_SA_Herr_Hc_E');
    end;

    local procedure RunV(Plan: Text): Text
    var
        P: Page "LT MCN R0";
    begin
        Cfg.Start(Plan, '');
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVT(Plan: Text): Text
    var
        P: Page "LT MCN R0";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVF(Plan: Text): Text
    var
        P: Page "LT MCN R0";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(false);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunS(Plan: Text): Text
    begin
        Cfg.Start(Plan, '');
        asserterror Page.RunModal(Page::"LT MCN R0");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunSA(Plan: Text): Text
    var
        Act: Action;
    begin
        Cfg.Start(Plan, '');
        asserterror Act := Page.RunModal(Page::"LT MCN R0");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    [ModalPageHandler]
    procedure Hdl(var TP: TestPage "LT MCN R0")
    begin
        Cfg.Note('hd');
        if Cfg.InActionMode() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;
}

codeunit 70150 "LT MCN T R2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "LT MCN Cfg";

    [Test]
    [HandlerFunctions('Hdl')]
    procedure R2_V_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunV(''), 'R2_V_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunV('H.q=F'), 'R2_V_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0', RunV('H.q=E'), 'R2_V_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunV('H.c=E'), 'R2_V_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunV('B.q=F'), 'R2_V_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunV('B.c=E'), 'R2_V_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure R2_VT_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVT(''), 'R2_VT_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=0', RunVT('H.q=F'), 'R2_VT_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=0', RunVT('H.q=E'), 'R2_VT_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunVT('H.c=E'), 'R2_VT_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunVT('B.q=F'), 'R2_VT_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVT('B.c=E'), 'R2_VT_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure R2_VF_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVF(''), 'R2_VF_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0', RunVF('H.q=F'), 'R2_VF_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0', RunVF('H.q=E'), 'R2_VF_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0', RunVF('H.c=E'), 'R2_VF_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=0', RunVF('B.q=F'), 'R2_VF_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0', RunVF('B.c=E'), 'R2_VF_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure R2_S_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunS(''), 'R2_S_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1', RunS('H.q=F'), 'R2_S_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=-1', RunS('H.q=E'), 'R2_S_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1', RunS('H.c=E'), 'R2_S_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1', RunS('B.q=F'), 'R2_S_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunS('B.c=E'), 'R2_S_Herr_Bc_E');
    end;

    [Test]
    [HandlerFunctions('Hdl')]
    procedure R2_SA_HandlerError()
    begin
        Assert.AreEqual('err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunSA(''), 'R2_SA_Herr_Allow');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1)|rows=|g=-1', RunSA('H.q=F'), 'R2_SA_Herr_Hq_F');
        Assert.AreEqual('err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=-1', RunSA('H.q=E'), 'R2_SA_Herr_Hq_E');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1', RunSA('H.c=E'), 'R2_SA_Herr_Hc_E');
        Assert.AreEqual('err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1', RunSA('B.q=F'), 'R2_SA_Herr_Bq_F');
        Assert.AreEqual('err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=-1', RunSA('B.c=E'), 'R2_SA_Herr_Bc_E');
    end;

    local procedure RunV(Plan: Text): Text
    var
        P: Page "LT MCN R2";
    begin
        Cfg.Start(Plan, '');
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVT(Plan: Text): Text
    var
        P: Page "LT MCN R2";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(true);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunVF(Plan: Text): Text
    var
        P: Page "LT MCN R2";
    begin
        Cfg.Start(Plan, '');
        P.LookupMode(false);
        asserterror P.RunModal();
        Cfg.Caught();
        exit(Cfg.Result(P.GetG()));
    end;

    local procedure RunS(Plan: Text): Text
    begin
        Cfg.Start(Plan, '');
        asserterror Page.RunModal(Page::"LT MCN R2");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    local procedure RunSA(Plan: Text): Text
    var
        Act: Action;
    begin
        Cfg.Start(Plan, '');
        asserterror Act := Page.RunModal(Page::"LT MCN R2");
        Cfg.Caught();
        exit(Cfg.Result(-1));
    end;

    [ModalPageHandler]
    procedure Hdl(var TP: TestPage "LT MCN R2")
    begin
        Cfg.Note('hd');
        if Cfg.InActionMode() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;
}
