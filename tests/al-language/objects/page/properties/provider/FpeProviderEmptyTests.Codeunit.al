// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-provider-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); FpeFixtures.Codeunit.al (FPE *)
// Probe: al-runner issue 12635. A host field's OnValidate takes the rows away from a FactBox's Provider part and calls that
//   part's CurrPage.Update. What the linked FactBox runs and shows.
// Result (BC 27.5, 28.5 and 29.0, identical): an Update of the part that then finds no row makes the part read again (OnFindRecord `=>`, then
//   `=><`) and the FactBox run only OnAfterGetCurrRecord on a blank record with no link filter, so its group is hidden. Taking a part's rows away without an Update reads nothing and the FactBox stays. A part with no row at the open that gets one inserted (shown by its OnFindRecord where it has one) makes the FactBox read it. A part left without a row that gets rows back without an Update: showing them (part with OnFindRecord) or removing the filter (part without) reads nothing and First() answers No until a following Update(false) shows the rows; inserting one or two rows (part without OnFindRecord) makes the FactBox read it and First() answers Yes. Of two rows inserted in key order with Rec on the second into an emptied part without OnFindRecord, without an Update, the part stands on the first. A row inserted into a part empty at the open whose OnFindRecord answers no is asked OnFindRecord(=), nothing follows and First() answers No. A part with OnFindRecord and both row triggers that keeps or gets back its one row on Update(false) runs OnAfterGetRecord and OnAfterGetCurrRecord; with its row back without an Update nothing runs and First() answers No; on Update(true) finding no row it runs as on Update(false). A second Update(false) on a part with OnFindRecord that an Update(false) left without a row asks OnFindRecord(=><); with both row triggers it also runs OnAfterGetCurrRecord twice again, without them nothing else.
// After Update(false) (and Update(true) for one row), a part that still has rows reads again from the row it stands on, and the FactBox runs nothing.
// Where the host fills the part before its first read, the reads at the open are not asserted; al-runner issue 12634 measures them.
// Not measured: a part with five rows or more; a part that stands on a row other than the first of two or four; a part with row triggers that keeps two rows or more, has only one of the two row triggers, or has no OnFindRecord; a part with row triggers that keeps or gets back its row on Update(true), on a Document host or over a stored table; a row inserted without an Update into an emptied part with OnFindRecord; a part without OnFindRecord getting rows back directly by the Update of the trigger that brings them back; rows returning after Update(true) on a Document host, on a stored part or on a part without OnFindRecord; a part that keeps more than one row after Update(true), on a Document host, over a stored table or without OnFindRecord; a stored part with OnFindRecord; an Update from a page action or a trigger other than a host page-variable field's OnValidate; other host page types than Card
//   and Document; a host opened with OpenView or run by a handler; a Provider part that allows insert.
// BC versions: 27.5+

