// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: Assert; "LT MCG Row", "LT MCG Scope Cfg" and page "LT MCG Plain" of ModalCloseGlobalsPages.al
// Probe: al-runner issue 6924. Which state of a Page variable a RunModal that ends in an error resets. Measured on BC 28.5 (standalone); the pull request run covers 27.5 and 29.0.
// One row per observed value, named after the step it follows.

codeunit 70141 "LT MCG Scope Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "LT MCG Scope Cfg";
        Assert: Codeunit Assert;
        Draining: Boolean;

    [Test]
    [HandlerFunctions('H3')]
    procedure Plain_Globals()
    var
        P: Page "LT MCG Plain";
    begin
        Seed();
        P.SetG(5);
        Cfg.Globals('', '', '', true);
        P.RunModal();
        Assert.AreEqual('5', Format(P.GetG()), 'ok');
        Cfg.Globals('', '', '', false);
        asserterror P.RunModal();
        Assert.AreEqual('0 E=HERR', Format(P.GetG()) + ' E=' + GetLastErrorText(), 'handlererr');
        P.SetG(7);
        Cfg.Globals('', '', 'EO', false);
        asserterror P.RunModal();
        Assert.AreEqual('0 E=boomO open[]', Format(P.GetG()) + ' E=' + GetLastErrorText() + ' ' + Cfg.Trace(), 'openerr');
        P.SetG(8);
        asserterror Error('unrelated');
        Assert.AreEqual('8', Format(P.GetG()), 'unrelated');
        TakeQueuedHandler();
    end;

    [Test]
    [HandlerFunctions('H3')]
    procedure Plain_Settings()
    var
        P: Page "LT MCG Plain";
        R: Record "LT MCG Row";
    begin
        Seed();
        P.LookupMode(true);
        P.Editable(false);
        R.SetFilter("No.", '2|3');
        P.SetTableView(R);
        R.Get('3');
        P.SetRecord(R);
        Cfg.Globals('', '', '', false);
        asserterror P.RunModal();
        Assert.AreEqual('open[2|3]3', Cfg.Trace(), 'first');
        Cfg.Globals('', '', '', true);
        Assert.AreEqual('lookup=No editable=Yes', 'lookup=' + Format(P.LookupMode()) + ' editable=' + Format(P.Editable()), 'after');
        P.RunModal();
        Assert.AreEqual('open[]', Cfg.Trace(), 'again');
        P.GetRecord(R);
        Assert.AreEqual('1', R."No.", 'getrecord');
    end;

    [Test]
    [HandlerFunctions('H3')]
    procedure Plain_SettingsKept()
    var
        P: Page "LT MCG Plain";
        R: Record "LT MCG Row";
    begin
        Seed();
        P.LookupMode(true);
        P.Editable(false);
        R.SetFilter("No.", '2|3');
        P.SetTableView(R);
        R.Get('3');
        P.SetRecord(R);
        Cfg.Globals('', '', '', true);
        P.RunModal();
        Assert.AreEqual('open[2|3]3', Cfg.Trace(), 'kfirst');
        Cfg.Globals('', '', '', true);
        Assert.AreEqual('lookup=Yes editable=No', 'lookup=' + Format(P.LookupMode()) + ' editable=' + Format(P.Editable()), 'kafter');
        P.RunModal();
        Assert.AreEqual('open[2|3]3', Cfg.Trace(), 'kagain');
    end;

    [ModalPageHandler]
    procedure H3(var T: TestPage "LT MCG Plain")
    begin
        if Draining then
            exit;
        if Cfg.Ok() then
            T.OK().Invoke()
        else
            Error('HERR');
    end;

    local procedure Seed()
    var
        R: Record "LT MCG Row";
    begin
        R.DeleteAll();
        R."No." := '1';
        R.Insert();
        R."No." := '2';
        R.Insert();
        R."No." := '3';
        R.Insert();
        Commit();
    end;
    // An error in OnOpenPage leaves H3 queued, and the next modal page that an action opens takes it (bc-linux 162).
    // In a later codeunit that fails, so this codeunit takes it itself. Draining: that page is already gone.
    local procedure TakeQueuedHandler()
    var
        Host: TestPage "MX IN Host";
    begin
        Draining := true;
        Host.OpenView();
        Host.OpenDrain.Invoke();
        Draining := false;
    end;

}
