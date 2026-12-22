// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A (XwsXaObjects.al): the log "XWS Log" (54000), the codeunits and table extensions
//   54001-54012 and the subscribers "XWS Subs" (54011); Base Application tables Sales Header, Sales Line, Purchase Header, Purchase Line and Item Reference (reference XWSREF), and the first unblocked inventory Item and customer / vendor of the demo data (only compared, never asserted) (rows with numbers XWS.. only,
//   deleted with DeleteAll(false) at the start of each test)
// Probe (al-runner issue 6924; neighbors of corpus PRs 1837 and 1843): what xRec holds at the read sites of two call chains of a
//   partner test suite, measured over the shapes those PRs left open. Written against BC 29.0, 28.5 and 27.5 in a standalone app
//   with the same objects; all three gave the same values.
//   Assignment cases: a Sales Line (Purchase Line) of type Item on an order, built like Library - Sales CreateSalesLine (the
//   library sequence, Validate Type, No., Quantity, Modify(true)); then Validate("Item Reference No.") with an item reference of
//   the customer (vendor). Microsoft's Item Reference Management calls UpdateUnitPrice (UpdateDirectUnitCost), whose event
//   OnBeforeUpdateUnitPrice (OnBeforeUpdateDirectUnitCost) hands xRec by value. The XApp A subscriber copies it into a global
//   record and reads the copy (C1) or reads the parameter (C2). U line: CalledByFieldNo, CurrFieldNo, xRec Type|document key|
//   No. compared with Rec's (same/blank/other)|Item Reference No.|Quantity, and Rec's Item Reference No. (rref).
// Facts:
//   - Sales Line: the event fires once, CalledByFieldNo 5725, CurrFieldNo 0; xRec has the same No. and a blank Item Reference
//     No. (the line before the Validate), Rec has XWSREF.
//   - Purchase Line: three times: first CalledByFieldNo 6 with xRec's reference XWSREF and Rec's blank, then twice 5725 (xRec
//     blank, Rec blank, then Rec XWSREF).
//   - The global copy reads the same values as the parameter.
// BC versions: 27, 28, 29

