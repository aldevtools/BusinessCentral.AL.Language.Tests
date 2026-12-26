// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-reporthandler-attribute
// Scope: in-scope
// local object: which part of a record argument reaches a report that a [ReportHandler] takes over is what is under test
// Fixtures used: shared Assert (60021); tables 95290 and 95291 of ReportHandlerTakesRun.al; own reports 95006 to 95018 and
//   codeunits 95284 and 95286; layouts ReportHandlerRun* in _fixtures/layouts
// Probe (al-runner issues 6924 and 8084), the second part of ReportHandlerTakesRun.al:
//   - The view of a record argument (direction, key, filter group 2) does not reach the report, for a Record, a Variant
//     and a RecordRef. A MarkedOnly record is the exception: a SaveAs in the handler reads its whole view, with its
//     filters. RunModal and Execute in the handler do not. Marks without MarkedOnly are dropped too.
//   - A SaveAs with a RecordRef argument reads the view of that RecordRef. Report parameters add to the MarkedOnly view.
//     A SetTableView in the handler does not replace it, and Clear of the report variable does not remove it.
//   - A temporary MarkedOnly record, and one of a table without a data item, leave the report unfiltered.
//   - What the handler of a processing-only report does after a filtered record: nothing, SetTableView, a report
//     procedure, Execute, a second RunModal.
//   - A handler that runs its dataset report again is called a second time, and that run ends there.
//   - Report.RunRequestPage and RunRequestPage of a variable call the handler once and return an empty text.
//   - A report with a layout of Type Custom is handed over like the other layouts.
//   - Order_*: a MarkedOnly record, then the handler runs a sequence of SaveAs (S), Clear (C) and SetTableView (V) that
//     ends in a SaveAs: every sequence of up to three steps before it, with and without the request page. It shows which
//     SaveAs still reads the MarkedOnly view, which one refuses because the report has run, and when the request page's
//     OnInit runs. The sequences CS (with and without the page) and SS (without it) are the MarkedOnly_*_ClearSave and
//     SaveTwice tests above them.
//   - Nested_*: the handler runs the report again from inside itself, one or two deep, with the request page of the
//     inner run switched off, switched on or left as it was, under an outer run with and without the page. It shows that
//     the handler is called for every inner run.
//   - Batch*: a processing-only report that declares a layout property, run with its request page on, is handed over like
//     any processing-only report.
// Every log is what BC 28.5 wrote.
// BC versions: 27, 28, 29

codeunit 95284 "RHV Log"
{
    SingleInstance = true;

    var
        Text: TextBuilder;
        Calls: Integer;

    procedure Add(Entry: Text)
    begin
        Text.Append(Entry + ';');
    end;

    procedure Take() Result: Text
    begin
        Result := Text.ToText();
        Text.Clear();
        Calls := 0;
    end;

    procedure NextCall(): Integer
    begin
        Calls += 1;
        exit(Calls);
    end;
}

