// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extensible-enums
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Base Application table Item (read only; one report reads one row, the two request page
//   reports run over every Item row).
// Probe: al-runner issue 9912 (outside reporter). First measured with a standalone app; this file measures every cell below
//   on BC 27.5, 28.5 and 29.0.
// local object: the twin enum's namespace and the object kinds that read the field are under test.
// Facts: this namespace declares its own enum "Item Type" (Service at ordinal 5). `Field::Service` on Item.Type still names the
//   field enum (ordinal 1) in a page extension (bare field with a global variable of the twin enum, bare, Rec, xRec, local and
//   global record), a page (global record, xRec), a report extension, a report trigger, an xmlport, a table (bare, Rec, xRec), a
//   codeunit with TableNo, a `with` record, an array element, `this.` and a call result. Also a query trigger (local and global
//   record), a report request page (Rec, bare field, local, global and dataitem record), a report extension request page
//   (local and dataitem record; it cannot read Rec, AL0161), an xmlport request page (OnInit; a test cannot open it), a table
//   trigger (xRec, global record), a value and a var parameter, a global record of a codeunit and of a report.
//   The field into a variable of the twin enum does not compile (AL0122): tests/must-not-compile/cases/3291 (codeunit), 5050
//   (query trigger), 5051 (report request page) and 5052 (xmlport request page). The request page extension cannot read
//   Rec (AL0161): tests/must-not-compile/cases/0950.
// BC versions: 27+

namespace ALLanguage.Coverage.EmfItemTwin;

using Microsoft.Inventory.Item;
using Microsoft.Inventory.Reports;

enum 52380 "Item Type"
{
    value(5; Service) { }
    value(7; OnlyTwin) { }
}

pageextension 52382 "LT EMF I Item Card Twin" extends "Item Card"
{
    var
        Type: Enum "Item Type";

    procedure BareWithGlobalOfTwin(): Integer
    begin
        Type := Type::Service;
        exit(Rec.Type.AsInteger());
    end;
}

pageextension 52383 "LT EMF I Item List Twin" extends "Item List"
{
    var
        GlobalItem: Record Item;

    procedure BareField(): Integer
    begin
        Type := Type::Service;
        exit(Rec.Type.AsInteger());
    end;

    procedure RecField(): Integer
    begin
        Rec.Type := Rec.Type::Inventory;
        Rec.Type := Rec.Type::Service;
        exit(Rec.Type.AsInteger());
    end;

    procedure XRecField(): Integer
    begin
        xRec.Type := xRec.Type::Service;
        exit(xRec.Type.AsInteger());
    end;

    procedure LocalRecord(): Integer
    var
        Item: Record Item;
    begin
        Item.Type := Item.Type::Service;
        exit(Item.Type.AsInteger());
    end;

    procedure GlobalRecord(): Integer
    begin
        GlobalItem.Type := GlobalItem.Type::Service;
        exit(GlobalItem.Type.AsInteger());
    end;
}

page 52384 "LT EMF I Twin Page"
{
    PageType = Card;
    SourceTable = Item;
    ApplicationArea = All;

    var
        GlobalItem: Record Item;

    procedure GlobalRecord(): Integer
    begin
        GlobalItem.Type := GlobalItem.Type::Service;
        exit(GlobalItem.Type.AsInteger());
    end;

    procedure XRecField(): Integer
    begin
        xRec.Type := xRec.Type::Service;
        exit(xRec.Type.AsInteger());
    end;
}

reportextension 52385 "LT EMF I Inventory List Twin" extends "Inventory - List"
{
    procedure DataItemRecord(): Integer
    begin
        Item.Type := Item.Type::Service;
        exit(Item.Type.AsInteger());
    end;
}

report 52386 "LT EMF I Twin Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; Item)
        {
            trigger OnAfterGetRecord()
            begin
                Type := Type::Service;
                BareOrdinal := Item.Type.AsInteger();
                Item.Type := Item.Type::Inventory;
                Item.Type := Item.Type::Service;
                DataItemOrdinal := Item.Type.AsInteger();
                CurrReport.Break();
            end;
        }
    }

    var
        BareOrdinal: Integer;
        DataItemOrdinal: Integer;

    procedure Ordinals(): Text
    begin
        exit(Format(BareOrdinal) + '|' + Format(DataItemOrdinal));
    end;
}

