// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XRecLayoutObjects.al (54400-54406: codeunits, Sales Line and Customer table extensions and
//   a subscriber in this app); XApp A (WxlXaObjects.al, 54420-54425: the log "XA WXL Log", codeunits, table extensions, a
//   subscriber); XApp P (54440-54446, reached through Codeunit.Run of its bridge 54446 with a temporary Name/Value Buffer, because
//   this app's dependency list is asserted elsewhere and must not grow); XApp Q (54461-54465); XApp R (54480); Base Application
//   tables Sales Header, Sales Line and Customer (rows with numbers XWL.. only, deleted with DeleteAll(false) at the start of each
//   test).
// Probe (al-runner issue 6924): does xRec at the end of the two partner call chains of XRecChainsTests.al depend on the app layout,
//   that is, on which app holds the table extension, the event subscriber and the called codeunit, and on what that app declares?
//   Chain A: Insert(true), Modify(true) or Delete(true) of a Sales Line; the extension trigger calls a local procedure, which calls
//   a public extension procedure with the parameter var xSalesLine, which passes it by value to a codeunit that reads Type first;
//   then a second extension procedure reads xRec. Mode cu only reads; mode varchg assigns two fields of the var parameter first.
//   Chain B: Validate("VAT Registration No.") on a Customer raises OnBeforeVATRegistrationValidation; the subscriber (var Customer)
//   calls an extension procedure without parameters, which passes Rec and xRec as var to a codeunit. Mode b only reads; bpw: the
//   extension procedure assigns xRec.Name first; bcw: the codeunit assigns its var parameter xCustomer.Name. In bpw and bcw the
//   extension procedure reads xRec after the call (E) and the subscriber then calls a second extension procedure (F).
//   Buffer origins before the Validate (chain B): Get of a row inserted in the test; Insert, Commit, Get, Modify(false); Insert,
//   Commit, Get, Rename; Insert, Commit, GetBySystemId; Insert, Get, Commit, Modify(false); Insert(false), Rename; Insert, Commit,
//   another variable Get and Modify(false), Get.
//   Layouts (the test name says which):
//   - Main: table extension, codeunit and subscriber in this test app.
//   - Split: table extension and subscriber in this test app, codeunit in XApp A.
//   - A: all in XApp A (platform; dependencies exactly System Application and Base Application; no application property).
//   - AMainSub: table extension and codeunit in XApp A, subscriber in this test app (the layout of XRecChainsTests.al).
//   - AOtherSub: table extension and codeunit in XApp A, subscriber in XApp R (platform; System Application, Base Application
//     and XApp A). Chain B only.
//   - P: all in XApp P (platform and application, no dependencies listed). No app depends on P.
//   - Q: all in XApp Q (platform and application, plus System Application, Base Application and the non-Microsoft XApp A).
//   Log lines: I/M/D r= (Rec in the trigger), C x= (codeunit), Q x= (second procedure), T2 (trigger at the end, varchg); chain B
//   C same=.. r=.. x=.. (codeunit), E x= (extension procedure after the call), F r=.. x=.. (second procedure). Sales Line fields:
//   Type|Document No./Line No.|No.|Quantity|Description 2. Customer fields: No.|Name|VAT Registration No.|whether Last Date
//   Modified is empty. "after" is the test's own record after the Validate.
// Facts (BC 27.5, 28.5 and 29.0 gave the same values, first in a standalone app set with the same objects):
//   - Every layout gives the same values for every cell: the app that holds the extension, the subscriber or the codeunit, and its
//     platform, application and dependency properties, do not change xRec.
//   - Chain A: in OnInsert xRec is the record as passed to Insert(true); in OnModify it is the record as passed to Modify(true) (the
//     new values); in OnDelete it is the row as Get read it. An assignment to the var parameter changes xRec itself (the codeunit,
//     the second procedure and the trigger read it); Rec does not change.
//   - Chain B: in the codeunit xRec is the record before the Validate (old VAT number, every other field as in Rec) for every
//     buffer origin above, Rename and GetBySystemId included. An assignment to xRec in the extension procedure, or by the codeunit
//     to its var parameter, stays on the record's xRec: the procedure after the call and a second procedure called by the
//     subscriber read it. The test's own record after the Validate has the new VAT number and the other fields unchanged.
// Not measured: the extension in one app and the codeunit in an app it does not reach through the extension's app (only Split);
//   other dependency forms (a dependency on a test library, a propagated dependency); apps loaded under another publisher or
//   version; Validate from a page; Country/Region Code as the event's entry field; the base validation with IsHandled false.
// BC versions: 27, 28, 29

