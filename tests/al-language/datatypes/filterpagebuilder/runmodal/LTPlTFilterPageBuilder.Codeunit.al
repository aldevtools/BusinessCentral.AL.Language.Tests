// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-data-type
// Scope: in-scope
// Fixtures used: table 74209 "LT PlT Row" (PlTRow.Table.al), self-contained codeunit 74212 (the handlers observe through the codeunit-level observer)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Members: FilterPageBuilder.AddTable, AddRecord, AddField, AddFieldNo, PageCaption, Count, Name, GetView, SetView, RunModal with a [FilterPageHandler].
// BC versions: 29 (27 and 28 by CI)

codeunit 74212 "LT PlT FilterPageBuilder"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [FilterPageHandler]
    procedure AcceptAndObserve(var Rec: RecordRef): Boolean
    begin
        Observer.Observe('h_table_is_row', Format(Rec.Number() = Database::"LT PlT Row"));
        Observer.Observe('h_view', Rec.GetView());
        Observer.Observe('h_view_no_names', Rec.GetView(false));
        exit(true);
    end;

    [FilterPageHandler]
    procedure Cancel(var Rec: RecordRef): Boolean
    begin
        Rec.SetView('WHERE(No.=CONST(7))');
        exit(false);
    end;

    [FilterPageHandler]
    procedure SetFilters(var Rec: RecordRef): Boolean
    begin
        Rec.SetView('SORTING(No.) WHERE(No.=FILTER(2..5),Name=CONST(abc))');
        exit(true);
    end;

    [FilterPageHandler]
    procedure SetBadView(var Rec: RecordRef): Boolean
    begin
        Rec.SetView('WHERE(Nope=CONST(1))');
        exit(true);
    end;

    [Test]
    [HandlerFunctions('AcceptAndObserve')]
    procedure RunModal_Accept()
    var
        Fpb: FilterPageBuilder;
    begin
        Fpb.AddTable('Rows', Database::"LT PlT Row");
        Fpb.PageCaption := 'Pick rows';
        Observer.Observe('run', Format(Fpb.RunModal()));
        Observer.Expect('h_table_is_row', 'Yes');
        Observer.Expect('h_view', 'VERSION(1) SORTING(No.)');
        Observer.Expect('h_view_no_names', 'VERSION(1) SORTING(Field1)');
        Observer.Expect('run', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Cancel')]
    procedure RunModal_CancelKeepsSetView()
    var
        Fpb: FilterPageBuilder;
    begin
        Fpb.AddTable('Rows', Database::"LT PlT Row");
        Observer.Observe('run', Format(Fpb.RunModal()));
        Observer.Observe('view_after_cancel', Fpb.GetView('Rows'));
        Observer.Expect('run', 'No');
        Observer.Expect('view_after_cancel', 'VERSION(1) SORTING(No.) WHERE(No.=FILTER(7))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SetFilters')]
    procedure RunModal_HandlerSetsView()
    var
        Fpb: FilterPageBuilder;
        Row: Record "LT PlT Row";
    begin
        Fpb.AddTable('Rows', Database::"LT PlT Row");
        Observer.Observe('run', Format(Fpb.RunModal()));
        Observer.Observe('view', Fpb.GetView('Rows'));
        Row.SetView(Fpb.GetView('Rows'));
        Observer.Observe('applied_filter_no', Row.GetFilter("No."));
        Observer.Observe('applied_filter_name', Row.GetFilter(Name));
        Observer.Expect('run', 'Yes');
        Observer.Expect('view', 'VERSION(1) SORTING(No.) WHERE(No.=FILTER(2..5),Name=FILTER(abc))');
        Observer.Expect('applied_filter_no', '2..5');
        Observer.Expect('applied_filter_name', 'abc');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SetBadView')]
    procedure RunModal_HandlerSetsBadView()
    var
        Fpb: FilterPageBuilder;
    begin
        Fpb.AddTable('Rows', Database::"LT PlT Row");
        Fpb.RunModal();
        Observer.Observe('bad_view', 'no error');
        Observer.Expect('bad_view', 'no error');
        Observer.Verify();
    end;
}
