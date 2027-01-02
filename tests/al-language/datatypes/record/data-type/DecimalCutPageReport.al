// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160, support app), DecimalCutValues.al
// Probe: values, rows and versions are in the header of DecimalCutValues.al. A page, report or XmlPort that gets a record (or request page
//   text) filtered on a Decimal with more than 20 decimals.
// Facts:
// - A page rounds the filter value to 18 decimals and then compares. DecimalKeyCutNestedPage.al has the same for the whole primary key and
//   for a field in no key; this file adds the first field of a two-field key. The list is editable, so a 0 is its new row.
// - A report and an XmlPort that get SetTableView compare the cut value. On the whole primary key an equality filter with more than 20
//   decimals finds no row; in no key or in part of a key it finds the row.
// - With a request page filter, GetFilters in the dataitem shows the value with 18 decimals; the rows are the same as with SetTableView.
// BC versions: 27+

codeunit 74911 "DKV State"
{
    SingleInstance = true;

    var
        Acc: Text;
        Seen: Text;
        Column: Text;
        F: Integer;

    procedure Start(NewColumn: Text; NewF: Integer)
    begin
        Acc := '';
        Seen := '';
        Column := NewColumn;
        F := NewF;
    end;

    procedure Add(T: Text)
    begin
        Acc += T;
    end;

    procedure Get(): Text
    begin
        exit(Acc);
    end;

    procedure SetSeen(T: Text)
    begin
        Seen := T;
    end;

    procedure GetSeen(): Text
    begin
        exit(Seen);
    end;

    procedure ColumnName(): Text
    begin
        exit(Column);
    end;

    procedure FilterNo(): Integer
    begin
        exit(F);
    end;
}

page 74904 "DKV Pair List"
{
    PageType = List;
    SourceTable = "DKV Pair";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}

report 74905 "DKV Single Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Item; "DKV Single")
        {
            RequestFilterFields = Dc, Nk;

            trigger OnPreDataItem()
            var
                State: Codeunit "DKV State";
            begin
                State.SetSeen(Item.GetFilters());
            end;

            trigger OnAfterGetRecord()
            var
                State: Codeunit "DKV State";
            begin
                State.Add(Format(Item.Id));
            end;
        }
    }
}

report 74906 "DKV Pair Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Item; "DKV Pair")
        {
            RequestFilterFields = Dc;

            trigger OnPreDataItem()
            var
                State: Codeunit "DKV State";
            begin
                State.SetSeen(Item.GetFilters());
            end;

            trigger OnAfterGetRecord()
            var
                State: Codeunit "DKV State";
            begin
                State.Add(Format(Item.Id));
            end;
        }
    }
}

xmlport 74907 "DKV Single Export"
{
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        textelement(root)
        {
            tableelement(Item; "DKV Single")
            {
                fieldelement(Id; Item.Id) { }

                trigger OnAfterGetRecord()
                var
                    State: Codeunit "DKV State";
                begin
                    State.Add(Format(Item.Id));
                end;
            }
        }
    }
}

xmlport 74908 "DKV Pair Export"
{
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        textelement(root)
        {
            tableelement(Item; "DKV Pair")
            {
                fieldelement(Id; Item.Id) { }

                trigger OnAfterGetRecord()
                var
                    State: Codeunit "DKV State";
                begin
                    State.Add(Format(Item.Id));
                end;
            }
        }
    }
}