codeunit 68171 "FPE Provider Empty Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "FPE Log";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure UpdateFalse_ProviderLosesItsRows_FactBoxGroupIsHidden()
    // CLAIM: after Update(false) of a Provider part that finds no row, the FactBox runs only OnAfterGetCurrRecord on a blank record without a link filter, and its group is hidden.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ProviderLosesItsRows_FirstAnswersNoAndRunsNothing()
    // CLAIM: after that Update(false), First() on the Provider part answers No and runs no trigger.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;B.curr:0[];');
        Observer.Expect('first', 'false ');
        Observer.Expect('box', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ProviderKeepsItsRow_ProviderReadsAgainFactBoxRunsNothing()
    // CLAIM: Update(false) of a Provider part that still has its row reads the part again and runs nothing on the FactBox.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=true:10000;L.next(1)=0;L.next(-1)=0;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoUpdate_ProviderHidden_FactBoxStays()
    // CLAIM: without an Update, the part is not read again and the FactBox group stays visible.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideOnly_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', '');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoUpdate_ProviderHidden_FirstAnswersYesAndRunsNothing()
    // CLAIM: without an Update, First() on the part answers Yes and runs nothing.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideOnly_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', '');
        Observer.Expect('first', 'true ');
        Observer.Expect('box', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateTrue_ProviderLosesItsRows_FactBoxGroupIsHidden()
    // CLAIM: Update(true) does the same as Update(false).
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdTrue_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ProviderGetsItsRowsBack_FactBoxGroupShows()
    // CLAIM: a second Update(false) after the rows are back reads the part with =>< and the FactBox with OnFindRecord(-) for its row.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_ShowUpdFalse_FPECard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;B.curr:0[];');
        Observer.Expect('set1', 'L.find(=><)=true:10000;L.next(1)=0;L.next(-1)=0;B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_DocumentHost_FactBoxGroupIsHidden()
    // CLAIM: a Document host does the same as a Card host.
    var
        Page: TestPage "FPE Document";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPEDocument(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPEDocument(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPEDocument(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEDocument(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ProviderWithRowTriggers_RunsAfterGetCurrRecordTwice()
    // CLAIM: a Provider part with OnAfterGetRecord and OnAfterGetCurrRecord that finds no row runs OnAfterGetCurrRecord twice on a blank record.
    var
        Page: TestPage "FPE Row Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPERowCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPERowCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPERowCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPERowCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ProviderFilteredEmpty_FactBoxGroupIsHidden()
    // CLAIM: a Provider part without OnFindRecord whose filter leaves no row hides the FactBox group.
    var
        Page: TestPage "FPE Plain Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_FilterUpdFalse_FPEPlainCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ProviderRowsDeleted_FactBoxGroupIsHidden()
    // CLAIM: the same when the rows are deleted from the temporary source.
    var
        Page: TestPage "FPE Plain Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_DeleteUpdFalse_FPEPlainCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_StoredProviderFilteredEmpty_FactBoxGroupIsHidden()
    // CLAIM: the same for a Provider part over a stored table that a filter empties.
    var
        Page: TestPage "FPE Stored Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_FilterUpdFalse_FPEStoredCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_StoredProviderRowsDeleted_FactBoxGroupIsHidden()
    // CLAIM: the same for a Provider part over a stored table whose rows are deleted.
    var
        Page: TestPage "FPE Stored Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        Page.DeleteUpdFalse.SetValue(true);
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_StoredFactBoxWithABlankKeyRow_GroupIsHidden()
    // CLAIM: a FactBox without OnFindRecord over a stored table does not show the row under the blank key.
    var
        Page: TestPage "FPE Stored Box Card";
        Shown: Boolean;
    begin
        Initialize();
        SeedBoxRows();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPEStoredBoxCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPEStoredBoxCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPEStoredBoxCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEStoredBoxCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_StoredFactBoxWithoutABlankKeyRow_GroupIsHidden()
    // CLAIM: the same without a row under the blank key.
    var
        Page: TestPage "FPE Stored Box Card";
        Shown: Boolean;
    begin
        Initialize();
        SeedShownBoxRow();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPEStoredBoxCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPEStoredBoxCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPEStoredBoxCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEStoredBoxCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ThreeRowProvider_ReadsItsRowsAgainFromTheFirst()
    // CLAIM: Update(false) of a Provider part standing on the first of three rows asks OnFindRecord(=>), reads the rows below and steps back once; the FactBox runs nothing.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_MoreRows_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_UpdFalse_FPECard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=)=true:20000;L.find(=)=true:30000;');
        Observer.Expect('set1', 'L.find(=>)=true:10000;L.next(1)=1;L.next(1)=1;L.next(1)=0;L.next(-1)=0;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ThreeRowProviderOnSecondRow_ReadsFromThatRow()
    // CLAIM: Update(false) of a Provider part on the second of three rows reads from that row down and up, and the FactBox runs nothing at it.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_MoreRows_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TryNext_FPECard(Page, Shown) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_FPECard(Page) then
            Observer.ObserveError('set2');
        Observer.Observe('set2', Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=)=true:20000;L.find(=)=true:30000;');
        Observer.Expect('set1', 'true B.find(-):10000[20000];B.row:20000[20000];B.curr:20000[20000];');
        Observer.Expect('set2', 'L.find(=>)=true:20000;L.next(1)=1;L.next(1)=0;L.next(-1)=-1;L.next(-1)=0;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true B.find(-):20000[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateTrue_ProviderKeepsItsRow()
    // CLAIM: Update(true) of a Provider part that still has its row reads the part again and runs nothing on the FactBox.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdTrue_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=true:10000;L.next(1)=0;L.next(-1)=0;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_DocumentHost_ProviderKeepsItsRow()
    // CLAIM: after Update(false), a Document host reads a Provider part that still has its row again and runs nothing on the FactBox.
    var
        Page: TestPage "FPE Document";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_FPEDocument(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPEDocument(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPEDocument(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEDocument(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=true:10000;L.next(1)=0;L.next(-1)=0;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ProviderWithoutFindKeepsItsRow()
    // CLAIM: Update(false) of a Provider part without OnFindRecord that still has its row runs nothing on the FactBox, which stays.
    var
        Page: TestPage "FPE Plain Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_FPEPlainCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', '');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_StoredProviderKeepsItsRow()
    // CLAIM: Update(false) of a Provider part over a stored table that still has its row runs nothing on the FactBox, which stays.
    var
        Page: TestPage "FPE Stored Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_FPEStoredCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', '');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ThreeRowProviderOnThirdRow_ReadsFromThatRow()
    // CLAIM: Update(false) of a Provider part on the third of three rows reads from that row down and up, and the FactBox runs nothing at it.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_MoreRows_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TryNext_FPECard(Page, Shown) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TryNext_FPECard(Page, Shown) then
            Observer.ObserveError('set2');
        Observer.Observe('set2', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_FPECard(Page) then
            Observer.ObserveError('set3');
        Observer.Observe('set3', Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=)=true:20000;L.find(=)=true:30000;');
        Observer.Expect('set1', 'true B.find(-):10000[20000];B.row:20000[20000];B.curr:20000[20000];');
        Observer.Expect('set2', 'true B.find(-):20000[30000];B.row:30000[30000];B.curr:30000[30000];');
        Observer.Expect('set3', 'L.find(=>)=true:30000;L.next(1)=0;L.next(-1)=-1;L.next(-1)=-1;L.next(-1)=0;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true B.find(-):30000[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoUpdate_ProviderRowsReturn_HiddenByFind_FirstAnswersNo()
    // CLAIM: after an Update left a part hidden by its own find without a row, showing its rows without an Update leaves First() answering No and runs nothing; a following Update(false) shows them.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_ShowOnly_FPECard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_FPECard(Page) then
            Observer.ObserveError('set2');
        Observer.Observe('set2', Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first2');
        Observer.Observe('first2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box3');
        Observer.Observe('box3', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;B.curr:0[];');
        Observer.Expect('set1', '');
        Observer.Expect('first', 'false ');
        Observer.Expect('box', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('set2', 'L.find(=><)=true:10000;L.next(1)=0;L.next(-1)=0;B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('first2', 'true ');
        Observer.Expect('box3', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoUpdate_ProviderFilterRemoved_FirstAnswersNo()
    // CLAIM: the same after the filter that emptied the part is removed: First() answers No and runs nothing; a following Update(false) shows the rows.
    var
        Page: TestPage "FPE Plain Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_FilterUpdFalse_FPEPlainCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_UnfilterOnly_FPEPlainCard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryFirst_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_FPEPlainCard(Page) then
            Observer.ObserveError('set2');
        Observer.Observe('set2', Log.Take());
        Shown := false;
        if not TryFirst_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('first2');
        Observer.Observe('first2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box3');
        Observer.Observe('box3', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'B.curr:0[];');
        Observer.Expect('set1', '');
        Observer.Expect('first', 'false ');
        Observer.Expect('box', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('set2', 'B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('first2', 'true ');
        Observer.Expect('box3', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoUpdate_ProviderRowsInserted_FirstAnswersYes()
    // CLAIM: a row inserted into an emptied part without an Update shows: the FactBox reads it and First() answers Yes.
    var
        Page: TestPage "FPE Plain Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_DeleteUpdFalse_FPEPlainCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_RefillOnly_FPEPlainCard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryFirst_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'B.curr:0[];');
        Observer.Expect('set1', 'B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('first', 'true ');
        Observer.Expect('box', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_TwoRowProviderHidesAll_FactBoxFollows()
    // CLAIM: Update(false) of a two-row part that hides all its rows hides the FactBox group.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_TwoRows_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_HideUpdFalse_FPECard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=)=true:20000;');
        Observer.Expect('set1', 'L.find(=>)=false:10000;L.find(=><)=false:20000;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_FourRowProviderHidesAll_FactBoxFollows()
    // CLAIM: Update(false) of a four-row part that hides all its rows hides the FactBox group.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_FourRows_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_HideUpdFalse_FPECard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=)=true:20000;L.find(=)=true:30000;L.find(=)=true:40000;');
        Observer.Expect('set1', 'L.find(=>)=false:10000;L.find(=><)=false:40000;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_TwoRowProvider_ReadsItsRowsAgain()
    // CLAIM: Update(false) of a Provider part standing on the first of two rows asks OnFindRecord(=>), reads the row below and steps back once; the FactBox runs nothing.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_TwoRows_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_UpdFalse_FPECard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=)=true:20000;');
        Observer.Expect('set1', 'L.find(=>)=true:10000;L.next(1)=1;L.next(1)=0;L.next(-1)=0;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_FourRowProvider_ReadsItsRowsAgain()
    // CLAIM: Update(false) of a Provider part standing on the first of four rows asks OnFindRecord(=>), reads the rows below and steps back once; the FactBox runs nothing.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_FourRows_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_UpdFalse_FPECard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=)=true:20000;L.find(=)=true:30000;L.find(=)=true:40000;');
        Observer.Expect('set1', 'L.find(=>)=true:10000;L.next(1)=1;L.next(1)=1;L.next(1)=1;L.next(1)=0;L.next(-1)=0;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_DocumentHostProviderGetsItsRowsBack_FactBoxGroupShows()
    // CLAIM: a Document host reads rows that are back like a Card host.
    var
        Page: TestPage "FPE Document";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPEDocument(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_ShowUpdFalse_FPEDocument(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_FPEDocument(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPEDocument(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEDocument(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;B.curr:0[];');
        Observer.Expect('set1', 'L.find(=><)=true:10000;L.next(1)=0;L.next(-1)=0;B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoUpdate_DocumentHostProviderRowsReturn_FirstAnswersNo()
    // CLAIM: on a Document host, showing the rows without an Update leaves First() answering No and runs nothing.
    var
        Page: TestPage "FPE Document";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPEDocument(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_ShowOnly_FPEDocument(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryFirst_FPEDocument(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEDocument(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEDocument(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_FPEDocument(Page) then
            Observer.ObserveError('set2');
        Observer.Observe('set2', Log.Take());
        Shown := false;
        if not TryFirst_FPEDocument(Page, Shown) then
            Observer.ObserveError('first2');
        Observer.Observe('first2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEDocument(Page, Shown) then
            Observer.ObserveError('box3');
        Observer.Observe('box3', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;B.curr:0[];');
        Observer.Expect('set1', '');
        Observer.Expect('first', 'false ');
        Observer.Expect('box', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('set2', 'L.find(=><)=true:10000;L.next(1)=0;L.next(-1)=0;B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('first2', 'true ');
        Observer.Expect('box3', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoUpdate_StoredProviderFilterRemoved_FirstAnswersNo()
    // CLAIM: the same over a stored table when the filter is removed.
    var
        Page: TestPage "FPE Stored Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_FilterUpdFalse_FPEStoredCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_UnfilterOnly_FPEStoredCard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryFirst_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'B.curr:0[];');
        Observer.Expect('set1', '');
        Observer.Expect('first', 'false ');
        Observer.Expect('box', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_StoredProviderGetsItsRowsBack_FactBoxGroupShows()
    // CLAIM: a following Update(false) of the stored part shows the row and the FactBox reads it.
    var
        Page: TestPage "FPE Stored Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_FilterUpdFalse_FPEStoredCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_UnfilterOnly_FPEStoredCard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        if not TrySet_UpdFalse_FPEStoredCard(Page) then
            Observer.ObserveError('set2');
        Observer.Observe('set2', Log.Take());
        Shown := false;
        if not TryVisible_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEStoredCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'B.curr:0[];');
        Observer.Expect('set1', '');
        Observer.Expect('set2', 'B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoUpdate_RowsReturnAfterUpdateTrue_FirstAnswersNo()
    // CLAIM: after Update(true) took the rows away, showing them without an Update leaves First() answering No.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdTrue_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_ShowOnly_FPECard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_FPECard(Page) then
            Observer.ObserveError('set2');
        Observer.Observe('set2', Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first2');
        Observer.Observe('first2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box3');
        Observer.Observe('box3', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;B.curr:0[];');
        Observer.Expect('set1', '');
        Observer.Expect('first', 'false ');
        Observer.Expect('box', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('set2', 'L.find(=><)=true:10000;L.next(1)=0;L.next(-1)=0;B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('first2', 'true ');
        Observer.Expect('box3', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ProviderGetsItsRowsBackAfterUpdateTrue_FactBoxGroupShows()
    // CLAIM: after Update(true) took the rows away, Update(false) reads them when they are back.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdTrue_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_ShowUpdFalse_FPECard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;B.curr:0[];');
        Observer.Expect('set1', 'L.find(=><)=true:10000;L.next(1)=0;L.next(-1)=0;B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ProviderWithoutFindGetsItsRowsBack_FactBoxGroupShows()
    // CLAIM: Update(false) right after the filter is removed shows the row of a part without OnFindRecord.
    var
        Page: TestPage "FPE Plain Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_FilterUpdFalse_FPEPlainCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_UnfilterOnly_FPEPlainCard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        if not TrySet_UpdFalse_FPEPlainCard(Page) then
            Observer.ObserveError('set2');
        Observer.Observe('set2', Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'B.curr:0[];');
        Observer.Expect('set1', '');
        Observer.Expect('set2', 'B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoUpdate_TwoRowsInsertedIntoAnEmptiedProvider_FirstAnswersYes()
    // CLAIM: two rows inserted into an emptied part without an Update show: the FactBox reads the first and First() answers Yes.
    var
        Page: TestPage "FPE Plain Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_DeleteUpdFalse_FPEPlainCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_RefillTwoOnly_FPEPlainCard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryFirst_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryNextRow_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('next');
        Observer.Observe('next', Format(Shown, 0, 9) + ' ' + Page.Lines."Line No.".Value() + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'B.curr:0[];');
        Observer.Expect('set1', 'B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('first', 'true ');
        Observer.Expect('box', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('next', 'true 20000 B.find(-):10000[20000];B.row:20000[20000];B.curr:20000[20000];');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ProviderStillWithoutRows_ReadsOnceAndStaysHidden()
    // CLAIM: a second Update(false) of a part that still finds no row asks OnFindRecord(=><) once, runs nothing on the FactBox and leaves First() answering No.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_UpdFalse_FPECard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;B.curr:0[];');
        Observer.Expect('set1', 'L.find(=><)=false:0;');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoUpdate_RowInsertedIntoAProviderEmptyAtOpen_FactBoxGroupShows()
    // CLAIM: a part without OnFindRecord and without a row at the open gets one without an Update: the FactBox reads it, its group shows and First() answers Yes.
    var
        Page: TestPage "FPE Empty Plain Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_RefillOnly_FPEEmptyPlainCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryFirst_FPEEmptyPlainCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEEmptyPlainCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEEmptyPlainCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'B.curr:0[];');
        Observer.Expect('openbox', 'false ');
        Observer.Expect('set0', 'B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('first', 'true ');
        Observer.Expect('box', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_RowInsertedIntoAProviderEmptyAtOpen_FactBoxRunsNothingMore()
    // CLAIM: an Update(false) after that insert runs nothing more on the FactBox, which stays.
    var
        Page: TestPage "FPE Empty Plain Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_RefillOnly_FPEEmptyPlainCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_UpdFalse_FPEEmptyPlainCard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_FPEEmptyPlainCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPEEmptyPlainCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEEmptyPlainCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'B.curr:0[];');
        Observer.Expect('openbox', 'false ');
        Observer.Expect('set0', 'B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('set1', '');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoUpdate_RowInsertedIntoAFindProviderEmptyAtOpen_FactBoxGroupShows()
    // CLAIM: a part with OnFindRecord without a row at the open gets one without an Update: it is asked OnFindRecord(=), the FactBox reads it and First() answers Yes.
    var
        Page: TestPage "FPE Empty Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_RefillOnly_FPEEmptyCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryFirst_FPEEmptyCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEEmptyCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEEmptyCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'L.find(=><)=false:0;B.curr:0[];');
        Observer.Expect('openbox', 'false ');
        Observer.Expect('set0', 'L.find(=)=true:10000;B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('first', 'true ');
        Observer.Expect('box', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_RowInsertedIntoAFindProviderEmptyAtOpen_FactBoxGroupShows()
    // CLAIM: a part with OnFindRecord without a row at the open reads the inserted row with OnFindRecord(=) before the FactBox does, and Update(false) reads it again.
    var
        Page: TestPage "FPE Empty Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_RefillOnly_FPEEmptyCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_UpdFalse_FPEEmptyCard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_FPEEmptyCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPEEmptyCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEEmptyCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'L.find(=><)=false:0;B.curr:0[];');
        Observer.Expect('openbox', 'false ');
        Observer.Expect('set0', 'L.find(=)=true:10000;B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('set1', 'L.find(=>)=true:10000;L.next(1)=0;L.next(-1)=0;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoUpdate_TwoRowsInsertedWithRecOnTheSecond_StandsOnTheFirstRow()
    // CLAIM: two rows inserted into an emptied part without an Update, with Rec left on the second: the part stands on the first row, which the FactBox reads.
    var
        Page: TestPage "FPE Plain Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_DeleteUpdFalse_FPEPlainCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_RefillTwoStayOnly_FPEPlainCard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Observer.Observe('line0', Page.Lines."Line No.".Value());
        Shown := false;
        if not TryFirst_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Observer.Observe('line', Page.Lines."Line No.".Value() + ' ' + Log.Take());
        Shown := false;
        if not TryNextRow_FPEPlainCard(Page, Shown) then
            Observer.ObserveError('next');
        Observer.Observe('next', Format(Shown, 0, 9) + ' ' + Page.Lines."Line No.".Value() + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'B.curr:0[];');
        Observer.Expect('set1', 'B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('line0', '10000');
        Observer.Expect('first', 'true ');
        Observer.Expect('box', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('line', '10000 ');
        Observer.Expect('next', 'true 20000 B.find(-):10000[20000];B.row:20000[20000];B.curr:20000[20000];');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoUpdate_RowInsertedIntoAFindProviderThatHidesIt_FactBoxStaysHidden()
    // CLAIM: a row inserted into a part empty at the open whose OnFindRecord answers no: it is asked OnFindRecord(=), nothing follows, and First() answers No.
    var
        Page: TestPage "FPE Empty Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideRefillOnly_FPEEmptyCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryFirst_FPEEmptyCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEEmptyCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPEEmptyCard(Page, Shown) then
            Observer.ObserveError('box2');
        Observer.Observe('box2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'L.find(=><)=false:0;B.curr:0[];');
        Observer.Expect('openbox', 'false ');
        Observer.Expect('set0', 'L.find(=)=false:10000;');
        Observer.Expect('first', 'false ');
        Observer.Expect('box', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ProviderWithRowTriggersKeepsItsRow_RunsItsRowTriggers()
    // CLAIM: after Update(false) of a Provider part with row triggers that keeps its row, the part runs its find and row triggers and the FactBox runs nothing.
    var
        Page: TestPage "FPE Row Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_UpdFalse_FPERowCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPERowCard(Page, Shown) then
            Observer.ObserveError('visible1');
        Observer.Observe('visible1', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPERowCard(Page, Shown) then
            Observer.ObserveError('first2');
        Observer.Observe('first2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPERowCard(Page, Shown) then
            Observer.ObserveError('visible3');
        Observer.Observe('visible3', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;');
        Observer.Expect('visible1', 'true ');
        Observer.Expect('first2', 'true ');
        Observer.Expect('visible3', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ProviderWithRowTriggersGetsItsRowBack_FactBoxGroupShows()
    // CLAIM: a Provider part with row triggers that gets its row back with Update(false) runs its row triggers, and the FactBox reads the row and shows.
    var
        Page: TestPage "FPE Row Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPERowCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPERowCard(Page, Shown) then
            Observer.ObserveError('visible1');
        Observer.Observe('visible1', Format(Shown, 0, 9) + ' ' + Log.Take());
        if not TrySet_ShowUpdFalse_FPERowCard(Page) then
            Observer.ObserveError('set2');
        Observer.Observe('set2', Log.Take());
        Shown := false;
        if not TryVisible_FPERowCard(Page, Shown) then
            Observer.ObserveError('visible3');
        Observer.Observe('visible3', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPERowCard(Page, Shown) then
            Observer.ObserveError('first4');
        Observer.Observe('first4', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPERowCard(Page, Shown) then
            Observer.ObserveError('visible5');
        Observer.Observe('visible5', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('visible1', 'false ');
        Observer.Expect('set2', 'L.find(=><)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('visible3', 'true ');
        Observer.Expect('first4', 'true ');
        Observer.Expect('visible5', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoUpdate_ProviderWithRowTriggersRowReturns_FirstAnswersNo()
    // CLAIM: when the row of a Provider part with row triggers returns without an Update, nothing runs and First() answers No.
    var
        Page: TestPage "FPE Row Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdFalse_FPERowCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_ShowOnly_FPERowCard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_FPERowCard(Page, Shown) then
            Observer.ObserveError('visible2');
        Observer.Observe('visible2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPERowCard(Page, Shown) then
            Observer.ObserveError('first3');
        Observer.Observe('first3', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPERowCard(Page, Shown) then
            Observer.ObserveError('first4');
        Observer.Observe('first4', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPERowCard(Page, Shown) then
            Observer.ObserveError('visible5');
        Observer.Observe('visible5', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('set1', '');
        Observer.Expect('visible2', 'false ');
        Observer.Expect('first3', 'false ');
        Observer.Expect('first4', 'false ');
        Observer.Expect('visible5', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateTrue_ProviderWithRowTriggersLosesItsRow_FactBoxGroupIsHidden()
    // CLAIM: after Update(true) of a Provider part with row triggers that finds no row, OnAfterGetCurrRecord runs twice on a blank record and the FactBox group is hidden.
    var
        Page: TestPage "FPE Row Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        Observer.Observe('openbox', Format(Page.Details.Shown.Visible(), 0, 9) + ' ' + Log.Take());
        if not TrySet_HideUpdTrue_FPERowCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        Shown := false;
        if not TryVisible_FPERowCard(Page, Shown) then
            Observer.ObserveError('visible1');
        Observer.Observe('visible1', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPERowCard(Page, Shown) then
            Observer.ObserveError('first2');
        Observer.Observe('first2', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryVisible_FPERowCard(Page, Shown) then
            Observer.ObserveError('visible3');
        Observer.Observe('visible3', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('visible1', 'false ');
        Observer.Expect('first2', 'false ');
        Observer.Expect('visible3', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ProviderWithRowTriggersAlreadyWithoutRow_RunsAfterGetCurrRecordTwiceAgain()
    // CLAIM: a second Update(false) of a Provider part with row triggers that already shows no row asks OnFindRecord(=><) and runs OnAfterGetCurrRecord twice again.
    var
        Page: TestPage "FPE Row Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        if not TrySet_HideUpdFalse_FPERowCard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_UpdFalse_FPERowCard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_FPERowCard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPERowCard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('set1', 'L.find(=><)=false:0;L.curr:0;L.curr:0;');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_ProviderAlreadyWithoutRow_AsksFindOnceMore()
    // CLAIM: a second Update(false) of a Provider part that already shows no row asks OnFindRecord(=><) alone, and the FactBox stays hidden.
    var
        Page: TestPage "FPE Card";
        Shown: Boolean;
    begin
        Initialize();
        Page.OpenEdit();
        Log.Take();
        if not TrySet_HideUpdFalse_FPECard(Page) then
            Observer.ObserveError('set0');
        Observer.Observe('set0', Log.Take());
        if not TrySet_UpdFalse_FPECard(Page) then
            Observer.ObserveError('set1');
        Observer.Observe('set1', Log.Take());
        Shown := false;
        if not TryVisible_FPECard(Page, Shown) then
            Observer.ObserveError('box');
        Observer.Observe('box', Format(Shown, 0, 9) + ' ' + Log.Take());
        Shown := false;
        if not TryFirst_FPECard(Page, Shown) then
            Observer.ObserveError('first');
        Observer.Observe('first', Format(Shown, 0, 9) + ' ' + Log.Take());
        Page.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;B.curr:0[];');
        Observer.Expect('set1', 'L.find(=><)=false:0;');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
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

    [TryFunction]
    local procedure TrySet_MoreRows_FPECard(var Page: TestPage "FPE Card")
    begin
        Page.MoreRows.SetValue(true);
    end;

    [TryFunction]
    local procedure TryNext_FPECard(var Page: TestPage "FPE Card"; var Shown: Boolean)
    begin
        Shown := Page.Lines.Next();
    end;

    [TryFunction]
    local procedure TrySet_UpdTrue_FPECard(var Page: TestPage "FPE Card")
    begin
        Page.UpdTrue.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_UpdFalse_FPEDocument(var Page: TestPage "FPE Document")
    begin
        Page.UpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_UpdFalse_FPEPlainCard(var Page: TestPage "FPE Plain Card")
    begin
        Page.UpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_UpdFalse_FPEStoredCard(var Page: TestPage "FPE Stored Card")
    begin
        Page.UpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_ShowOnly_FPECard(var Page: TestPage "FPE Card")
    begin
        Page.ShowOnly.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_UnfilterOnly_FPEPlainCard(var Page: TestPage "FPE Plain Card")
    begin
        Page.UnfilterOnly.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_RefillOnly_FPEPlainCard(var Page: TestPage "FPE Plain Card")
    begin
        Page.RefillOnly.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_TwoRows_FPECard(var Page: TestPage "FPE Card")
    begin
        Page.TwoRows.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_FourRows_FPECard(var Page: TestPage "FPE Card")
    begin
        Page.FourRows.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_ShowUpdFalse_FPEDocument(var Page: TestPage "FPE Document")
    begin
        Page.ShowUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_ShowOnly_FPEDocument(var Page: TestPage "FPE Document")
    begin
        Page.ShowOnly.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_UnfilterOnly_FPEStoredCard(var Page: TestPage "FPE Stored Card")
    begin
        Page.UnfilterOnly.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_RefillTwoOnly_FPEPlainCard(var Page: TestPage "FPE Plain Card")
    begin
        Page.RefillTwoOnly.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_RefillOnly_FPEEmptyPlainCard(var Page: TestPage "FPE Empty Plain Card")
    begin
        Page.RefillOnly.SetValue(true);
    end;

    [TryFunction]
    local procedure TryFirst_FPEEmptyPlainCard(var Page: TestPage "FPE Empty Plain Card"; var Shown: Boolean)
    begin
        Shown := Page.Lines.First();
    end;

    [TryFunction]
    local procedure TryVisible_FPEEmptyPlainCard(var Page: TestPage "FPE Empty Plain Card"; var Shown: Boolean)
    begin
        Shown := Page.Details.Shown.Visible();
    end;

    [TryFunction]
    local procedure TrySet_UpdFalse_FPEEmptyPlainCard(var Page: TestPage "FPE Empty Plain Card")
    begin
        Page.UpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_RefillOnly_FPEEmptyCard(var Page: TestPage "FPE Empty Card")
    begin
        Page.RefillOnly.SetValue(true);
    end;

    [TryFunction]
    local procedure TryFirst_FPEEmptyCard(var Page: TestPage "FPE Empty Card"; var Shown: Boolean)
    begin
        Shown := Page.Lines.First();
    end;

    [TryFunction]
    local procedure TryVisible_FPEEmptyCard(var Page: TestPage "FPE Empty Card"; var Shown: Boolean)
    begin
        Shown := Page.Details.Shown.Visible();
    end;

    [TryFunction]
    local procedure TrySet_UpdFalse_FPEEmptyCard(var Page: TestPage "FPE Empty Card")
    begin
        Page.UpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_RefillTwoStayOnly_FPEPlainCard(var Page: TestPage "FPE Plain Card")
    begin
        Page.RefillTwoStayOnly.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_HideRefillOnly_FPEEmptyCard(var Page: TestPage "FPE Empty Card")
    begin
        Page.HideRefillOnly.SetValue(true);
    end;

    [TryFunction]
    local procedure TryNextRow_FPEPlainCard(var Page: TestPage "FPE Plain Card"; var Shown: Boolean)
    begin
        Shown := Page.Lines.Next();
    end;

    [TryFunction]
    local procedure TrySet_HideUpdTrue_FPERowCard(var Page: TestPage "FPE Row Card")
    begin
        Page.HideUpdTrue.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_ShowOnly_FPERowCard(var Page: TestPage "FPE Row Card")
    begin
        Page.ShowOnly.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_ShowUpdFalse_FPERowCard(var Page: TestPage "FPE Row Card")
    begin
        Page.ShowUpdFalse.SetValue(true);
    end;

    [TryFunction]
    local procedure TrySet_UpdFalse_FPERowCard(var Page: TestPage "FPE Row Card")
    begin
        Page.UpdFalse.SetValue(true);
    end;
}
