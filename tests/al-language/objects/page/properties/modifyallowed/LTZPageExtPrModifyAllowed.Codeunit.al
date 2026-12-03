// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 76000, card 76001, log 76002 (pages/lt-z-page-props/ZFixtures.al); pages 76100-76129, page extensions 76130-76159, codeunit 76160
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles corpus issue 617: page extension properties AdditionalSearchTerms(ML), CardPageId, DeleteAllowed, InsertAllowed, ModifyAllowed, PromotedActionCategories(ML).
// Facts: what the Page Metadata table reports for each base page, the page it opens for a built-in Edit action, the error text of New and of an edit on a page that
//   does not allow it, and what a page action that deletes does when DeleteAllowed is false. TestPage has no member for the standard Delete command.
//   Combinations the compiler rejects (AdditionalSearchTerms together with AdditionalSearchTermsML, an unknown CardPageId) are must-not-compile cases.
// BC versions: 29 (27 and 28 by CI)

codeunit 56429 "LT Z Page Ext Pr ModifyAllowed"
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
    local procedure TryM1(var P: TestPage "LT Z XM1 Base")
    begin
        P.Name.SetValue('Changed');
    end;

    [TryFunction]
    local procedure TryCloseM1(var P: TestPage "LT Z XM1 Base")
    begin
        P.Close();
    end;

    [Test]
    procedure ZModifyAllowed_1()
    var
        R: Record "LT Z Row";
        P: TestPage "LT Z XM1 Base";
    begin
        Seed();
        Meta(Page::"LT Z XM1 Base", 'page');
        P.OpenEdit();
        P.First();
        Observer.Observe('name editable', Format(P.Name.Editable()));
        ClearLastError();
        Observer.Observe('edit ok', Format(TryM1(P)));
        Observer.ObserveError('edit');
        ClearLastError();
        Observer.Observe('close ok', Format(TryCloseM1(P)));
        Observer.ObserveError('close');
        R.Get(1);
        Observer.Observe('stored name', R.Name);
        Observer.Expect('page card page id', '0');
        Observer.Expect('page insert allowed', 'Yes');
        Observer.Expect('page modify allowed', 'No');
        Observer.Expect('page delete allowed', 'Yes');
        Observer.Expect('name editable', 'No');
        Observer.Expect('edit ok', 'Yes');
        Observer.Expect('edit|text', '');
        Observer.Expect('edit|code', '');
        Observer.Expect('close ok', 'No');
        Observer.Expect('close|text', 'Page cannot be saved.');
        Observer.Expect('close|code', 'TestWrapped');
        Observer.Expect('stored name', 'One');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryM2(var P: TestPage "LT Z XM2 Base")
    begin
        P.Name.SetValue('Changed');
    end;

    [TryFunction]
    local procedure TryCloseM2(var P: TestPage "LT Z XM2 Base")
    begin
        P.Close();
    end;

    [Test]
    procedure ZModifyAllowed_2()
    var
        R: Record "LT Z Row";
        P: TestPage "LT Z XM2 Base";
    begin
        Seed();
        Meta(Page::"LT Z XM2 Base", 'page');
        P.OpenEdit();
        P.First();
        Observer.Observe('name editable', Format(P.Name.Editable()));
        ClearLastError();
        Observer.Observe('edit ok', Format(TryM2(P)));
        Observer.ObserveError('edit');
        ClearLastError();
        Observer.Observe('close ok', Format(TryCloseM2(P)));
        Observer.ObserveError('close');
        R.Get(1);
        Observer.Observe('stored name', R.Name);
        Observer.Expect('page card page id', '0');
        Observer.Expect('page insert allowed', 'Yes');
        Observer.Expect('page modify allowed', 'Yes');
        Observer.Expect('page delete allowed', 'Yes');
        Observer.Expect('name editable', 'Yes');
        Observer.Expect('edit ok', 'Yes');
        Observer.Expect('edit|text', '');
        Observer.Expect('edit|code', '');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('stored name', 'Changed');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryM3(var P: TestPage "LT Z XM3 Base")
    begin
        P.Name.SetValue('Changed');
    end;

    [TryFunction]
    local procedure TryCloseM3(var P: TestPage "LT Z XM3 Base")
    begin
        P.Close();
    end;

    [Test]
    procedure ZModifyAllowed_3()
    var
        R: Record "LT Z Row";
        P: TestPage "LT Z XM3 Base";
    begin
        Seed();
        Meta(Page::"LT Z XM3 Base", 'page');
        P.OpenEdit();
        P.First();
        Observer.Observe('name editable', Format(P.Name.Editable()));
        ClearLastError();
        Observer.Observe('edit ok', Format(TryM3(P)));
        Observer.ObserveError('edit');
        ClearLastError();
        Observer.Observe('close ok', Format(TryCloseM3(P)));
        Observer.ObserveError('close');
        R.Get(1);
        Observer.Observe('stored name', R.Name);
        Observer.Expect('page card page id', '0');
        Observer.Expect('page insert allowed', 'Yes');
        Observer.Expect('page modify allowed', 'Yes');
        Observer.Expect('page delete allowed', 'Yes');
        Observer.Expect('name editable', 'Yes');
        Observer.Expect('edit ok', 'Yes');
        Observer.Expect('edit|text', '');
        Observer.Expect('edit|code', '');
        Observer.Expect('close ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('stored name', 'Changed');
        Observer.Verify();
    end;


    [TryFunction]
    local procedure TryM4(var P: TestPage "LT Z XM4 Base")
    begin
        P.Name.SetValue('Changed');
    end;

    [TryFunction]
    local procedure TryCloseM4(var P: TestPage "LT Z XM4 Base")
    begin
        P.Close();
    end;

    [Test]
    procedure ZModifyAllowed_4()
    var
        R: Record "LT Z Row";
        P: TestPage "LT Z XM4 Base";
    begin
        Seed();
        Meta(Page::"LT Z XM4 Base", 'page');
        P.OpenEdit();
        P.First();
        Observer.Observe('name editable', Format(P.Name.Editable()));
        ClearLastError();
        Observer.Observe('edit ok', Format(TryM4(P)));
        Observer.ObserveError('edit');
        ClearLastError();
        Observer.Observe('close ok', Format(TryCloseM4(P)));
        Observer.ObserveError('close');
        R.Get(1);
        Observer.Observe('stored name', R.Name);
        Observer.Expect('page card page id', '0');
        Observer.Expect('page insert allowed', 'Yes');
        Observer.Expect('page modify allowed', 'No');
        Observer.Expect('page delete allowed', 'Yes');
        Observer.Expect('name editable', 'No');
        Observer.Expect('edit ok', 'Yes');
        Observer.Expect('edit|text', '');
        Observer.Expect('edit|code', '');
        Observer.Expect('close ok', 'No');
        Observer.Expect('close|text', 'Page cannot be saved.');
        Observer.Expect('close|code', 'TestWrapped');
        Observer.Expect('stored name', 'One');
        Observer.Verify();
    end;
}
