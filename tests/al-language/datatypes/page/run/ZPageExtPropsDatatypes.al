// Split from ZPageExtProps.al (corpus restructure): the tests of this file that belong to datatypes/page/run.

codeunit 50083 "LT Z Page Ext Props Test Types"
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

    [Test]
    procedure ZSearchTermsML_PageRunsUnchanged()
    var
        P: TestPage "LT Z XB Base";
    begin
        Seed();
        Meta(Page::"LT Z XB Base", 'ml');
        P.OpenEdit();
        P.First();
        Observer.Observe('name', P.Name.Value());
        Observer.Observe('name editable', Format(P.Name.Editable()));
        Observer.Observe('delete it visible', Format(P.DeleteIt.Visible()));
        P.Close();
        Observer.Expect('ml card page id', '0');
        Observer.Expect('ml insert allowed', 'Yes');
        Observer.Expect('ml modify allowed', 'Yes');
        Observer.Expect('ml delete allowed', 'Yes');
        Observer.Expect('name', 'One');
        Observer.Expect('name editable', 'Yes');
        Observer.Expect('delete it visible', 'Yes');
        Observer.Verify();
    end;
}
