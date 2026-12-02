// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 76000, card 76001, log 76002 (pages/lt-z-page-props/ZFixtures.al); pages 76100-76129, page extensions 76130-76159, codeunit 76160
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles corpus issue 617: page extension properties AdditionalSearchTerms(ML), CardPageId, DeleteAllowed, InsertAllowed, ModifyAllowed, PromotedActionCategories(ML).
// Facts: what the Page Metadata table reports for each base page, the page it opens for a built-in Edit action, the error text of New and of an edit on a page that
//   does not allow it, and what a page action that deletes does when DeleteAllowed is false. TestPage has no member for the standard Delete command.
//   Combinations the compiler rejects (AdditionalSearchTerms together with AdditionalSearchTermsML, an unknown CardPageId) are must-not-compile cases.
// BC versions: 29 (27 and 28 by CI)

codeunit 56428 "LT Z Page Ext Pr InsertAllowed"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Meta(PageId: Integer; Prefix: Text)
    var
        PageMeta: Record "Page Metadata";
    begin
        if not PageMeta.Get(PageId) then begin
            Observer.Observe(Prefix + ' meta', 'not found');
            exit;
        end;
        Observer.Observe(Prefix + ' card page id', Format(PageMeta.CardPageID));
        Observer.Observe(Prefix + ' insert allowed', Format(PageMeta.InsertAllowed));
        Observer.Observe(Prefix + ' modify allowed', Format(PageMeta.ModifyAllowed));
        Observer.Observe(Prefix + ' delete allowed', Format(PageMeta.DeleteAllowed));
    end;

    local procedure Seed()
    var
        R: Record "LT Z Row";
    begin
        R.DeleteAll();
        R.Id := 1;
        R.Name := 'One';
        R.Insert();
        R.Id := 2;
        R.Name := 'Two';
        R.Insert();
    end;


    [TryFunction]
    local procedure TryI1(var P: TestPage "LT Z XI1 Base")
    begin
        P.New();
        P.Id.SetValue(3);
        P.Name.SetValue('Three');
    end;

    [Test]
    procedure ZInsertAllowed_1()
    var
        R: Record "LT Z Row";
        P: TestPage "LT Z XI1 Base";
    begin
        Seed();
        Meta(Page::"LT Z XI1 Base", 'page');
        P.OpenEdit();
        P.First();
        ClearLastError();
        Observer.Observe('new ok', Format(TryI1(P)));
        Observer.ObserveError('new');
        P.Close();
        Observer.Observe('rows', Format(R.Count()));
        Observer.Expect('page card page id', '0');
        Observer.Expect('page insert allowed', 'No');
        Observer.Expect('page modify allowed', 'Yes');
        Observer.Expect('page delete allowed', 'Yes');
        Observer.Expect('new ok', 'No');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT Z XI1 Base, Id = 76106.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryI2(var P: TestPage "LT Z XI2 Base")
    begin
        P.New();
        P.Id.SetValue(3);
        P.Name.SetValue('Three');
    end;

    [Test]
    procedure ZInsertAllowed_2()
    var
        R: Record "LT Z Row";
        P: TestPage "LT Z XI2 Base";
    begin
        Seed();
        Meta(Page::"LT Z XI2 Base", 'page');
        P.OpenEdit();
        P.First();
        ClearLastError();
        Observer.Observe('new ok', Format(TryI2(P)));
        Observer.ObserveError('new');
        P.Close();
        Observer.Observe('rows', Format(R.Count()));
        Observer.Expect('page card page id', '0');
        Observer.Expect('page insert allowed', 'Yes');
        Observer.Expect('page modify allowed', 'Yes');
        Observer.Expect('page delete allowed', 'Yes');
        Observer.Expect('new ok', 'Yes');
        Observer.Expect('new|text', '');
        Observer.Expect('new|code', '');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryI3(var P: TestPage "LT Z XI3 Base")
    begin
        P.New();
        P.Id.SetValue(3);
        P.Name.SetValue('Three');
    end;

    [Test]
    procedure ZInsertAllowed_3()
    var
        R: Record "LT Z Row";
        P: TestPage "LT Z XI3 Base";
    begin
        Seed();
        Meta(Page::"LT Z XI3 Base", 'page');
        P.OpenEdit();
        P.First();
        ClearLastError();
        Observer.Observe('new ok', Format(TryI3(P)));
        Observer.ObserveError('new');
        P.Close();
        Observer.Observe('rows', Format(R.Count()));
        Observer.Expect('page card page id', '0');
        Observer.Expect('page insert allowed', 'Yes');
        Observer.Expect('page modify allowed', 'Yes');
        Observer.Expect('page delete allowed', 'Yes');
        Observer.Expect('new ok', 'Yes');
        Observer.Expect('new|text', '');
        Observer.Expect('new|code', '');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryI4(var P: TestPage "LT Z XI4 Base")
    begin
        P.New();
        P.Id.SetValue(3);
        P.Name.SetValue('Three');
    end;

    [Test]
    procedure ZInsertAllowed_4()
    var
        R: Record "LT Z Row";
        P: TestPage "LT Z XI4 Base";
    begin
        Seed();
        Meta(Page::"LT Z XI4 Base", 'page');
        P.OpenEdit();
        P.First();
        ClearLastError();
        Observer.Observe('new ok', Format(TryI4(P)));
        Observer.ObserveError('new');
        P.Close();
        Observer.Observe('rows', Format(R.Count()));
        Observer.Expect('page card page id', '0');
        Observer.Expect('page insert allowed', 'No');
        Observer.Expect('page modify allowed', 'Yes');
        Observer.Expect('page delete allowed', 'Yes');
        Observer.Expect('new ok', 'No');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT Z XI4 Base, Id = 76109.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;
}
