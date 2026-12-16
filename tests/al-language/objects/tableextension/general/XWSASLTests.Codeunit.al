// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A (XwsXaObjects.al): the log "XWS Log" (54000), the codeunits and table extensions
//   54001-54012 and the subscribers "XWS Subs" (54011); Base Application tables Sales Header and Sales Line (rows with numbers XWS.. only,
//   deleted with DeleteAll(false) at the start of each test)
// Probe (al-runner issue 6924; neighbors of corpus PRs 1837 and 1843): what xRec holds at the read sites of two call chains of a
//   partner test suite, measured over the shapes those PRs left open. Written against BC 29.0, 28.5 and 27.5 in a standalone app
//   with the same objects; all three gave the same values.
//   Chain A on Sales Line: Insert(true) or Delete(true) runs the OnInsert / OnDelete trigger of the XApp A extension. The trigger
//   logs Rec (I/D), hands xRec on and logs xRec and Rec at its end (T). Hand-on (test suffix H1..H5): H1 extension procedure
//   (var) -> codeunit (by value) reads (C); H2 (var) -> public codeunit procedure (var) -> local procedure (by value) reads (C2);
//   H3 (var) -> public (by value) -> local (var) reads (C2); H4 extension procedure BY VALUE -> codeunit (by value); H5 extension
//   procedure without parameters passes its own xRec to the codeunit. P = the extension procedure's parameter after the call.
//   Caller and record build: Assign (field assignments, Type G/L Account, then Insert(true) in the test), LibCu (a codeunit in
//   XApp A runs Init, Validate Document Type, Validate Document No., RecordRef.GetTable, Validate Line No. with a number read
//   through the RecordRef, Insert(true); Type stays blank), Local (the same sequence in the test codeunit). Header: Min (Insert(false)
//   of a bare order header) or Full (Insert(true), Validate of the sell-to customer, Modify(true)).
//   Fields: Type|Document Type Document No./Line No.|No.|Quantity|Description 2; f = the Boolean Quantity <> 0 passed along.
// Facts:
//   - OnInsert: every read site (codeunit at one or two levels, var or by value at each level, the by-value and the own-xRec
//     extension procedure, the var parameter after the call, the trigger at its end) gives the record as the caller passed it to
//     Insert(true), the same values as Rec. For the library sequence that is the blank-Type line with the document key and Line
//     No. 10000 (Quantity 0). Minimal or full header: same values.
//   - OnDelete after Get and an assignment of Description 2: xRec is the variable as passed to Delete(true) (the assigned value
//     CALLER, not the stored STORED), at every read site.
// Not measured: Library - Sales itself (no corpus app depends on Microsoft's test libraries; the LibCu sequence copies its
//   statement order); OnModify, Rename and the OnBefore/OnAfter triggers; lines of type Item.
// BC versions: 27, 28, 29

