// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// BC versions: 27, 28, 29
// local object: each object is under test (the record is passed by value to these objects, their extensions and their publishers)
// Fixtures used: none; objects 79740 (table, table and page extension, report, xmlport, query), 79743 (reportextension), 79741 (table), 79746 (page, codeunit), 79741..79744 (codeunits)
// What this measures, with ByValueRecordCopyExt.al: a record passed by value to a procedure of each kind of object and of each
// kind of extension object, or published by an event of one, is a copy. The cells assert its loaded fields, its filters, key,
// MarkedOnly and FlowField, and what a Get and a FindFirst of its own give. The Prepared_* cells set filters, a key, marks, load
// fields, auto calc fields or a company on the record before the call or the event is raised.
// The *_LoadThenReset cells call Get(1) and Reset() on the copy, then read only its loaded fields.

table 79740 "BVRX Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Text[30]) { }
        field(5; Total; Integer) { FieldClass = FlowField; CalcFormula = sum("BVRX Line".Amt where(RowId = field(Id))); }
    }
    keys { key(PK; Id) { Clustered = true; } key(Q; Qty) { } }

    procedure TakeStored(R: Record "BVRX Row")
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('tab', R);
    end;

    procedure TakeTemp(R: Record "BVRX Row" temporary)
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('tab', R);
    end;

    procedure Raise(var Given: Record "BVRX Row"; ToTemp: Boolean)
    begin
        if ToTemp then
            OnTabTemp(Given, Given)
        else
            OnTab(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnTab(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnTabTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
    end;
}

table 79741 "BVRX Line"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; RowId; Integer) { }
        field(3; Amt; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 79740 "BVRX Row Ext" extends "BVRX Row"
{
    procedure TakeStoredX(R: Record "BVRX Row")
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('tabx', R);
    end;

    procedure TakeTempX(R: Record "BVRX Row" temporary)
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('tabx', R);
    end;

    procedure RaiseOneX(var Given: Record "BVRX Row")
    begin
        OnTabExtOne(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnTabExtOne(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
    end;

    procedure RaiseX(var Given: Record "BVRX Row"; ToTemp: Boolean)
    begin
        if ToTemp then
            OnTabExtTemp(Given, Given)
        else
            OnTabExt(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnTabExt(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnTabExtTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
    end;
}

page 79746 "BVRX Page"
{
    PageType = List;
    SourceTable = "BVRX Line";
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } } } }

    procedure TakeStored(R: Record "BVRX Row")
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('pag', R);
    end;

    procedure TakeTemp(R: Record "BVRX Row" temporary)
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('pag', R);
    end;

    procedure RaiseOne(var Given: Record "BVRX Row")
    begin
        OnPagOne(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPagOne(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
    end;

    procedure Raise(var Given: Record "BVRX Row"; ToTemp: Boolean)
    begin
        if ToTemp then
            OnPagTemp(Given, Given)
        else
            OnPag(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPag(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPagTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
    end;
}

pageextension 79740 "BVRX Page Ext" extends "BVRX Page"
{
    procedure TakeStoredX(R: Record "BVRX Row")
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('pagx', R);
    end;

    procedure TakeTempX(R: Record "BVRX Row" temporary)
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('pagx', R);
    end;

    procedure RaiseOneX(var Given: Record "BVRX Row")
    begin
        OnPagExtOne(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPagExtOne(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
    end;

    procedure RaiseX(var Given: Record "BVRX Row"; ToTemp: Boolean)
    begin
        if ToTemp then
            OnPagExtTemp(Given, Given)
        else
            OnPagExt(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPagExt(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPagExtTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
    end;
}

report 79740 "BVRX Report"
{
    ProcessingOnly = true;
    dataset { dataitem(L; "BVRX Line") { } }

    procedure TakeStored(R: Record "BVRX Row")
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('rep', R);
    end;

    procedure TakeTemp(R: Record "BVRX Row" temporary)
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('rep', R);
    end;

    procedure RaiseOne(var Given: Record "BVRX Row")
    begin
        OnRepOne(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRepOne(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
    end;

    procedure Raise(var Given: Record "BVRX Row"; ToTemp: Boolean)
    begin
        if ToTemp then
            OnRepTemp(Given, Given)
        else
            OnRep(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRep(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRepTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
    end;
}

reportextension 79743 "BVRX Report Ext" extends "BVRX Report"
{
    procedure TakeStoredX(R: Record "BVRX Row")
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('repx', R);
    end;

    procedure TakeTempX(R: Record "BVRX Row" temporary)
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('repx', R);
    end;

    procedure RaiseOneX(var Given: Record "BVRX Row")
    begin
        OnRepExtOne(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRepExtOne(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
    end;

    procedure RaiseX(var Given: Record "BVRX Row"; ToTemp: Boolean)
    begin
        if ToTemp then
            OnRepExtTemp(Given, Given)
        else
            OnRepExt(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRepExt(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRepExtTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
    end;
}

xmlport 79740 "BVRX Port"
{
    schema { textelement(Root) { tableelement(L; "BVRX Line") { fieldelement(Id; L.Id) { } } } }

    procedure TakeStored(R: Record "BVRX Row")
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('xml', R);
    end;

    procedure TakeTemp(R: Record "BVRX Row" temporary)
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('xml', R);
    end;

    procedure RaiseOne(var Given: Record "BVRX Row")
    begin
        OnXmlOne(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnXmlOne(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
    end;

    procedure Raise(var Given: Record "BVRX Row"; ToTemp: Boolean)
    begin
        if ToTemp then
            OnXmlTemp(Given, Given)
        else
            OnXml(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnXml(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnXmlTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
    end;
}

query 79740 "BVRX Query"
{
    elements { dataitem(L; "BVRX Line") { column(Id; Id) { } } }

    procedure TakeStored(R: Record "BVRX Row")
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('que', R);
    end;

    procedure TakeTemp(R: Record "BVRX Row" temporary)
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('que', R);
    end;

    procedure RaiseOne(var Given: Record "BVRX Row")
    begin
        OnQueOne(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnQueOne(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
    end;

    procedure Raise(var Given: Record "BVRX Row"; ToTemp: Boolean)
    begin
        if ToTemp then
            OnQueTemp(Given, Given)
        else
            OnQue(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnQue(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnQueTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
    end;
}

interface "BVRX Take"
{
    procedure TakeStored(R: Record "BVRX Row");
    procedure TakeTemp(R: Record "BVRX Row" temporary);
}

codeunit 79746 "BVRX Taker" implements "BVRX Take"
{
    procedure TakeStored(R: Record "BVRX Row")
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('cod', R);
    end;

    procedure TakeTemp(R: Record "BVRX Row" temporary)
    var
        Log: Codeunit "BVRX Log";
    begin
        Log.Look('cod', R);
    end;

    procedure Raise(var Given: Record "BVRX Row"; ToTemp: Boolean)
    begin
        if ToTemp then
            OnCodTemp(Given, Given)
        else
            OnCod(Given, Given);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCod(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnCodTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
    end;
}

codeunit 79741 "BVRX Log"
{
    SingleInstance = true;

    var
        Buffer: Text;
        Act: Integer;
        Turn: Integer;
        OwnLoad: Boolean;

    procedure Start(NewAct: Integer; NewOwnLoad: Boolean)
    begin
        Buffer := '';
        Act := NewAct;
        OwnLoad := NewOwnLoad;
        Turn := 0;
    end;

    procedure Add(T: Text)
    begin
        Buffer += T;
    end;

    procedure All(): Text
    begin
        exit(Buffer);
    end;

    /// The state of the copy, then what its own reads give. AreFieldsLoaded goes first: reading a field can load it.
    procedure Look(Who: Text; var R: Record "BVRX Row")
    begin
        // Act 22: the second subscriber reads nothing, so only the third copy asks.
        if (Act = 22) and (Turn = 1) then
            exit;
        if Act = 21 then begin
            R.Get(1);
            R.Reset();
            Buffer += Who + '(' + Loaded(R) + ') ';
            exit;
        end;
        State(Who, R);
        if Act = 20 then
            Groups(R);
        if OwnLoad then
            R.SetLoadFields(Qty);
        if R.IsTemporary() then begin
            R.Id := 3;
            R.Txt := 'temp3';
            if R.Insert() then;
        end;
        if R.Get(3) then
            Buffer += ' get:' + Loaded(R) + ' tot=' + Format(R.Total);
        if R.FindFirst() then
            Buffer += ' first:' + Format(R.Id) + Loaded(R) + ' tot=' + Format(R.Total);
        Buffer += ') ';
    end;

    /// The filter group the record stands in, then the filters of the groups the prepared cells set.
    local procedure Groups(var R: Record "BVRX Row")
    var
        Standing: Integer;
        Group: Integer;
    begin
        Standing := R.FilterGroup();
        Buffer += ' fg=' + Format(Standing);
        for Group := 0 to 2 do begin
            R.FilterGroup(2 * Group);
            Buffer += ' g' + Format(2 * Group) + '=' + R.GetFilters();
        end;
        R.FilterGroup(Standing);
    end;

    /// The state of the caller's record after the call, without a read of its own.
    procedure Caller(var R: Record "BVRX Row")
    begin
        State('caller', R);
        Buffer += ')';
    end;

    local procedure State(Who: Text; var R: Record "BVRX Row")
    begin
        Buffer += Who + '(' + Loaded(R) + ' id=' + Format(R.Id) + ' txt=' + R.Txt + ' tot=' + Format(R.Total);
        Buffer += ' f=' + R.GetFilters() + ' key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending(), 0, 9) + ' n=' + Format(R.Count());
        Buffer += ' mo=' + Format(R.MarkedOnly(), 0, 9);
        if R.CurrentCompany() <> CompanyName() then
            Buffer += ' other';
    end;

    procedure Loaded(var R: Record "BVRX Row") T: Text
    begin
        T := ' ld=';
        if R.AreFieldsLoaded(Txt) then
            T += 'T';
        if R.AreFieldsLoaded(Qty) then
            T += 'Q';
        if R.AreFieldsLoaded(Note) then
            T += 'N';
    end;

    /// What the first two subscribers do with the caller's record.
    procedure Change(var Given: Record "BVRX Row")
    begin
        Turn += 1;
        if Turn > 2 then
            exit;
        case Act of
            1:
                Given.Txt := 'turn' + Format(Turn);
            2:
                Given.SetRange(Qty, 10 * Turn, 30);
            3:
                Given.Get(Turn + 1);
            4:
                begin
                    Given.SetLoadFields(Txt);
                    Given.Get(2);
                end;
            5:
                if Turn = 1 then
                    Given.ChangeCompany(OtherCompany())
                else
                    Given.ChangeCompany(CompanyName());
            6:
                begin
                    Given.Id := 10 + Turn;
                    Given.Insert();
                end;
            7:
                Given.DeleteAll();
            8:
                begin
                    Given.SetCurrentKey(Qty);
                    Given.Ascending(false);
                end;
            9:
                begin
                    Given.SetAutoCalcFields(Total);
                    Given.Get(Turn + 1);
                end;
            10:
                begin
                    Given.Mark(true);
                    Given.MarkedOnly(true);
                end;
            11:
                Given.CalcFields(Total);
            12:
                begin
                    Given.SetLoadFields(Txt);
                    Given.Get(1);
                end;
            13:
                begin
                    Given.FilterGroup(2 * Turn);
                    Given.SetRange(Qty, 10 + 10 * Turn, 30);
                    Given.FilterGroup(0);
                end;
            22:
                if Turn = 1 then begin
                    Given.SetLoadFields();
                    Given.Get(1);
                end;
        end;
    end;

    procedure OtherCompany(): Text[30]
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        Company.FindFirst();
        exit(CopyStr(Company.Name, 1, 30));
    end;
}

codeunit 79742 "BVRX Sub A"
{
    var
        Log: Codeunit "BVRX Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRX Taker", 'OnCod', '', false, false)]
    local procedure TakeOnCod(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRX Taker", 'OnCodTemp', '', false, false)]
    local procedure TakeOnCodTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRX Row", 'OnTab', '', false, false)]
    local procedure TakeOnTab(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRX Row", 'OnTabTemp', '', false, false)]
    local procedure TakeOnTabTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRX Page", 'OnPag', '', false, false)]
    local procedure TakeOnPag(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRX Page", 'OnPagTemp', '', false, false)]
    local procedure TakeOnPagTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRX Report", 'OnRep', '', false, false)]
    local procedure TakeOnRep(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRX Report", 'OnRepTemp', '', false, false)]
    local procedure TakeOnRepTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRX Row", 'OnTabExt', '', false, false)]
    local procedure TakeOnTabExt(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRX Row", 'OnTabExtTemp', '', false, false)]
    local procedure TakeOnTabExtTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRX Page", 'OnPagExt', '', false, false)]
    local procedure TakeOnPagExt(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRX Page", 'OnPagExtTemp', '', false, false)]
    local procedure TakeOnPagExtTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRX Report", 'OnRepExt', '', false, false)]
    local procedure TakeOnRepExt(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRX Report", 'OnRepExtTemp', '', false, false)]
    local procedure TakeOnRepExtTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::XmlPort, Xmlport::"BVRX Port", 'OnXml', '', false, false)]
    local procedure TakeOnXml(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::XmlPort, Xmlport::"BVRX Port", 'OnXmlTemp', '', false, false)]
    local procedure TakeOnXmlTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Query, Query::"BVRX Query", 'OnQue', '', false, false)]
    local procedure TakeOnQue(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Query, Query::"BVRX Query", 'OnQueTemp', '', false, false)]
    local procedure TakeOnQueTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRX Page", 'OnPagOne', '', false, false)]
    local procedure TakeOnPagOne(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRX Report", 'OnRepOne', '', false, false)]
    local procedure TakeOnRepOne(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRX Row", 'OnTabExtOne', '', false, false)]
    local procedure TakeOnTabExtOne(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRX Page", 'OnPagExtOne', '', false, false)]
    local procedure TakeOnPagExtOne(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRX Report", 'OnRepExtOne', '', false, false)]
    local procedure TakeOnRepExtOne(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
    end;

    [EventSubscriber(ObjectType::XmlPort, Xmlport::"BVRX Port", 'OnXmlOne', '', false, false)]
    local procedure TakeOnXmlOne(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
    end;

    [EventSubscriber(ObjectType::Query, Query::"BVRX Query", 'OnQueOne', '', false, false)]
    local procedure TakeOnQueOne(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
    end;
}

codeunit 79743 "BVRX Sub B"
{
    var
        Log: Codeunit "BVRX Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRX Taker", 'OnCod', '', false, false)]
    local procedure TakeOnCod(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRX Taker", 'OnCodTemp', '', false, false)]
    local procedure TakeOnCodTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRX Row", 'OnTab', '', false, false)]
    local procedure TakeOnTab(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRX Row", 'OnTabTemp', '', false, false)]
    local procedure TakeOnTabTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRX Page", 'OnPag', '', false, false)]
    local procedure TakeOnPag(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRX Page", 'OnPagTemp', '', false, false)]
    local procedure TakeOnPagTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRX Report", 'OnRep', '', false, false)]
    local procedure TakeOnRep(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRX Report", 'OnRepTemp', '', false, false)]
    local procedure TakeOnRepTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRX Row", 'OnTabExt', '', false, false)]
    local procedure TakeOnTabExt(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRX Row", 'OnTabExtTemp', '', false, false)]
    local procedure TakeOnTabExtTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRX Page", 'OnPagExt', '', false, false)]
    local procedure TakeOnPagExt(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRX Page", 'OnPagExtTemp', '', false, false)]
    local procedure TakeOnPagExtTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRX Report", 'OnRepExt', '', false, false)]
    local procedure TakeOnRepExt(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRX Report", 'OnRepExtTemp', '', false, false)]
    local procedure TakeOnRepExtTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::XmlPort, Xmlport::"BVRX Port", 'OnXml', '', false, false)]
    local procedure TakeOnXml(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::XmlPort, Xmlport::"BVRX Port", 'OnXmlTemp', '', false, false)]
    local procedure TakeOnXmlTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Query, Query::"BVRX Query", 'OnQue', '', false, false)]
    local procedure TakeOnQue(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Query, Query::"BVRX Query", 'OnQueTemp', '', false, false)]
    local procedure TakeOnQueTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;
}

codeunit 79744 "BVRX Sub C"
{
    var
        Log: Codeunit "BVRX Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRX Taker", 'OnCod', '', false, false)]
    local procedure TakeOnCod(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVRX Taker", 'OnCodTemp', '', false, false)]
    local procedure TakeOnCodTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRX Row", 'OnTab', '', false, false)]
    local procedure TakeOnTab(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRX Row", 'OnTabTemp', '', false, false)]
    local procedure TakeOnTabTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRX Page", 'OnPag', '', false, false)]
    local procedure TakeOnPag(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRX Page", 'OnPagTemp', '', false, false)]
    local procedure TakeOnPagTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRX Report", 'OnRep', '', false, false)]
    local procedure TakeOnRep(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRX Report", 'OnRepTemp', '', false, false)]
    local procedure TakeOnRepTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRX Row", 'OnTabExt', '', false, false)]
    local procedure TakeOnTabExt(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Table, Database::"BVRX Row", 'OnTabExtTemp', '', false, false)]
    local procedure TakeOnTabExtTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRX Page", 'OnPagExt', '', false, false)]
    local procedure TakeOnPagExt(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Page, Page::"BVRX Page", 'OnPagExtTemp', '', false, false)]
    local procedure TakeOnPagExtTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRX Report", 'OnRepExt', '', false, false)]
    local procedure TakeOnRepExt(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVRX Report", 'OnRepExtTemp', '', false, false)]
    local procedure TakeOnRepExtTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::XmlPort, Xmlport::"BVRX Port", 'OnXml', '', false, false)]
    local procedure TakeOnXml(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::XmlPort, Xmlport::"BVRX Port", 'OnXmlTemp', '', false, false)]
    local procedure TakeOnXmlTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Query, Query::"BVRX Query", 'OnQue', '', false, false)]
    local procedure TakeOnQue(var Given: Record "BVRX Row"; Got: Record "BVRX Row")
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;

    [EventSubscriber(ObjectType::Query, Query::"BVRX Query", 'OnQueTemp', '', false, false)]
    local procedure TakeOnQueTemp(var Given: Record "BVRX Row"; Got: Record "BVRX Row" temporary)
    begin
        Log.Look('S', Got);
        Log.Change(Given);
    end;
}