xmlport 52387 "LT EMF I Twin XmlPort"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Item; Item)
            {
                fieldelement(No; Item."No.") { }
            }
        }
    }

    procedure TableElementRecord(): Integer
    begin
        Item.Type := Item.Type::Service;
        exit(Item.Type.AsInteger());
    end;
}

table 52388 "LT EMF I Twin Table"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Enum Microsoft.Inventory.Item."Item Type") { }
    }
    keys
    {
        key(PK; Id) { }
    }

    procedure BareInTable(): Integer
    begin
        Kind := Kind::Service;
        exit(Rec.Kind.AsInteger());
    end;

    procedure RecInTable(): Integer
    begin
        Rec.Kind := Rec.Kind::Inventory;
        Rec.Kind := Rec.Kind::Service;
        exit(Rec.Kind.AsInteger());
    end;

    procedure XRecInTable(): Integer
    begin
        xRec.Kind := xRec.Kind::Service;
        exit(xRec.Kind.AsInteger());
    end;
}

codeunit 52389 "LT EMF I Twin TableNo"
{
    TableNo = Item;

    trigger OnRun()
    begin
        Rec.Type := Rec.Type::Service;
        Rec."Low-Level Code" := Rec.Type.AsInteger();
        Rec.Type := Rec.Type::Inventory;
        Type := Type::Service;
        Rec."Reorder Point" := Rec.Type.AsInteger();
    end;
}

codeunit 52390 "LT EMF I Twin Receivers"
{
    var
        GlobalItem: Record Item;

    local procedure MakeItem(var Item: Record Item): Record Item
    begin
        exit(Item);
    end;

    procedure WithRecord(): Integer
    var
        Item: Record Item;
    begin
        with Item do
            Type := Type::Service;
        exit(Item.Type.AsInteger());
    end;

    procedure ArrayElement(): Integer
    var
        Items: array[2] of Record Item;
    begin
        Items[2].Type := Items[2].Type::Service;
        exit(Items[2].Type.AsInteger());
    end;

    procedure ThisGlobal(): Integer
    begin
        this.GlobalItem.Type := this.GlobalItem.Type::Service;
        exit(this.GlobalItem.Type.AsInteger());
    end;

    procedure CallResult(): Integer
    var
        Item: Record Item;
    begin
        exit(MakeItem(Item).Type::Service.AsInteger());
    end;
}

query 52392 "LT EMF I Twin Query"
{
    elements
    {
        dataitem(ItemRow; Item)
        {
            column(No; "No.") { }
        }
    }

    var
        GlobalItem: Record Item;
        LocalOrdinal: Integer;
        GlobalOrdinal: Integer;

    trigger OnBeforeOpen()
    var
        Item: Record Item;
    begin
        Item.Type := Item.Type::Service;
        LocalOrdinal := Item.Type.AsInteger();
        GlobalItem.Type := GlobalItem.Type::Service;
        GlobalOrdinal := GlobalItem.Type.AsInteger();
    end;

    procedure Ordinals(): Text
    begin
        exit(Format(LocalOrdinal) + '|' + Format(GlobalOrdinal));
    end;
}

report 52393 "LT EMF I Twin Request"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Item; Item)
        {
        }
    }

    requestpage
    {
        SourceTable = Item;

        layout
        {
            area(Content)
            {
                group(Cells)
                {
                    field(RecCell; RecOrdinals) { ApplicationArea = All; }
                    field(LocalCell; LocalOrdinals) { ApplicationArea = All; }
                }
            }
        }

        trigger OnOpenPage()
        var
            LocalItem: Record Item;
        begin
            Rec.Type := Rec.Type::Service;
            RecOrdinals := Format(Rec.Type.AsInteger());
            LocalItem.Type := LocalItem.Type::Service;
            LocalOrdinals := Format(LocalItem.Type.AsInteger());
            GlobalItem.Type := GlobalItem.Type::Service;
            LocalOrdinals += '|' + Format(GlobalItem.Type.AsInteger());
        end;
    }

    trigger OnPreReport()
    begin
        GlobalItem.Type := GlobalItem.Type::Inventory;
        GlobalItem.Type := GlobalItem.Type::Service;
        PreReportOrdinal := GlobalItem.Type.AsInteger();
    end;

    var
        GlobalItem: Record Item;
        RecOrdinals: Text;
        LocalOrdinals: Text;
        PreReportOrdinal: Integer;

    procedure GlobalInTrigger(): Integer
    begin
        exit(PreReportOrdinal);
    end;
}

