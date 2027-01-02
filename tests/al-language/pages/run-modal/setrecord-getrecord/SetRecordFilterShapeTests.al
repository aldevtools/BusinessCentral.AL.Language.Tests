// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setrecord-method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler, a PageHandler and Trap.
// Fixtures used: SetRecordGetRecordObjects.al, Library Assert.
// Area: what a page shows of the filters, the key and the order of the record given to SetRecord, without SetTableView.
// 'at' is the row the page opens on; 'rows' is the walk with Next from there ('from first': after First()).
// Measured on BC 27.5, 28.5 and 29.0, same values on all three.
// local object: the page shapes are what the tests check
// BC versions: 27.5, 28.5, 29.0

codeunit 94705 "SGR Filter Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Data: Codeunit "SGR Data";
        Step: Text;
        Seen: Text;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        Assert.AreEqual(Expected, Actual, 'BC value');
    end;

    // Group: '0', '2' or 'both'.
    local procedure FilteredRow(var R: Record "SGR Row"; Group: Text)
    begin
        Data.TwoGroups(R);
        Seen := '-';
        Step := 'filters';
        case Group of
            '0':
                R.SetRange(Grp, 'C');
            '2':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Grp, 'C');
                    R.FilterGroup(0);
                end;
            'both':
                begin
                    R.SetFilter("Code", 'A|B');
                    R.FilterGroup(2);
                    R.SetRange(Grp, 'C');
                    R.FilterGroup(0);
                end;
        end;
    end;

    local procedure ListFilters(Group: Text): Text
    var
        R: Record "SGR Row";
        Pg: Page "SGR List";
    begin
        FilteredRow(R, Group);
        Pg.SetRecord(R);
        Pg.LookupMode(true);
        Pg.RunModal();
        exit(Seen);
    end;

    local procedure WorksheetFilters(Group: Text): Text
    var
        R: Record "SGR Row";
        Pg: Page "SGR Worksheet";
    begin
        FilteredRow(R, Group);
        Pg.SetRecord(R);
        Pg.LookupMode(true);
        Pg.RunModal();
        exit(Seen);
    end;

    // Grp: the group the filter of the record keeps; 'C' shows row A, 'Z' hides it.
    local procedure DocumentCell(Grp: Text; What: Text): Text
    var
        R: Record "SGR Row";
        Pg: Page "SGR Document";
    begin
        Data.TwoGroups(R);
        Seen := '-';
        Step := What;
        R.SetRange(Grp, CopyStr(Grp, 1, 10));
        Pg.SetRecord(R);
        Pg.LookupMode(true);
        Pg.RunModal();
        exit(Seen);
    end;

    local procedure ListPlusCell(Grp: Text; What: Text): Text
    var
        R: Record "SGR Row";
        Pg: Page "SGR ListPlus";
    begin
        Data.TwoGroups(R);
        Seen := '-';
        Step := What;
        R.SetRange(Grp, CopyStr(Grp, 1, 10));
        Pg.SetRecord(R);
        Pg.LookupMode(true);
        Pg.RunModal();
        exit(Seen);
    end;

    local procedure RunCell(Grp: Text): Text
    var
        R: Record "SGR Row";
        Pg: Page "SGR List";
    begin
        Data.TwoGroups(R);
        Seen := '-';
        R.SetRange(Grp, CopyStr(Grp, 1, 10));
        Pg.SetRecord(R);
        Pg.Run();
        exit(Seen);
    end;

    local procedure TrapCell(Grp: Text): Text
    var
        R: Record "SGR Row";
        Pg: Page "SGR List";
        P: TestPage "SGR List";
    begin
        Data.TwoGroups(R);
        R.SetRange(Grp, CopyStr(Grp, 1, 10));
        Pg.SetRecord(R);
        P.Trap();
        Pg.Run();
        Seen := 'at=' + P."Code".Value() + ';rows=' + P."Code".Value();
        while P.Next() do
            Seen += P."Code".Value();
        P.Close();
        exit(Seen);
    end;

    local procedure OrderCell(Ascend: Boolean; ByName: Boolean; WithView: Boolean): Text
    var
        R: Record "SGR Row";
        Pg: Page "SGR List";
    begin
        Data.NamedOutOfOrder(R);
        Seen := '-';
        Step := 'order';
        if ByName then
            R.SetCurrentKey(Name);
        R.Ascending(Ascend);
        if WithView then
            Pg.SetTableView(R);
        Pg.SetRecord(R);
        Pg.LookupMode(true);
        Pg.RunModal();
        exit(Seen);
    end;

    [Test]
    [HandlerFunctions('HandleList')]
    procedure List_GetFilters_Group0()
    begin
        // [SCENARIO] A list given a record with a filter in group 0 by SetRecord has no filter on Rec.
        Check('open:g0=[]g2=[];action:g0=[]g2=[]', ListFilters('0'));
    end;

    [Test]
    [HandlerFunctions('HandleList')]
    procedure List_GetFilters_Group2()
    begin
        // [SCENARIO] A list given a record with a filter in group 2 by SetRecord has no filter on Rec.
        Check('open:g0=[]g2=[];action:g0=[]g2=[]', ListFilters('2'));
    end;

    [Test]
    [HandlerFunctions('HandleList')]
    procedure List_GetFilters_BothGroups()
    begin
        // [SCENARIO] A list given a record with filters in groups 0 and 2 by SetRecord has no filter on Rec.
        Check('open:g0=[]g2=[];action:g0=[]g2=[]', ListFilters('both'));
    end;

    [Test]
    [HandlerFunctions('HandleWorksheet')]
    procedure Worksheet_GetFilters_Group0()
    begin
        // [SCENARIO] A worksheet given a record with a filter in group 0 by SetRecord has no filter on Rec.
        Check('open:g0=[]g2=[];action:g0=[]g2=[]', WorksheetFilters('0'));
    end;

    [Test]
    [HandlerFunctions('HandleWorksheet')]
    procedure Worksheet_GetFilters_Group2()
    begin
        // [SCENARIO] A worksheet given a record with a filter in group 2 by SetRecord has no filter on Rec.
        Check('open:g0=[]g2=[];action:g0=[]g2=[]', WorksheetFilters('2'));
    end;

    [Test]
    [HandlerFunctions('HandleWorksheet')]
    procedure Worksheet_GetFilters_Both()
    begin
        // [SCENARIO] A worksheet given a record with filters in groups 0 and 2 by SetRecord has no filter on Rec.
        Check('open:g0=[]g2=[];action:g0=[]g2=[]', WorksheetFilters('both'));
    end;

    [Test]
    [HandlerFunctions('HandleList')]
    procedure List_Order_SecondKey()
    begin
        // [SCENARIO] SetRecord alone with a record sorted by the second key: the list keeps the primary key order.
        Check('at=C;from first=ABC', OrderCell(true, true, false));
    end;

    [Test]
    [HandlerFunctions('HandleList')]
    procedure List_Order_Descending()
    begin
        // [SCENARIO] SetRecord alone with a descending record: the list stays ascending.
        Check('at=C;from first=ABC', OrderCell(false, false, false));
    end;

    [Test]
    [HandlerFunctions('HandleList')]
    procedure List_Order_DescendingView()
    begin
        // [SCENARIO] SetTableView and SetRecord with a descending record: the list is descending.
        Check('at=C;from first=CBA', OrderCell(false, false, true));
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure Document_HiddenRow_Next()
    begin
        // [SCENARIO] Document page, the filter of the record hides its own row: the page opens on it and walks all rows.
        Check('at=A;rows=ABZ', DocumentCell('Z', 'walk'));
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure Document_ShownRow_Next()
    begin
        // [SCENARIO] Document page, the filter of the record shows its row: Next also reaches the row outside it.
        Check('at=A;rows=ABZ', DocumentCell('C', 'walk'));
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure Document_GetFilters()
    begin
        // [SCENARIO] A document page given a filtered record by SetRecord has no filter on Rec.
        Check('open:g0=[]g2=[];action:g0=[]g2=[]', DocumentCell('C', 'filters'));
    end;

    [Test]
    [HandlerFunctions('HandleListPlus')]
    procedure ListPlus_HiddenRow_Next()
    begin
        // [SCENARIO] ListPlus page, the filter of the record hides its own row: the page opens on it and walks all rows.
        Check('at=A;rows=ABZ', ListPlusCell('Z', 'walk'));
    end;

    [Test]
    [HandlerFunctions('HandleListPlus')]
    procedure ListPlus_ShownRow_Next()
    begin
        // [SCENARIO] ListPlus page, the filter of the record shows its row: Next also reaches the row outside it.
        Check('at=A;rows=ABZ', ListPlusCell('C', 'walk'));
    end;

    [Test]
    [HandlerFunctions('HandleListPlus')]
    procedure ListPlus_GetFilters()
    begin
        // [SCENARIO] A ListPlus page given a filtered record by SetRecord has no filter on Rec.
        Check('open:g0=[]g2=[];action:g0=[]g2=[]', ListPlusCell('C', 'filters'));
    end;

    [Test]
    [HandlerFunctions('HandleRunList')]
    procedure List_Run_HiddenRow_Next()
    begin
        // [SCENARIO] List run by Run, the filter of the record hides its own row: the page opens on it and walks all rows.
        Check('at=A;rows=ABZ', RunCell('Z'));
    end;

    [Test]
    [HandlerFunctions('HandleRunList')]
    procedure List_Run_ShownRow_Next()
    begin
        // [SCENARIO] List run by Run, the filter of the record shows its row: Next also reaches the row outside it.
        Check('at=A;rows=ABZ', RunCell('C'));
    end;

    [Test]
    procedure List_Trap_HiddenRow_Next()
    begin
        // [SCENARIO] List trapped from Run, the filter of the record hides its own row: the page opens on it and walks all rows.
        Check('at=A;rows=ABZ', TrapCell('Z'));
    end;

    [Test]
    procedure List_Trap_ShownRow_Next()
    begin
        // [SCENARIO] List trapped from Run, the filter of the record shows its row: Next also reaches the row outside it.
        Check('at=A;rows=ABZ', TrapCell('C'));
    end;

    // Which rows the MarkOnly action of a list marks when SetRecord got a filtered record.
    [Test]
    [HandlerFunctions('HandleList')]
    procedure List_MarkOnlyAction_Rows()
    var
        R: Record "SGR Row";
        Pg: Page "SGR List";
    begin
        // [SCENARIO] An action that marks every row of Rec also marks the row outside the filter of the record set.
        Data.TwoGroups(R);
        Seen := '-';
        Step := 'mark';
        R.SetRange(Grp, 'C');
        Pg.SetRecord(R);
        Pg.LookupMode(true);
        Pg.RunModal();
        Check('rows=ABZ', Seen);
    end;

    [ModalPageHandler]
    procedure HandleList(var P: TestPage "SGR List")
    begin
        case Step of
            'filters':
                begin
                    P.ReadFilters.Invoke();
                    Seen := 'open:' + P.OpenFilters.Value() + ';action:' + P.ActionFilters.Value();
                end;
            'order':
                begin
                    Seen := 'at=' + P."Code".Value() + ';from first=';
                    P.First();
                    Seen += P."Code".Value();
                    while P.Next() do
                        Seen += P."Code".Value();
                end;
            'mark':
                begin
                    P.MarkOnly.Invoke();
                    P.First();
                    Seen := 'rows=' + P."Code".Value();
                    while P.Next() do
                        Seen += P."Code".Value();
                end;
        end;
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleWorksheet(var P: TestPage "SGR Worksheet")
    begin
        P.ReadFilters.Invoke();
        Seen := 'open:' + P.OpenFilters.Value() + ';action:' + P.ActionFilters.Value();
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleDocument(var P: TestPage "SGR Document")
    begin
        if Step = 'filters' then begin
            P.ReadFilters.Invoke();
            Seen := 'open:' + P.OpenFilters.Value() + ';action:' + P.ActionFilters.Value();
        end else begin
            Seen := 'at=' + P."Code".Value() + ';rows=' + P."Code".Value();
            while P.Next() do
                Seen += P."Code".Value();
        end;
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleListPlus(var P: TestPage "SGR ListPlus")
    begin
        if Step = 'filters' then begin
            P.ReadFilters.Invoke();
            Seen := 'open:' + P.OpenFilters.Value() + ';action:' + P.ActionFilters.Value();
        end else begin
            Seen := 'at=' + P."Code".Value() + ';rows=' + P."Code".Value();
            while P.Next() do
                Seen += P."Code".Value();
        end;
        P.Cancel().Invoke();
    end;

    [PageHandler]
    procedure HandleRunList(var P: TestPage "SGR List")
    begin
        Seen := 'at=' + P."Code".Value() + ';rows=' + P."Code".Value();
        while P.Next() do
            Seen += P."Code".Value();
        P.Close();
    end;
}