codeunit 95286 "RHV Report Handler View Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RHV Log";
        Plan: Text;

    // Rows 1, 2, 3 with Qty 30, 10, 20; Other holds one row.
    local procedure Start(var Row: Record "RHR Rec Row")
    var
        Other: Record "RHR Rec Other";
        I: Integer;
        Discard: Text;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to 3 do begin
            Row.Id := I;
            case I of
                1: Row.Qty := 30;
                2: Row.Qty := 10;
                3: Row.Qty := 20;
            end;
            Row.Insert();
        end;
        Other.DeleteAll();
        Other.Id := 7;
        Other.Insert();
        // Report.Run and RunModal stop the transaction when the rows are still uncommitted.
        Commit();
        Row.Reset();
        Discard := Log.Take();
    end;

    [Test]
    [HandlerFunctions('SaveViewPage')]
    procedure RunDataset_Descending_Record()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Ascending(false);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunViewProcPage')]
    procedure RunModalProcessing_Descending_Record()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Ascending(false);
        Report.RunModal(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveViewPage')]
    procedure RunDataset_Descending_Variant()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
    begin
        Start(Row);
        Row.Ascending(false);
        V := Row;
        Report.Run(Report::"RHV Page", false, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunViewProcPage')]
    procedure RunModalProcessing_Descending_Variant()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
    begin
        Start(Row);
        Row.Ascending(false);
        V := Row;
        Report.RunModal(Report::"RHV ProcPage", true, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveViewPage')]
    procedure RunDataset_Descending_RecordRef()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
        Ref: RecordRef;
    begin
        Start(Row);
        Row.Ascending(false);
        Ref.GetTable(Row);
        V := Ref;
        Report.Run(Report::"RHV Page", false, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunViewProcPage')]
    procedure RunModalProcessing_Descending_RecordRef()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
        Ref: RecordRef;
    begin
        Start(Row);
        Row.Ascending(false);
        Ref.GetTable(Row);
        V := Ref;
        Report.RunModal(Report::"RHV ProcPage", true, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveViewPage')]
    procedure RunDataset_SecondKey_Record()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.SetCurrentKey(Qty);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunViewProcPage')]
    procedure RunModalProcessing_SecondKey_Record()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.SetCurrentKey(Qty);
        Report.RunModal(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveViewPage')]
    procedure RunDataset_SecondKey_Variant()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
    begin
        Start(Row);
        Row.SetCurrentKey(Qty);
        V := Row;
        Report.Run(Report::"RHV Page", false, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunViewProcPage')]
    procedure RunModalProcessing_SecondKey_Variant()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
    begin
        Start(Row);
        Row.SetCurrentKey(Qty);
        V := Row;
        Report.RunModal(Report::"RHV ProcPage", true, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveViewPage')]
    procedure RunDataset_SecondKey_RecordRef()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
        Ref: RecordRef;
    begin
        Start(Row);
        Row.SetCurrentKey(Qty);
        Ref.GetTable(Row);
        V := Ref;
        Report.Run(Report::"RHV Page", false, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunViewProcPage')]
    procedure RunModalProcessing_SecondKey_RecordRef()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
        Ref: RecordRef;
    begin
        Start(Row);
        Row.SetCurrentKey(Qty);
        Ref.GetTable(Row);
        V := Ref;
        Report.RunModal(Report::"RHV ProcPage", true, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveViewPage')]
    procedure RunDataset_MarkedOnly_Record()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 1;row 2;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunViewProcPage')]
    procedure RunModalProcessing_MarkedOnly_Record()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.RunModal(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveViewPage')]
    procedure RunDataset_MarkedOnly_Variant()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        V := Row;
        Report.Run(Report::"RHV Page", false, false, V);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 1;row 2;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunViewProcPage')]
    procedure RunModalProcessing_MarkedOnly_Variant()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        V := Row;
        Report.RunModal(Report::"RHV ProcPage", true, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveViewPage')]
    procedure RunDataset_MarkedOnly_RecordRef()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
        Ref: RecordRef;
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Ref.GetTable(Row);
        V := Ref;
        Report.Run(Report::"RHV Page", false, false, V);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 1;row 2;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunViewProcPage')]
    procedure RunModalProcessing_MarkedOnly_RecordRef()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
        Ref: RecordRef;
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Ref.GetTable(Row);
        V := Ref;
        Report.RunModal(Report::"RHV ProcPage", true, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveViewPage')]
    procedure RunDataset_FilterGroup_Record()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.FilterGroup(2);
        Row.SetRange(Id, 2);
        Row.FilterGroup(0);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunViewProcPage')]
    procedure RunModalProcessing_FilterGroup_Record()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.FilterGroup(2);
        Row.SetRange(Id, 2);
        Row.FilterGroup(0);
        Report.RunModal(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveViewPage')]
    procedure RunDataset_FilterGroup_Variant()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
    begin
        Start(Row);
        Row.FilterGroup(2);
        Row.SetRange(Id, 2);
        Row.FilterGroup(0);
        V := Row;
        Report.Run(Report::"RHV Page", false, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunViewProcPage')]
    procedure RunModalProcessing_FilterGroup_Variant()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
    begin
        Start(Row);
        Row.FilterGroup(2);
        Row.SetRange(Id, 2);
        Row.FilterGroup(0);
        V := Row;
        Report.RunModal(Report::"RHV ProcPage", true, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveViewPage')]
    procedure RunDataset_FilterGroup_RecordRef()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
        Ref: RecordRef;
    begin
        Start(Row);
        Row.FilterGroup(2);
        Row.SetRange(Id, 2);
        Row.FilterGroup(0);
        Ref.GetTable(Row);
        V := Ref;
        Report.Run(Report::"RHV Page", false, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunViewProcPage')]
    procedure RunModalProcessing_FilterGroup_RecordRef()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
        Ref: RecordRef;
    begin
        Start(Row);
        Row.FilterGroup(2);
        Row.SetRange(Id, 2);
        Row.FilterGroup(0);
        Ref.GetTable(Row);
        V := Ref;
        Report.RunModal(Report::"RHV ProcPage", true, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveViewPage')]
    procedure RunDataset_Unfiltered_Record()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunViewProcPage')]
    procedure RunModalProcessing_Unfiltered_Record()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.RunModal(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveViewPage')]
    procedure RunDataset_Unfiltered_Variant()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
    begin
        Start(Row);
        V := Row;
        Report.Run(Report::"RHV Page", false, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunViewProcPage')]
    procedure RunModalProcessing_Unfiltered_Variant()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
    begin
        Start(Row);
        V := Row;
        Report.RunModal(Report::"RHV ProcPage", true, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveViewPage')]
    procedure RunDataset_Unfiltered_RecordRef()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
        Ref: RecordRef;
    begin
        Start(Row);
        Ref.GetTable(Row);
        V := Ref;
        Report.Run(Report::"RHV Page", false, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunViewProcPage')]
    procedure RunModalProcessing_Unfiltered_RecordRef()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
        Ref: RecordRef;
    begin
        Start(Row);
        Ref.GetTable(Row);
        V := Ref;
        Report.RunModal(Report::"RHV ProcPage", true, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ActNothing')]
    procedure FilteredRecord_EmptyHandler()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.SetRange(Id, 2);
        Report.RunModal(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ActSetView')]
    procedure FilteredRecord_HandlerSetsAView()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.SetRange(Id, 2);
        Report.RunModal(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Id: 3];predata Row [Id: 3] Id true 1;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ActSetEmptyView')]
    procedure FilteredRecord_HandlerSetsAnUnfilteredView()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.SetRange(Id, 2);
        Report.RunModal(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ActReadView')]
    procedure FilteredRecord_HandlerReadsTheView()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.SetRange(Id, 2);
        Report.RunModal(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;view [] Id true;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ActExecute')]
    procedure FilteredRecord_HandlerExecutes()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.SetRange(Id, 2);
        Report.RunModal(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ActRunTwice')]
    procedure FilteredRecord_HandlerRunsTwice()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.SetRange(Id, 2);
        asserterror Report.RunModal(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('The object has been run. Use the function CLEAR(Report).', GetLastErrorText(), 'error');
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ActSetOther')]
    procedure FilteredRecord_HandlerSetsTheOtherView()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.SetRange(Id, 2);
        Report.RunModal(Report::"RHV ProcTwo", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;predata Other [Id: 9] Id true 0;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ActDatasetOnce')]
    procedure NestedDatasetRunWithoutPage()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.SetRange(Id, 2);
        Report.RunModal(Report::"RHV Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H1;H2;out;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ActNoPageOnce')]
    procedure NestedDatasetRunNoPageDeclared()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.SetRange(Id, 2);
        Report.RunModal(Report::"RHV NoPage", true, false, Row);
        Assert.AreEqual('init;H1;H2;out;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ActDatasetOnce')]
    procedure NestedDatasetRunOuterWithoutPage()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.SetRange(Id, 2);
        Report.RunModal(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H1;H2;out;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('NothingPage')]
    procedure RunRequestPageStatic_Page()
    var
        Row: Record "RHR Rec Row";
        Params: Text;
    begin
        Start(Row);
        Params := Report.RunRequestPage(Report::"RHV Page");
        Assert.AreEqual('init;rp.init;H;/', Log.Take() + '/' + Params, 'log/text');
    end;

    [Test]
    [HandlerFunctions('NothingPage')]
    procedure RunRequestPageVariable_Page()
    var
        Row: Record "RHR Rec Row";
        Rep: Report "RHV Page";
        Params: Text;
    begin
        Start(Row);
        Params := Rep.RunRequestPage();
        Assert.AreEqual('init;rp.init;H;/', Log.Take() + '/' + Params, 'log/text');
    end;

    [Test]
    [HandlerFunctions('NothingNoPage')]
    procedure RunRequestPageStatic_NoPage()
    var
        Row: Record "RHR Rec Row";
        Params: Text;
    begin
        Start(Row);
        Params := Report.RunRequestPage(Report::"RHV NoPage");
        Assert.AreEqual('init;H;/', Log.Take() + '/' + Params, 'log/text');
    end;

    [Test]
    [HandlerFunctions('NothingNoPage')]
    procedure RunRequestPageVariable_NoPage()
    var
        Row: Record "RHR Rec Row";
        Rep: Report "RHV NoPage";
        Params: Text;
    begin
        Start(Row);
        Params := Rep.RunRequestPage();
        Assert.AreEqual('init;H;/', Log.Take() + '/' + Params, 'log/text');
    end;

    [Test]
    [HandlerFunctions('NothingProcNoPage')]
    procedure RunRequestPageStatic_ProcNoPage()
    var
        Row: Record "RHR Rec Row";
        Params: Text;
    begin
        Start(Row);
        Params := Report.RunRequestPage(Report::"RHV ProcNoPage");
        Assert.AreEqual('init;H;/', Log.Take() + '/' + Params, 'log/text');
    end;

    [Test]
    [HandlerFunctions('NothingProcNoPage')]
    procedure RunRequestPageVariable_ProcNoPage()
    var
        Row: Record "RHR Rec Row";
        Rep: Report "RHV ProcNoPage";
        Params: Text;
    begin
        Start(Row);
        Params := Rep.RunRequestPage();
        Assert.AreEqual('init;H;/', Log.Take() + '/' + Params, 'log/text');
    end;

    [Test]
    [HandlerFunctions('NothingProcPage')]
    procedure RunRequestPageStatic_ProcPage()
    var
        Row: Record "RHR Rec Row";
        Params: Text;
    begin
        Start(Row);
        Params := Report.RunRequestPage(Report::"RHV ProcPage");
        Assert.AreEqual('init;rp.init;H;/', Log.Take() + '/' + Params, 'log/text');
    end;

    [Test]
    [HandlerFunctions('NothingProcPage')]
    procedure RunRequestPageVariable_ProcPage()
    var
        Row: Record "RHR Rec Row";
        Rep: Report "RHV ProcPage";
        Params: Text;
    begin
        Start(Row);
        Params := Rep.RunRequestPage();
        Assert.AreEqual('init;rp.init;H;/', Log.Take() + '/' + Params, 'log/text');
    end;

    [Test]
    [HandlerFunctions('NothingWord')]
    procedure RunRequestPageStatic_Word()
    var
        Row: Record "RHR Rec Row";
        Params: Text;
    begin
        Start(Row);
        Params := Report.RunRequestPage(Report::"RHV Word");
        Assert.AreEqual('init;rp.init;H;/', Log.Take() + '/' + Params, 'log/text');
    end;

    [Test]
    [HandlerFunctions('NothingWord')]
    procedure RunRequestPageVariable_Word()
    var
        Row: Record "RHR Rec Row";
        Rep: Report "RHV Word";
        Params: Text;
    begin
        Start(Row);
        Params := Rep.RunRequestPage();
        Assert.AreEqual('init;rp.init;H;/', Log.Take() + '/' + Params, 'log/text');
    end;

    [Test]
    [HandlerFunctions('NothingRdlc')]
    procedure RunRequestPageStatic_Rdlc()
    var
        Row: Record "RHR Rec Row";
        Params: Text;
    begin
        Start(Row);
        Params := Report.RunRequestPage(Report::"RHV Rdlc");
        Assert.AreEqual('init;rp.init;H;/', Log.Take() + '/' + Params, 'log/text');
    end;

    [Test]
    [HandlerFunctions('NothingRdlc')]
    procedure RunRequestPageVariable_Rdlc()
    var
        Row: Record "RHR Rec Row";
        Rep: Report "RHV Rdlc";
        Params: Text;
    begin
        Start(Row);
        Params := Rep.RunRequestPage();
        Assert.AreEqual('init;rp.init;H;/', Log.Take() + '/' + Params, 'log/text');
    end;

    [Test]
    [HandlerFunctions('NothingExcel')]
    procedure RunRequestPageStatic_Excel()
    var
        Row: Record "RHR Rec Row";
        Params: Text;
    begin
        Start(Row);
        Params := Report.RunRequestPage(Report::"RHV Excel");
        Assert.AreEqual('init;rp.init;H;/', Log.Take() + '/' + Params, 'log/text');
    end;

    [Test]
    [HandlerFunctions('NothingExcel')]
    procedure RunRequestPageVariable_Excel()
    var
        Row: Record "RHR Rec Row";
        Rep: Report "RHV Excel";
        Params: Text;
    begin
        Start(Row);
        Params := Rep.RunRequestPage();
        Assert.AreEqual('init;rp.init;H;/', Log.Take() + '/' + Params, 'log/text');
    end;

    [Test]
    [HandlerFunctions('ReadPage')]
    procedure Page_Run_Window_Read_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H;view [] Id true;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure Page_Run_Window_Save_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 1;row 2;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ReadPage')]
    procedure Page_Run_NoWindow_Read_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;view [] Id true;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure Page_Run_NoWindow_Save_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 1;row 2;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ReadProcPage')]
    procedure ProcPage_Run_Window_Read_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;view [] Id true;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunProcPage')]
    procedure ProcPage_Run_Window_Run_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ExecuteProcPage')]
    procedure ProcPage_Run_Window_Execute_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveProcPage')]
    procedure ProcPage_Run_Window_Save_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        asserterror Report.Run(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('Report 95008 is a processing-only report. Output cannot be rendered and saved to a file.', GetLastErrorText(), 'error');
    end;

    [Test]
    [HandlerFunctions('ReadPage')]
    procedure Page_RunModal_Window_Read_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.RunModal(Report::"RHV Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H;view [] Id true;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure Page_RunModal_Window_Save_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.RunModal(Report::"RHV Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 1;row 2;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ReadPage')]
    procedure Page_RunModal_NoWindow_Read_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.RunModal(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;view [] Id true;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure Page_RunModal_NoWindow_Save_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.RunModal(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 1;row 2;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ReadProcPage')]
    procedure ProcPage_RunModal_Window_Read_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.RunModal(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;view [] Id true;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunProcPage')]
    procedure ProcPage_RunModal_Window_Run_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.RunModal(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ExecuteProcPage')]
    procedure ProcPage_RunModal_Window_Execute_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.RunModal(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveProcPage')]
    procedure ProcPage_RunModal_Window_Save_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        asserterror Report.RunModal(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('Report 95008 is a processing-only report. Output cannot be rendered and saved to a file.', GetLastErrorText(), 'error');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure Page_Run_NoWindow_Save_Marked()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure Page_RunModal_Window_Save_Marked()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Report.RunModal(Report::"RHV Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunProcPage')]
    procedure ProcPage_Run_Window_Run_Marked()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Report.Run(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure Page_Run_NoWindow_Save_MarkedAndFilter()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(1);
        Row.Mark(true);
        Row.SetRange(Id, 2, 3);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes, Id: 2..3];predata Row [Marked: Yes, Id: 2..3] Id true 1;row 2;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure Page_RunModal_Window_Save_MarkedAndFilter()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(1);
        Row.Mark(true);
        Row.SetRange(Id, 2, 3);
        Row.MarkedOnly(true);
        Report.RunModal(Report::"RHV Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes, Id: 2..3];predata Row [Marked: Yes, Id: 2..3] Id true 1;row 2;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunProcPage')]
    procedure ProcPage_Run_Window_Run_MarkedAndFilter()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(1);
        Row.Mark(true);
        Row.SetRange(Id, 2, 3);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveNoPage')]
    procedure NoPage_RunModal_NoWindow_Save_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.RunModal(Report::"RHV NoPage", false, false, Row);
        Assert.AreEqual('init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 1;row 2;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveNoPage')]
    procedure NoPage_RunModal_Window_Save_MarkedOnly()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.RunModal(Report::"RHV NoPage", true, false, Row);
        Assert.AreEqual('init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 1;row 2;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure MarkedOnly_Page_Window_Save_Descending()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.Ascending(false);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id false 2;row 3;row 2;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure MarkedOnly_Page_Window_Save_Key()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.SetCurrentKey(Qty);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Qty true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure MarkedOnly_Page_Window_Save_Group()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.FilterGroup(2);
        Row.SetRange(Id, 3);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes, Id: 3];predata Row [Marked: Yes, Id: 3] Id true 1;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure MarkedOnly_Page_Window_Save_NoMarks()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 0;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure MarkedOnly_Page_Window_Save_Temp()
    var
        Row: Record "RHR Rec Row";
        TempRow: Record "RHR Rec Row" temporary;
    begin
        Start(Row);
        TempRow.Id := 2;
        TempRow.Insert();
        TempRow.Mark(true);
        TempRow.SetRange(Id, 2);
        TempRow.MarkedOnly(true);
        Report.Run(Report::"RHV Page", true, false, TempRow);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure MarkedOnly_Page_Window_Save_OtherTable()
    var
        Row: Record "RHR Rec Row";
        Other: Record "RHR Rec Other";
    begin
        Start(Row);
        Other.FindFirst();
        Other.Mark(true);
        Other.MarkedOnly(true);
        Report.Run(Report::"RHV Page", true, false, Other);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure MarkedOnly_Page_NoWindow_Save_Descending()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.Ascending(false);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id false 2;row 3;row 2;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure MarkedOnly_Page_NoWindow_Save_Key()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.SetCurrentKey(Qty);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Qty true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure MarkedOnly_Page_NoWindow_Save_Group()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.FilterGroup(2);
        Row.SetRange(Id, 3);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes, Id: 3];predata Row [Marked: Yes, Id: 3] Id true 1;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure MarkedOnly_Page_NoWindow_Save_NoMarks()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 0;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure MarkedOnly_Page_NoWindow_Save_Temp()
    var
        Row: Record "RHR Rec Row";
        TempRow: Record "RHR Rec Row" temporary;
    begin
        Start(Row);
        TempRow.Id := 2;
        TempRow.Insert();
        TempRow.Mark(true);
        TempRow.SetRange(Id, 2);
        TempRow.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, TempRow);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SavePage')]
    procedure MarkedOnly_Page_NoWindow_Save_OtherTable()
    var
        Row: Record "RHR Rec Row";
        Other: Record "RHR Rec Other";
    begin
        Start(Row);
        Other.FindFirst();
        Other.Mark(true);
        Other.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, Other);
        Assert.AreEqual('init;rp.init;H;pre [];predata Row [] Id true 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SetRowSavePage')]
    procedure MarkedOnly_Page_Window_SetRowSave()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ReadSavePage')]
    procedure MarkedOnly_Page_Window_ReadSave()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H;view [] Id true;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RefSavePage')]
    procedure MarkedOnly_Page_Window_RefSave()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Id: 1..2];predata Row [Id: 1..2] Id true 2;row 1;row 2;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ParamSavePage')]
    procedure MarkedOnly_Page_Window_ParamSave()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H;rp.open;pre [Marked: Yes, Id: 1..2];predata Row [Marked: Yes, Id: 1..2] Id true 1;row 2;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ClearSavePage')]
    procedure MarkedOnly_Page_Window_ClearSave()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SetRowSavePage')]
    procedure MarkedOnly_Page_NoWindow_SetRowSave()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ReadSavePage')]
    procedure MarkedOnly_Page_NoWindow_ReadSave()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;view [] Id true;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RefSavePage')]
    procedure MarkedOnly_Page_NoWindow_RefSave()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Id: 1..2];predata Row [Id: 1..2] Id true 2;row 1;row 2;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ParamSavePage')]
    procedure MarkedOnly_Page_NoWindow_ParamSave()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;rp.open;pre [Marked: Yes, Id: 1..2];predata Row [Marked: Yes, Id: 1..2] Id true 1;row 2;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('ClearSavePage')]
    procedure MarkedOnly_Page_NoWindow_ClearSave()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SetOtherSaveDataTwo')]
    procedure MarkedOnly_DataTwo_Window_SetOtherSave()
    var
        Row: Record "RHR Rec Row";
        Other: Record "RHR Rec Other";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV DataTwo", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;predata Other [Id: 8] Id true 0;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SetOtherSaveDataTwo')]
    procedure MarkedOnly_DataTwo_NoWindow_SetOtherSave()
    var
        Row: Record "RHR Rec Row";
        Other: Record "RHR Rec Other";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV DataTwo", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;predata Other [Id: 8] Id true 0;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('NothingPage')]
    procedure MarkedOnly_Page_NoWindow_Nothing_OtherTable()
    var
        Row: Record "RHR Rec Row";
        Other: Record "RHR Rec Other";
    begin
        Start(Row);
        Other.FindFirst();
        Other.Mark(true);
        Other.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, Other);
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('NothingPage')]
    procedure MarkedOnly_Page_Window_Nothing_OtherTable()
    var
        Row: Record "RHR Rec Row";
        Other: Record "RHR Rec Other";
    begin
        Start(Row);
        Other.FindFirst();
        Other.Mark(true);
        Other.MarkedOnly(true);
        Report.Run(Report::"RHV Page", true, false, Other);
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveTwicePage')]
    procedure MarkedOnly_Page_NoWindow_SaveTwice()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('RunSavePage')]
    procedure MarkedOnly_Page_NoWindow_RunSave()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        asserterror Report.Run(Report::"RHV Page", false, false, Row);
        Assert.AreEqual('The object has been run. Use the function CLEAR(Report).', GetLastErrorText(), 'error');
    end;

    [Test]
    [HandlerFunctions('SaveWord')]
    procedure MarkedOnly_Word_Window_Save()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Word", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveWord')]
    procedure MarkedOnly_Word_NoWindow_Save()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Word", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveRdlc')]
    procedure MarkedOnly_Rdlc_Window_Save()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Rdlc", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveRdlc')]
    procedure MarkedOnly_Rdlc_NoWindow_Save()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Rdlc", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveExcel')]
    procedure MarkedOnly_Excel_Window_Save()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Excel", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('SaveExcel')]
    procedure MarkedOnly_Excel_NoWindow_Save()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Excel", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('NothingCustom')]
    procedure Custom_Run()
    var
        Row: Record "RHR Rec Row";
        Parameters: Text;
    begin
        Start(Row);
        Report.Run(Report::"RHV Custom");
        Assert.AreEqual('init;rp.init;H;[]', Log.Take() + '[' + Parameters + ']', 'what ran');
    end;

    [Test]
    [HandlerFunctions('NothingCustom')]
    procedure Custom_RunModal()
    var
        Row: Record "RHR Rec Row";
        Parameters: Text;
    begin
        Start(Row);
        Report.RunModal(Report::"RHV Custom");
        Assert.AreEqual('init;rp.init;H;[]', Log.Take() + '[' + Parameters + ']', 'what ran');
    end;

    [Test]
    [HandlerFunctions('NothingCustom')]
    procedure Custom_RunNoWindow()
    var
        Row: Record "RHR Rec Row";
        Parameters: Text;
    begin
        Start(Row);
        Report.Run(Report::"RHV Custom", false);
        Assert.AreEqual('init;rp.init;H;[]', Log.Take() + '[' + Parameters + ']', 'what ran');
    end;

    [Test]
    [HandlerFunctions('NothingCustom')]
    procedure Custom_RunVariable()
    var
        Row: Record "RHR Rec Row";
        Rep: Report "RHV Custom";
        Parameters: Text;
    begin
        Start(Row);
        Rep.Run();
        Assert.AreEqual('init;rp.init;H;[]', Log.Take() + '[' + Parameters + ']', 'what ran');
    end;

    [Test]
    [HandlerFunctions('NothingCustom')]
    procedure Custom_RunRequestPage()
    var
        Row: Record "RHR Rec Row";
        Parameters: Text;
    begin
        Start(Row);
        Parameters := Report.RunRequestPage(Report::"RHV Custom");
        Assert.AreEqual('init;rp.init;H;[]', Log.Take() + '[' + Parameters + ']', 'what ran');
    end;

    [Test]
    [HandlerFunctions('NothingCustom')]
    procedure Custom_RunRequestPageVariable()
    var
        Row: Record "RHR Rec Row";
        Rep: Report "RHV Custom";
        Parameters: Text;
    begin
        Start(Row);
        Parameters := Rep.RunRequestPage();
        Assert.AreEqual('init;rp.init;H;[]', Log.Take() + '[' + Parameters + ']', 'what ran');
    end;

    [ReportHandler]
    procedure SaveViewPage(var Rep: Report "RHV Page")
    var
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
    begin
        Log.Add('H');
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        Log.Add('ran');
    end;

    [ReportHandler]
    procedure RunViewProcPage(var Rep: Report "RHV ProcPage")
    begin
        Log.Add('H');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Add('ran');
    end;

    [ReportHandler]
    procedure ActNothing(var Rep: Report "RHV ProcPage")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure ActSetView(var Rep: Report "RHV ProcPage")
    var
        Row: Record "RHR Rec Row";
    begin
        Log.Add('H');
        Row.SetRange(Id, 3);
        Rep.SetTableView(Row);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Add('ran');
    end;

    [ReportHandler]
    procedure ActSetEmptyView(var Rep: Report "RHV ProcPage")
    var
        Row: Record "RHR Rec Row";
    begin
        Log.Add('H');
        Rep.SetTableView(Row);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Add('ran');
    end;

    [ReportHandler]
    procedure ActReadView(var Rep: Report "RHV ProcPage")
    begin
        Log.Add('H');
        Log.Add('view ' + Rep.ViewNow());
    end;

    [ReportHandler]
    procedure ActExecute(var Rep: Report "RHV ProcPage")
    begin
        Log.Add('H');
        Rep.Execute('');
        Log.Add('ran');
    end;

    [ReportHandler]
    procedure ActRunTwice(var Rep: Report "RHV ProcPage")
    begin
        Log.Add('H');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Add('ran');
        Rep.RunModal();
        Log.Add('ran');
    end;

    [ReportHandler]
    procedure ActSetOther(var Rep: Report "RHV ProcTwo")
    var
        Other: Record "RHR Rec Other";
    begin
        Log.Add('H');
        Other.SetRange(Id, 9);
        Rep.SetTableView(Other);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Add('ran');
    end;

    [ReportHandler]
    procedure ActDatasetOnce(var Rep: Report "RHV Page")
    var
        N: Integer;
    begin
        N := Log.NextCall();
        Log.Add('H' + Format(N));
        if N > 1 then begin
            Log.Add('out');
            exit;
        end;
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Add('ran');
    end;

    [ReportHandler]
    procedure ActNoPageOnce(var Rep: Report "RHV NoPage")
    var
        N: Integer;
    begin
        N := Log.NextCall();
        Log.Add('H' + Format(N));
        if N > 1 then begin
            Log.Add('out');
            exit;
        end;
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Add('ran');
    end;

    [ReportHandler]
    procedure NothingPage(var Rep: Report "RHV Page")
    begin
        Log.Add('H');

    end;

    [ReportHandler]
    procedure NothingNoPage(var Rep: Report "RHV NoPage")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure NothingProcNoPage(var Rep: Report "RHV ProcNoPage")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure NothingProcPage(var Rep: Report "RHV ProcPage")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure NothingWord(var Rep: Report "RHV Word")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure NothingRdlc(var Rep: Report "RHV Rdlc")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure NothingExcel(var Rep: Report "RHV Excel")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure SaveNoPage(var Rep: Report "RHV NoPage")
    var
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
    begin
        Log.Add('H');
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        Log.Add('saved');
    end;

    [ReportHandler]
    procedure ReadPage(var Rep: Report "RHV Page")
    begin
        Log.Add('H');
        Log.Add('view ' + Rep.ViewNow());
    end;

    [ReportHandler]
    procedure SavePage(var Rep: Report "RHV Page")
    var
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
    begin
        Log.Add('H');
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        Log.Add('saved');
    end;

    [ReportHandler]
    procedure ExecuteProcPage(var Rep: Report "RHV ProcPage")
    begin
        Log.Add('H');
        Rep.Execute('');
        Log.Add('ran');
    end;

    [ReportHandler]
    procedure ReadProcPage(var Rep: Report "RHV ProcPage")
    begin
        Log.Add('H');
        Log.Add('view ' + Rep.ViewNow());
    end;

    [ReportHandler]
    procedure RunProcPage(var Rep: Report "RHV ProcPage")
    begin
        Log.Add('H');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Add('ran');
    end;

    [ReportHandler]
    procedure SaveProcPage(var Rep: Report "RHV ProcPage")
    var
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
    begin
        Log.Add('H');
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        Log.Add('saved');
    end;

    [ReportHandler]
    procedure NothingCustom(var Rep: Report "RHV Custom")
    begin
        Log.Add('H');

    end;

    [ReportHandler]
    procedure SetOtherSaveDataTwo(var Rep: Report "RHV DataTwo")
    var
        Other: Record "RHR Rec Other";
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
    begin
        Log.Add('H');
        Other.SetRange(Id, 8);
        Rep.SetTableView(Other);
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        Log.Add('saved');
    end;

    [ReportHandler]
    procedure SaveExcel(var Rep: Report "RHV Excel")
    var
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
    begin
        Log.Add('H');
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        Log.Add('saved');
    end;

    [ReportHandler]
    procedure ClearSavePage(var Rep: Report "RHV Page")
    var
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
    begin
        Log.Add('H');
        Clear(Rep);
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        Log.Add('saved');
    end;

    [ReportHandler]
    procedure ParamSavePage(var Rep: Report "RHV Page")
    var
        Row: Record "RHR Rec Row";
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
    begin
        Log.Add('H');
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('<?xml version="1.0" standalone="yes"?><ReportParameters name="RHV Page" id="95006"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(1..2))</DataItem></DataItems></ReportParameters>', ReportFormat::Xml, OutStr);
        Log.Add('saved');
    end;

    [ReportHandler]
    procedure ReadSavePage(var Rep: Report "RHV Page")
    var
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
    begin
        Log.Add('H');
        Log.Add('view ' + Rep.ViewNow());
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        Log.Add('saved');
    end;

    [ReportHandler]
    procedure RefSavePage(var Rep: Report "RHV Page")
    var
        Row: Record "RHR Rec Row";
        Target: Record "RHR Rec Other" temporary;
        Ref: RecordRef;
        OutStr: OutStream;
    begin
        Log.Add('H');
        Row.SetRange(Id, 1, 2);
        Ref.GetTable(Row);
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr, Ref);
        Log.Add('saved');
    end;

    [ReportHandler]
    procedure RunSavePage(var Rep: Report "RHV Page")
    var
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
    begin
        Log.Add('H');
        asserterror Rep.Execute('');
        Log.Add('E ' + GetLastErrorText());
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        Log.Add('saved');
    end;

    [ReportHandler]
    procedure SaveTwicePage(var Rep: Report "RHV Page")
    var
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
    begin
        Log.Add('H');
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        Log.Add('saved');
        if Rep.SaveAs('', ReportFormat::Xml, OutStr) then
            Log.Add('saved twice')
        else
            Log.Add(GetLastErrorText());
    end;

    [ReportHandler]
    procedure SetRowSavePage(var Rep: Report "RHV Page")
    var
        Row: Record "RHR Rec Row";
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
    begin
        Log.Add('H');
        Row.SetRange(Id, 1, 2);
        Rep.SetTableView(Row);
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        Log.Add('saved');
    end;

    [ReportHandler]
    procedure SaveRdlc(var Rep: Report "RHV Rdlc")
    var
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
    begin
        Log.Add('H');
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        Log.Add('saved');
    end;

    [ReportHandler]
    procedure SaveWord(var Rep: Report "RHV Word")
    var
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
    begin
        Log.Add('H');
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        Log.Add('saved');
    end;

    [Test]
    [HandlerFunctions('InnerOffOnce')]
    procedure Nested_Window_Off_Once()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.RunModal(Report::"RHV Page", true, false);
        Assert.AreEqual('init;rp.init;H1;H2;ran1;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InnerOffTwice')]
    procedure Nested_Window_Off_Twice()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.RunModal(Report::"RHV Page", true, false);
        Assert.AreEqual('init;rp.init;H1;H2;H3;ran2;ran1;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InnerOnOnce')]
    procedure Nested_Window_On_Once()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.RunModal(Report::"RHV Page", true, false);
        Assert.AreEqual('init;rp.init;H1;H2;ran1;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InnerOnTwice')]
    procedure Nested_Window_On_Twice()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.RunModal(Report::"RHV Page", true, false);
        Assert.AreEqual('init;rp.init;H1;H2;H3;ran2;ran1;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InnerLeftOnce')]
    procedure Nested_Window_Left_Once()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.RunModal(Report::"RHV Page", true, false);
        Assert.AreEqual('init;rp.init;H1;H2;ran1;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InnerLeftTwice')]
    procedure Nested_Window_Left_Twice()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.RunModal(Report::"RHV Page", true, false);
        Assert.AreEqual('init;rp.init;H1;H2;H3;ran2;ran1;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InnerOffOnce')]
    procedure Nested_NoWindow_Off_Once()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.RunModal(Report::"RHV Page", false, false);
        Assert.AreEqual('init;rp.init;H1;H2;ran1;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InnerOffTwice')]
    procedure Nested_NoWindow_Off_Twice()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.RunModal(Report::"RHV Page", false, false);
        Assert.AreEqual('init;rp.init;H1;H2;H3;ran2;ran1;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InnerOnOnce')]
    procedure Nested_NoWindow_On_Once()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.RunModal(Report::"RHV Page", false, false);
        Assert.AreEqual('init;rp.init;H1;H2;ran1;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InnerOnTwice')]
    procedure Nested_NoWindow_On_Twice()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.RunModal(Report::"RHV Page", false, false);
        Assert.AreEqual('init;rp.init;H1;H2;H3;ran2;ran1;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InnerLeftOnce')]
    procedure Nested_NoWindow_Left_Once()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.RunModal(Report::"RHV Page", false, false);
        Assert.AreEqual('init;rp.init;H1;H2;ran1;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('InnerLeftTwice')]
    procedure Nested_NoWindow_Left_Twice()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.RunModal(Report::"RHV Page", false, false);
        Assert.AreEqual('init;rp.init;H1;H2;H3;ran2;ran1;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_S()
    begin
        RunSteps('S', true, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_SS()
    begin
        RunSteps('SS', true, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_VS()
    begin
        RunSteps('VS', true, 'init;rp.init;H;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_SSS()
    begin
        RunSteps('SSS', true, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_SCS()
    begin
        RunSteps('SCS', true, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_SVS()
    begin
        RunSteps('SVS', true, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;view;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_CSS()
    begin
        RunSteps('CSS', true, 'init;rp.init;H;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_CCS()
    begin
        RunSteps('CCS', true, 'init;rp.init;H;clear;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_CVS()
    begin
        RunSteps('CVS', true, 'init;rp.init;H;clear;init;rp.init;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_VSS()
    begin
        RunSteps('VSS', true, 'init;rp.init;H;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_VCS()
    begin
        RunSteps('VCS', true, 'init;rp.init;H;view;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_VVS()
    begin
        RunSteps('VVS', true, 'init;rp.init;H;view;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_SSSS()
    begin
        RunSteps('SSSS', true, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;The object has been run. Use the function CLEAR(Report).;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_SSCS()
    begin
        RunSteps('SSCS', true, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_SSVS()
    begin
        RunSteps('SSVS', true, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;view;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_SCSS()
    begin
        RunSteps('SCSS', true, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_SCCS()
    begin
        RunSteps('SCCS', true, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;clear;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_SCVS()
    begin
        RunSteps('SCVS', true, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;clear;init;rp.init;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_SVSS()
    begin
        RunSteps('SVSS', true, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;view;The object has been run. Use the function CLEAR(Report).;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_SVCS()
    begin
        RunSteps('SVCS', true, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;view;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_SVVS()
    begin
        RunSteps('SVVS', true, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;view;view;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_CSSS()
    begin
        RunSteps('CSSS', true, 'init;rp.init;H;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_CSCS()
    begin
        RunSteps('CSCS', true, 'init;rp.init;H;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_CSVS()
    begin
        RunSteps('CSVS', true, 'init;rp.init;H;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;view;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_CCSS()
    begin
        RunSteps('CCSS', true, 'init;rp.init;H;clear;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_CCCS()
    begin
        RunSteps('CCCS', true, 'init;rp.init;H;clear;clear;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_CCVS()
    begin
        RunSteps('CCVS', true, 'init;rp.init;H;clear;clear;init;rp.init;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_CVSS()
    begin
        RunSteps('CVSS', true, 'init;rp.init;H;clear;init;rp.init;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_CVCS()
    begin
        RunSteps('CVCS', true, 'init;rp.init;H;clear;init;rp.init;view;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_CVVS()
    begin
        RunSteps('CVVS', true, 'init;rp.init;H;clear;init;rp.init;view;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_VSSS()
    begin
        RunSteps('VSSS', true, 'init;rp.init;H;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_VSCS()
    begin
        RunSteps('VSCS', true, 'init;rp.init;H;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_VSVS()
    begin
        RunSteps('VSVS', true, 'init;rp.init;H;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;view;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_VCSS()
    begin
        RunSteps('VCSS', true, 'init;rp.init;H;view;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_VCCS()
    begin
        RunSteps('VCCS', true, 'init;rp.init;H;view;clear;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_VCVS()
    begin
        RunSteps('VCVS', true, 'init;rp.init;H;view;clear;init;rp.init;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_VVSS()
    begin
        RunSteps('VVSS', true, 'init;rp.init;H;view;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_VVCS()
    begin
        RunSteps('VVCS', true, 'init;rp.init;H;view;view;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_Window_VVVS()
    begin
        RunSteps('VVVS', true, 'init;rp.init;H;view;view;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_S()
    begin
        RunSteps('S', false, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_VS()
    begin
        RunSteps('VS', false, 'init;rp.init;H;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_SSS()
    begin
        RunSteps('SSS', false, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_SCS()
    begin
        RunSteps('SCS', false, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_SVS()
    begin
        RunSteps('SVS', false, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;view;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_CSS()
    begin
        RunSteps('CSS', false, 'init;rp.init;H;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_CCS()
    begin
        RunSteps('CCS', false, 'init;rp.init;H;clear;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_CVS()
    begin
        RunSteps('CVS', false, 'init;rp.init;H;clear;init;rp.init;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_VSS()
    begin
        RunSteps('VSS', false, 'init;rp.init;H;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_VCS()
    begin
        RunSteps('VCS', false, 'init;rp.init;H;view;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_VVS()
    begin
        RunSteps('VVS', false, 'init;rp.init;H;view;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_SSSS()
    begin
        RunSteps('SSSS', false, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;The object has been run. Use the function CLEAR(Report).;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_SSCS()
    begin
        RunSteps('SSCS', false, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_SSVS()
    begin
        RunSteps('SSVS', false, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;view;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_SCSS()
    begin
        RunSteps('SCSS', false, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_SCCS()
    begin
        RunSteps('SCCS', false, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;clear;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_SCVS()
    begin
        RunSteps('SCVS', false, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;clear;init;rp.init;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_SVSS()
    begin
        RunSteps('SVSS', false, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;view;The object has been run. Use the function CLEAR(Report).;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_SVCS()
    begin
        RunSteps('SVCS', false, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;view;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_SVVS()
    begin
        RunSteps('SVVS', false, 'init;rp.init;H;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;view;view;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_CSSS()
    begin
        RunSteps('CSSS', false, 'init;rp.init;H;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_CSCS()
    begin
        RunSteps('CSCS', false, 'init;rp.init;H;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_CSVS()
    begin
        RunSteps('CSVS', false, 'init;rp.init;H;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;view;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_CCSS()
    begin
        RunSteps('CCSS', false, 'init;rp.init;H;clear;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_CCCS()
    begin
        RunSteps('CCCS', false, 'init;rp.init;H;clear;clear;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_CCVS()
    begin
        RunSteps('CCVS', false, 'init;rp.init;H;clear;clear;init;rp.init;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_CVSS()
    begin
        RunSteps('CVSS', false, 'init;rp.init;H;clear;init;rp.init;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_CVCS()
    begin
        RunSteps('CVCS', false, 'init;rp.init;H;clear;init;rp.init;view;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_CVVS()
    begin
        RunSteps('CVVS', false, 'init;rp.init;H;clear;init;rp.init;view;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_VSSS()
    begin
        RunSteps('VSSS', false, 'init;rp.init;H;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_VSCS()
    begin
        RunSteps('VSCS', false, 'init;rp.init;H;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_VSVS()
    begin
        RunSteps('VSVS', false, 'init;rp.init;H;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;view;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_VCSS()
    begin
        RunSteps('VCSS', false, 'init;rp.init;H;view;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_VCCS()
    begin
        RunSteps('VCCS', false, 'init;rp.init;H;view;clear;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_VCVS()
    begin
        RunSteps('VCVS', false, 'init;rp.init;H;view;clear;init;rp.init;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_VVSS()
    begin
        RunSteps('VVSS', false, 'init;rp.init;H;view;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_VVCS()
    begin
        RunSteps('VVCS', false, 'init;rp.init;H;view;view;clear;init;rp.init;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('StepsHandler')]
    procedure Order_NoWindow_VVVS()
    begin
        RunSteps('VVVS', false, 'init;rp.init;H;view;view;view;pre [Marked: Yes];predata Row [Marked: Yes] Id true 2;row 2;row 3;post;saved;');
    end;

    [Test]
    [HandlerFunctions('BatchPreviewHandler')]
    procedure BatchPreview_Static()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.Run(Report::"RHV BatchPreview");
        Log.Add('ran');
        Assert.AreEqual('init;rp.init;H;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('BatchPreviewHandler')]
    procedure BatchPreview_Variable()
    var
        Row: Record "RHR Rec Row";
        Rep: Report "RHV BatchPreview";
    begin
        Start(Row);
        Rep.RunModal();
        Log.Add('ran');
        Assert.AreEqual('init;rp.init;H;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('BatchLinksHandler')]
    procedure BatchLinks_Static()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.Run(Report::"RHV BatchLinks");
        Log.Add('ran');
        Assert.AreEqual('init;rp.init;H;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('BatchLinksHandler')]
    procedure BatchLinks_Variable()
    var
        Row: Record "RHR Rec Row";
        Rep: Report "RHV BatchLinks";
    begin
        Start(Row);
        Rep.RunModal();
        Log.Add('ran');
        Assert.AreEqual('init;rp.init;H;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('BatchLayoutHandler')]
    procedure BatchLayout_Static()
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Report.Run(Report::"RHV BatchLayout");
        Log.Add('ran');
        Assert.AreEqual('init;rp.init;H;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('BatchLayoutHandler')]
    procedure BatchLayout_Variable()
    var
        Row: Record "RHR Rec Row";
        Rep: Report "RHV BatchLayout";
    begin
        Start(Row);
        Rep.RunModal();
        Log.Add('ran');
        Assert.AreEqual('init;rp.init;H;ran;', Log.Take(), 'what ran');
    end;

    local procedure RunSteps(Steps: Text; ReqWindow: Boolean; Expected: Text)
    var
        Row: Record "RHR Rec Row";
    begin
        Start(Row);
        Plan := Steps;
        Row.Get(2);
        Row.Mark(true);
        Row.Get(3);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Report.Run(Report::"RHV Page", ReqWindow, false, Row);
        Assert.AreEqual(Expected, Log.Take(), 'what ran');
    end;

    [ReportHandler]
    procedure InnerOffOnce(var Rep: Report "RHV Page")
    var
        N: Integer;
    begin
        N := Log.NextCall();
        Log.Add('H' + Format(N));
        if N > 1 then
            exit;
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Add('ran' + Format(N));
    end;

    [ReportHandler]
    procedure InnerOffTwice(var Rep: Report "RHV Page")
    var
        N: Integer;
    begin
        N := Log.NextCall();
        Log.Add('H' + Format(N));
        if N > 2 then
            exit;
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Add('ran' + Format(N));
    end;

    [ReportHandler]
    procedure InnerOnOnce(var Rep: Report "RHV Page")
    var
        N: Integer;
    begin
        N := Log.NextCall();
        Log.Add('H' + Format(N));
        if N > 1 then
            exit;
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Log.Add('ran' + Format(N));
    end;

    [ReportHandler]
    procedure InnerOnTwice(var Rep: Report "RHV Page")
    var
        N: Integer;
    begin
        N := Log.NextCall();
        Log.Add('H' + Format(N));
        if N > 2 then
            exit;
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Log.Add('ran' + Format(N));
    end;

    [ReportHandler]
    procedure InnerLeftOnce(var Rep: Report "RHV Page")
    var
        N: Integer;
    begin
        N := Log.NextCall();
        Log.Add('H' + Format(N));
        if N > 1 then
            exit;
        Rep.RunModal();
        Log.Add('ran' + Format(N));
    end;

    [ReportHandler]
    procedure InnerLeftTwice(var Rep: Report "RHV Page")
    var
        N: Integer;
    begin
        N := Log.NextCall();
        Log.Add('H' + Format(N));
        if N > 2 then
            exit;
        Rep.RunModal();
        Log.Add('ran' + Format(N));
    end;

    [ReportHandler]
    procedure BatchPreviewHandler(var Rep: Report "RHV BatchPreview")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure BatchLinksHandler(var Rep: Report "RHV BatchLinks")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure BatchLayoutHandler(var Rep: Report "RHV BatchLayout")
    begin
        Log.Add('H');
    end;

    // Runs the steps of Plan in order: S = SaveAs, C = Clear, V = SetTableView with a filter on row 1.
    [ReportHandler]
    procedure StepsHandler(var Rep: Report "RHV Page")
    var
        Row: Record "RHR Rec Row";
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
        I: Integer;
        Saved: Boolean;
    begin
        Log.Add('H');
        Row.SetRange(Id, 1);
        Target.Data.CreateOutStream(OutStr);
        for I := 1 to StrLen(Plan) do
            case Plan[I] of
                'S':
                    begin
                        if Saved then begin
                            if Rep.SaveAs('', ReportFormat::Xml, OutStr) then
                                Log.Add('again')
                            else
                                Log.Add(GetLastErrorText());
                        end else begin
                            Rep.SaveAs('', ReportFormat::Xml, OutStr);
                            Log.Add('saved');
                        end;
                        Saved := true;
                    end;
                'C':
                    begin
                        Clear(Rep);
                        Log.Add('clear');
                        Saved := false;
                    end;
                'V':
                    begin
                        Rep.SetTableView(Row);
                        Log.Add('view');
                    end;
            end;
    end;
}

report 95006 "RHV Page"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHR Rec Row")
        {
            column(Id_Row; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rp.open');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    procedure ViewNow(): Text
    begin
        exit('[' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9));
    end;

    var
        Log: Codeunit "RHV Log";
}

report 95007 "RHV NoPage"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHR Rec Row")
        {
            column(Id_Row; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHV Log";
}

report 95008 "RHV ProcPage"
{
    UsageCategory = None;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "RHR Rec Row")
        {
            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rp.open');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    procedure ViewNow(): Text
    begin
        exit('[' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9));
    end;

    var
        Log: Codeunit "RHV Log";
}

report 95009 "RHV ProcNoPage"
{
    UsageCategory = None;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "RHR Rec Row")
        {
            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHV Log";
}

report 95010 "RHV ProcTwo"
{
    UsageCategory = None;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "RHR Rec Row")
        {
            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
        dataitem(Other; "RHR Rec Other")
        {
            trigger OnPreDataItem()
            begin
                Log.Add('predata Other [' + Other.GetFilters() + '] ' + Other.CurrentKey() + ' ' + Format(Other.Ascending(), 0, 9) + ' ' + Format(Other.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Other.Id));
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rp.open');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHV Log";
}

report 95011 "RHV Word"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "RHR Rec Row")
        {
            column(Number; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rp.open');
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = Word;
            LayoutFile = './_fixtures/layouts/ReportHandlerRunWord.docx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHV Log";
}

report 95012 "RHV Rdlc"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "RHR Rec Row")
        {
            column(Number; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rp.open');
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = RDLC;
            LayoutFile = './_fixtures/layouts/ReportHandlerRunRdlc.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHV Log";
}

report 95013 "RHV Excel"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "RHR Rec Row")
        {
            column(Number; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rp.open');
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = Excel;
            LayoutFile = './_fixtures/layouts/ReportHandlerRunExcel.xlsx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHV Log";
}

report 95014 "RHV Custom"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "RHR Rec Row")
        {
            column(Number; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rp.open');
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = Custom;
            MimeType = 'reportlayout/txt';
            LayoutFile = './_fixtures/layouts/ReportHandlerRunCustom.txt';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHV Log";
}

report 95015 "RHV DataTwo"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHR Rec Row")
        {
            column(Id_Row; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Row [' + Row.GetFilters() + '] ' + Row.CurrentKey() + ' ' + Format(Row.Ascending(), 0, 9) + ' ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
        dataitem(Other; "RHR Rec Other")
        {
            column(Id_Other; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata Other [' + Other.GetFilters() + '] ' + Other.CurrentKey() + ' ' + Format(Other.Ascending(), 0, 9) + ' ' + Format(Other.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Other.Id));
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rp.open');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHV Log";
}

report 95016 "RHV BatchPreview"
{
    UsageCategory = None;
    ProcessingOnly = true;
    PreviewMode = PrintLayout;

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "RHV Log";
}

report 95017 "RHV BatchLinks"
{
    UsageCategory = None;
    ProcessingOnly = true;
    EnableHyperlinks = true;

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "RHV Log";
}

report 95018 "RHV BatchLayout"
{
    UsageCategory = None;
    ProcessingOnly = true;
    DefaultLayout = RDLC;

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "RHV Log";
}
