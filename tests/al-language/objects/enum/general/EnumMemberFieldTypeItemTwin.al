// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extensible-enums
// Scope: in-scope
// Fixtures used: Probe Observer (69160); Base Application table Item (read only, one row read by the report).
// Probe: al-runner issue 9912 (outside reporter); measured with a standalone app, same results on BC 27.5, 28.5 and 29.0.
// Facts: this namespace declares its own enum "Item Type" (Service at ordinal 5). `Field::Service` on Item.Type still names the
//   field enum (ordinal 1) in a page extension (bare field with a global variable of the twin enum, bare, Rec, xRec, local and
//   global record), a page (global record, xRec), a report extension, a report trigger, an xmlport, a table (bare, Rec, xRec), a
//   codeunit with TableNo, a `with` record, an array element, `this.` and a call result.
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

codeunit 52391 "LT EMF I Twin Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure PageExtensions()
    var
        Card: Page "Item Card";
        List: Page "Item List";
    begin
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
    procedure PageGlobalAndXRec()
    var
        P: Page "LT EMF I Twin Page";
    begin
        Observer.Observe('page_global_record', Format(P.GlobalRecord()));
        Observer.Observe('page_xrec', Format(P.XRecField()));
        Observer.Expect('page_global_record', '1');
        Observer.Expect('page_xrec', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ReportsAndXmlPort()
    var
        Item: Record Item;
        Ext: Report "Inventory - List";
        Rep: Report "LT EMF I Twin Report";
        Xml: XmlPort "LT EMF I Twin XmlPort";
    begin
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
    procedure TableAndTableNo()
    var
        Row: Record "LT EMF I Twin Table";
        Item: Record Item;
    begin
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
    procedure CodeunitReceivers()
    var
        R: Codeunit "LT EMF I Twin Receivers";
    begin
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
}
