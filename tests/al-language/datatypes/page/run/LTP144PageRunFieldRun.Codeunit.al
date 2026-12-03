// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), own table 74810, pages 74800 and 74801
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Page.Run(Page, Rec, Field) and Page.RunModal(Page, Rec, Field) under a PageHandler / ModalPageHandler: what the handler sees through the TestPage
// (current record, field values, Editable and Visible of fields, returned Action, record after the call); the focus control is not observable.
// BC versions: 29 (27 and 28 by CI)

codeunit 56320 "LT P144 Page Run Field Run"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Row: Record "LT P144 Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Code := 'A';
        Row.Name := 'Alpha';
        Row.Qty := 1;
        Row.Insert();
        Row.Code := 'B';
        Row.Name := 'Beta';
        Row.Qty := 2;
        Row.Insert();
        Row.Code := 'C';
        Row.Name := 'Gamma';
        Row.Qty := 3;
        Row.Insert();
    end;

    local procedure ObserveList(Prefix: Text; var ListPage: TestPage "LT P144 Row List")
    begin
        Observer.Observe(Prefix + 'code', ListPage.Code.Value);
        Observer.Observe(Prefix + 'name', ListPage.Name.Value);
        Observer.Observe(Prefix + 'qty', ListPage.Qty.Value);
        Observer.Observe(Prefix + 'name_editable', Format(ListPage.Name.Editable()));
        Observer.Observe(Prefix + 'qty_editable', Format(ListPage.Qty.Editable()));
        Observer.Observe(Prefix + 'hidden_visible', Format(ListPage.Hidden.Visible()));
        Observer.Observe(Prefix + 'name_visible', Format(ListPage.Name.Visible()));
    end;

    local procedure ObserveCard(Prefix: Text; var CardPage: TestPage "LT P144 Row Card")
    begin
        Observer.Observe(Prefix + 'code', CardPage.Code.Value);
        Observer.Observe(Prefix + 'name', CardPage.Name.Value);
        Observer.Observe(Prefix + 'qty', CardPage.Qty.Value);
        Observer.Observe(Prefix + 'name_editable', Format(CardPage.Name.Editable()));
        Observer.Observe(Prefix + 'qty_editable', Format(CardPage.Qty.Editable()));
        Observer.Observe(Prefix + 'hidden_visible', Format(CardPage.Hidden.Visible()));
    end;

    [PageHandler]
    procedure ListRunHandler(var ListPage: TestPage "LT P144 Row List")
    var
        n: Integer;
    begin
        ObserveList('h_', ListPage);
        n := 0;
        if ListPage.First() then
            repeat
                n += 1;
            until not ListPage.Next();
        Observer.Observe('h_rows', Format(n));
    end;

    [PageHandler]
    procedure CardRunHandler(var CardPage: TestPage "LT P144 Row Card")
    begin
        ObserveCard('h_', CardPage);
    end;

    [Test]
    [HandlerFunctions('ListRunHandler')]
    procedure P144_PageRun_ListWithField()
    var
        Row: Record "LT P144 Row";
    begin
        Seed();
        Row.Get('B');
        asserterror Page.Run(Page::"LT P144 Row List", Row, Row.Name);
        Observer.ObserveError('af182');
        Observer.Expect('h_code', 'B');
        Observer.Expect('h_name', 'Beta');
        Observer.Expect('h_qty', '2');
        Observer.Expect('h_name_editable', 'Yes');
        Observer.Expect('h_qty_editable', 'No');
        Observer.Expect('af182|text', 'The field with ID = n is not found on the page.');
        Observer.Expect('af182|code', 'TestFieldNotFound');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListRunHandler')]
    procedure P144_PageRun_ListWithQtyField()
    var
        Row: Record "LT P144 Row";
    begin
        Seed();
        Row.Get('B');
        asserterror Page.Run(Page::"LT P144 Row List", Row, Row.Qty);
        Observer.ObserveError('af195');
        Observer.Expect('h_code', 'B');
        Observer.Expect('h_name', 'Beta');
        Observer.Expect('h_qty', '2');
        Observer.Expect('h_name_editable', 'Yes');
        Observer.Expect('h_qty_editable', 'No');
        Observer.Expect('af195|text', 'The field with ID = n is not found on the page.');
        Observer.Expect('af195|code', 'TestFieldNotFound');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListRunHandler')]
    procedure P144_PageRun_ListWithoutField()
    var
        Row: Record "LT P144 Row";
    begin
        Seed();
        Row.Get('B');
        asserterror Page.Run(Page::"LT P144 Row List", Row);
        Observer.ObserveError('af208');
        Observer.Expect('h_code', 'B');
        Observer.Expect('h_name', 'Beta');
        Observer.Expect('h_qty', '2');
        Observer.Expect('h_name_editable', 'Yes');
        Observer.Expect('h_qty_editable', 'No');
        Observer.Expect('af208|text', 'The field with ID = n is not found on the page.');
        Observer.Expect('af208|code', 'TestFieldNotFound');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListRunHandler')]
    procedure P144_PageRun_FilteredRecordWithField()
    var
        Row: Record "LT P144 Row";
    begin
        Seed();
        Row.SetFilter(Qty, '>=2');
        Row.FindFirst();
        asserterror Page.Run(Page::"LT P144 Row List", Row, Row.Name);
        Observer.ObserveError('af222');
        Observer.Observe('rec_filter_after', Row.GetFilters());
        Observer.Expect('h_code', 'B');
        Observer.Expect('h_name', 'Beta');
        Observer.Expect('h_qty', '2');
        Observer.Expect('h_name_editable', 'Yes');
        Observer.Expect('h_qty_editable', 'No');
        Observer.Expect('af222|text', 'The field with ID = n is not found on the page.');
        Observer.Expect('af222|code', 'TestFieldNotFound');
        Observer.Expect('rec_filter_after', 'Qty: >=2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardRunHandler')]
    procedure P144_PageRun_CardWithField()
    var
        Row: Record "LT P144 Row";
    begin
        Seed();
        Row.Get('C');
        asserterror Page.Run(Page::"LT P144 Row Card", Row, Row.Name);
        Observer.ObserveError('af236');
        Observer.Expect('h_code', 'C');
        Observer.Expect('h_name', 'Gamma');
        Observer.Expect('h_qty', '3');
        Observer.Expect('h_name_editable', 'Yes');
        Observer.Expect('h_qty_editable', 'No');
        Observer.Expect('af236|text', 'The field with ID = n is not found on the page.');
        Observer.Expect('af236|code', 'TestFieldNotFound');
        Observer.Verify();
    end;
}