codeunit 54020 "XWS A SL Tests"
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

    local procedure Start(var H: Record "Sales Header"; Full: Boolean)
    var
        L: Record "Sales Line";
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
        if not Full then begin
            H.Insert(false);
            exit;
        end;
        H.Insert(true);
        H.Validate("Sell-to Customer No.", PartyNo());
        H.Modify(true);
    end;

    local procedure PartyNo(): Code[20]
    var
        C: Record Customer;
    begin
        C.SetFilter("Customer Posting Group", '<>%1', '');
        C.SetFilter("Gen. Bus. Posting Group", '<>%1', '');
        C.SetRange(Blocked, C.Blocked::" ");
        C.SetRange("Currency Code", '');
        C.FindFirst();
        exit(C."No.");
    end;

    local procedure NewLine(var L: Record "Sales Line")
    begin
        L.Init();
        L."Document Type" := L."Document Type"::Order;
        L."Document No." := 'XWS100';
        L."Line No." := 10000;
        L.Type := L.Type::"G/L Account";
        L."No." := 'XWSGL';
        L.Quantity := 5;
        L."Description 2" := 'CALLER';
    end;

    // The library sequence in the test codeunit itself.
    local procedure LocalSimple(var L: Record "Sales Line"; H: Record "Sales Header")
    var
        RecRef: RecordRef;
    begin
        L.Init();
        L.Validate("Document Type", H."Document Type");
        L.Validate("Document No.", H."No.");
        RecRef.GetTable(L);
        L.Validate("Line No.", Lib.NextLineNo(RecRef));
        L.Insert(true);
    end;

    [Test]
    procedure Ins_Assign_Min_H1()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        NewLine(L);
        Log.SetMode('h1');
        L.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER f=Yes');
        Observer.Expect('l3', 'P x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l4', 'T x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('final', 'G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Assign_Min_H2()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        NewLine(L);
        Log.SetMode('h2');
        L.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l2', 'C2 x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER f=Yes');
        Observer.Expect('l3', 'P x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l4', 'T x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('final', 'G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Assign_Min_H3()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        NewLine(L);
        Log.SetMode('h3');
        L.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l2', 'C2 x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER f=Yes');
        Observer.Expect('l3', 'P x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l4', 'T x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('final', 'G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Assign_Min_H4()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        NewLine(L);
        Log.SetMode('h4');
        L.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER f=Yes');
        Observer.Expect('l3', 'P x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l4', 'T x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('final', 'G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Assign_Min_H5()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        NewLine(L);
        Log.SetMode('h5');
        L.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER f=Yes');
        Observer.Expect('l3', 'P x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l4', 'T x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('final', 'G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Assign_Full_H1()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, true);
        NewLine(L);
        Log.SetMode('h1');
        L.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER f=Yes');
        Observer.Expect('l3', 'P x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l4', 'T x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('final', 'G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Assign_Full_H2()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, true);
        NewLine(L);
        Log.SetMode('h2');
        L.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l2', 'C2 x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER f=Yes');
        Observer.Expect('l3', 'P x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l4', 'T x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('final', 'G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Assign_Full_H3()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, true);
        NewLine(L);
        Log.SetMode('h3');
        L.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l2', 'C2 x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER f=Yes');
        Observer.Expect('l3', 'P x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l4', 'T x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('final', 'G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Assign_Full_H4()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, true);
        NewLine(L);
        Log.SetMode('h4');
        L.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER f=Yes');
        Observer.Expect('l3', 'P x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l4', 'T x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('final', 'G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Assign_Full_H5()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, true);
        NewLine(L);
        Log.SetMode('h5');
        L.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER f=Yes');
        Observer.Expect('l3', 'P x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l4', 'T x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('final', 'G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LibCu_Min_H1()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        Log.SetMode('h1');
        Lib.CreateSalesLineSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LibCu_Min_H2()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        Log.SetMode('h2');
        Lib.CreateSalesLineSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C2 x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LibCu_Min_H3()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        Log.SetMode('h3');
        Lib.CreateSalesLineSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C2 x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LibCu_Min_H4()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        Log.SetMode('h4');
        Lib.CreateSalesLineSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LibCu_Min_H5()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        Log.SetMode('h5');
        Lib.CreateSalesLineSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LibCu_Full_H1()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, true);
        Log.SetMode('h1');
        Lib.CreateSalesLineSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LibCu_Full_H2()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, true);
        Log.SetMode('h2');
        Lib.CreateSalesLineSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C2 x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LibCu_Full_H3()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, true);
        Log.SetMode('h3');
        Lib.CreateSalesLineSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C2 x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LibCu_Full_H4()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, true);
        Log.SetMode('h4');
        Lib.CreateSalesLineSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_LibCu_Full_H5()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, true);
        Log.SetMode('h5');
        Lib.CreateSalesLineSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Local_Min_H1()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        Log.SetMode('h1');
        LocalSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Local_Min_H2()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        Log.SetMode('h2');
        LocalSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C2 x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Local_Min_H3()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        Log.SetMode('h3');
        LocalSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C2 x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Local_Min_H4()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        Log.SetMode('h4');
        LocalSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Local_Min_H5()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        Log.SetMode('h5');
        LocalSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Local_Full_H1()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, true);
        Log.SetMode('h1');
        LocalSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Local_Full_H2()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, true);
        Log.SetMode('h2');
        LocalSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C2 x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Local_Full_H3()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, true);
        Log.SetMode('h3');
        LocalSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C2 x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Local_Full_H4()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, true);
        Log.SetMode('h4');
        LocalSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_Local_Full_H5()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, true);
        Log.SetMode('h5');
        LocalSimple(L, H);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'I r= |Order XWS100/10000||0|');
        Observer.Expect('l2', 'C x= |Order XWS100/10000||0| f=No');
        Observer.Expect('l3', 'P x= |Order XWS100/10000||0|');
        Observer.Expect('l4', 'T x= |Order XWS100/10000||0| r= |Order XWS100/10000||0|');
        Observer.Expect('final', ' |Order XWS100/10000||0|');
        Observer.Verify();
    end;

    [Test]
    procedure Del_Assign_Min_H1()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        NewLine(L);
        L."Description 2" := 'STORED';
        L.Insert(false);
        Clear(L);
        L.Get(L."Document Type"::Order, 'XWS100', 10000);
        L."Description 2" := 'CALLER';
        Log.SetMode('h1');
        L.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'D r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER f=Yes');
        Observer.Expect('l3', 'P x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l4', 'T x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('final', 'G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Del_Assign_Min_H2()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        NewLine(L);
        L."Description 2" := 'STORED';
        L.Insert(false);
        Clear(L);
        L.Get(L."Document Type"::Order, 'XWS100', 10000);
        L."Description 2" := 'CALLER';
        Log.SetMode('h2');
        L.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'D r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l2', 'C2 x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER f=Yes');
        Observer.Expect('l3', 'P x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l4', 'T x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('final', 'G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Del_Assign_Min_H3()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        NewLine(L);
        L."Description 2" := 'STORED';
        L.Insert(false);
        Clear(L);
        L.Get(L."Document Type"::Order, 'XWS100', 10000);
        L."Description 2" := 'CALLER';
        Log.SetMode('h3');
        L.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'D r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l2', 'C2 x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER f=Yes');
        Observer.Expect('l3', 'P x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l4', 'T x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('final', 'G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Del_Assign_Min_H4()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        NewLine(L);
        L."Description 2" := 'STORED';
        L.Insert(false);
        Clear(L);
        L.Get(L."Document Type"::Order, 'XWS100', 10000);
        L."Description 2" := 'CALLER';
        Log.SetMode('h4');
        L.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'D r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER f=Yes');
        Observer.Expect('l3', 'P x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l4', 'T x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('final', 'G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Del_Assign_Min_H5()
    var
        H: Record "Sales Header";
        L: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        Start(H, false);
        NewLine(L);
        L."Description 2" := 'STORED';
        L.Insert(false);
        Clear(L);
        L.Get(L."Document Type"::Order, 'XWS100', 10000);
        L."Description 2" := 'CALLER';
        Log.SetMode('h5');
        L.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Observer.Observe('final', Log.SL(L));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'D r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER f=Yes');
        Observer.Expect('l3', 'P x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('l4', 'T x=G/L Account|Order XWS100/10000|XWSGL|5|CALLER r=G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Expect('final', 'G/L Account|Order XWS100/10000|XWSGL|5|CALLER');
        Observer.Verify();
    end;
}