codeunit 54025 "XWS C Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XWS Log";
        Lib: Codeunit "XWS Lib";

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    local procedure ItemNo(): Code[20]
    var
        I: Record Item;
    begin
        I.SetRange(Type, I.Type::Inventory);
        I.SetRange(Blocked, false);
        I.SetFilter("Base Unit of Measure", '<>%1', '');
        I.SetFilter("Gen. Prod. Posting Group", '<>%1', '');
        I.SetFilter("Inventory Posting Group", '<>%1', '');
        I.FindFirst();
        exit(I."No.");
    end;

    local procedure NewRef(ItemNo: Code[20]; RefType: Enum "Item Reference Type"; RefTypeNo: Code[20])
    var
        Ref: Record "Item Reference";
    begin
        Ref.SetRange("Reference No.", 'XWSREF');
        Ref.DeleteAll(false);
        Ref.Init();
        Ref."Item No." := ItemNo;
        Ref."Reference Type" := RefType;
        Ref."Reference Type No." := RefTypeNo;
        Ref."Reference No." := 'XWSREF';
        Ref.Insert(false);
    end;

    [Test]
    procedure SL_ItemRef_C1()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        C: Record Customer;
        Observer: Codeunit "Probe Observer";
        Item: Code[20];
    begin
        Log.Reset();
        L.SetFilter("Document No.", 'XWS*');
        L.DeleteAll(false);
        H.SetFilter("No.", 'XWS*');
        H.DeleteAll(false);
        H.Reset();
        H.Init();
        H."Document Type" := H."Document Type"::Order;
        H."No." := 'XWS100';
        H.Insert(true);
        C.SetFilter("Customer Posting Group", '<>%1', '');
        C.SetFilter("Gen. Bus. Posting Group", '<>%1', '');
        C.SetRange(Blocked, C.Blocked::" ");
        C.SetRange("Currency Code", '');
        C.FindFirst();
        H.Validate("Sell-to Customer No.", C."No.");
        H.Modify(true);
        Item := ItemNo();
        Lib.CreateSalesLineSimple(L, H);
        L.Validate(Type, L.Type::Item);
        L.Validate("No.", Item);
        L.Validate(Quantity, 1);
        L.Modify(true);
        NewRef(Item, Enum::"Item Reference Type"::Customer, C."No.");
        Log.SetMode('c1');
        L.Validate("Item Reference No.", 'XWSREF');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Format(L.Type) + '|' + Format(L."No." = Item) + '|' + L."Item Reference No." + '|' + Format(L.Quantity));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'U by=5725 cur=0 x=Item|XWS100/10000|no=same|ref=|q=1 rref=XWSREF');
        Observer.Expect('final', 'Item|Yes|XWSREF|1');
        Observer.Verify();
    end;

    [Test]
    procedure PL_ItemRef_C1()
    var
        H: Record "Purchase Header";
        L: Record "Purchase Line";
        V: Record Vendor;
        Observer: Codeunit "Probe Observer";
        Item: Code[20];
    begin
        Log.Reset();
        L.SetFilter("Document No.", 'XWS*');
        L.DeleteAll(false);
        H.SetFilter("No.", 'XWS*');
        H.DeleteAll(false);
        H.Reset();
        H.Init();
        H."Document Type" := H."Document Type"::Order;
        H."No." := 'XWS100';
        H.Insert(true);
        V.SetFilter("Vendor Posting Group", '<>%1', '');
        V.SetFilter("Gen. Bus. Posting Group", '<>%1', '');
        V.SetRange(Blocked, V.Blocked::" ");
        V.SetRange("Currency Code", '');
        V.FindFirst();
        H.Validate("Buy-from Vendor No.", V."No.");
        H.Modify(true);
        Item := ItemNo();
        Lib.CreatePurchLineSimple(L, H);
        L.Validate(Type, L.Type::Item);
        L.Validate("No.", Item);
        L.Validate(Quantity, 1);
        L.Modify(true);
        NewRef(Item, Enum::"Item Reference Type"::Vendor, V."No.");
        Log.SetMode('c1');
        L.Validate("Item Reference No.", 'XWSREF');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Format(L.Type) + '|' + Format(L."No." = Item) + '|' + L."Item Reference No." + '|' + Format(L.Quantity));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'U by=6 cur=0 x=Item|XWS100/10000|no=same|ref=XWSREF|q=1 rref=');
        Observer.Expect('l2', 'U by=5725 cur=0 x=Item|XWS100/10000|no=same|ref=|q=1 rref=');
        Observer.Expect('l3', 'U by=5725 cur=0 x=Item|XWS100/10000|no=same|ref=|q=1 rref=XWSREF');
        Observer.Expect('final', 'Item|Yes|XWSREF|1');
        Observer.Verify();
    end;

    [Test]
    procedure SL_ItemRef_C2()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        C: Record Customer;
        Observer: Codeunit "Probe Observer";
        Item: Code[20];
    begin
        Log.Reset();
        L.SetFilter("Document No.", 'XWS*');
        L.DeleteAll(false);
        H.SetFilter("No.", 'XWS*');
        H.DeleteAll(false);
        H.Reset();
        H.Init();
        H."Document Type" := H."Document Type"::Order;
        H."No." := 'XWS100';
        H.Insert(true);
        C.SetFilter("Customer Posting Group", '<>%1', '');
        C.SetFilter("Gen. Bus. Posting Group", '<>%1', '');
        C.SetRange(Blocked, C.Blocked::" ");
        C.SetRange("Currency Code", '');
        C.FindFirst();
        H.Validate("Sell-to Customer No.", C."No.");
        H.Modify(true);
        Item := ItemNo();
        Lib.CreateSalesLineSimple(L, H);
        L.Validate(Type, L.Type::Item);
        L.Validate("No.", Item);
        L.Validate(Quantity, 1);
        L.Modify(true);
        NewRef(Item, Enum::"Item Reference Type"::Customer, C."No.");
        Log.SetMode('c2');
        L.Validate("Item Reference No.", 'XWSREF');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Format(L.Type) + '|' + Format(L."No." = Item) + '|' + L."Item Reference No." + '|' + Format(L.Quantity));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'U by=5725 cur=0 x=Item|XWS100/10000|no=same|ref=|q=1 rref=XWSREF');
        Observer.Expect('final', 'Item|Yes|XWSREF|1');
        Observer.Verify();
    end;

    [Test]
    procedure PL_ItemRef_C2()
    var
        H: Record "Purchase Header";
        L: Record "Purchase Line";
        V: Record Vendor;
        Observer: Codeunit "Probe Observer";
        Item: Code[20];
    begin
        Log.Reset();
        L.SetFilter("Document No.", 'XWS*');
        L.DeleteAll(false);
        H.SetFilter("No.", 'XWS*');
        H.DeleteAll(false);
        H.Reset();
        H.Init();
        H."Document Type" := H."Document Type"::Order;
        H."No." := 'XWS100';
        H.Insert(true);
        V.SetFilter("Vendor Posting Group", '<>%1', '');
        V.SetFilter("Gen. Bus. Posting Group", '<>%1', '');
        V.SetRange(Blocked, V.Blocked::" ");
        V.SetRange("Currency Code", '');
        V.FindFirst();
        H.Validate("Buy-from Vendor No.", V."No.");
        H.Modify(true);
        Item := ItemNo();
        Lib.CreatePurchLineSimple(L, H);
        L.Validate(Type, L.Type::Item);
        L.Validate("No.", Item);
        L.Validate(Quantity, 1);
        L.Modify(true);
        NewRef(Item, Enum::"Item Reference Type"::Vendor, V."No.");
        Log.SetMode('c2');
        L.Validate("Item Reference No.", 'XWSREF');
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Format(L.Type) + '|' + Format(L."No." = Item) + '|' + L."Item Reference No." + '|' + Format(L.Quantity));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'U by=6 cur=0 x=Item|XWS100/10000|no=same|ref=XWSREF|q=1 rref=');
        Observer.Expect('l2', 'U by=5725 cur=0 x=Item|XWS100/10000|no=same|ref=|q=1 rref=');
        Observer.Expect('l3', 'U by=5725 cur=0 x=Item|XWS100/10000|no=same|ref=|q=1 rref=XWSREF');
        Observer.Expect('final', 'Item|Yes|XWSREF|1');
        Observer.Verify();
    end;
}
