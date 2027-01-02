// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
// Scope: in-scope
// Fixtures used: Assert; TFC Row and TFC Line; TFT Lib (codeunit 84987, data and second company).
// Which company a page, report, xmlport or codeunit run reads for the FlowFields of a temporary record.
// In the expected texts S is the session company and O the other company. TFC Line for row 1: 102 in S and 102000 in O.

// local object: a card on TFC Row that shows the FlowField and CurrentCompany.
page 84980 "TFT Card"
{
    PageType = Card;
    SourceTable = "TFC Row";
    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(SumF; Rec.SumF) { ApplicationArea = All; }
            field(CurCompany; Rec.CurrentCompany()) { ApplicationArea = All; }
        }
    }

    procedure Read(): Text
    begin
        Rec.CalcFields(SumF);
        exit(Format(Rec.SumF, 0, 9));
    end;
}

// local object: a list with a temporary source table that takes the rows of a caller by a ShareTable copy.
page 84981 "TFT Temp List"
{
    PageType = List;
    SourceTable = "TFC Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(SumF; Rec.SumF) { ApplicationArea = All; }
                field(CurCompany; Rec.CurrentCompany()) { ApplicationArea = All; }
            }
        }
    }

    procedure Load(var Source: Record "TFC Row" temporary)
    begin
        Rec.Copy(Source, true);
    end;
}

// local object: what the report and the xmlport read, and whether they make a row of their own.
codeunit 84980 "TFT Log"
{
    SingleInstance = true;

    var
        Txt: Text;
        OtherName: Text;
        MakeRow: Boolean;

    procedure Reset(NewMakeRow: Boolean; NewOtherName: Text)
    begin
        Txt := '';
        MakeRow := NewMakeRow;
        OtherName := NewOtherName;
    end;

    procedure MakesRow(): Boolean
    begin
        exit(MakeRow);
    end;

    procedure Company(): Text
    begin
        exit(OtherName);
    end;

    procedure Add(CompanyRead: Text; Amount: Decimal)
    var
        Lib: Codeunit "TFT Lib";
    begin
        Txt += StrSubstNo('%1 %2;', Lib.Where(CompanyRead), Format(Amount, 0, 9));
    end;

    procedure Take(): Text
    begin
        exit(Txt);
    end;
}

// local object: a report whose temporary dataitem makes its row and changes company when the log says so.
report 84980 "TFT Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    dataset
    {
        dataitem(Row; "TFC Row")
        {
            UseTemporary = true;

            trigger OnPreDataItem()
            begin
                if Log.Company() <> '' then
                    Row.ChangeCompany(Log.Company());
                if Log.MakesRow() then begin
                    Row.Id := 1;
                    Row.Insert();
                end;
            end;

            trigger OnAfterGetRecord()
            begin
                Row.CalcFields(SumF);
                Log.Add(Row.CurrentCompany(), Row.SumF);
            end;
        }
    }

    var
        Log: Codeunit "TFT Log";
}

// local object: the xmlport form of the report above.
xmlport 84980 "TFT XmlPort"
{
    Direction = Export;
    Format = Xml;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Row; "TFC Row")
            {
                UseTemporary = true;
                fieldelement(Id; Row.Id) { }

                trigger OnPreXmlItem()
                begin
                    if Log.Company() <> '' then
                        Row.ChangeCompany(Log.Company());
                    if Log.MakesRow() then begin
                        Row.Id := 1;
                        Row.Insert();
                    end;
                end;

                trigger OnAfterGetRecord()
                begin
                    Row.CalcFields(SumF);
                    Log.Add(Row.CurrentCompany(), Row.SumF);
                end;
            }
        }
    }

    var
        Log: Codeunit "TFT Log";
}

// local object: a codeunit run on a record.
codeunit 84981 "TFT Runner"
{
    TableNo = "TFC Row";

    trigger OnRun()
    begin
        Rec.CalcFields(SumF);
        Log.Add(Rec.CurrentCompany(), Rec.SumF);
    end;

    var
        Log: Codeunit "TFT Log";
}