reportextension 52394 "LT EMF I Twin Request Ext" extends "LT EMF I Twin Request"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(ExtCell; ExtOrdinals) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        var
            LocalItem: Record Item;
        begin
            LocalItem.Type := LocalItem.Type::Service;
            ExtOrdinals := Format(LocalItem.Type.AsInteger());
        end;
    }

    var
        ExtOrdinals: Text;
}

report 52398 "LT EMF I Twin Request Bare"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Item; Item)
        {
        }
    }

    requestpage
    {
        SourceTable = Item;

        layout
        {
            area(Content)
            {
                group(Cells)
                {
                    field(BareCell; BareOrdinals) { ApplicationArea = All; }
                }
            }
        }

        trigger OnOpenPage()
        begin
            Type := Type::Service;
            BareOrdinals := Format(Rec.Type.AsInteger());
            Item.Type := Item.Type::Service;
            BareOrdinals += '|' + Format(Item.Type.AsInteger());
        end;
    }

    var
        BareOrdinals: Text;
}

reportextension 52399 "LT EMF I Twin Request Bare Ext" extends "LT EMF I Twin Request Bare"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(ExtDataItemCell; ExtDataItemOrdinals) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Item.Type := Item.Type::Inventory;
            Item.Type := Item.Type::Service;
            ExtDataItemOrdinals := Format(Item.Type.AsInteger());
        end;
    }

    var
        ExtDataItemOrdinals: Text;
}

xmlport 52395 "LT EMF I Twin Request XmlPort"
{
    Direction = Export;

    schema
    {
        textelement(Root)
        {
            tableelement(Item; Item)
            {
                fieldelement(No; Item."No.") { }
            }
        }
    }

    requestpage
    {
        trigger OnInit()
        var
            LocalItem: Record Item;
        begin
            LocalItem.Type := LocalItem.Type::Service;
            Item.Type := Item.Type::Service;
            Error('%1|%2', LocalItem.Type.AsInteger(), Item.Type.AsInteger());
        end;
    }
}

table 52396 "LT EMF I Twin Trigger"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Enum Microsoft.Inventory.Item."Item Type") { }
        field(3; XRecOrdinal; Integer) { }
        field(4; GlobalOrdinal; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
    }

    var
        GlobalItem: Record Item;

    trigger OnInsert()
    begin
        xRec.Kind := xRec.Kind::Service;
        XRecOrdinal := xRec.Kind.AsInteger();
        GlobalItem.Type := GlobalItem.Type::Service;
        GlobalOrdinal := GlobalItem.Type.AsInteger();
    end;
}

codeunit 52397 "LT EMF I Twin Parameters"
{
    var
        GlobalItem: Record Item;

    procedure ByValue(Item: Record Item): Integer
    begin
        Item.Type := Item.Type::Service;
        exit(Item.Type.AsInteger());
    end;

    procedure ByReference(var Item: Record Item): Integer
    begin
        Item.Type := Item.Type::Service;
        exit(Item.Type.AsInteger());
    end;

    procedure PlainGlobal(): Integer
    begin
        GlobalItem.Type := GlobalItem.Type::Service;
        exit(GlobalItem.Type.AsInteger());
    end;
}