codeunit 54410 "LT WXL Layout Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA WXL Log";
        Buf: Record "Name/Value Buffer" temporary;

    local procedure Bridge(Cmd: Text; Val: Text)
    begin
        Buf.Reset();
        Buf.DeleteAll();
        Buf.Init();
        Buf.Name := CopyStr(Cmd, 1, MaxStrLen(Buf.Name));
        Buf.Value := CopyStr(Val, 1, MaxStrLen(Buf.Value));
        Codeunit.Run(54446, Buf); // "XP WXL Bridge" in XApp P
    end;

    local procedure ResetLogs()
    begin
        Log.Reset();
        Bridge('reset', '');
    end;

    local procedure SetMode(Layout: Text; Mode: Text)
    begin
        if Layout = 'P' then begin
            Log.SetMode('', '');
            Bridge('mode', Mode);
        end else begin
            Bridge('mode', '');
            if Mode = '' then
                Log.SetMode('', '')
            else
                Log.SetMode(Layout, Mode);
        end;
    end;

    local procedure ObserveLog(Layout: Text; var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        if Layout = 'P' then begin
            Bridge('dump', '');
            Buf.Reset();
            Observer.Observe('lines', Format(Buf.Count()));
            if Buf.FindSet() then
                repeat
                    Observer.Observe('l' + Format(Buf.ID), Buf.Value);
                until Buf.Next() = 0;
            exit;
        end;
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    local procedure StartA()
    var
        SH: Record "Sales Header";
        SL: Record "Sales Line";
    begin
        ResetLogs();
        SL.SetFilter("Document No.", 'XWL*');
        SL.DeleteAll(false);
        SH.SetFilter("No.", 'XWL*');
        SH.DeleteAll(false);
        SH.Init();
        SH."Document Type" := SH."Document Type"::Order;
        SH."No." := 'XWL100';
        SH.Insert(false);
    end;

    local procedure NewLine(var SL: Record "Sales Line"; Qty: Decimal; Desc: Text[50])
    begin
        SL.Init();
        SL."Document Type" := SL."Document Type"::Order;
        SL."Document No." := 'XWL100';
        SL."Line No." := 10000;
        SL.Type := SL.Type::"G/L Account";
        SL."No." := 'XWLGL';
        SL.Quantity := Qty;
        SL."Description 2" := Desc;
    end;

    local procedure SeedLine(var SL: Record "Sales Line")
    begin
        NewLine(SL, 5, 'OLD');
        SL.Insert(false);
        Clear(SL);
        SL.Get(SL."Document Type"::Order, 'XWL100', 10000);
    end;

    local procedure StartB()
    var
        C: Record Customer;
    begin
        ResetLogs();
        C.SetFilter("No.", 'XWL*');
        C.DeleteAll(false);
    end;

    local procedure LC(var C: Record Customer): Text
    begin
        exit(C."No." + '|' + C.Name + '|' + C."VAT Registration No." + '|' + Format(C."Last Date Modified" = 0D));
    end;

    [Test]
    procedure A_Main_Insert()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        NewLine(SL, 5, 'CALLER');
        SetMode('Main', 'cu');
        SL.Insert(true);
        SetMode('Main', '');
        ObserveLog('Main', Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I r=G/L Account|XWL100/10000|XWLGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|5|CALLER flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure A_Main_Modify()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SL.Quantity := 7;
        SL."Description 2" := 'NEW';
        SetMode('Main', 'cu');
        SL.Modify(true);
        SetMode('Main', '');
        ObserveLog('Main', Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'M r=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|7|NEW flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure A_Main_Delete()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SetMode('Main', 'cu');
        SL.Delete(true);
        SetMode('Main', '');
        ObserveLog('Main', Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D r=G/L Account|XWL100/10000|XWLGL|5|OLD');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|5|OLD flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|5|OLD');
        Observer.Verify();
    end;

    [Test]
    procedure A_Main_ModifyProcAssigns()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SL.Quantity := 7;
        SL."Description 2" := 'NEW';
        SetMode('Main', 'varchg');
        SL.Modify(true);
        SetMode('Main', '');
        ObserveLog('Main', Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'M r=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|98|P flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|98|P');
        Observer.Expect('l4', 'T2 x=G/L Account|XWL100/10000|XWLGL|98|P r=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure A_Split_Insert()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        NewLine(SL, 5, 'CALLER');
        SetMode('Split', 'cu');
        SL.Insert(true);
        SetMode('Split', '');
        ObserveLog('Split', Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I r=G/L Account|XWL100/10000|XWLGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|5|CALLER flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure A_Split_Modify()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SL.Quantity := 7;
        SL."Description 2" := 'NEW';
        SetMode('Split', 'cu');
        SL.Modify(true);
        SetMode('Split', '');
        ObserveLog('Split', Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'M r=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|7|NEW flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure A_Split_Delete()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SetMode('Split', 'cu');
        SL.Delete(true);
        SetMode('Split', '');
        ObserveLog('Split', Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D r=G/L Account|XWL100/10000|XWLGL|5|OLD');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|5|OLD flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|5|OLD');
        Observer.Verify();
    end;

    [Test]
    procedure A_Split_ModifyProcAssigns()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SL.Quantity := 7;
        SL."Description 2" := 'NEW';
        SetMode('Split', 'varchg');
        SL.Modify(true);
        SetMode('Split', '');
        ObserveLog('Split', Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'M r=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|98|P flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|98|P');
        Observer.Expect('l4', 'T2 x=G/L Account|XWL100/10000|XWLGL|98|P r=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure A_A_Insert()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        NewLine(SL, 5, 'CALLER');
        SetMode('A', 'cu');
        SL.Insert(true);
        SetMode('A', '');
        ObserveLog('A', Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I r=G/L Account|XWL100/10000|XWLGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|5|CALLER flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure A_A_Modify()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SL.Quantity := 7;
        SL."Description 2" := 'NEW';
        SetMode('A', 'cu');
        SL.Modify(true);
        SetMode('A', '');
        ObserveLog('A', Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'M r=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|7|NEW flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure A_A_Delete()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SetMode('A', 'cu');
        SL.Delete(true);
        SetMode('A', '');
        ObserveLog('A', Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D r=G/L Account|XWL100/10000|XWLGL|5|OLD');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|5|OLD flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|5|OLD');
        Observer.Verify();
    end;

    [Test]
    procedure A_A_ModifyProcAssigns()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SL.Quantity := 7;
        SL."Description 2" := 'NEW';
        SetMode('A', 'varchg');
        SL.Modify(true);
        SetMode('A', '');
        ObserveLog('A', Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'M r=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|98|P flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|98|P');
        Observer.Expect('l4', 'T2 x=G/L Account|XWL100/10000|XWLGL|98|P r=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure A_P_Insert()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        NewLine(SL, 5, 'CALLER');
        SetMode('P', 'cu');
        SL.Insert(true);
        SetMode('P', '');
        ObserveLog('P', Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I r=G/L Account|XWL100/10000|XWLGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|5|CALLER flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure A_P_Modify()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SL.Quantity := 7;
        SL."Description 2" := 'NEW';
        SetMode('P', 'cu');
        SL.Modify(true);
        SetMode('P', '');
        ObserveLog('P', Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'M r=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|7|NEW flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure A_P_Delete()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SetMode('P', 'cu');
        SL.Delete(true);
        SetMode('P', '');
        ObserveLog('P', Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D r=G/L Account|XWL100/10000|XWLGL|5|OLD');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|5|OLD flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|5|OLD');
        Observer.Verify();
    end;

    [Test]
    procedure A_P_ModifyProcAssigns()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SL.Quantity := 7;
        SL."Description 2" := 'NEW';
        SetMode('P', 'varchg');
        SL.Modify(true);
        SetMode('P', '');
        ObserveLog('P', Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'M r=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|98|P flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|98|P');
        Observer.Expect('l4', 'T2 x=G/L Account|XWL100/10000|XWLGL|98|P r=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure A_Q_Insert()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        NewLine(SL, 5, 'CALLER');
        SetMode('Q', 'cu');
        SL.Insert(true);
        SetMode('Q', '');
        ObserveLog('Q', Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'I r=G/L Account|XWL100/10000|XWLGL|5|CALLER');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|5|CALLER flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|5|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure A_Q_Modify()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SL.Quantity := 7;
        SL."Description 2" := 'NEW';
        SetMode('Q', 'cu');
        SL.Modify(true);
        SetMode('Q', '');
        ObserveLog('Q', Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'M r=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|7|NEW flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure A_Q_Delete()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SetMode('Q', 'cu');
        SL.Delete(true);
        SetMode('Q', '');
        ObserveLog('Q', Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D r=G/L Account|XWL100/10000|XWLGL|5|OLD');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|5|OLD flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|5|OLD');
        Observer.Verify();
    end;

    [Test]
    procedure A_Q_ModifyProcAssigns()
    var
        SL: Record "Sales Line";
        Observer: Codeunit "Probe Observer";
    begin
        StartA();
        SeedLine(SL);
        SL.Quantity := 7;
        SL."Description 2" := 'NEW';
        SetMode('Q', 'varchg');
        SL.Modify(true);
        SetMode('Q', '');
        ObserveLog('Q', Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'M r=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Expect('l2', 'C x=G/L Account|XWL100/10000|XWLGL|98|P flag=Yes');
        Observer.Expect('l3', 'Q x=G/L Account|XWL100/10000|XWLGL|98|P');
        Observer.Expect('l4', 'T2 x=G/L Account|XWL100/10000|XWLGL|98|P r=G/L Account|XWL100/10000|XWLGL|7|NEW');
        Observer.Verify();
    end;

    [Test]
    procedure B_Main_AfterGet()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('Main', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Main', '');
        ObserveLog('Main', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Main_ProcAssignsXRec()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('Main', 'bpw');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Main', '');
        ObserveLog('Main', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('l2', 'E x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('l3', 'F r=XWL1|OLDN|NEWVAT|Yes x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Main_CodeunitAssignsXRec()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('Main', 'bcw');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Main', '');
        ObserveLog('Main', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('l2', 'E x=XWL1|CW|OLDVAT|Yes');
        Observer.Expect('l3', 'F r=XWL1|OLDN|NEWVAT|Yes x=XWL1|CW|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Main_GetCommittedThenModify()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Clear(C);
        C.Get('XWL1');
        C.Name := 'MODN';
        C.Modify(false);
        SetMode('Main', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Main', '');
        ObserveLog('Main', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|MODN|NEWVAT|Yes x=XWL1|MODN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|MODN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Main_GetCommittedThenRename()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Clear(C);
        C.Get('XWL1');
        C.Rename('XWL2');
        SetMode('Main', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Main', '');
        ObserveLog('Main', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL2|OLDN|NEWVAT|No x=XWL2|OLDN|OLDVAT|No');
        Observer.Expect('after', 'XWL2|OLDN|NEWVAT|No');
        Observer.Verify();
    end;

    [Test]
    procedure B_Main_GetBySystemIdCommitted()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Id := C.SystemId;
        Commit();
        Clear(C);
        C.GetBySystemId(Id);
        SetMode('Main', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Main', '');
        ObserveLog('Main', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Main_ModifyAfterCommit()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        Commit();
        C.Name := 'MODN';
        C.Modify(false);
        SetMode('Main', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Main', '');
        ObserveLog('Main', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|MODN|NEWVAT|Yes x=XWL1|MODN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|MODN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Main_InsertThenRename()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        C.Rename('XWL2');
        SetMode('Main', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Main', '');
        ObserveLog('Main', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL2|OLDN|NEWVAT|No x=XWL2|OLDN|OLDVAT|No');
        Observer.Expect('after', 'XWL2|OLDN|NEWVAT|No');
        Observer.Verify();
    end;

    [Test]
    procedure B_Main_GetOfRowOtherVarModified()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Other.Get('XWL1');
        Other.Name := 'OTHN';
        Other.Modify(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('Main', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Main', '');
        ObserveLog('Main', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OTHN|NEWVAT|Yes x=XWL1|OTHN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OTHN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Split_AfterGet()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('Split', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Split', '');
        ObserveLog('Split', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Split_ProcAssignsXRec()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('Split', 'bpw');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Split', '');
        ObserveLog('Split', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('l2', 'E x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('l3', 'F r=XWL1|OLDN|NEWVAT|Yes x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Split_CodeunitAssignsXRec()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('Split', 'bcw');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Split', '');
        ObserveLog('Split', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('l2', 'E x=XWL1|CW|OLDVAT|Yes');
        Observer.Expect('l3', 'F r=XWL1|OLDN|NEWVAT|Yes x=XWL1|CW|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Split_GetCommittedThenModify()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Clear(C);
        C.Get('XWL1');
        C.Name := 'MODN';
        C.Modify(false);
        SetMode('Split', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Split', '');
        ObserveLog('Split', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|MODN|NEWVAT|Yes x=XWL1|MODN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|MODN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Split_GetCommittedThenRename()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Clear(C);
        C.Get('XWL1');
        C.Rename('XWL2');
        SetMode('Split', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Split', '');
        ObserveLog('Split', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL2|OLDN|NEWVAT|No x=XWL2|OLDN|OLDVAT|No');
        Observer.Expect('after', 'XWL2|OLDN|NEWVAT|No');
        Observer.Verify();
    end;

    [Test]
    procedure B_Split_GetBySystemIdCommitted()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Id := C.SystemId;
        Commit();
        Clear(C);
        C.GetBySystemId(Id);
        SetMode('Split', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Split', '');
        ObserveLog('Split', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Split_ModifyAfterCommit()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        Commit();
        C.Name := 'MODN';
        C.Modify(false);
        SetMode('Split', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Split', '');
        ObserveLog('Split', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|MODN|NEWVAT|Yes x=XWL1|MODN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|MODN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Split_InsertThenRename()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        C.Rename('XWL2');
        SetMode('Split', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Split', '');
        ObserveLog('Split', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL2|OLDN|NEWVAT|No x=XWL2|OLDN|OLDVAT|No');
        Observer.Expect('after', 'XWL2|OLDN|NEWVAT|No');
        Observer.Verify();
    end;

    [Test]
    procedure B_Split_GetOfRowOtherVarModified()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Other.Get('XWL1');
        Other.Name := 'OTHN';
        Other.Modify(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('Split', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Split', '');
        ObserveLog('Split', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OTHN|NEWVAT|Yes x=XWL1|OTHN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OTHN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_A_AfterGet()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('A', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('A', '');
        ObserveLog('A', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_A_ProcAssignsXRec()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('A', 'bpw');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('A', '');
        ObserveLog('A', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('l2', 'E x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('l3', 'F r=XWL1|OLDN|NEWVAT|Yes x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_A_CodeunitAssignsXRec()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('A', 'bcw');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('A', '');
        ObserveLog('A', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('l2', 'E x=XWL1|CW|OLDVAT|Yes');
        Observer.Expect('l3', 'F r=XWL1|OLDN|NEWVAT|Yes x=XWL1|CW|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_A_GetCommittedThenModify()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Clear(C);
        C.Get('XWL1');
        C.Name := 'MODN';
        C.Modify(false);
        SetMode('A', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('A', '');
        ObserveLog('A', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|MODN|NEWVAT|Yes x=XWL1|MODN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|MODN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_A_GetCommittedThenRename()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Clear(C);
        C.Get('XWL1');
        C.Rename('XWL2');
        SetMode('A', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('A', '');
        ObserveLog('A', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL2|OLDN|NEWVAT|No x=XWL2|OLDN|OLDVAT|No');
        Observer.Expect('after', 'XWL2|OLDN|NEWVAT|No');
        Observer.Verify();
    end;

    [Test]
    procedure B_A_GetBySystemIdCommitted()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Id := C.SystemId;
        Commit();
        Clear(C);
        C.GetBySystemId(Id);
        SetMode('A', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('A', '');
        ObserveLog('A', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_A_ModifyAfterCommit()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        Commit();
        C.Name := 'MODN';
        C.Modify(false);
        SetMode('A', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('A', '');
        ObserveLog('A', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|MODN|NEWVAT|Yes x=XWL1|MODN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|MODN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_A_InsertThenRename()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        C.Rename('XWL2');
        SetMode('A', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('A', '');
        ObserveLog('A', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL2|OLDN|NEWVAT|No x=XWL2|OLDN|OLDVAT|No');
        Observer.Expect('after', 'XWL2|OLDN|NEWVAT|No');
        Observer.Verify();
    end;

    [Test]
    procedure B_A_GetOfRowOtherVarModified()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Other.Get('XWL1');
        Other.Name := 'OTHN';
        Other.Modify(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('A', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('A', '');
        ObserveLog('A', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OTHN|NEWVAT|Yes x=XWL1|OTHN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OTHN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_AMainSub_AfterGet()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('AMainSub', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AMainSub', '');
        ObserveLog('AMainSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_AMainSub_ProcAssignsXRec()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('AMainSub', 'bpw');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AMainSub', '');
        ObserveLog('AMainSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('l2', 'E x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('l3', 'F r=XWL1|OLDN|NEWVAT|Yes x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_AMainSub_CodeunitAssignsXRec()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('AMainSub', 'bcw');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AMainSub', '');
        ObserveLog('AMainSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('l2', 'E x=XWL1|CW|OLDVAT|Yes');
        Observer.Expect('l3', 'F r=XWL1|OLDN|NEWVAT|Yes x=XWL1|CW|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_AMainSub_GetCommittedThenModify()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Clear(C);
        C.Get('XWL1');
        C.Name := 'MODN';
        C.Modify(false);
        SetMode('AMainSub', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AMainSub', '');
        ObserveLog('AMainSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|MODN|NEWVAT|Yes x=XWL1|MODN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|MODN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_AMainSub_GetCommittedThenRename()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Clear(C);
        C.Get('XWL1');
        C.Rename('XWL2');
        SetMode('AMainSub', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AMainSub', '');
        ObserveLog('AMainSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL2|OLDN|NEWVAT|No x=XWL2|OLDN|OLDVAT|No');
        Observer.Expect('after', 'XWL2|OLDN|NEWVAT|No');
        Observer.Verify();
    end;

    [Test]
    procedure B_AMainSub_GetBySystemIdCommitted()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Id := C.SystemId;
        Commit();
        Clear(C);
        C.GetBySystemId(Id);
        SetMode('AMainSub', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AMainSub', '');
        ObserveLog('AMainSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_AMainSub_ModifyAfterCommit()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        Commit();
        C.Name := 'MODN';
        C.Modify(false);
        SetMode('AMainSub', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AMainSub', '');
        ObserveLog('AMainSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|MODN|NEWVAT|Yes x=XWL1|MODN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|MODN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_AMainSub_InsertThenRename()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        C.Rename('XWL2');
        SetMode('AMainSub', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AMainSub', '');
        ObserveLog('AMainSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL2|OLDN|NEWVAT|No x=XWL2|OLDN|OLDVAT|No');
        Observer.Expect('after', 'XWL2|OLDN|NEWVAT|No');
        Observer.Verify();
    end;

    [Test]
    procedure B_AMainSub_GetOfRowOtherVarModified()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Other.Get('XWL1');
        Other.Name := 'OTHN';
        Other.Modify(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('AMainSub', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AMainSub', '');
        ObserveLog('AMainSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OTHN|NEWVAT|Yes x=XWL1|OTHN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OTHN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_AOtherSub_AfterGet()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('AOtherSub', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AOtherSub', '');
        ObserveLog('AOtherSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_AOtherSub_ProcAssignsXRec()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('AOtherSub', 'bpw');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AOtherSub', '');
        ObserveLog('AOtherSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('l2', 'E x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('l3', 'F r=XWL1|OLDN|NEWVAT|Yes x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_AOtherSub_CodeunitAssignsXRec()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('AOtherSub', 'bcw');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AOtherSub', '');
        ObserveLog('AOtherSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('l2', 'E x=XWL1|CW|OLDVAT|Yes');
        Observer.Expect('l3', 'F r=XWL1|OLDN|NEWVAT|Yes x=XWL1|CW|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_AOtherSub_GetCommittedThenModify()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Clear(C);
        C.Get('XWL1');
        C.Name := 'MODN';
        C.Modify(false);
        SetMode('AOtherSub', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AOtherSub', '');
        ObserveLog('AOtherSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|MODN|NEWVAT|Yes x=XWL1|MODN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|MODN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_AOtherSub_GetCommittedThenRename()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Clear(C);
        C.Get('XWL1');
        C.Rename('XWL2');
        SetMode('AOtherSub', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AOtherSub', '');
        ObserveLog('AOtherSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL2|OLDN|NEWVAT|No x=XWL2|OLDN|OLDVAT|No');
        Observer.Expect('after', 'XWL2|OLDN|NEWVAT|No');
        Observer.Verify();
    end;

    [Test]
    procedure B_AOtherSub_GetBySystemIdCommitted()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Id := C.SystemId;
        Commit();
        Clear(C);
        C.GetBySystemId(Id);
        SetMode('AOtherSub', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AOtherSub', '');
        ObserveLog('AOtherSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_AOtherSub_ModifyAfterCommit()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        Commit();
        C.Name := 'MODN';
        C.Modify(false);
        SetMode('AOtherSub', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AOtherSub', '');
        ObserveLog('AOtherSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|MODN|NEWVAT|Yes x=XWL1|MODN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|MODN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_AOtherSub_InsertThenRename()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        C.Rename('XWL2');
        SetMode('AOtherSub', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AOtherSub', '');
        ObserveLog('AOtherSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL2|OLDN|NEWVAT|No x=XWL2|OLDN|OLDVAT|No');
        Observer.Expect('after', 'XWL2|OLDN|NEWVAT|No');
        Observer.Verify();
    end;

    [Test]
    procedure B_AOtherSub_GetOfRowOtherVarModified()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Other.Get('XWL1');
        Other.Name := 'OTHN';
        Other.Modify(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('AOtherSub', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('AOtherSub', '');
        ObserveLog('AOtherSub', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OTHN|NEWVAT|Yes x=XWL1|OTHN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OTHN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_P_AfterGet()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('P', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('P', '');
        ObserveLog('P', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_P_ProcAssignsXRec()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('P', 'bpw');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('P', '');
        ObserveLog('P', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('l2', 'E x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('l3', 'F r=XWL1|OLDN|NEWVAT|Yes x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_P_CodeunitAssignsXRec()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('P', 'bcw');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('P', '');
        ObserveLog('P', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('l2', 'E x=XWL1|CW|OLDVAT|Yes');
        Observer.Expect('l3', 'F r=XWL1|OLDN|NEWVAT|Yes x=XWL1|CW|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_P_GetCommittedThenModify()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Clear(C);
        C.Get('XWL1');
        C.Name := 'MODN';
        C.Modify(false);
        SetMode('P', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('P', '');
        ObserveLog('P', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|MODN|NEWVAT|Yes x=XWL1|MODN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|MODN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_P_GetCommittedThenRename()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Clear(C);
        C.Get('XWL1');
        C.Rename('XWL2');
        SetMode('P', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('P', '');
        ObserveLog('P', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL2|OLDN|NEWVAT|No x=XWL2|OLDN|OLDVAT|No');
        Observer.Expect('after', 'XWL2|OLDN|NEWVAT|No');
        Observer.Verify();
    end;

    [Test]
    procedure B_P_GetBySystemIdCommitted()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Id := C.SystemId;
        Commit();
        Clear(C);
        C.GetBySystemId(Id);
        SetMode('P', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('P', '');
        ObserveLog('P', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_P_ModifyAfterCommit()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        Commit();
        C.Name := 'MODN';
        C.Modify(false);
        SetMode('P', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('P', '');
        ObserveLog('P', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|MODN|NEWVAT|Yes x=XWL1|MODN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|MODN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_P_InsertThenRename()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        C.Rename('XWL2');
        SetMode('P', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('P', '');
        ObserveLog('P', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL2|OLDN|NEWVAT|No x=XWL2|OLDN|OLDVAT|No');
        Observer.Expect('after', 'XWL2|OLDN|NEWVAT|No');
        Observer.Verify();
    end;

    [Test]
    procedure B_P_GetOfRowOtherVarModified()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Other.Get('XWL1');
        Other.Name := 'OTHN';
        Other.Modify(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('P', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('P', '');
        ObserveLog('P', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OTHN|NEWVAT|Yes x=XWL1|OTHN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OTHN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Q_AfterGet()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('Q', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Q', '');
        ObserveLog('Q', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Q_ProcAssignsXRec()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('Q', 'bpw');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Q', '');
        ObserveLog('Q', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('l2', 'E x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('l3', 'F r=XWL1|OLDN|NEWVAT|Yes x=XWL1|PW|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Q_CodeunitAssignsXRec()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('Q', 'bcw');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Q', '');
        ObserveLog('Q', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('l2', 'E x=XWL1|CW|OLDVAT|Yes');
        Observer.Expect('l3', 'F r=XWL1|OLDN|NEWVAT|Yes x=XWL1|CW|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Q_GetCommittedThenModify()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Clear(C);
        C.Get('XWL1');
        C.Name := 'MODN';
        C.Modify(false);
        SetMode('Q', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Q', '');
        ObserveLog('Q', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|MODN|NEWVAT|Yes x=XWL1|MODN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|MODN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Q_GetCommittedThenRename()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Clear(C);
        C.Get('XWL1');
        C.Rename('XWL2');
        SetMode('Q', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Q', '');
        ObserveLog('Q', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL2|OLDN|NEWVAT|No x=XWL2|OLDN|OLDVAT|No');
        Observer.Expect('after', 'XWL2|OLDN|NEWVAT|No');
        Observer.Verify();
    end;

    [Test]
    procedure B_Q_GetBySystemIdCommitted()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Id := C.SystemId;
        Commit();
        Clear(C);
        C.GetBySystemId(Id);
        SetMode('Q', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Q', '');
        ObserveLog('Q', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OLDN|NEWVAT|Yes x=XWL1|OLDN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OLDN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Q_ModifyAfterCommit()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Clear(C);
        C.Get('XWL1');
        Commit();
        C.Name := 'MODN';
        C.Modify(false);
        SetMode('Q', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Q', '');
        ObserveLog('Q', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|MODN|NEWVAT|Yes x=XWL1|MODN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|MODN|NEWVAT|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure B_Q_InsertThenRename()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        C.Rename('XWL2');
        SetMode('Q', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Q', '');
        ObserveLog('Q', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL2|OLDN|NEWVAT|No x=XWL2|OLDN|OLDVAT|No');
        Observer.Expect('after', 'XWL2|OLDN|NEWVAT|No');
        Observer.Verify();
    end;

    [Test]
    procedure B_Q_GetOfRowOtherVarModified()
    var
        C: Record Customer;
        Other: Record Customer;
        Observer: Codeunit "Probe Observer";
        Id: Guid;
    begin
        StartB();
        C.Init();
        C."No." := 'XWL1';
        C.Name := 'OLDN';
        C."VAT Registration No." := 'OLDVAT';
        C.Insert(false);
        Commit();
        Other.Get('XWL1');
        Other.Name := 'OTHN';
        Other.Modify(false);
        Clear(C);
        C.Get('XWL1');
        SetMode('Q', 'b');
        C.Validate("VAT Registration No.", 'NEWVAT');
        SetMode('Q', '');
        ObserveLog('Q', Observer);
        Observer.Observe('after', LC(C));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'C same=No r=XWL1|OTHN|NEWVAT|Yes x=XWL1|OTHN|OLDVAT|Yes');
        Observer.Expect('after', 'XWL1|OTHN|NEWVAT|Yes');
        Observer.Verify();
    end;
}