codeunit 84985 "TFT Object Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Lib: Codeunit "TFT Lib";
        Log: Codeunit "TFT Log";

    local procedure NewChanged(var A: Record "TFC Row" temporary)
    begin
        Lib.Initialize();
        Commit();
        A.ChangeCompany(Lib.Other());
        A.Id := 1;
        A.Insert();
    end;

    [Test]
    [HandlerFunctions('TypedHandler')]
    procedure PageRun_TypedHandler_CalculatesTheOtherCompany()
    // CLAIM: Page.Run on a temporary record that did ChangeCompany calculates that company; GetRecord reports the session company.
    var
        A: Record "TFC Row" temporary;
    begin
        NewChanged(A);
        Page.Run(Page::"TFT Card", A);
        Lib.Done();
    end;

    [PageHandler]
    procedure TypedHandler(var Card: Page "TFT Card")
    var
        Row: Record "TFC Row";
    begin
        Assert.AreEqual('102000', Card.Read(), 'typed page');
        Card.GetRecord(Row);
        Assert.AreEqual('S', Lib.Where(Row.CurrentCompany()), 'typed GetRecord');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure PageRunModal_ControlShowsTheOtherCompany()
    // CLAIM: Page.RunModal on a temporary record that did ChangeCompany shows that company in the FlowField control and the session company as CurrentCompany.
    var
        A: Record "TFC Row" temporary;
    begin
        NewChanged(A);
        Page.RunModal(Page::"TFT Card", A);
        Assert.AreEqual('O 102000', Lib.St(A), 'after');
        Lib.Done();
    end;

    [ModalPageHandler]
    procedure CardHandler(var Card: TestPage "TFT Card")
    begin
        Assert.AreEqual(102000, Card.SumF.AsDecimal(), 'page sum');
        Assert.AreEqual('S', Lib.Where(Card.CurCompany.Value()), 'page company');
    end;

    [Test]
    [HandlerFunctions('ListHandler')]
    procedure TemporaryPage_LoadedByShare_ShowsTheOtherCompany()
    // CLAIM: a temporary page that takes the caller's rows by Copy with ShareTable shows the caller's company.
    var
        A: Record "TFC Row" temporary;
        ListPage: Page "TFT Temp List";
    begin
        NewChanged(A);
        ListPage.Load(A);
        ListPage.RunModal();
        Lib.Done();
    end;

    [ModalPageHandler]
    procedure ListHandler(var ListPage: TestPage "TFT Temp List")
    begin
        ListPage.First();
        Assert.AreEqual(102000, ListPage.SumF.AsDecimal(), 'list');
        Assert.AreEqual('S', Lib.Where(ListPage.CurCompany.Value()), 'list company');
    end;

    [Test]
    procedure CodeunitRun_ReadsTheCompanyOfTheRecord()
    // CLAIM: Codeunit.Run on a temporary record reads and reports the record's company; on a ShareTable copy it reads it and reports the session company.
    var
        A: Record "TFC Row" temporary;
        B: Record "TFC Row" temporary;
    begin
        NewChanged(A);
        Log.Reset(false, '');
        Codeunit.Run(Codeunit::"TFT Runner", A);
        Assert.AreEqual('O 102000;', Log.Take(), 'run');
        B.Copy(A, true);
        B.Get(1);
        Log.Reset(false, '');
        Codeunit.Run(Codeunit::"TFT Runner", B);
        Assert.AreEqual('S 102000;', Log.Take(), 'run share');
        Lib.Done();
    end;

    [Test]
    procedure Report_OwnTemporaryDataItemAfterChangeCompany()
    // CLAIM: a temporary report dataitem that calls ChangeCompany calculates that company.
    var
        Rep: Report "TFT Report";
    begin
        Lib.Initialize();
        Commit();
        Log.Reset(true, Lib.Other());
        Rep.UseRequestPage(false);
        Rep.Run();
        Assert.AreEqual('O 102000;', Log.Take(), 'report');
        Lib.Done();
    end;

    [Test]
    procedure XmlPort_OwnTemporaryTableElementAfterChangeCompany()
    // CLAIM: a temporary xmlport table element that calls ChangeCompany calculates that company.
    var
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "TFT XmlPort";
        OutStr: OutStream;
    begin
        Lib.Initialize();
        Commit();
        Log.Reset(true, Lib.Other());
        TempBlob.CreateOutStream(OutStr);
        Port.SetDestination(OutStr);
        Port.Export();
        Assert.AreEqual('O 102000;', Log.Take(), 'xmlport');
        Lib.Done();
    end;

    [Test]
    procedure Report_RunWithRecord_GetsNeitherRowsNorCompany()
    // CLAIM: a temporary record passed to Report.Run or SetTableView gives a temporary dataitem neither its rows nor its company.
    var
        A: Record "TFC Row" temporary;
        Rep: Report "TFT Report";
    begin
        NewChanged(A);
        Log.Reset(false, '');
        Report.Run(Report::"TFT Report", false, false, A);
        Assert.AreEqual('', Log.Take(), 'Report.Run, no own row');
        Log.Reset(true, '');
        Report.Run(Report::"TFT Report", false, false, A);
        Assert.AreEqual('S 102;', Log.Take(), 'Report.Run, own row');
        Log.Reset(false, '');
        Rep.SetTableView(A);
        Rep.UseRequestPage(false);
        Rep.Run();
        Assert.AreEqual('', Log.Take(), 'SetTableView, no own row');
        Clear(Rep);
        Log.Reset(true, '');
        Rep.SetTableView(A);
        Rep.UseRequestPage(false);
        Rep.Run();
        Assert.AreEqual('S 102;', Log.Take(), 'SetTableView, own row');
        Lib.Done();
    end;

    [Test]
    procedure XmlPort_ExportWithRecord_GetsNeitherRowsNorCompany()
    // CLAIM: a temporary record passed to Xmlport.Export or SetTableView gives a temporary table element neither its rows nor its company.
    var
        A: Record "TFC Row" temporary;
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "TFT XmlPort";
        OutStr: OutStream;
    begin
        NewChanged(A);
        TempBlob.CreateOutStream(OutStr);
        Log.Reset(false, '');
        Xmlport.Export(Xmlport::"TFT XmlPort", OutStr, A);
        Assert.AreEqual('', Log.Take(), 'Export, no own row');
        Log.Reset(true, '');
        Xmlport.Export(Xmlport::"TFT XmlPort", OutStr, A);
        Assert.AreEqual('S 102;', Log.Take(), 'Export, own row');
        Log.Reset(false, '');
        Port.SetTableView(A);
        Port.SetDestination(OutStr);
        Port.Export();
        Assert.AreEqual('', Log.Take(), 'SetTableView, no own row');
        Clear(Port);
        Log.Reset(true, '');
        Port.SetTableView(A);
        Port.SetDestination(OutStr);
        Port.Export();
        Assert.AreEqual('S 102;', Log.Take(), 'SetTableView, own row');
        Lib.Done();
    end;
}
