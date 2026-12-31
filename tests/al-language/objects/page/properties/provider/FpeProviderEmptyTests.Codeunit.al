// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-provider-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); FpeFixtures.Codeunit.al (FPE *)
// Probe: al-runner issue 12635. A host field's OnValidate takes the rows away from a FactBox's Provider part and calls that
//   part's CurrPage.Update. What the linked FactBox runs and shows. Observe round: the values are not asserted yet.

codeunit 68171 "FPE Provider Empty Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "FPE Log";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure HideUpdFalse_ReadBox()
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure HideUpdFalse_ReadLines()
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure UpdFalse_ReadBox()
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure HideOnly_ReadBox()
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideOnly_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure HideOnly_ReadLines()
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideOnly_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure HideUpdTrue_ReadBox()
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdTrue_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure HideThenShow_ReadBox()
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_ShowUpdFalse_FPECard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Document_HideUpdFalse()
    var
        Page: TestPage "FPE Document";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPEDocument(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TryVisible_FPEDocument(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryFirst_FPEDocument(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPEDocument(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure RowTriggers_HideUpdFalse()
    var
        Page: TestPage "FPE Row Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPERowCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TryVisible_FPERowCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryFirst_FPERowCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPERowCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Plain_FilterUpdFalse()
    var
        Page: TestPage "FPE Plain Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_FilterUpdFalse_FPEPlainCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryFirst_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Plain_DeleteUpdFalse()
    var
        Page: TestPage "FPE Plain Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_DeleteUpdFalse_FPEPlainCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryFirst_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Stored_FilterUpdFalse()
    var
        Page: TestPage "FPE Stored Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_FilterUpdFalse_FPEStoredCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TryVisible_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryFirst_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Stored_DeleteUpdFalse()
    var
        Page: TestPage "FPE Stored Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        Page.DeleteUpdFalse.SetValue(true);
        Observer.Observe('set0', Log.Take());
        if not TryVisible_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryFirst_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure StoredBox_HideUpdFalse()
    var
        Page: TestPage "FPE Stored Box Card";
        Shown: Boolean;
    begin
        Initialize();
        SeedBoxRows();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPEStoredBoxCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TryVisible_FPEStoredBoxCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryFirst_FPEStoredBoxCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPEStoredBoxCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure StoredBoxNoBlank_HideUpdFalse()
    var
        Page: TestPage "FPE Stored Box Card";
        Shown: Boolean;
    begin
        Initialize();
        SeedShownBoxRow();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPEStoredBoxCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TryVisible_FPEStoredBoxCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryFirst_FPEStoredBoxCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryVisible_FPEStoredBoxCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    local procedure Initialize()
    var
        Host: Record "FPE Host";
        Row: Record "FPE Stored Row";
    begin
        Host.DeleteAll();
        Host."No." := 'H1';
        Host.Insert();
        Row.DeleteAll();
        Log.Take();
    end;

    // The box table holds only the row the list part shows, none under the blank link value.
    local procedure SeedShownBoxRow()
    var
        Row: Record "FPE Stored Row";
    begin
        Row."Line No." := 10000;
        Row.Insert();
    end;

    // A row under the blank link value beside the row the list part shows.
    local procedure SeedBoxRows()
    var
        Row: Record "FPE Stored Row";
    begin
        Row."Line No." := 0;
        Row.Insert();
        Row."Line No." := 10000;
        Row.Insert();
    end;

    [TryFunction]
    local procedure TrySet_HideUpdFalse_FPECard(var Page: TestPage "FPE Card")
    begin
        Page.HideUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TryFirst_FPECard(var Page: TestPage "FPE Card"; var Shown: Boolean)
    begin
        Shown := Page.Lines.First();
    end;

    [TryFunction]
    local procedure TryVisible_FPECard(var Page: TestPage "FPE Card"; var Shown: Boolean)
    begin
        Shown := Page.Details.Shown.Visible();
    end;

    [TryFunction]
    local procedure TrySet_UpdFalse_FPECard(var Page: TestPage "FPE Card")
    begin
        Page.UpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_HideOnly_FPECard(var Page: TestPage "FPE Card")
    begin
        Page.HideOnly.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_HideUpdTrue_FPECard(var Page: TestPage "FPE Card")
    begin
        Page.HideUpdTrue.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_ShowUpdFalse_FPECard(var Page: TestPage "FPE Card")
    begin
        Page.ShowUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_HideUpdFalse_FPEDocument(var Page: TestPage "FPE Document")
    begin
        Page.HideUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TryFirst_FPEDocument(var Page: TestPage "FPE Document"; var Shown: Boolean)
    begin
        Shown := Page.Lines.First();
    end;

    [TryFunction]
    local procedure TryVisible_FPEDocument(var Page: TestPage "FPE Document"; var Shown: Boolean)
    begin
        Shown := Page.Details.Shown.Visible();
    end;

    [TryFunction]
    local procedure TrySet_HideUpdFalse_FPERowCard(var Page: TestPage "FPE Row Card")
    begin
        Page.HideUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TryFirst_FPERowCard(var Page: TestPage "FPE Row Card"; var Shown: Boolean)
    begin
        Shown := Page.Lines.First();
    end;

    [TryFunction]
    local procedure TryVisible_FPERowCard(var Page: TestPage "FPE Row Card"; var Shown: Boolean)
    begin
        Shown := Page.Details.Shown.Visible();
    end;

    [TryFunction]
    local procedure TrySet_FilterUpdFalse_FPEPlainCard(var Page: TestPage "FPE Plain Card")
    begin
        Page.FilterUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TryFirst_FPEPlainCard(var Page: TestPage "FPE Plain Card"; var Shown: Boolean)
    begin
        Shown := Page.Lines.First();
    end;

    [TryFunction]
    local procedure TryVisible_FPEPlainCard(var Page: TestPage "FPE Plain Card"; var Shown: Boolean)
    begin
        Shown := Page.Details.Shown.Visible();
    end;

    [TryFunction]
    local procedure TrySet_DeleteUpdFalse_FPEPlainCard(var Page: TestPage "FPE Plain Card")
    begin
        Page.DeleteUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_FilterUpdFalse_FPEStoredCard(var Page: TestPage "FPE Stored Card")
    begin
        Page.FilterUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TryFirst_FPEStoredCard(var Page: TestPage "FPE Stored Card"; var Shown: Boolean)
    begin
        Shown := Page.Lines.First();
    end;

    [TryFunction]
    local procedure TryVisible_FPEStoredCard(var Page: TestPage "FPE Stored Card"; var Shown: Boolean)
    begin
        Shown := Page.Details.Shown.Visible();
    end;

    [TryFunction]
    local procedure TrySet_HideUpdFalse_FPEStoredBoxCard(var Page: TestPage "FPE Stored Box Card")
    begin
        Page.HideUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TryFirst_FPEStoredBoxCard(var Page: TestPage "FPE Stored Box Card"; var Shown: Boolean)
    begin
        Shown := Page.Lines.First();
    end;

    [TryFunction]
    local procedure TryVisible_FPEStoredBoxCard(var Page: TestPage "FPE Stored Box Card"; var Shown: Boolean)
    begin
        Shown := Page.Details.Shown.Visible();
    end;
}