codeunit 74912 "DKV Page Report Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        V: Codeunit "DKV Values";
        State: Codeunit "DKV State";

    local procedure RunPage(F: Integer): Text
    var
        Pair: Record "DKV Pair";
        List: Page "DKV Pair List";
    begin
        State.Start('PART', F);
        V.ApplyPair(Pair, F);
        Commit();
        List.SetTableView(Pair);
        List.RunModal();
        exit(State.Get());
    end;

    local procedure RunReport(Column: Text; F: Integer): Text
    var
        Single: Record "DKV Single";
        Pair: Record "DKV Pair";
        SingleReport: Report "DKV Single Report";
        PairReport: Report "DKV Pair Report";
    begin
        State.Start(Column, F);
        Commit();
        if Column = 'PART' then begin
            V.ApplyPair(Pair, F);
            PairReport.SetTableView(Pair);
            PairReport.UseRequestPage(false);
            PairReport.Run();
        end else begin
            V.ApplySingle(Single, Column, F);
            SingleReport.SetTableView(Single);
            SingleReport.UseRequestPage(false);
            SingleReport.Run();
        end;
        exit(State.Get());
    end;

    local procedure RunXmlPort(Column: Text; F: Integer): Text
    var
        Single: Record "DKV Single";
        Pair: Record "DKV Pair";
        Blob: Record "DKV Blob";
        SingleExport: XmlPort "DKV Single Export";
        PairExport: XmlPort "DKV Pair Export";
        Out: OutStream;
    begin
        State.Start(Column, F);
        Blob.Data.CreateOutStream(Out);
        if Column = 'PART' then begin
            V.ApplyPair(Pair, F);
            PairExport.SetTableView(Pair);
            PairExport.SetDestination(Out);
            PairExport.Export();
        end else begin
            V.ApplySingle(Single, Column, F);
            SingleExport.SetTableView(Single);
            SingleExport.SetDestination(Out);
            SingleExport.Export();
        end;
        exit(State.Get());
    end;

    local procedure ReportViews(Column: Text)
    var
        F: Integer;
    begin
        V.Seed();
        for F := 1 to 5 do
            Observer.Observe(V.FilterName(F), RunReport(Column, F));
    end;

    local procedure XmlPortViews(Column: Text)
    var
        F: Integer;
    begin
        V.Seed();
        for F := 1 to 5 do
            Observer.Observe(V.FilterName(F), RunXmlPort(Column, F));
    end;

    local procedure ExpectRows(EqL: Text; EqE: Text; EqD: Text; GeL: Text; LtL: Text)
    begin
        Observer.Expect('eqL', EqL);
        Observer.Expect('eqE', EqE);
        Observer.Expect('eqD', EqD);
        Observer.Expect('geL', GeL);
        Observer.Expect('ltL', LtL);
    end;

    // SetTableView: only an equality filter on the whole primary key tells the three long equality filters apart.
    local procedure ExpectViews(Column: Text)
    begin
        if Column = 'PK' then
            ExpectRows('', '2', '', '23', '1')
        else
            ExpectRows('2', '2', '2', '23', '1');
    end;

    // The request page adds the filter text the dataitem got, after the rows.
    local procedure ExpectRequestPages(Column: Text)
    var
        Name: Text;
        Equal: Text;
        AtLeast: Text;
        Less: Text;
    begin
        Name := 'Dc';
        if Column = 'NK' then
            Name := 'Nk';
        Equal := ' [' + Name + ': 0.000000000012345679]';
        AtLeast := ' [' + Name + ': >=0.000000000012345679]';
        Less := ' [' + Name + ': <0.000000000012345679]';
        if Column = 'PK' then
            ExpectRows(Equal, '2' + Equal, Equal, '23' + AtLeast, '1' + Less)
        else
            ExpectRows('2' + Equal, '2' + Equal, '2' + Equal, '23' + AtLeast, '1' + Less);
    end;

    local procedure RequestPages(Column: Text)
    var
        F: Integer;
    begin
        V.Seed();
        Commit();
        for F := 1 to 5 do begin
            State.Start(Column, F);
            if Column = 'PART' then
                Report.Run(Report::"DKV Pair Report", true)
            else
                Report.Run(Report::"DKV Single Report", true);
            Observer.Observe(V.FilterName(F), State.Get() + ' [' + State.GetSeen() + ']');
        end;
    end;

    [Test]
    [HandlerFunctions('PairListHandler')]
    procedure Page_FilteredRecord_FirstOfTwoKeyFields()
    var
        F: Integer;
    begin
        V.Seed();
        for F := 1 to 5 do
            Observer.Observe(V.FilterName(F), RunPage(F));
        // The list is editable: a 0 in the rows is its new row.
        ExpectRows('', '', '', '30', '120');
        Observer.Verify();
    end;

    [Test]
    procedure Report_SetTableView_WholePrimaryKey()
    begin
        ReportViews('PK');
        ExpectViews('PK');
        Observer.Verify();
    end;

    [Test]
    procedure Report_SetTableView_FieldInNoKey()
    begin
        ReportViews('NK');
        ExpectViews('NK');
        Observer.Verify();
    end;

    [Test]
    procedure Report_SetTableView_FirstOfTwoKeyFields()
    begin
        ReportViews('PART');
        ExpectViews('PART');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SingleRequestHandler')]
    procedure Report_RequestPageFilter_WholePrimaryKey()
    begin
        RequestPages('PK');
        ExpectRequestPages('PK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SingleRequestHandler')]
    procedure Report_RequestPageFilter_FieldInNoKey()
    begin
        RequestPages('NK');
        ExpectRequestPages('NK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PairRequestHandler')]
    procedure Report_RequestPageFilter_FirstOfTwoKeyFields()
    begin
        RequestPages('PART');
        ExpectRequestPages('PART');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_SetTableView_WholePrimaryKey()
    begin
        XmlPortViews('PK');
        ExpectViews('PK');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_SetTableView_FieldInNoKey()
    begin
        XmlPortViews('NK');
        ExpectViews('NK');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_SetTableView_FirstOfTwoKeyFields()
    begin
        XmlPortViews('PART');
        ExpectViews('PART');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure PairListHandler(var List: TestPage "DKV Pair List")
    begin
        if List.First() then
            repeat
                State.Add(List.Id.Value());
            until not List.Next();
    end;

    [RequestPageHandler]
    procedure SingleRequestHandler(var Request: TestRequestPage "DKV Single Report")
    begin
        if State.ColumnName() = 'PK' then
            Request.Item.SetFilter(Dc, V.FilterText(State.FilterNo()))
        else
            Request.Item.SetFilter(Nk, V.FilterText(State.FilterNo()));
        Request.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure PairRequestHandler(var Request: TestRequestPage "DKV Pair Report")
    begin
        Request.Item.SetFilter(Dc, V.FilterText(State.FilterNo()));
        Request.OK().Invoke();
    end;
}
