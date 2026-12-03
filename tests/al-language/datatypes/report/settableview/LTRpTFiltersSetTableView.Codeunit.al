// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-dataitem-properties
// Scope: in-scope
// Fixtures used: tables and helper of RptFixtures.al; SingleInstance log 73830 is used only by test codeunit 73838; reports 84654-84655 (writer CJ, corpus issue 667 item 154)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Data item filters: DataItemTableView (where, sorting), SetTableView, RequestFilterFields on the request page, DataItemLink,
// ReqFilterFields observed through GetFilter and the parameters text, PrintOnlyIfDetail seen in the dataset of SaveAs Xml.
// Writer QP (al-runtime-rs ask, Microsoft's Customer "Currency Filter" shape): report 87147 links its child to a FlowFilter field of the
//   parent, DataItemLink = "Currency Code" = field("Currency Filter") (tables 87145, 87146). The parent has no filter on the FlowFilter,
//   a single value, a range and an or-filter (set through SetTableView); the log shows the child's filter in OnPreDataItem and the child rows
//   read in OnAfterGetRecord. QP_ tests in codeunit 73838.
// BC versions: 29 (27 and 28 by CI)

codeunit 56715 "LT RpT Filters SetTableView"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT RpT Filter Log";
        Helper: Codeunit "LT RpT Helper";

    local procedure Seed()
    var
        Row: Record "LT RpT Row";
        Child: Record "LT RpT Child";
        I: Integer;
    begin
        Row.DeleteAll();
        Child.DeleteAll();
        L.Take();
        for I := 1 to 4 do begin
            Row.Id := I;
            Row.Grp := (I + 1) div 2;
            Row.Name := 'Row' + Format(I);
            Row.Insert();
        end;
        Child.Id := 10;
        Child.ParentId := 1;
        Child.Insert();
        Child.Id := 11;
        Child.ParentId := 1;
        Child.Insert();
        Child.Id := 12;
        Child.ParentId := 3;
        Child.Insert();
        Commit();
    end;

    [Test]
    procedure SetTableView_AddsToDataItemTableView()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RpT TableView";
        Row: Record "LT RpT Row";
    begin
        Seed();
        Row.SetRange(Id, 2, 4);
        Rpt.SetTableView(Row);
        Rpt.Run();
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'pre filter=[Id: 2..4] key=[Grp,Id];get 4;get 3;get 2;');
        Observer.Verify();
    end;

    [Test]
    procedure SetTableView_SameFieldAsTableView()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RpT TableView";
        Row: Record "LT RpT Row";
    begin
        Seed();
        Row.SetRange(Grp, 2);
        Rpt.SetTableView(Row);
        Rpt.Run();
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'pre filter=[Grp: 2] key=[Grp,Id];get 4;get 3;');
        Observer.Verify();
    end;

    [Test]
    procedure SetTableView_OtherKey()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RpT TableView";
        Row: Record "LT RpT Row";
    begin
        Seed();
        Row.SetCurrentKey(Name);
        Row.SetRange(Id, 1, 3);
        Rpt.SetTableView(Row);
        Rpt.Run();
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'pre filter=[Id: 1..3] key=[Grp,Id];get 3;get 2;get 1;');
        Observer.Verify();
    end;

    [Test]
    procedure SetTableView_CalledTwice_LastWins()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RpT TableView";
        Row: Record "LT RpT Row";
    begin
        Seed();
        Row.SetRange(Id, 1);
        Rpt.SetTableView(Row);
        Row.SetRange(Id, 2);
        Rpt.SetTableView(Row);
        Rpt.Run();
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'pre filter=[Id: 2] key=[Grp,Id];get 2;');
        Observer.Verify();
    end;

    [Test]
    procedure SetTableView_WrongTable_Error()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RpT TableView";
        Child: Record "LT RpT Child";
    begin
        Seed();
        asserterror Rpt.SetTableView(Child);
        Observer.ObserveError('wrong table');
        Observer.Expect('wrong table|text', 'The LT RpT TableView report does not have a DataItem that uses the table (Table 73807 LT RpT Child) specified in the function SetTableView.');
        Observer.Expect('wrong table|code', 'ReportNoDataItem');
        Observer.Verify();
    end;

    [Test]
    procedure SetTableView_NoDataItemInReport()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RpT Bare";
        Row: Record "LT RpT Row";
    begin
        Seed();
        Row.SetRange(Id, 1);
        asserterror Rpt.SetTableView(Row);
        Observer.ObserveError('no data item');
        Observer.Expect('no data item|text', 'The LT RpT Bare report does not have a DataItem that uses the table (Table 73806 LT RpT Row) specified in the function SetTableView.');
        Observer.Expect('no data item|code', 'ReportNoDataItem');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure ReqFiltersOk(var RP: TestRequestPage "LT RpT ReqFilters")
    begin
        L.Add('handler grp=[' + RP.Row.GetFilter(Grp) + '] id=[' + RP.Row.GetFilter(Id) + ']');
        RP.Row.SetFilter(Grp, '2');
        RP.Row.SetFilter(Id, '>=3');
        L.Add('handler after grp=[' + RP.Row.GetFilter(Grp) + '] id=[' + RP.Row.GetFilter(Id) + ']');
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('ReqFiltersOk')]
    procedure SetTableView_AndRequestFilter_Combined()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RpT ReqFilters";
        Row: Record "LT RpT Row";
    begin
        Seed();
        Row.SetRange(Id, 1, 3);
        Rpt.SetTableView(Row);
        Rpt.Run();
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'handler grp=[] id=[1..3];handler after grp=[2] id=[1..3];pre filters=[Id: >=3, Grp: 2] grp=[2] id=[>=3];get 3;get 4;');
        Observer.Verify();
    end;
}
