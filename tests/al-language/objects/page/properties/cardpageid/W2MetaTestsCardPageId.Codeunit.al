// Probe: the Page Metadata, Page Control Field and Page Action virtual tables for page types beyond the thirteen named ones, SourceTableView shapes, declared Visible / Enabled / Editable, and the numbering and nesting of actions.
// Settles: md:350 (other page types, SourceTableView with sorting, order, several conditions), md:351 (spelling of declared Visible / Enabled / Editable, expressions), md:359 (Action Index, Action ID, Parent Action ID, containers, actionrefs, system actions).

codeunit 56397 "W2 Meta Tests CardPageId"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Writer RP (al-runner issue 5758): codeunit 700 "Page Management".GetDefaultCardPageID reads the Page Metadata row of the
    // table's lookup page; here that page has SourceTableView = sorting(<secondary key>) and a CardPageId.
    [Test]
    procedure RP_LookupPageSortedBySecondaryKey_CardPageId()
    var
        Observer: Codeunit "Probe Observer";
        PageManagement: Codeunit "Page Management";
        Meta: Record "Page Metadata";
        TableMeta: Record "Table Metadata";
    begin
        RpObserveMeta(Observer, 'one', Page::"LT RP Meta Sorted List");
        RpObserveMeta(Observer, 'two', Page::"LT RP Meta Sorted Two");
        RpObserveMeta(Observer, 'card', Page::"LT RP Meta Card");
        TableMeta.Get(Database::"LT RP Meta Row");
        Observer.Observe('one_table_lookup', Format(TableMeta.LookupPageID, 0, 9));
        TableMeta.Get(Database::"LT RP Meta Row Two");
        Observer.Observe('two_table_lookup', Format(TableMeta.LookupPageID, 0, 9));
        Observer.Observe('one_default_card', Format(PageManagement.GetDefaultCardPageID(Database::"LT RP Meta Row"), 0, 9));
        Observer.Observe('two_default_card', Format(PageManagement.GetDefaultCardPageID(Database::"LT RP Meta Row Two"), 0, 9));
        Observer.Observe('one_default_lookup', Format(PageManagement.GetDefaultLookupPageID(Database::"LT RP Meta Row"), 0, 9));
        Meta.SetRange(ID, Page::"LT RP Meta Sorted List");
        Observer.Observe('one_filtered_find', Format(Meta.FindFirst()) + '/' + Format(Meta.CardPageID, 0, 9));
        Observer.Expect('one_view', 'SORTING(Field2) ');
        Observer.Expect('one_card', '88387');
        Observer.Expect('one_source', '88385');
        Observer.Expect('one_type', 'List');
        Observer.Expect('one_editable', 'No');
        Observer.Expect('two_view', 'SORTING(Field2,Field1) ORDER(1) ');
        Observer.Expect('two_card', '88390');
        Observer.Expect('two_source', '88389');
        Observer.Expect('two_type', 'List');
        Observer.Expect('two_editable', 'No');
        Observer.Expect('card_view', '');
        Observer.Expect('card_card', '0');
        Observer.Expect('card_source', '88385');
        Observer.Expect('card_type', 'Card');
        Observer.Expect('card_editable', 'Yes');
        Observer.Expect('one_table_lookup', '88386');
        Observer.Expect('two_table_lookup', '88388');
        Observer.Expect('one_default_card', '88387');
        Observer.Expect('two_default_card', '88390');
        Observer.Expect('one_default_lookup', '88386');
        Observer.Expect('one_filtered_find', 'Yes/88387');
        Observer.Verify();
    end;

    local procedure RpObserveMeta(var Observer: Codeunit "Probe Observer"; Name: Text; PageId: Integer)
    var
        Meta: Record "Page Metadata";
    begin
        if not Meta.Get(PageId) then begin
            Observer.Observe(Name, '<no row>');
            exit;
        end;
        Observer.Observe(Name + '_view', Meta.SourceTableView);
        Observer.Observe(Name + '_card', Format(Meta.CardPageID, 0, 9));
        Observer.Observe(Name + '_source', Format(Meta.SourceTable, 0, 9));
        Observer.Observe(Name + '_type', Format(Meta.PageType));
        Observer.Observe(Name + '_editable', Format(Meta.Editable));
    end;
}
