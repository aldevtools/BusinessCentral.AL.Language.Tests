// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-execute-method
// Scope: in-scope
// Fixtures: ParamSortingObjects.al (tables 95545-95547, log codeunit 95545, reports 95545-95555)
// Probe: standalone app on BC 28.5 (2026-12-31, al-runner 12729); every literal below is what the service tier produced.
// Facts: which key and direction a data item gets from SORTING / ORDER in <DataItem name="..">VIEW</DataItem> of the request
//   page parameters, against the data item's DataItemTableView, on a root and a nested data item, and on the routes Execute,
//   Execute with a RecordRef, SetTableView, SaveAs and RunRequestPage.
//   Each result is '[CurrentKey|Ascending]' of OnPreDataItem, then the "No." of the rows in the order they are read.
// Rows (No., Grp, Name): (1,B,D) (2,B,A) (3,A,C) (4,A,B) (5,B,A) (6,A,D). Field1 = "No.", Field2 = Grp, Field3 = Name.
//
// Not measured: more than one SORTING or ORDER clause; SORTING of a field number the table does not have; a DataItem name that
//   two data items share; parameters with a sorting for a parent and a child at once; a temporary or FlowField sort field;
//   a report or data item extension; BC 27 and 29 before the CI of this file.
// BC versions: 27, 28, 29
codeunit 95546 "PSO Parameter Sorting Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        L: Codeunit "PSO Log";

    local procedure Seed()
    var
        Row: Record "PSO Row";
        Head: Record "PSO Group";
    begin
        Row.DeleteAll();
        Head.DeleteAll();
        InsertRow(5, 'B', 'A');
        InsertRow(1, 'B', 'D');
        InsertRow(3, 'A', 'C');
        InsertRow(4, 'A', 'B');
        InsertRow(2, 'B', 'A');
        InsertRow(6, 'A', 'D');
        Head.Code := 'A';
        Head.Insert();
        Head.Code := 'B';
        Head.Insert();
    end;

    local procedure InsertRow(No: Integer; Grp: Code[10]; Name: Code[10])
    var
        Row: Record "PSO Row";
    begin
        Row."No." := No;
        Row.Grp := Grp;
        Row.Name := Name;
        Row.Insert();
    end;

    local procedure Params(View: Text): Text
    begin
        exit('<?xml version="1.0" standalone="yes"?><ReportParameters><Options></Options><DataItems><DataItem name="Row">' +
          View + '</DataItem></DataItems></ReportParameters>');
    end;

    local procedure NamedParams(ReportName: Text; ReportId: Integer; View: Text): Text
    begin
        exit('<?xml version="1.0" standalone="yes"?><ReportParameters name="' + ReportName + '" id="' + Format(ReportId, 0, 9) +
          '"><Options></Options><DataItems><DataItem name="Row">' + View + '</DataItem></DataItems></ReportParameters>');
    end;

    local procedure Run(ReportId: Integer; Parameters: Text): Text
    begin
        L.Reset();
        Report.Execute(ReportId, Parameters);
        exit(L.Get());
    end;

    // One Execute per view, in the order of the list; the results are joined by one space.
    local procedure Matrix(ReportId: Integer): Text
    var
        Views: List of [Text];
        View: Text;
        Result: Text;
    begin
        Views.Add('SORTING(Field1)');
        Views.Add('SORTING(Field2)');
        Views.Add('SORTING(Field3)');
        Views.Add('SORTING(Field3,Field2)');
        Views.Add('SORTING(Field2,Field3)');
        Views.Add('SORTING(Field2) ORDER(Descending)');
        Views.Add('SORTING(Field3) ORDER(Descending)');
        Views.Add('ORDER(Descending)');
        Views.Add('SORTING(Field3) ORDER(Ascending)');
        Views.Add('SORTING(Field2) ORDER(1)');
        Views.Add('SORTING(Field2) ORDER(0)');
        Views.Add('SORTING(Field2) WHERE(Field3=1(A|B|C))');
        Views.Add('SORTING(Field3) WHERE(Field3=1(A|B|C))');
        Views.Add('WHERE(Field3=1(A|B|C))');
        Views.Add('SORTING(Field1,Field2)');
        Views.Add('SORTING(Field2,Field1)');
        foreach View in Views do
            Result += ' ' + Run(ReportId, Params('VERSION(1) ' + View));
        exit(Result.TrimStart());
    end;

    [Test]
    procedure NoTableView_ParameterSortingAndOrderApply()
    begin
        Seed();
        Assert.AreEqual(
          '[No.|Yes]123456 [Grp|Yes]346125 [Name|Yes]254316 [Name,Grp|Yes]254361 ' +
          '[Grp,Name|Yes]436251 [Grp|No]521643 [Name|No]613452 [No.|No]654321 ' +
          '[Name|Yes]254316 [Grp|No]521643 [Grp|Yes]346125 [Grp|Yes]3425 ' +
          '[Name|Yes]2543 [No.|Yes]2345 [No.,Grp|Yes]123456 [Grp|Yes]346125',
          Matrix(Report::"PSO Open"), 'no DataItemTableView');
    end;

    [Test]
    procedure ViewSorting_ParameterSortingIgnoredOrderApplies()
    begin
        Seed();
        Assert.AreEqual(
          '[No.|Yes]123456 [No.|Yes]123456 [No.|Yes]123456 [No.|Yes]123456 ' +
          '[No.|Yes]123456 [No.|No]654321 [No.|No]654321 [No.|No]654321 ' +
          '[No.|Yes]123456 [No.|No]654321 [No.|Yes]123456 [No.|Yes]2345 ' +
          '[No.|Yes]2345 [No.|Yes]2345 [No.|Yes]123456 [No.|Yes]123456',
          Matrix(Report::"PSO Sort No"), 'DataItemTableView sorting("No.")');
    end;

    [Test]
    procedure ViewFilterOnly_ParameterSortingApplies()
    begin
        Seed();
        Assert.AreEqual(
          '[No.|Yes]12345 [Grp|Yes]34125 [Name|Yes]25431 [Name,Grp|Yes]25431 ' +
          '[Grp,Name|Yes]43251 [Grp|No]52143 [Name|No]13452 [No.|No]54321 ' +
          '[Name|Yes]25431 [Grp|No]52143 [Grp|Yes]34125 [Grp|Yes]3425 ' +
          '[Name|Yes]2543 [No.|Yes]2345 [No.,Grp|Yes]12345 [Grp|Yes]34125',
          Matrix(Report::"PSO Where"), 'DataItemTableView where()');
    end;

    [Test]
    procedure ViewSortingDescending_WinsOverParameters()
    begin
        Seed();
        Assert.AreEqual(
          '[Grp|No]521643 [Grp|No]521643 [Grp|No]521643 [Grp|No]521643 ' +
          '[Grp|No]521643 [Grp|No]521643 [Grp|No]521643 [Grp|No]521643 ' +
          '[Grp|No]521643 [Grp|No]521643 [Grp|No]521643 [Grp|No]5243 ' +
          '[Grp|No]5243 [Grp|No]5243 [Grp|No]521643 [Grp|No]521643',
          Matrix(Report::"PSO Sort Grp Desc"), 'DataItemTableView sorting(Grp) order(descending)');
    end;

    [Test]
    procedure ViewSortingAndFilter_ParameterSortingIgnoredOrderApplies()
    begin
        Seed();
        Assert.AreEqual(
          '[No.|Yes]12345 [No.|Yes]12345 [No.|Yes]12345 [No.|Yes]12345 ' +
          '[No.|Yes]12345 [No.|No]54321 [No.|No]54321 [No.|No]54321 ' +
          '[No.|Yes]12345 [No.|No]54321 [No.|Yes]12345 [No.|Yes]2345 ' +
          '[No.|Yes]2345 [No.|Yes]2345 [No.|Yes]12345 [No.|Yes]12345',
          Matrix(Report::"PSO Sort Where"), 'DataItemTableView sorting("No.") where()');
    end;

    [Test]
    procedure ViewSortingWithoutKey_ParameterSortingIgnoredOrderApplies()
    begin
        Seed();
        Assert.AreEqual(
          '[Name|Yes]254316 [Name|Yes]254316 [Name|Yes]254316 [Name|Yes]254316 ' +
          '[Name|Yes]254316 [Name|No]613452 [Name|No]613452 [Name|No]613452 ' +
          '[Name|Yes]254316 [Name|No]613452 [Name|Yes]254316 [Name|Yes]2543 ' +
          '[Name|Yes]2543 [Name|Yes]2543 [Name|Yes]254316 [Name|Yes]254316',
          Matrix(Report::"PSO Sort No Key"), 'DataItemTableView sorting(Name)');
    end;

    [Test]
    procedure ViewOrderDescendingOnly_ParameterSortingAppliesDescending()
    begin
        Seed();
        Assert.AreEqual(
          '[No.|No]654321 [Grp|No]521643 [Name|No]613452 [Name,Grp|No]163452 ' +
          '[Grp,Name|No]152634 [Grp|No]521643 [Name|No]613452 [No.|No]654321 ' +
          '[Name|No]613452 [Grp|No]521643 [Grp|No]521643 [Grp|No]5243 ' +
          '[Name|No]3452 [No.|No]5432 [No.,Grp|No]654321 [Grp|No]521643',
          Matrix(Report::"PSO Order Only"), 'DataItemTableView order(descending)');
    end;

    [Test]
    procedure NestedNoTableView_ParameterSortingAndOrderApply()
    begin
        Seed();
        Assert.AreEqual(
          '[No.|Yes]346[No.|Yes]125 [Grp|Yes]346[Grp|Yes]125 [Name|Yes]436[Name|Yes]251 [Name,Grp|Yes]436[Name,Grp|Yes]251 ' +
          '[Grp,Name|Yes]436[Grp,Name|Yes]251 [Grp|No]643[Grp|No]521 [Name|No]634[Name|No]152 [No.|No]643[No.|No]521 ' +
          '[Name|Yes]436[Name|Yes]251 [Grp|No]643[Grp|No]521 [Grp|Yes]346[Grp|Yes]125 [Grp|Yes]34[Grp|Yes]25 ' +
          '[Name|Yes]43[Name|Yes]25 [No.|Yes]34[No.|Yes]25 [No.,Grp|Yes]346[No.,Grp|Yes]125 [Grp|Yes]346[Grp|Yes]125',
          Matrix(Report::"PSO Child Open"), 'nested, no DataItemTableView');
    end;

    [Test]
    procedure NestedViewSorting_ParameterSortingIgnoredOrderApplies()
    begin
        Seed();
        Assert.AreEqual(
          '[No.|Yes]346[No.|Yes]125 [No.|Yes]346[No.|Yes]125 [No.|Yes]346[No.|Yes]125 [No.|Yes]346[No.|Yes]125 ' +
          '[No.|Yes]346[No.|Yes]125 [No.|No]643[No.|No]521 [No.|No]643[No.|No]521 [No.|No]643[No.|No]521 ' +
          '[No.|Yes]346[No.|Yes]125 [No.|No]643[No.|No]521 [No.|Yes]346[No.|Yes]125 [No.|Yes]34[No.|Yes]25 ' +
          '[No.|Yes]34[No.|Yes]25 [No.|Yes]34[No.|Yes]25 [No.|Yes]346[No.|Yes]125 [No.|Yes]346[No.|Yes]125',
          Matrix(Report::"PSO Child Sort"), 'nested, DataItemTableView sorting("No.")');
    end;

    [Test]
    procedure ViewWithOnlyVersionAndATrailingSpace_IsRefused()
    begin
        Seed();
        asserterror Report.Execute(Report::"PSO Open", Params('VERSION(1) '));
        Assert.AreEqual('Invalid expression of type: table view.\VERSION(1) ', GetLastErrorText(), 'error text');
    end;

    [Test]
    procedure TwoReportVariables_EachTakesItsOwnParameters()
    var
        SortNo: Report "PSO Sort No";
        Open: Report "PSO Open";
    begin
        Seed();
        L.Reset();
        SortNo.Execute(Params('VERSION(1) SORTING(Field2) ORDER(Descending)'));
        Assert.AreEqual('[No.|No]654321', L.Get(), 'sorted');
        L.Reset();
        Open.Execute(Params('VERSION(1) SORTING(Field3)'));
        Assert.AreEqual('[Name|Yes]254316', L.Get(), 'open');
    end;

    [Test]
    procedure RecordRefSortingAppliesAfterTheParameters()
    var
        RecRef: RecordRef;
    begin
        Seed();
        RecRef.Open(Database::"PSO Row");
        RecRef.CurrentKeyIndex(2);
        L.Reset();
        Report.Execute(Report::"PSO Sort No", Params('VERSION(1) SORTING(Field3)'), RecRef);
        Assert.AreEqual('[No.|Yes]123456', L.Get(), 'sorted');
        L.Reset();
        Report.Execute(Report::"PSO Open", Params('VERSION(1) SORTING(Field3)'), RecRef);
        Assert.AreEqual('[Grp|Yes]346125', L.Get(), 'open');
        L.Reset();
        Report.Execute(Report::"PSO Sort No", '', RecRef);
        Assert.AreEqual('[No.|Yes]123456', L.Get(), 'sorted, no parameters');
        L.Reset();
        Report.Execute(Report::"PSO Open", '', RecRef);
        Assert.AreEqual('[Grp|Yes]346125', L.Get(), 'open, no parameters');
    end;

    [Test]
    procedure RecordRefViewAgainstParameterOrder()
    var
        Row: Record "PSO Row";
        RecRef: RecordRef;
    begin
        Seed();
        RecRef.Open(Database::"PSO Row");
        L.Reset();
        Report.Execute(Report::"PSO Open", Params('VERSION(1) SORTING(Field3)'), RecRef);
        Assert.AreEqual('[No.|Yes]123456', L.Get(), 'primary key RecordRef, open');
        L.Reset();
        Report.Execute(Report::"PSO Open", Params('VERSION(1) SORTING(Field2) ORDER(Descending)'), RecRef);
        Assert.AreEqual('[No.|Yes]123456', L.Get(), 'primary key RecordRef, parameters descending');
        L.Reset();
        Report.Execute(Report::"PSO Sort No", Params('VERSION(1) SORTING(Field3) ORDER(Descending)'), RecRef);
        Assert.AreEqual('[No.|Yes]123456', L.Get(), 'primary key RecordRef, sorted data item');
        Row.SetCurrentKey(Grp);
        Row.Ascending(false);
        RecRef.GetTable(Row);
        L.Reset();
        Report.Execute(Report::"PSO Open", Params('VERSION(1) SORTING(Field3) ORDER(Ascending)'), RecRef);
        Assert.AreEqual('[Grp|No]521643', L.Get(), 'descending RecordRef');
    end;

    [Test]
    procedure SetTableViewThenExecute_SortingAndDirection()
    var
        Row: Record "PSO Row";
        SortNo: Report "PSO Sort No";
        Open: Report "PSO Open";
        SortNoNoSorting: Report "PSO Sort No";
        OpenNoSorting: Report "PSO Open";
    begin
        Seed();
        Row.SetCurrentKey(Grp);
        Row.Ascending(false);
        SortNo.SetTableView(Row);
        L.Reset();
        SortNo.Execute(Params('VERSION(1) SORTING(Field3)'));
        Assert.AreEqual('[No.|No]654321', L.Get(), 'sorted');
        Open.SetTableView(Row);
        L.Reset();
        Open.Execute(Params('VERSION(1) SORTING(Field3)'));
        Assert.AreEqual('[Name|No]613452', L.Get(), 'open');
        SortNoNoSorting.SetTableView(Row);
        L.Reset();
        SortNoNoSorting.Execute(Params('VERSION(1)'));
        Assert.AreEqual('[No.|No]654321', L.Get(), 'sorted, no SORTING');
        OpenNoSorting.SetTableView(Row);
        L.Reset();
        OpenNoSorting.Execute(Params('VERSION(1)'));
        Assert.AreEqual('[No.|No]654321', L.Get(), 'open, no SORTING');
    end;

    [Test]
    procedure SetTableViewThenExecute_ParameterOrderAndFilterOnlyView()
    var
        Row: Record "PSO Row";
        Filtered: Record "PSO Row";
        OpenAsc: Report "PSO Open";
        DescView: Report "PSO Sort Grp Desc";
        OpenFilter: Report "PSO Open";
        OpenDescKey: Report "PSO Open";
        SortedAsc: Report "PSO Sort No";
    begin
        Seed();
        Row.SetCurrentKey(Grp);
        Row.Ascending(false);
        OpenAsc.SetTableView(Row);
        L.Reset();
        OpenAsc.Execute(Params('VERSION(1) SORTING(Field3) ORDER(Ascending)'));
        Assert.AreEqual('[Name|Yes]254316', L.Get(), 'descending SetTableView, parameters ascending');
        Filtered.SetFilter("No.", '1..5');
        DescView.SetTableView(Filtered);
        L.Reset();
        DescView.Execute(Params('VERSION(1) SORTING(Field3) ORDER(Ascending)'));
        Assert.AreEqual('[Grp|No]521643', L.Get(), 'descending DataItemTableView, filtered SetTableView');
        OpenFilter.SetTableView(Filtered);
        L.Reset();
        OpenFilter.Execute(Params('VERSION(1) SORTING(Field3)'));
        Assert.AreEqual('[Name|Yes]254316', L.Get(), 'filtered SetTableView, parameters sorting');
        OpenDescKey.SetTableView(Row);
        L.Reset();
        OpenDescKey.Execute(Params('VERSION(1) SORTING(Field2)'));
        Assert.AreEqual('[Grp|No]521643', L.Get(), 'descending SetTableView, parameters without ORDER');
        SortedAsc.SetTableView(Row);
        L.Reset();
        SortedAsc.Execute(Params('VERSION(1) SORTING(Field3) ORDER(Ascending)'));
        Assert.AreEqual('[No.|Yes]123456', L.Get(), 'sorted data item, parameters ascending');
    end;

    [Test]
    procedure SaveAsXml_ReadsTheSameSorting()
    var
        Blob: Record "PSO Blob" temporary;
        OutStr: OutStream;
    begin
        Seed();
        Blob.Data.CreateOutStream(OutStr);
        L.Reset();
        Report.SaveAs(Report::"PSO Save Sort No", Params('VERSION(1) SORTING(Field2) ORDER(Descending)'), ReportFormat::Xml, OutStr);
        Assert.AreEqual('654321', L.Get(), 'sorted');
        L.Reset();
        Report.SaveAs(Report::"PSO Save Open", Params('VERSION(1) SORTING(Field3)'), ReportFormat::Xml, OutStr);
        Assert.AreEqual('254316', L.Get(), 'open');
    end;

    [Test]
    [HandlerFunctions('SortNoRequestPage')]
    procedure RunRequestPage_ViewSortingIsReturned()
    var
        Parameters: Text;
    begin
        Seed();
        Commit();
        Parameters := Report.RunRequestPage(Report::"PSO Sort No",
            NamedParams('PSO Sort No', Report::"PSO Sort No", 'VERSION(1) SORTING(Field3) ORDER(Descending)'));
        Assert.AreEqual(
          '<DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) ORDER(1)</DataItem></DataItems></ReportParameters>',
          DataItemsOf(Parameters), 'returned');
        Assert.AreEqual('[No.|No]654321', Run(Report::"PSO Sort No", Parameters), 'run');
    end;

    [Test]
    [HandlerFunctions('OpenRequestPage')]
    procedure RunRequestPage_ParameterSortingIsReturned()
    var
        Parameters: Text;
    begin
        Seed();
        Commit();
        Parameters := Report.RunRequestPage(Report::"PSO Open",
            NamedParams('PSO Open', Report::"PSO Open", 'VERSION(1) SORTING(Field3) ORDER(Descending)'));
        Assert.AreEqual(
          '<DataItems><DataItem name="Row">VERSION(1) SORTING(Field3) ORDER(1)</DataItem></DataItems></ReportParameters>',
          DataItemsOf(Parameters), 'returned');
        Assert.AreEqual('[Name|No]613452', Run(Report::"PSO Open", Parameters), 'run');
    end;

    // Two Report.Execute calls: the second one has no direction left from the first.
    [Test]
    procedure ReportExecuteTwice_NoDirectionOrKeyIsKept()
    begin
        Seed();
        Assert.AreEqual('[Grp|No]521643', Run(Report::"PSO Open", Params('VERSION(1) SORTING(Field2) ORDER(1)')), 'first');
        Assert.AreEqual('[Name|Yes]254316', Run(Report::"PSO Open", Params('VERSION(1) SORTING(Field3)')), 'second');
        Assert.AreEqual('[No.|Yes]123456', Run(Report::"PSO Open", Params('VERSION(1)')), 'third');
        Assert.AreEqual('[No.|No]654321', Run(Report::"PSO Sort No", Params('VERSION(1) ORDER(1)')), 'sorted, first');
        Assert.AreEqual('[No.|Yes]123456', Run(Report::"PSO Sort No", Params('VERSION(1)')), 'sorted, second');
    end;

    // The same report variable cannot run a second time; after Clear it starts with no direction.
    [Test]
    procedure SameReportVariableTwice_SecondExecuteErrors()
    var
        Open: Report "PSO Open";
    begin
        Seed();
        L.Reset();
        Open.Execute(Params('VERSION(1) SORTING(Field2) ORDER(1)'));
        Assert.AreEqual('[Grp|No]521643', L.Get(), 'first');
        L.Reset();
        asserterror Open.Execute(Params('VERSION(1)'));
        Assert.AreEqual('The object has been run. Use the function CLEAR(Report).', GetLastErrorText(), 'second');
        Assert.AreEqual('', L.Get(), 'second, log');
        Clear(Open);
        L.Reset();
        Open.Execute(Params('VERSION(1)'));
        Assert.AreEqual('[No.|Yes]123456', L.Get(), 'after Clear');
    end;

    local procedure DataItemsOf(Parameters: Text): Text
    begin
        exit(CopyStr(Parameters, StrPos(Parameters, '<DataItems')));
    end;

    [RequestPageHandler]
    procedure SortNoRequestPage(var RequestPage: TestRequestPage "PSO Sort No")
    begin
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure OpenRequestPage(var RequestPage: TestRequestPage "PSO Open")
    begin
        RequestPage.OK().Invoke();
    end;
}
