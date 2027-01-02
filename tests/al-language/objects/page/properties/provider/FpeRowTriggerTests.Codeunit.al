// Suite: Provider parts with row triggers
// Category: objects/page/properties/provider
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-provider-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); FpeFixtures.Codeunit.al, FpeRowTriggerFixtures.Codeunit.al
// Probe: al-runner issue 12919. A Provider part with row triggers whose host field's OnValidate calls CurrPage.Update on it.
// Result: observation.
// BC versions: 27.5+

codeunit 68281 "FPE Row Trigger Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "FPE RT Log";
        Setup: Codeunit "FPE RT Setup";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Both_0Rows_UpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Card";
        Shown: Boolean;
    begin
        Initialize(0);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_Card(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Card(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Both_0Rows_UpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_0Rows_UpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_0Rows_UpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_1Rows_UpdTrue()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Card";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdTrue_Card(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Card(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Both_1Rows_UpdTrue_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_1Rows_UpdTrue_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_1Rows_UpdTrue_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_1Rows_DeleteUpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Card";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_DeleteUpdFalse_Card(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Card(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Both_1Rows_DeleteUpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_1Rows_DeleteUpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_1Rows_DeleteUpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_1Rows_FilterUpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Card";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_FilterUpdFalse_Card(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Card(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Both_1Rows_FilterUpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_1Rows_FilterUpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_1Rows_FilterUpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_2Rows_UpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Card";
        Shown: Boolean;
    begin
        Initialize(2);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_Card(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Card(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Both_2Rows_UpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_2Rows_UpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_2Rows_UpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_2Rows_UpdTrue()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Card";
        Shown: Boolean;
    begin
        Initialize(2);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdTrue_Card(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Card(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Both_2Rows_UpdTrue_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_2Rows_UpdTrue_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_2Rows_UpdTrue_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_2Rows_HideUpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Card";
        Shown: Boolean;
    begin
        Initialize(2);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_Card(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Card(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Both_2Rows_HideUpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_2Rows_HideUpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_2Rows_HideUpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_2Rows_HideUpdTrue()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Card";
        Shown: Boolean;
    begin
        Initialize(2);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdTrue_Card(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Card(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Both_2Rows_HideUpdTrue_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_2Rows_HideUpdTrue_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_2Rows_HideUpdTrue_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_2Rows_DeleteUpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Card";
        Shown: Boolean;
    begin
        Initialize(2);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_DeleteUpdFalse_Card(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Card(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Both_2Rows_DeleteUpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_2Rows_DeleteUpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_2Rows_DeleteUpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_4Rows_UpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Card";
        Shown: Boolean;
    begin
        Initialize(4);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_Card(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Card(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Both_4Rows_UpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_4Rows_UpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_4Rows_UpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_4Rows_HideUpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Card";
        Shown: Boolean;
    begin
        Initialize(4);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_Card(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Card(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Both_4Rows_HideUpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_4Rows_HideUpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_4Rows_HideUpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_6Rows_UpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Card";
        Shown: Boolean;
    begin
        Initialize(6);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_Card(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Card(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Both_6Rows_UpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_6Rows_UpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_6Rows_UpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_6Rows_HideUpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Card";
        Shown: Boolean;
    begin
        Initialize(6);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_Card(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Card(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Both_6Rows_HideUpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_6Rows_HideUpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_6Rows_HideUpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_1Rows_UpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Document";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_Document(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Document(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Document(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Document(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Doc_1Rows_UpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_1Rows_UpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_1Rows_UpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_1Rows_HideUpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Document";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_Document(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Document(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Document(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Document(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Doc_1Rows_HideUpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_1Rows_HideUpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_1Rows_HideUpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_1Rows_HideUpdFalseShowUpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Document";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_Document(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_ShowUpdFalse_Document(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_Document(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Document(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Document(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Doc_1Rows_HideUpdFalseShowUpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_1Rows_HideUpdFalseShowUpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_1Rows_HideUpdFalseShowUpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_2Rows_UpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Document";
        Shown: Boolean;
    begin
        Initialize(2);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_Document(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Document(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Document(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Document(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Doc_2Rows_UpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_2Rows_UpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Doc_2Rows_UpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure RowOnly_1Rows_UpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Row Only Card";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_RowOnlyCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_RowOnlyCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_RowOnlyCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_RowOnlyCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure RowOnly_1Rows_UpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure RowOnly_1Rows_UpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure RowOnly_1Rows_UpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure RowOnly_1Rows_HideUpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Row Only Card";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_RowOnlyCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_RowOnlyCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_RowOnlyCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_RowOnlyCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure RowOnly_1Rows_HideUpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure RowOnly_1Rows_HideUpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure RowOnly_1Rows_HideUpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure RowOnly_1Rows_HideUpdFalseShowUpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Row Only Card";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_RowOnlyCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_ShowUpdFalse_RowOnlyCard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_RowOnlyCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_RowOnlyCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_RowOnlyCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure RowOnly_1Rows_HideUpdFalseShowUpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure RowOnly_1Rows_HideUpdFalseShowUpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure RowOnly_1Rows_HideUpdFalseShowUpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure RowOnly_2Rows_UpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Row Only Card";
        Shown: Boolean;
    begin
        Initialize(2);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_RowOnlyCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_RowOnlyCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_RowOnlyCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_RowOnlyCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure RowOnly_2Rows_UpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure RowOnly_2Rows_UpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure RowOnly_2Rows_UpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure CurrOnly_1Rows_UpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Curr Only Card";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_CurrOnlyCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_CurrOnlyCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_CurrOnlyCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_CurrOnlyCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure CurrOnly_1Rows_UpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure CurrOnly_1Rows_UpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure CurrOnly_1Rows_UpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure CurrOnly_1Rows_HideUpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Curr Only Card";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_CurrOnlyCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_CurrOnlyCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_CurrOnlyCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_CurrOnlyCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure CurrOnly_1Rows_HideUpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure CurrOnly_1Rows_HideUpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure CurrOnly_1Rows_HideUpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure CurrOnly_1Rows_HideUpdFalseShowUpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Curr Only Card";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_CurrOnlyCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_ShowUpdFalse_CurrOnlyCard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_CurrOnlyCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_CurrOnlyCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_CurrOnlyCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure CurrOnly_1Rows_HideUpdFalseShowUpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure CurrOnly_1Rows_HideUpdFalseShowUpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure CurrOnly_1Rows_HideUpdFalseShowUpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure CurrOnly_2Rows_UpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Curr Only Card";
        Shown: Boolean;
    begin
        Initialize(2);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_CurrOnlyCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_CurrOnlyCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_CurrOnlyCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_CurrOnlyCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure CurrOnly_2Rows_UpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure CurrOnly_2Rows_UpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure CurrOnly_2Rows_UpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure NoFind_1Rows_UpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Plain Card";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_PlainCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_PlainCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_PlainCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_PlainCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure NoFind_1Rows_UpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure NoFind_1Rows_UpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure NoFind_1Rows_UpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure NoFind_1Rows_DeleteUpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Plain Card";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_DeleteUpdFalse_PlainCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_PlainCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_PlainCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_PlainCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure NoFind_1Rows_DeleteUpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure NoFind_1Rows_DeleteUpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure NoFind_1Rows_DeleteUpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure NoFind_2Rows_UpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Plain Card";
        Shown: Boolean;
    begin
        Initialize(2);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_PlainCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_PlainCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_PlainCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_PlainCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure NoFind_2Rows_UpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure NoFind_2Rows_UpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure NoFind_2Rows_UpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Stored_1Rows_UpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Stored Card";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_StoredCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_StoredCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_StoredCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_StoredCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Stored_1Rows_UpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Stored_1Rows_UpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Stored_1Rows_UpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Stored_1Rows_DeleteUpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Stored Card";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        Page.DeleteUpdFalse.SetValue(true);
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_StoredCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_StoredCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_StoredCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Stored_1Rows_DeleteUpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Stored_1Rows_DeleteUpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Stored_1Rows_DeleteUpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Stored_2Rows_UpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Stored Card";
        Shown: Boolean;
    begin
        Initialize(2);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_StoredCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_StoredCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_StoredCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_StoredCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Stored_2Rows_UpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Stored_2Rows_UpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Stored_2Rows_UpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure NoFind_1Rows_FilterUpdFalse()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Plain Card";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_FilterUpdFalse_PlainCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_PlainCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_PlainCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_PlainCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure NoFind_1Rows_FilterUpdFalse_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure NoFind_1Rows_FilterUpdFalse_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure NoFind_1Rows_FilterUpdFalse_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_1Rows_HideUpdFalse_AssignsBlank()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Card";
        Shown: Boolean;
    begin
        Initialize(1);
        Setup.AssignOnBlank();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_Card(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Card(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Both_1Rows_HideUpdFalse_AssignsBlank_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_1Rows_HideUpdFalse_AssignsBlank_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_1Rows_HideUpdFalse_AssignsBlank_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_1Rows_HideUpdFalse_UpdatesBlank()
    // CLAIM: observation.
    var
        Page: TestPage "FPE RT Card";
        Shown: Boolean;
    begin
        Initialize(1);
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        Setup.UpdateOnBlank();
        if not TrySet_HideUpdFalse_Card(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_Card(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_Card(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Both_1Rows_HideUpdFalse_UpdatesBlank_More1()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_1Rows_HideUpdFalse_UpdatesBlank_More2()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    [Test]
    procedure Both_1Rows_HideUpdFalse_UpdatesBlank_More3()
    // CLAIM: observation.
    begin
        Observer.More();
    end;

    local procedure Initialize(Rows: Integer)
    var
        Host: Record "FPE Host";
        Row: Record "FPE Stored Row";
    begin
        Host.DeleteAll();
        Host."No." := 'H1';
        Host.Insert();
        Row.DeleteAll();
        Setup.Reset(Rows);
        Log.Take();
    end;

    [TryFunction]
    local procedure TryFirst_Card(var Page: TestPage "FPE RT Card"; var Shown: Boolean)
    begin
        Shown := Page.Lines.First();
    end;

    [TryFunction]
    local procedure TryFirst_CurrOnlyCard(var Page: TestPage "FPE RT Curr Only Card"; var Shown: Boolean)
    begin
        Shown := Page.Lines.First();
    end;

    [TryFunction]
    local procedure TryFirst_Document(var Page: TestPage "FPE RT Document"; var Shown: Boolean)
    begin
        Shown := Page.Lines.First();
    end;

    [TryFunction]
    local procedure TryFirst_PlainCard(var Page: TestPage "FPE RT Plain Card"; var Shown: Boolean)
    begin
        Shown := Page.Lines.First();
    end;

    [TryFunction]
    local procedure TryFirst_RowOnlyCard(var Page: TestPage "FPE RT Row Only Card"; var Shown: Boolean)
    begin
        Shown := Page.Lines.First();
    end;

    [TryFunction]
    local procedure TryFirst_StoredCard(var Page: TestPage "FPE RT Stored Card"; var Shown: Boolean)
    begin
        Shown := Page.Lines.First();
    end;

    [TryFunction]
    local procedure TrySet_DeleteUpdFalse_Card(var Page: TestPage "FPE RT Card")
    begin
        Page.DeleteUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_DeleteUpdFalse_PlainCard(var Page: TestPage "FPE RT Plain Card")
    begin
        Page.DeleteUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_DeleteUpdFalse_StoredCard(var Page: TestPage "FPE RT Stored Card")
    begin
        Page.DeleteUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_FilterUpdFalse_Card(var Page: TestPage "FPE RT Card")
    begin
        Page.FilterUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_FilterUpdFalse_PlainCard(var Page: TestPage "FPE RT Plain Card")
    begin
        Page.FilterUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_HideUpdFalse_Card(var Page: TestPage "FPE RT Card")
    begin
        Page.HideUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_HideUpdFalse_CurrOnlyCard(var Page: TestPage "FPE RT Curr Only Card")
    begin
        Page.HideUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_HideUpdFalse_Document(var Page: TestPage "FPE RT Document")
    begin
        Page.HideUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_HideUpdFalse_RowOnlyCard(var Page: TestPage "FPE RT Row Only Card")
    begin
        Page.HideUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_HideUpdTrue_Card(var Page: TestPage "FPE RT Card")
    begin
        Page.HideUpdTrue.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_ShowUpdFalse_CurrOnlyCard(var Page: TestPage "FPE RT Curr Only Card")
    begin
        Page.ShowUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_ShowUpdFalse_Document(var Page: TestPage "FPE RT Document")
    begin
        Page.ShowUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_ShowUpdFalse_RowOnlyCard(var Page: TestPage "FPE RT Row Only Card")
    begin
        Page.ShowUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_UpdFalse_Card(var Page: TestPage "FPE RT Card")
    begin
        Page.UpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_UpdFalse_CurrOnlyCard(var Page: TestPage "FPE RT Curr Only Card")
    begin
        Page.UpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_UpdFalse_Document(var Page: TestPage "FPE RT Document")
    begin
        Page.UpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_UpdFalse_PlainCard(var Page: TestPage "FPE RT Plain Card")
    begin
        Page.UpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_UpdFalse_RowOnlyCard(var Page: TestPage "FPE RT Row Only Card")
    begin
        Page.UpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_UpdFalse_StoredCard(var Page: TestPage "FPE RT Stored Card")
    begin
        Page.UpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_UpdTrue_Card(var Page: TestPage "FPE RT Card")
    begin
        Page.UpdTrue.SetValue(true);
    end;

    [TryFunction]
    local procedure TryVisible_Card(var Page: TestPage "FPE RT Card"; var Shown: Boolean)
    begin
        Shown := Page.Details.Shown.Visible();
    end;

    [TryFunction]
    local procedure TryVisible_CurrOnlyCard(var Page: TestPage "FPE RT Curr Only Card"; var Shown: Boolean)
    begin
        Shown := Page.Details.Shown.Visible();
    end;

    [TryFunction]
    local procedure TryVisible_Document(var Page: TestPage "FPE RT Document"; var Shown: Boolean)
    begin
        Shown := Page.Details.Shown.Visible();
    end;

    [TryFunction]
    local procedure TryVisible_PlainCard(var Page: TestPage "FPE RT Plain Card"; var Shown: Boolean)
    begin
        Shown := Page.Details.Shown.Visible();
    end;

    [TryFunction]
    local procedure TryVisible_RowOnlyCard(var Page: TestPage "FPE RT Row Only Card"; var Shown: Boolean)
    begin
        Shown := Page.Details.Shown.Visible();
    end;

    [TryFunction]
    local procedure TryVisible_StoredCard(var Page: TestPage "FPE RT Stored Card"; var Shown: Boolean)
    begin
        Shown := Page.Details.Shown.Visible();
    end;
}