codeunit 52391 "LT EMF I Twin Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure FieldMember_InPageExtension_IsTheFieldsEnumMember()
    // CLAIM: Field::Member in a page extension is the member of the field's enum, not of the twin enum.
    var
        Card: Page "Item Card";
        List: Page "Item List";
    begin
        Initialize();
        Observer.Observe('bare_with_global_of_twin', Format(Card.BareWithGlobalOfTwin()));
        Observer.Observe('bare', Format(List.BareField()));
        Observer.Observe('rec', Format(List.RecField()));
        Observer.Observe('xrec', Format(List.XRecField()));
        Observer.Observe('local_record', Format(List.LocalRecord()));
        Observer.Observe('global_record', Format(List.GlobalRecord()));
        Observer.Expect('bare_with_global_of_twin', '1');
        Observer.Expect('bare', '1');
        Observer.Expect('rec', '1');
        Observer.Expect('xrec', '1');
        Observer.Expect('local_record', '1');
        Observer.Expect('global_record', '1');
        Observer.Verify();
    end;

    [Test]
    procedure FieldMember_InPage_GlobalRecordAndXRec_IsTheFieldsEnumMember()
    // CLAIM: Field::Member on a global record and on xRec of a page is the member of the field's enum.
    var
        P: Page "LT EMF I Twin Page";
    begin
        Initialize();
        Observer.Observe('page_global_record', Format(P.GlobalRecord()));
        Observer.Observe('page_xrec', Format(P.XRecField()));
        Observer.Expect('page_global_record', '1');
        Observer.Expect('page_xrec', '1');
        Observer.Verify();
    end;

    [Test]
    procedure FieldMember_InReportAndXmlPortCode_IsTheFieldsEnumMember()
    // CLAIM: Field::Member in a report extension, a report trigger and an xmlport is the member of the field's enum.
    var
        Item: Record Item;
        Ext: Report "Inventory - List";
        Rep: Report "LT EMF I Twin Report";
        Xml: XmlPort "LT EMF I Twin XmlPort";
    begin
        Initialize();
        Observer.Observe('reportextension_dataitem', Format(Ext.DataItemRecord()));
        Item.FindFirst();
        Item.SetRecFilter();
        Rep.SetTableView(Item);
        Rep.RunModal();
        Observer.Observe('report_trigger_bare_and_dataitem', Rep.Ordinals());
        Observer.Observe('xmlport_tableelement', Format(Xml.TableElementRecord()));
        Observer.Expect('reportextension_dataitem', '1');
        Observer.Expect('report_trigger_bare_and_dataitem', '1|1');
        Observer.Expect('xmlport_tableelement', '1');
        Observer.Verify();
    end;

    [Test]
    procedure FieldMember_InTableAndTableNoCodeunit_IsTheFieldsEnumMember()
    // CLAIM: Field::Member in table code and in a codeunit with TableNo is the member of the field's enum.
    var
        Row: Record "LT EMF I Twin Table";
        Item: Record Item;
    begin
        Initialize();
        Observer.Observe('table_bare', Format(Row.BareInTable()));
        Observer.Observe('table_rec', Format(Row.RecInTable()));
        Observer.Observe('table_xrec', Format(Row.XRecInTable()));
        Codeunit.Run(Codeunit::"LT EMF I Twin TableNo", Item);
        Observer.Observe('tableno_rec', Format(Item."Low-Level Code"));
        Observer.Observe('tableno_bare', Format(Item."Reorder Point"));
        Observer.Expect('table_bare', '1');
        Observer.Expect('table_rec', '1');
        Observer.Expect('table_xrec', '1');
        Observer.Expect('tableno_rec', '1');
        Observer.Expect('tableno_bare', '1');
        Observer.Verify();
    end;

    [Test]
    procedure FieldMember_OnWithArrayThisAndCallResult_IsTheFieldsEnumMember()
    // CLAIM: Field::Member on a `with` record, an array element, `this.` and a call result is the member of the field's enum.
    var
        R: Codeunit "LT EMF I Twin Receivers";
    begin
        Initialize();
        Observer.Observe('with_record', Format(R.WithRecord()));
        Observer.Observe('array_element', Format(R.ArrayElement()));
        Observer.Observe('this_global', Format(R.ThisGlobal()));
        Observer.Observe('call_result', Format(R.CallResult()));
        Observer.Expect('with_record', '1');
        Observer.Expect('array_element', '1');
        Observer.Expect('this_global', '1');
        Observer.Expect('call_result', '1');
        Observer.Verify();
    end;

    [Test]
    procedure FieldMember_InQueryTrigger_IsTheFieldsEnumMember()
    // CLAIM: Field::Member in a query trigger is the member of the field's enum.
    var
        Q: Query "LT EMF I Twin Query";
    begin
        Initialize();
        Q.Open();
        Q.Close();
        Observer.Observe('query_local_and_global_record', Q.Ordinals());
        Observer.Expect('query_local_and_global_record', '1|1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwinRequestHandler')]
    procedure FieldMember_InReportRequestPage_IsTheFieldsEnumMember()
    // CLAIM: Field::Member in a report request page and its extension is the member of the field's enum.
    var
        Rep: Report "LT EMF I Twin Request";
    begin
        Initialize();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Observer.Observe('report_global_record', Format(Rep.GlobalInTrigger()));
        Observer.Expect('requestpage_rec', '1');
        Observer.Expect('requestpage_local_and_global', '1|1');
        Observer.Expect('reportextension_requestpage_local', '1');
        Observer.Expect('report_global_record', '1');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure TwinRequestHandler(var RequestPage: TestRequestPage "LT EMF I Twin Request")
    begin
        Observer.Observe('requestpage_rec', RequestPage.RecCell.Value());
        Observer.Observe('requestpage_local_and_global', RequestPage.LocalCell.Value());
        Observer.Observe('reportextension_requestpage_local', RequestPage.ExtCell.Value());
        RequestPage.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('TwinBareRequestHandler')]
    procedure FieldMember_InRequestPage_BareAndDataItem_IsTheFieldsEnumMember()
    // CLAIM: Field::Member on a bare field and on a data item record in a request page is the member of the field's enum.
    var
        Rep: Report "LT EMF I Twin Request Bare";
    begin
        Initialize();
        Rep.UseRequestPage(true);
        Rep.RunModal();
        Observer.Expect('requestpage_bare_and_dataitem', '1|1');
        Observer.Expect('reportextension_requestpage_dataitem', '1');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure TwinBareRequestHandler(var RequestPage: TestRequestPage "LT EMF I Twin Request Bare")
    begin
        Observer.Observe('requestpage_bare_and_dataitem', RequestPage.BareCell.Value());
        Observer.Observe('reportextension_requestpage_dataitem', RequestPage.ExtDataItemCell.Value());
        RequestPage.OK().Invoke();
    end;

    [Test]
    procedure FieldMember_InXmlPortRequestPage_IsTheFieldsEnumMember()
    // CLAIM: Field::Member in an xmlport request page is the member of the field's enum.
    var
        Xml: XmlPort "LT EMF I Twin Request XmlPort";
    begin
        Initialize();
        asserterror Xml.Run();
        Observer.Observe('xmlport_requestpage_local_and_tableelement', GetLastErrorText());
        Observer.Expect('xmlport_requestpage_local_and_tableelement', '1|1');
        Observer.Verify();
    end;

    [Test]
    procedure FieldMember_InTableTriggerAndParameters_IsTheFieldsEnumMember()
    // CLAIM: Field::Member in a table trigger, on parameters and on a codeunit global is the member of the field's enum.
    var
        Row: Record "LT EMF I Twin Trigger";
        Item: Record Item;
        P: Codeunit "LT EMF I Twin Parameters";
    begin
        Initialize();
        Row.Insert(true);
        Observer.Observe('table_trigger_xrec', Format(Row.XRecOrdinal));
        Observer.Observe('table_trigger_global_record', Format(Row.GlobalOrdinal));
        Observer.Observe('value_parameter', Format(P.ByValue(Item)));
        Observer.Observe('var_parameter', Format(P.ByReference(Item)));
        Observer.Observe('codeunit_global_record', Format(P.PlainGlobal()));
        Observer.Expect('table_trigger_xrec', '1');
        Observer.Expect('table_trigger_global_record', '1');
        Observer.Expect('value_parameter', '1');
        Observer.Expect('var_parameter', '1');
        Observer.Expect('codeunit_global_record', '1');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Triggered: Record "LT EMF I Twin Trigger";
        Row: Record "LT EMF I Twin Table";
    begin
        Clear(Observer);
        Triggered.DeleteAll();
        Row.DeleteAll();
    end;
}
