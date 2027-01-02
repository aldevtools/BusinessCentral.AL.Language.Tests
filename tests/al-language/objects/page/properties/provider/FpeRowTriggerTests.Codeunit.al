// Suite: Provider parts with row triggers
// Category: objects/page/properties/provider
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-provider-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); FpeFixtures.Codeunit.al, FpeRowTriggerFixtures.Codeunit.al
// Probe: al-runner issue 12919. A Provider part with row triggers whose host field's OnValidate calls CurrPage.Update on it.
// Result (BC 27.5, 28.5 and 29.0, identical): on CurrPage.Update the part reads again at every measured row count. With a row
//   it runs its find and row triggers and the linked FactBox stays. A part with OnFindRecord and both row triggers that had
//   a row and now finds none asks OnFindRecord `=>` then `=><` and runs OnAfterGetCurrRecord twice on a record without a
//   row (under a filter it carries the filter value). A part with no row at the open asks `=><` alone. Without OnFindRecord
//   no find is asked; without OnAfterGetCurrRecord it does not run.
// Measured: the part with OnFindRecord and both row triggers on a Card, with 0, 1, 2, 4 and 6 rows (0, DeleteAll and a
//   filter with few rows only, see the names); Update(true) with one row kept, two rows kept and two rows hidden; a
//   Document host with Update(false), one or two rows; one row trigger alone with one or two rows; without OnFindRecord,
//   temporary and stored, one or two rows; a blank-record trigger that writes the key or calls Update, with one row.
// Not measured: every other combination of these, and three, five or more than six rows.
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
    procedure UpdateFalse_PartWithRowTriggersNoRows_FactBoxGroupIsHidden()
    // CLAIM: a temporary Provider part with both row triggers holding no row is read again on Update(false), and the FactBox group is hidden and First() answers No.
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
        Observer.Expect('open', 'L.find(=><)=false:0;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('openbox', 'false ');
        Observer.Expect('set0', 'L.find(=><)=false:0;L.curr:0;L.curr:0;');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateTrue_PartWithRowTriggersOneRow_FactBoxStays()
    // CLAIM: a temporary Provider part with both row triggers holding one row is read again on Update(true), and the FactBox group shows.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithRowTriggersOneRow_Deleted_FactBoxGroupIsHidden()
    // CLAIM: a temporary Provider part with both row triggers holding one row is read again on DeleteAll and Update(false), and the FactBox group is hidden and First() answers No.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithRowTriggersOneRow_Filtered_FactBoxGroupIsHidden()
    // CLAIM: a temporary Provider part with both row triggers holding one row is read again on a filter that leaves no row and Update(false), and the FactBox group is hidden and First() answers No.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:1;L.curr:1;L.curr:1;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithRowTriggersTwoRows_FactBoxStays()
    // CLAIM: a temporary Provider part with both row triggers holding two rows is read again on Update(false), and the FactBox group shows.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=0;L.row:10000;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=0;L.row:10000;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateTrue_PartWithRowTriggersTwoRows_FactBoxStays()
    // CLAIM: a temporary Provider part with both row triggers holding two rows is read again on Update(true), and the FactBox group shows.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=0;L.row:10000;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=0;L.row:10000;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithRowTriggersTwoRows_HiddenByFind_FactBoxGroupIsHidden()
    // CLAIM: a temporary Provider part with both row triggers holding two rows is read again on Update(false) with its OnFindRecord answering no, and the FactBox group is hidden and First() answers No.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=0;L.row:10000;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateTrue_PartWithRowTriggersTwoRows_HiddenByFind_FactBoxGroupIsHidden()
    // CLAIM: a temporary Provider part with both row triggers holding two rows is read again on Update(true) with its OnFindRecord answering no, and the FactBox group is hidden and First() answers No.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=0;L.row:10000;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithRowTriggersTwoRows_Deleted_FactBoxGroupIsHidden()
    // CLAIM: a temporary Provider part with both row triggers holding two rows is read again on DeleteAll and Update(false), and the FactBox group is hidden and First() answers No.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=0;L.row:10000;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithRowTriggersFourRows_FactBoxStays()
    // CLAIM: a temporary Provider part with both row triggers holding four rows is read again on Update(false), and the FactBox group shows.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=1;L.row:30000;L.next(1)=1;L.row:40000;L.next(1)=0;L.row:10000;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=1;L.row:30000;L.next(1)=1;L.row:40000;L.next(1)=0;L.row:10000;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithRowTriggersFourRows_HiddenByFind_FactBoxGroupIsHidden()
    // CLAIM: a temporary Provider part with both row triggers holding four rows is read again on Update(false) with its OnFindRecord answering no, and the FactBox group is hidden and First() answers No.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=1;L.row:30000;L.next(1)=1;L.row:40000;L.next(1)=0;L.row:10000;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithRowTriggersSixRows_FactBoxStays()
    // CLAIM: a temporary Provider part with both row triggers holding six rows is read again on Update(false), and the FactBox group shows.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=1;L.row:30000;L.next(1)=1;L.row:40000;L.next(1)=1;L.row:50000;L.next(1)=1;L.row:60000;L.next(1)=0;L.row:10000;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=1;L.row:30000;L.next(1)=1;L.row:40000;L.next(1)=1;L.row:50000;L.next(1)=1;L.row:60000;L.next(1)=0;L.row:10000;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithRowTriggersSixRows_HiddenByFind_FactBoxGroupIsHidden()
    // CLAIM: a temporary Provider part with both row triggers holding six rows is read again on Update(false) with its OnFindRecord answering no, and the FactBox group is hidden and First() answers No.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=1;L.row:30000;L.next(1)=1;L.row:40000;L.next(1)=1;L.row:50000;L.next(1)=1;L.row:60000;L.next(1)=0;L.row:10000;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_DocumentHostPartWithRowTriggersOneRow_FactBoxStays()
    // CLAIM: on a Document host, a temporary Provider part with both row triggers holding one row is read again on Update(false), and the FactBox group shows.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_DocumentHostPartWithRowTriggersOneRow_HiddenByFind_FactBoxGroupIsHidden()
    // CLAIM: on a Document host, a temporary Provider part with both row triggers holding one row is read again on Update(false) with its OnFindRecord answering no, and the FactBox group is hidden and First() answers No.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_DocumentHostPartWithRowTriggersOneRow_RowBack_FactBoxGroupShows()
    // CLAIM: on a Document host, a temporary Provider part with both row triggers holding one row is read again on Update(false) with its OnFindRecord answering no and gets its row back on Update(false), and the FactBox group shows.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('set1', 'L.find(=><)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_DocumentHostPartWithRowTriggersTwoRows_FactBoxStays()
    // CLAIM: on a Document host, a temporary Provider part with both row triggers holding two rows is read again on Update(false), and the FactBox group shows.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=0;L.row:10000;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=0;L.row:10000;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithOnAfterGetRecordOnlyOneRow_FactBoxStays()
    // CLAIM: a temporary Provider part with OnAfterGetRecord and no OnAfterGetCurrRecord holding one row is read again on Update(false), and the FactBox group shows.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithOnAfterGetRecordOnlyOneRow_HiddenByFind_FactBoxGroupIsHidden()
    // CLAIM: a temporary Provider part with OnAfterGetRecord and no OnAfterGetCurrRecord holding one row is read again on Update(false) with its OnFindRecord answering no, and the FactBox group is hidden and First() answers No.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithOnAfterGetRecordOnlyOneRow_RowBack_FactBoxGroupShows()
    // CLAIM: a temporary Provider part with OnAfterGetRecord and no OnAfterGetCurrRecord holding one row is read again on Update(false) with its OnFindRecord answering no and gets its row back on Update(false), and the FactBox group shows.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;B.curr:0[];');
        Observer.Expect('set1', 'L.find(=><)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithOnAfterGetRecordOnlyTwoRows_FactBoxStays()
    // CLAIM: a temporary Provider part with OnAfterGetRecord and no OnAfterGetCurrRecord holding two rows is read again on Update(false), and the FactBox group shows.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=0;L.row:10000;L.next(-1)=0;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=1;L.row:20000;L.next(1)=0;L.row:10000;L.next(-1)=0;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithOnAfterGetCurrRecordOnlyOneRow_FactBoxStays()
    // CLAIM: a temporary Provider part with OnAfterGetCurrRecord and no OnAfterGetRecord holding one row is read again on Update(false), and the FactBox group shows.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=true:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.curr:10000;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithOnAfterGetCurrRecordOnlyOneRow_HiddenByFind_FactBoxGroupIsHidden()
    // CLAIM: a temporary Provider part with OnAfterGetCurrRecord and no OnAfterGetRecord holding one row is read again on Update(false) with its OnFindRecord answering no, and the FactBox group is hidden and First() answers No.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithOnAfterGetCurrRecordOnlyOneRow_RowBack_FactBoxGroupShows()
    // CLAIM: a temporary Provider part with OnAfterGetCurrRecord and no OnAfterGetRecord holding one row is read again on Update(false) with its OnFindRecord answering no and gets its row back on Update(false), and the FactBox group shows.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('set1', 'L.find(=><)=true:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.curr:10000;B.find(-):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithOnAfterGetCurrRecordOnlyTwoRows_FactBoxStays()
    // CLAIM: a temporary Provider part with OnAfterGetCurrRecord and no OnAfterGetRecord holding two rows is read again on Update(false), and the FactBox group shows.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.next(1)=1;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=true:10000;L.next(1)=1;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.curr:10000;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithoutFindRowTriggersOneRow_FactBoxStays()
    // CLAIM: a temporary Provider part with both row triggers and no OnFindRecord holding one row is read again on Update(false), and the FactBox group shows.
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
        Observer.Expect('open', 'L.row:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.row:10000;L.row:10000;L.curr:10000;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithoutFindRowTriggersOneRow_Deleted_FactBoxGroupIsHidden()
    // CLAIM: a temporary Provider part with both row triggers and no OnFindRecord holding one row is read again on DeleteAll and Update(false), and the FactBox group is hidden and First() answers No.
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
        Observer.Expect('open', 'L.row:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithoutFindRowTriggersTwoRows_FactBoxStays()
    // CLAIM: a temporary Provider part with both row triggers and no OnFindRecord holding two rows is read again on Update(false), and the FactBox group shows.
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
        Observer.Expect('open', 'L.row:10000;L.row:20000;L.row:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.row:10000;L.row:20000;L.row:10000;L.row:10000;L.curr:10000;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_StoredPartRowTriggersOneRow_FactBoxStays()
    // CLAIM: a stored Provider part with both row triggers and no OnFindRecord holding one row is read again on Update(false), and the FactBox group shows.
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
        Observer.Expect('open', 'L.row:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.row:10000;L.row:10000;L.curr:10000;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_StoredPartRowTriggersOneRow_Deleted_FactBoxGroupIsHidden()
    // CLAIM: a stored Provider part with both row triggers and no OnFindRecord holding one row is read again on DeleteAll and Update(false), and the FactBox group is hidden and First() answers No.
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
        Observer.Expect('open', 'L.row:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_StoredPartRowTriggersTwoRows_FactBoxStays()
    // CLAIM: a stored Provider part with both row triggers and no OnFindRecord holding two rows is read again on Update(false), and the FactBox group shows.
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
        Observer.Expect('open', 'L.row:10000;L.row:20000;L.row:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.row:10000;L.row:20000;L.row:10000;L.row:10000;L.curr:10000;');
        Observer.Expect('box', 'true ');
        Observer.Expect('first', 'true ');
        Observer.Expect('box2', 'true ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithoutFindRowTriggersOneRow_Filtered_FactBoxGroupIsHidden()
    // CLAIM: a temporary Provider part with both row triggers and no OnFindRecord holding one row is read again on a filter that leaves no row and Update(false), and the FactBox group is hidden and First() answers No.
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
        Observer.Expect('open', 'L.row:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.curr:1;L.curr:1;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithRowTriggersOneRow_HiddenByFindKeyAssignedOnBlank_FactBoxGroupIsHidden()
    // CLAIM: a temporary Provider part with both row triggers holding one row is read again on Update(false) with its OnFindRecord answering no, and the FactBox group is hidden and First() answers No, also when OnAfterGetCurrRecord assigns the key of the blank record.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateFalse_PartWithRowTriggersOneRow_HiddenByFindUpdateAskedOnBlank_FactBoxGroupIsHidden()
    // CLAIM: a temporary Provider part with both row triggers holding one row is read again on Update(false) with its OnFindRecord answering no, and the FactBox group is hidden and First() answers No, also when OnAfterGetCurrRecord calls CurrPage.Update on the blank record.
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
        Observer.Expect('open', 'L.find(=>)=true:10000;L.row:10000;L.next(1)=0;L.next(-1)=0;L.find(=)=true:10000;L.row:10000;L.curr:10000;B.find(=><):0[10000];B.row:10000[10000];B.curr:10000[10000];');
        Observer.Expect('openbox', 'true ');
        Observer.Expect('set0', 'L.find(=>)=false:10000;L.find(=><)=false:10000;L.curr:0;L.curr:0;B.curr:0[];');
        Observer.Expect('box', 'false ');
        Observer.Expect('first', 'false ');
        Observer.Expect('box2', 'false ');
        Observer.Expect('close', '');
        Observer.Verify();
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
