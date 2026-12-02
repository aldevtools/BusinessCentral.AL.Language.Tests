// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), table 76000, card 76001, log 76002 (pages/lt-z-page-props/ZFixtures.al); pages 76100-76129, page extensions 76130-76159, codeunit 76160
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles corpus issue 617: page extension properties AdditionalSearchTerms(ML), CardPageId, DeleteAllowed, InsertAllowed, ModifyAllowed, PromotedActionCategories(ML).
// Facts: what the Page Metadata table reports for each base page, the page it opens for a built-in Edit action, the error text of New and of an edit on a page that
//   does not allow it, and what a page action that deletes does when DeleteAllowed is false. TestPage has no member for the standard Delete command.
//   Combinations the compiler rejects (AdditionalSearchTerms together with AdditionalSearchTermsML, an unknown CardPageId) are must-not-compile cases.
// BC versions: 29 (27 and 28 by CI)

codeunit 56430 "LT Z Page Ext Props CardPageId"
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

    [PageHandler]
    procedure CardHandler(var C: TestPage "LT Z Card")
    begin
        Observer.Observe('card id', C.Id.Value());
        Observer.Observe('card name', C.Name.Value());
        Observer.Observe('card editable', Format(C.Name.Editable()));
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure ZCardPageId_EditOpensTheCard()
    var
        P: TestPage "LT Z XA Base";
    begin
        Seed();
        Meta(Page::"LT Z XA Base", 'ext');
        P.OpenEdit();
        P.First();
        P.Next();
        P.Edit().Invoke();
        P.Close();
        Observer.Expect('ext card page id', '76001');
        Observer.Expect('ext insert allowed', 'Yes');
        Observer.Expect('ext modify allowed', 'Yes');
        Observer.Expect('ext delete allowed', 'Yes');
        Observer.Expect('card id', '2');
        Observer.Expect('card name', 'Two');
        Observer.Expect('card editable', 'Yes');
        Observer.Verify();
    end;
}
