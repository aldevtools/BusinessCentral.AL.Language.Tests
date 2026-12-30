// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-run--method
// Scope: in-scope
// Fixtures used: Assert; "PVK Row", "PVK Log", "PVK Pub", "PVK Sub", "PVK C", "PVK L" (PageRunHeldBindingEnds.al)
//
// Probe, measured by the CI of corpus PR 3017 on 27.5, 28.5 and 29.0. A generated matrix: one test per cell, each asserting the whole log of the cell, and
// for each cell a second test that asks whether the binding is still there in the next test.
// Topic: a manual subscriber that a page binds in OnOpenPage, when the page was opened with a RECORD and caught with TestPage.Trap()
//   (al-runner issue 12352). PageRunHeldBindingEnds.al TP_C_trapstatic_* and TP_L_trapstatic_* measure the same without a record.
// Pages: Card and List that hold the subscriber in a page global; Card and List that hold a codeunit which binds in its own global.
// BC versions: 27, 28, 29
// local object: the pages, their triggers and the holder are the thing under test (standing rule 2).

codeunit 82078 "PVK Holder"
{
    var
        Held: Codeunit "PVK Sub";

    procedure Hold()
    var
        Log: Codeunit "PVK Log";
    begin
        Held.SetCell(Log.CurrCell());
        BindSubscription(Held);
    end;
}

page 82079 "PVK HC"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    SourceTable = "PVK Row";

    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }

    var
        Holder: Codeunit "PVK Holder";

    trigger OnOpenPage()
    begin
        Holder.Hold();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVK Log";
    begin
        Log.Add('Q');
        exit(Log.MayClose());
    end;
}

page 82080 "PVK HL"
{
    PageType = List;
    UsageCategory = None;
    ApplicationArea = All;
    SourceTable = "PVK Row";

    layout { area(Content) { repeater(R) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }

    var
        Holder: Codeunit "PVK Holder";

    trigger OnOpenPage()
    begin
        Holder.Hold();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "PVK Log";
    begin
        Log.Add('Q');
        exit(Log.MayClose());
    end;
}

codeunit 82081 "PVK P8"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PVK Log";
        Assert: Codeunit Assert;

    local procedure Start(Cell: Integer; Refuse: Boolean; var Row: Record "PVK Row")
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Start(Cell, Refuse);
        ClearLastError();
    end;

    local procedure Did(Ok: Boolean)
    begin
        Log.Add(StrSubstNo('%1/%2', Ok, GetLastErrorCode()));
        ClearLastError();
    end;

    [Test]
    procedure Card_Record_Trap_Closed()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK C";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the Card is opened with Page.Run with a record and caught with Trap(), TestPage.Close() ends the binding.
        Start(301, false, Row);
        Pub.Raise('before');
        T.Trap();
        Page.Run(Page::"PVK C", Row);
        Pub.Raise('open');
        Did(TryCloseC(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/;after;cleared;', Log.Get(), 'Card_Record_Trap_Closed');
    end;

    [Test]
    procedure Card_Record_Trap_Closed_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(301, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'Card_Record_Trap_Closed_NextTest');
    end;

    [Test]
    procedure Card_Record_Trap_CloseRefused()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK C";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the Card is opened with Page.Run with a record and caught with Trap(), a refused TestPage.Close() keeps the binding.
        Start(302, true, Row);
        Pub.Raise('before');
        T.Trap();
        Page.Run(Page::"PVK C", Row);
        Pub.Raise('open');
        Did(TryCloseC(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'Card_Record_Trap_CloseRefused');
    end;

    [Test]
    procedure Card_Record_Trap_CloseRefused_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is still there.
        Log.Start(302, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'Card_Record_Trap_CloseRefused_NextTest');
    end;

    [Test]
    procedure Card_RecordAndField_Trap_Closed()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK C";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the Card is opened with Page.Run with a record and a field and caught with Trap(), TestPage.Close() ends the binding.
        Start(303, false, Row);
        Pub.Raise('before');
        T.Trap();
        Page.Run(Page::"PVK C", Row, Row.Id);
        Pub.Raise('open');
        Did(TryCloseC(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/;after;cleared;', Log.Get(), 'Card_RecordAndField_Trap_Closed');
    end;

    [Test]
    procedure Card_RecordAndField_Trap_Closed_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(303, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'Card_RecordAndField_Trap_Closed_NextTest');
    end;

    [Test]
    procedure Card_RecordAndField_Trap_CloseRefused()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK C";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the Card is opened with Page.Run with a record and a field and caught with Trap(), a refused TestPage.Close() keeps the binding.
        Start(304, true, Row);
        Pub.Raise('before');
        T.Trap();
        Page.Run(Page::"PVK C", Row, Row.Id);
        Pub.Raise('open');
        Did(TryCloseC(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'Card_RecordAndField_Trap_CloseRefused');
    end;

    [Test]
    procedure Card_RecordAndField_Trap_CloseRefused_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is still there.
        Log.Start(304, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'Card_RecordAndField_Trap_CloseRefused_NextTest');
    end;

    [Test]
    procedure Card_RecordIntegerId_Trap_Closed()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK C";
        Pub: Codeunit "PVK Pub";
        PageNo: Integer;
    begin
        // CLAIM: when the Card is opened with Page.Run with an Integer page id and a record and caught with Trap(), TestPage.Close() ends the binding.
        Start(305, false, Row);
        Pub.Raise('before');
        T.Trap();
        PageNo := Page::"PVK C";
        Page.Run(PageNo, Row);
        Pub.Raise('open');
        Did(TryCloseC(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/;after;cleared;', Log.Get(), 'Card_RecordIntegerId_Trap_Closed');
    end;

    [Test]
    procedure Card_RecordIntegerId_Trap_Closed_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(305, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'Card_RecordIntegerId_Trap_Closed_NextTest');
    end;

    [Test]
    procedure Card_RecordIntegerId_Trap_CloseRefused()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK C";
        Pub: Codeunit "PVK Pub";
        PageNo: Integer;
    begin
        // CLAIM: when the Card is opened with Page.Run with an Integer page id and a record and caught with Trap(), a refused TestPage.Close() keeps the binding.
        Start(306, true, Row);
        Pub.Raise('before');
        T.Trap();
        PageNo := Page::"PVK C";
        Page.Run(PageNo, Row);
        Pub.Raise('open');
        Did(TryCloseC(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'Card_RecordIntegerId_Trap_CloseRefused');
    end;

    [Test]
    procedure Card_RecordIntegerId_Trap_CloseRefused_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is still there.
        Log.Start(306, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'Card_RecordIntegerId_Trap_CloseRefused_NextTest');
    end;

    [Test]
    procedure Card_TemporaryRecord_Trap_Closed()
    var
        Row: Record "PVK Row";
        TempRow: Record "PVK Row" temporary;
        T: TestPage "PVK C";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the Card is opened with Page.Run with a temporary record and caught with Trap(), TestPage.Close() ends the binding.
        Start(307, false, Row);
        Pub.Raise('before');
        T.Trap();
        TempRow.Id := 1;
        TempRow.Insert();
        Page.Run(Page::"PVK C", TempRow);
        Pub.Raise('open');
        Did(TryCloseC(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/;after;cleared;', Log.Get(), 'Card_TemporaryRecord_Trap_Closed');
    end;

    [Test]
    procedure Card_TemporaryRecord_Trap_Closed_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(307, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'Card_TemporaryRecord_Trap_Closed_NextTest');
    end;

    [Test]
    procedure Card_TemporaryRecord_Trap_CloseRefused()
    var
        Row: Record "PVK Row";
        TempRow: Record "PVK Row" temporary;
        T: TestPage "PVK C";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the Card is opened with Page.Run with a temporary record and caught with Trap(), a refused TestPage.Close() keeps the binding.
        Start(308, true, Row);
        Pub.Raise('before');
        T.Trap();
        TempRow.Id := 1;
        TempRow.Insert();
        Page.Run(Page::"PVK C", TempRow);
        Pub.Raise('open');
        Did(TryCloseC(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'Card_TemporaryRecord_Trap_CloseRefused');
    end;

    [Test]
    procedure Card_TemporaryRecord_Trap_CloseRefused_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is still there.
        Log.Start(308, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'Card_TemporaryRecord_Trap_CloseRefused_NextTest');
    end;

    [Test]
    procedure Card_SetRecord_Trap_Closed()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK C";
        P: Page "PVK C";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the Card is opened with Run of a page variable after SetRecord and caught with Trap(), TestPage.Close() ends the binding.
        Start(309, false, Row);
        Pub.Raise('before');
        T.Trap();
        P.SetRecord(Row);
        P.Run();
        Pub.Raise('open');
        Did(TryCloseC(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/;after;cleared;', Log.Get(), 'Card_SetRecord_Trap_Closed');
    end;

    [Test]
    procedure Card_SetRecord_Trap_Closed_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(309, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'Card_SetRecord_Trap_Closed_NextTest');
    end;

    [Test]
    procedure Card_SetRecord_Trap_CloseRefused()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK C";
        P: Page "PVK C";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the Card is opened with Run of a page variable after SetRecord and caught with Trap(), a refused TestPage.Close() keeps the binding.
        Start(310, true, Row);
        Pub.Raise('before');
        T.Trap();
        P.SetRecord(Row);
        P.Run();
        Pub.Raise('open');
        Did(TryCloseC(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'Card_SetRecord_Trap_CloseRefused');
    end;

    [Test]
    procedure Card_SetRecord_Trap_CloseRefused_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is still there.
        Log.Start(310, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'Card_SetRecord_Trap_CloseRefused_NextTest');
    end;

    [Test]
    procedure Card_SetTableView_Trap_Closed()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK C";
        P: Page "PVK C";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the Card is opened with Run of a page variable after SetTableView and caught with Trap(), TestPage.Close() ends the binding.
        Start(311, false, Row);
        Pub.Raise('before');
        T.Trap();
        P.SetTableView(Row);
        P.Run();
        Pub.Raise('open');
        Did(TryCloseC(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/;after;cleared;', Log.Get(), 'Card_SetTableView_Trap_Closed');
    end;

    [Test]
    procedure Card_SetTableView_Trap_Closed_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(311, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'Card_SetTableView_Trap_Closed_NextTest');
    end;

    [Test]
    procedure Card_SetTableView_Trap_CloseRefused()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK C";
        P: Page "PVK C";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the Card is opened with Run of a page variable after SetTableView and caught with Trap(), a refused TestPage.Close() keeps the binding.
        Start(312, true, Row);
        Pub.Raise('before');
        T.Trap();
        P.SetTableView(Row);
        P.Run();
        Pub.Raise('open');
        Did(TryCloseC(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'Card_SetTableView_Trap_CloseRefused');
    end;

    [Test]
    procedure Card_SetTableView_Trap_CloseRefused_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is still there.
        Log.Start(312, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'Card_SetTableView_Trap_CloseRefused_NextTest');
    end;

    [Test]
    procedure Card_Record_Trap_OpenedTwice()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK C";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: each of two trapped runs with a record binds once, and each TestPage.Close() ends its own binding.
        Start(313, false, Row);
        T.Trap();
        Page.Run(Page::"PVK C", Row);
        Pub.Raise('open');
        Did(TryCloseC(T));
        Pub.Raise('after');
        T.Trap();
        Page.Run(Page::"PVK C", Row);
        Pub.Raise('open');
        Did(TryCloseC(T));
        Pub.Raise('after');
        Assert.AreEqual('open;SUB;Q;Yes/;after;open;SUB;Q;Yes/;after;', Log.Get(), 'Card_Record_Trap_OpenedTwice');
    end;

    [Test]
    procedure Card_Record_Trap_OpenedTwice_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: no binding of the test before is left.
        Log.Start(313, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'Card_Record_Trap_OpenedTwice_NextTest');
    end;

    [Test]
    procedure Card_Record_Trap_LeftOpen()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK C";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: a trapped page that was opened with a record holds its binding while it is open.
        Start(314, false, Row);
        T.Trap();
        Page.Run(Page::"PVK C", Row);
        Pub.Raise('open');
        // no Close(): the page is open when the test ends
        Assert.AreEqual('open;SUB;', Log.Get(), 'Card_Record_Trap_LeftOpen');
    end;

    [Test]
    procedure Card_Record_Trap_LeftOpen_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the end of the test before ended the binding of its open page.
        Log.Start(314, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'Card_Record_Trap_LeftOpen_NextTest');
    end;

    [Test]
    [HandlerFunctions('HandleC')]
    procedure Card_Record_PageHandler()
    var
        Row: Record "PVK Row";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: without Trap(), the binding lives while the PageHandler runs and ends with it.
        Start(315, false, Row);
        Pub.Raise('before');
        Page.Run(Page::"PVK C", Row);
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;after;', Log.Get(), 'Card_Record_PageHandler');
    end;

    [Test]
    procedure Card_Record_PageHandler_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(315, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'Card_Record_PageHandler_NextTest');
    end;

    [Test]
    procedure List_Record_Trap_Closed()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK L";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the List is opened with Page.Run with a record and caught with Trap(), TestPage.Close() ends the binding.
        Start(316, false, Row);
        Pub.Raise('before');
        T.Trap();
        Page.Run(Page::"PVK L", Row);
        Pub.Raise('open');
        Did(TryCloseL(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/;after;cleared;', Log.Get(), 'List_Record_Trap_Closed');
    end;

    [Test]
    procedure List_Record_Trap_Closed_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(316, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'List_Record_Trap_Closed_NextTest');
    end;

    [Test]
    procedure List_Record_Trap_CloseRefused()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK L";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the List is opened with Page.Run with a record and caught with Trap(), a refused TestPage.Close() keeps the binding.
        Start(317, true, Row);
        Pub.Raise('before');
        T.Trap();
        Page.Run(Page::"PVK L", Row);
        Pub.Raise('open');
        Did(TryCloseL(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'List_Record_Trap_CloseRefused');
    end;

    [Test]
    procedure List_Record_Trap_CloseRefused_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is still there.
        Log.Start(317, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'List_Record_Trap_CloseRefused_NextTest');
    end;

    [Test]
    procedure List_RecordAndField_Trap_Closed()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK L";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the List is opened with Page.Run with a record and a field and caught with Trap(), TestPage.Close() ends the binding.
        Start(318, false, Row);
        Pub.Raise('before');
        T.Trap();
        Page.Run(Page::"PVK L", Row, Row.Id);
        Pub.Raise('open');
        Did(TryCloseL(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/;after;cleared;', Log.Get(), 'List_RecordAndField_Trap_Closed');
    end;

    [Test]
    procedure List_RecordAndField_Trap_Closed_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(318, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'List_RecordAndField_Trap_Closed_NextTest');
    end;

    [Test]
    procedure List_RecordAndField_Trap_CloseRefused()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK L";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the List is opened with Page.Run with a record and a field and caught with Trap(), a refused TestPage.Close() keeps the binding.
        Start(319, true, Row);
        Pub.Raise('before');
        T.Trap();
        Page.Run(Page::"PVK L", Row, Row.Id);
        Pub.Raise('open');
        Did(TryCloseL(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'List_RecordAndField_Trap_CloseRefused');
    end;

    [Test]
    procedure List_RecordAndField_Trap_CloseRefused_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is still there.
        Log.Start(319, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'List_RecordAndField_Trap_CloseRefused_NextTest');
    end;

    [Test]
    procedure List_RecordIntegerId_Trap_Closed()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK L";
        Pub: Codeunit "PVK Pub";
        PageNo: Integer;
    begin
        // CLAIM: when the List is opened with Page.Run with an Integer page id and a record and caught with Trap(), TestPage.Close() ends the binding.
        Start(320, false, Row);
        Pub.Raise('before');
        T.Trap();
        PageNo := Page::"PVK L";
        Page.Run(PageNo, Row);
        Pub.Raise('open');
        Did(TryCloseL(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/;after;cleared;', Log.Get(), 'List_RecordIntegerId_Trap_Closed');
    end;

    [Test]
    procedure List_RecordIntegerId_Trap_Closed_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(320, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'List_RecordIntegerId_Trap_Closed_NextTest');
    end;

    [Test]
    procedure List_RecordIntegerId_Trap_CloseRefused()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK L";
        Pub: Codeunit "PVK Pub";
        PageNo: Integer;
    begin
        // CLAIM: when the List is opened with Page.Run with an Integer page id and a record and caught with Trap(), a refused TestPage.Close() keeps the binding.
        Start(321, true, Row);
        Pub.Raise('before');
        T.Trap();
        PageNo := Page::"PVK L";
        Page.Run(PageNo, Row);
        Pub.Raise('open');
        Did(TryCloseL(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'List_RecordIntegerId_Trap_CloseRefused');
    end;

    [Test]
    procedure List_RecordIntegerId_Trap_CloseRefused_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is still there.
        Log.Start(321, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'List_RecordIntegerId_Trap_CloseRefused_NextTest');
    end;

    [Test]
    procedure List_TemporaryRecord_Trap_Closed()
    var
        Row: Record "PVK Row";
        TempRow: Record "PVK Row" temporary;
        T: TestPage "PVK L";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the List is opened with Page.Run with a temporary record and caught with Trap(), TestPage.Close() ends the binding.
        Start(322, false, Row);
        Pub.Raise('before');
        T.Trap();
        TempRow.Id := 1;
        TempRow.Insert();
        Page.Run(Page::"PVK L", TempRow);
        Pub.Raise('open');
        Did(TryCloseL(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/;after;cleared;', Log.Get(), 'List_TemporaryRecord_Trap_Closed');
    end;

    [Test]
    procedure List_TemporaryRecord_Trap_Closed_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(322, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'List_TemporaryRecord_Trap_Closed_NextTest');
    end;

    [Test]
    procedure List_TemporaryRecord_Trap_CloseRefused()
    var
        Row: Record "PVK Row";
        TempRow: Record "PVK Row" temporary;
        T: TestPage "PVK L";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the List is opened with Page.Run with a temporary record and caught with Trap(), a refused TestPage.Close() keeps the binding.
        Start(323, true, Row);
        Pub.Raise('before');
        T.Trap();
        TempRow.Id := 1;
        TempRow.Insert();
        Page.Run(Page::"PVK L", TempRow);
        Pub.Raise('open');
        Did(TryCloseL(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'List_TemporaryRecord_Trap_CloseRefused');
    end;

    [Test]
    procedure List_TemporaryRecord_Trap_CloseRefused_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is still there.
        Log.Start(323, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'List_TemporaryRecord_Trap_CloseRefused_NextTest');
    end;

    [Test]
    procedure List_SetRecord_Trap_Closed()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK L";
        P: Page "PVK L";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the List is opened with Run of a page variable after SetRecord and caught with Trap(), TestPage.Close() ends the binding.
        Start(324, false, Row);
        Pub.Raise('before');
        T.Trap();
        P.SetRecord(Row);
        P.Run();
        Pub.Raise('open');
        Did(TryCloseL(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/;after;cleared;', Log.Get(), 'List_SetRecord_Trap_Closed');
    end;

    [Test]
    procedure List_SetRecord_Trap_Closed_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(324, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'List_SetRecord_Trap_Closed_NextTest');
    end;

    [Test]
    procedure List_SetRecord_Trap_CloseRefused()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK L";
        P: Page "PVK L";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the List is opened with Run of a page variable after SetRecord and caught with Trap(), a refused TestPage.Close() keeps the binding.
        Start(325, true, Row);
        Pub.Raise('before');
        T.Trap();
        P.SetRecord(Row);
        P.Run();
        Pub.Raise('open');
        Did(TryCloseL(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'List_SetRecord_Trap_CloseRefused');
    end;

    [Test]
    procedure List_SetRecord_Trap_CloseRefused_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is still there.
        Log.Start(325, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'List_SetRecord_Trap_CloseRefused_NextTest');
    end;

    [Test]
    procedure List_SetTableView_Trap_Closed()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK L";
        P: Page "PVK L";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the List is opened with Run of a page variable after SetTableView and caught with Trap(), TestPage.Close() ends the binding.
        Start(326, false, Row);
        Pub.Raise('before');
        T.Trap();
        P.SetTableView(Row);
        P.Run();
        Pub.Raise('open');
        Did(TryCloseL(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/;after;cleared;', Log.Get(), 'List_SetTableView_Trap_Closed');
    end;

    [Test]
    procedure List_SetTableView_Trap_Closed_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(326, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'List_SetTableView_Trap_Closed_NextTest');
    end;

    [Test]
    procedure List_SetTableView_Trap_CloseRefused()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK L";
        P: Page "PVK L";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the List is opened with Run of a page variable after SetTableView and caught with Trap(), a refused TestPage.Close() keeps the binding.
        Start(327, true, Row);
        Pub.Raise('before');
        T.Trap();
        P.SetTableView(Row);
        P.Run();
        Pub.Raise('open');
        Did(TryCloseL(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'List_SetTableView_Trap_CloseRefused');
    end;

    [Test]
    procedure List_SetTableView_Trap_CloseRefused_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is still there.
        Log.Start(327, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'List_SetTableView_Trap_CloseRefused_NextTest');
    end;

    [Test]
    procedure List_Record_Trap_OpenedTwice()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK L";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: each of two trapped runs with a record binds once, and each TestPage.Close() ends its own binding.
        Start(328, false, Row);
        T.Trap();
        Page.Run(Page::"PVK L", Row);
        Pub.Raise('open');
        Did(TryCloseL(T));
        Pub.Raise('after');
        T.Trap();
        Page.Run(Page::"PVK L", Row);
        Pub.Raise('open');
        Did(TryCloseL(T));
        Pub.Raise('after');
        Assert.AreEqual('open;SUB;Q;Yes/;after;open;SUB;Q;Yes/;after;', Log.Get(), 'List_Record_Trap_OpenedTwice');
    end;

    [Test]
    procedure List_Record_Trap_OpenedTwice_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: no binding of the test before is left.
        Log.Start(328, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'List_Record_Trap_OpenedTwice_NextTest');
    end;

    [Test]
    procedure List_Record_Trap_LeftOpen()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK L";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: a trapped page that was opened with a record holds its binding while it is open.
        Start(329, false, Row);
        T.Trap();
        Page.Run(Page::"PVK L", Row);
        Pub.Raise('open');
        // no Close(): the page is open when the test ends
        Assert.AreEqual('open;SUB;', Log.Get(), 'List_Record_Trap_LeftOpen');
    end;

    [Test]
    procedure List_Record_Trap_LeftOpen_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the end of the test before ended the binding of its open page.
        Log.Start(329, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'List_Record_Trap_LeftOpen_NextTest');
    end;

    [Test]
    [HandlerFunctions('HandleL')]
    procedure List_Record_PageHandler()
    var
        Row: Record "PVK Row";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: without Trap(), the binding lives while the PageHandler runs and ends with it.
        Start(330, false, Row);
        Pub.Raise('before');
        Page.Run(Page::"PVK L", Row);
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;after;', Log.Get(), 'List_Record_PageHandler');
    end;

    [Test]
    procedure List_Record_PageHandler_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(330, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'List_Record_PageHandler_NextTest');
    end;

    [Test]
    procedure HolderCard_Record_Trap_Closed()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK HC";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the HolderCard is opened with Page.Run with a record and caught with Trap(), TestPage.Close() ends the binding.
        Start(331, false, Row);
        Pub.Raise('before');
        T.Trap();
        Page.Run(Page::"PVK HC", Row);
        Pub.Raise('open');
        Did(TryCloseHC(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/;after;cleared;', Log.Get(), 'HolderCard_Record_Trap_Closed');
    end;

    [Test]
    procedure HolderCard_Record_Trap_Closed_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(331, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'HolderCard_Record_Trap_Closed_NextTest');
    end;

    [Test]
    procedure HolderCard_Record_Trap_CloseRefused()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK HC";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the HolderCard is opened with Page.Run with a record and caught with Trap(), a refused TestPage.Close() keeps the binding.
        Start(332, true, Row);
        Pub.Raise('before');
        T.Trap();
        Page.Run(Page::"PVK HC", Row);
        Pub.Raise('open');
        Did(TryCloseHC(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'HolderCard_Record_Trap_CloseRefused');
    end;

    [Test]
    procedure HolderCard_Record_Trap_CloseRefused_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is still there.
        Log.Start(332, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'HolderCard_Record_Trap_CloseRefused_NextTest');
    end;

    [Test]
    procedure HolderCard_SetRecord_Trap_Closed()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK HC";
        P: Page "PVK HC";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the HolderCard is opened with Run of a page variable after SetRecord and caught with Trap(), TestPage.Close() ends the binding.
        Start(333, false, Row);
        Pub.Raise('before');
        T.Trap();
        P.SetRecord(Row);
        P.Run();
        Pub.Raise('open');
        Did(TryCloseHC(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/;after;cleared;', Log.Get(), 'HolderCard_SetRecord_Trap_Closed');
    end;

    [Test]
    procedure HolderCard_SetRecord_Trap_Closed_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(333, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'HolderCard_SetRecord_Trap_Closed_NextTest');
    end;

    [Test]
    procedure HolderCard_SetRecord_Trap_CloseRefused()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK HC";
        P: Page "PVK HC";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the HolderCard is opened with Run of a page variable after SetRecord and caught with Trap(), a refused TestPage.Close() keeps the binding.
        Start(334, true, Row);
        Pub.Raise('before');
        T.Trap();
        P.SetRecord(Row);
        P.Run();
        Pub.Raise('open');
        Did(TryCloseHC(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'HolderCard_SetRecord_Trap_CloseRefused');
    end;

    [Test]
    procedure HolderCard_SetRecord_Trap_CloseRefused_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is still there.
        Log.Start(334, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'HolderCard_SetRecord_Trap_CloseRefused_NextTest');
    end;

    [Test]
    procedure HolderCard_Record_Trap_OpenedTwice()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK HC";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: each of two trapped runs with a record binds once, and each TestPage.Close() ends its own binding.
        Start(335, false, Row);
        T.Trap();
        Page.Run(Page::"PVK HC", Row);
        Pub.Raise('open');
        Did(TryCloseHC(T));
        Pub.Raise('after');
        T.Trap();
        Page.Run(Page::"PVK HC", Row);
        Pub.Raise('open');
        Did(TryCloseHC(T));
        Pub.Raise('after');
        Assert.AreEqual('open;SUB;Q;Yes/;after;open;SUB;Q;Yes/;after;', Log.Get(), 'HolderCard_Record_Trap_OpenedTwice');
    end;

    [Test]
    procedure HolderCard_Record_Trap_OpenedTwice_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: no binding of the test before is left.
        Log.Start(335, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'HolderCard_Record_Trap_OpenedTwice_NextTest');
    end;

    [Test]
    procedure HolderCard_Record_Trap_LeftOpen()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK HC";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: a trapped page that was opened with a record holds its binding while it is open.
        Start(336, false, Row);
        T.Trap();
        Page.Run(Page::"PVK HC", Row);
        Pub.Raise('open');
        // no Close(): the page is open when the test ends
        Assert.AreEqual('open;SUB;', Log.Get(), 'HolderCard_Record_Trap_LeftOpen');
    end;

    [Test]
    procedure HolderCard_Record_Trap_LeftOpen_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the end of the test before ended the binding of its open page.
        Log.Start(336, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'HolderCard_Record_Trap_LeftOpen_NextTest');
    end;

    [Test]
    [HandlerFunctions('HandleHC')]
    procedure HolderCard_Record_PageHandler()
    var
        Row: Record "PVK Row";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: without Trap(), the binding lives while the PageHandler runs and ends with it.
        Start(337, false, Row);
        Pub.Raise('before');
        Page.Run(Page::"PVK HC", Row);
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;after;', Log.Get(), 'HolderCard_Record_PageHandler');
    end;

    [Test]
    procedure HolderCard_Record_PageHandler_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(337, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'HolderCard_Record_PageHandler_NextTest');
    end;

    [Test]
    procedure HolderList_Record_Trap_Closed()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK HL";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the HolderList is opened with Page.Run with a record and caught with Trap(), TestPage.Close() ends the binding.
        Start(338, false, Row);
        Pub.Raise('before');
        T.Trap();
        Page.Run(Page::"PVK HL", Row);
        Pub.Raise('open');
        Did(TryCloseHL(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/;after;cleared;', Log.Get(), 'HolderList_Record_Trap_Closed');
    end;

    [Test]
    procedure HolderList_Record_Trap_Closed_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(338, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'HolderList_Record_Trap_Closed_NextTest');
    end;

    [Test]
    procedure HolderList_Record_Trap_CloseRefused()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK HL";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the HolderList is opened with Page.Run with a record and caught with Trap(), a refused TestPage.Close() keeps the binding.
        Start(339, true, Row);
        Pub.Raise('before');
        T.Trap();
        Page.Run(Page::"PVK HL", Row);
        Pub.Raise('open');
        Did(TryCloseHL(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'HolderList_Record_Trap_CloseRefused');
    end;

    [Test]
    procedure HolderList_Record_Trap_CloseRefused_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is still there.
        Log.Start(339, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'HolderList_Record_Trap_CloseRefused_NextTest');
    end;

    [Test]
    procedure HolderList_SetRecord_Trap_Closed()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK HL";
        P: Page "PVK HL";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the HolderList is opened with Run of a page variable after SetRecord and caught with Trap(), TestPage.Close() ends the binding.
        Start(340, false, Row);
        Pub.Raise('before');
        T.Trap();
        P.SetRecord(Row);
        P.Run();
        Pub.Raise('open');
        Did(TryCloseHL(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/;after;cleared;', Log.Get(), 'HolderList_SetRecord_Trap_Closed');
    end;

    [Test]
    procedure HolderList_SetRecord_Trap_Closed_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(340, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'HolderList_SetRecord_Trap_Closed_NextTest');
    end;

    [Test]
    procedure HolderList_SetRecord_Trap_CloseRefused()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK HL";
        P: Page "PVK HL";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: when the HolderList is opened with Run of a page variable after SetRecord and caught with Trap(), a refused TestPage.Close() keeps the binding.
        Start(341, true, Row);
        Pub.Raise('before');
        T.Trap();
        P.SetRecord(Row);
        P.Run();
        Pub.Raise('open');
        Did(TryCloseHL(T));
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('before;open;SUB;Q;Yes/FormCloseNotAllowed;after;SUB;cleared;SUB;', Log.Get(), 'HolderList_SetRecord_Trap_CloseRefused');
    end;

    [Test]
    procedure HolderList_SetRecord_Trap_CloseRefused_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is still there.
        Log.Start(341, false);
        Pub.Raise('next');
        Assert.AreEqual('next;SUB;', Log.Get(), 'HolderList_SetRecord_Trap_CloseRefused_NextTest');
    end;

    [Test]
    procedure HolderList_Record_Trap_OpenedTwice()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK HL";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: each of two trapped runs with a record binds once, and each TestPage.Close() ends its own binding.
        Start(342, false, Row);
        T.Trap();
        Page.Run(Page::"PVK HL", Row);
        Pub.Raise('open');
        Did(TryCloseHL(T));
        Pub.Raise('after');
        T.Trap();
        Page.Run(Page::"PVK HL", Row);
        Pub.Raise('open');
        Did(TryCloseHL(T));
        Pub.Raise('after');
        Assert.AreEqual('open;SUB;Q;Yes/;after;open;SUB;Q;Yes/;after;', Log.Get(), 'HolderList_Record_Trap_OpenedTwice');
    end;

    [Test]
    procedure HolderList_Record_Trap_OpenedTwice_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: no binding of the test before is left.
        Log.Start(342, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'HolderList_Record_Trap_OpenedTwice_NextTest');
    end;

    [Test]
    procedure HolderList_Record_Trap_LeftOpen()
    var
        Row: Record "PVK Row";
        T: TestPage "PVK HL";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: a trapped page that was opened with a record holds its binding while it is open.
        Start(343, false, Row);
        T.Trap();
        Page.Run(Page::"PVK HL", Row);
        Pub.Raise('open');
        // no Close(): the page is open when the test ends
        Assert.AreEqual('open;SUB;', Log.Get(), 'HolderList_Record_Trap_LeftOpen');
    end;

    [Test]
    procedure HolderList_Record_Trap_LeftOpen_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the end of the test before ended the binding of its open page.
        Log.Start(343, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'HolderList_Record_Trap_LeftOpen_NextTest');
    end;

    [Test]
    [HandlerFunctions('HandleHL')]
    procedure HolderList_Record_PageHandler()
    var
        Row: Record "PVK Row";
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: without Trap(), the binding lives while the PageHandler runs and ends with it.
        Start(344, false, Row);
        Pub.Raise('before');
        Page.Run(Page::"PVK HL", Row);
        Pub.Raise('after');
        Assert.AreEqual('before;in;SUB;Q;after;', Log.Get(), 'HolderList_Record_PageHandler');
    end;

    [Test]
    procedure HolderList_Record_PageHandler_NextTest()
    var
        Pub: Codeunit "PVK Pub";
    begin
        // CLAIM: the binding of the test before is gone.
        Log.Start(344, false);
        Pub.Raise('next');
        Assert.AreEqual('next;', Log.Get(), 'HolderList_Record_PageHandler_NextTest');
    end;

    [PageHandler]
    procedure HandleC(var P: TestPage "PVK C")
    var
        Pub: Codeunit "PVK Pub";
    begin
        Pub.Raise('in');
    end;

    [TryFunction]
    local procedure TryCloseC(var T: TestPage "PVK C")
    begin
        T.Close();
    end;

    [PageHandler]
    procedure HandleL(var P: TestPage "PVK L")
    var
        Pub: Codeunit "PVK Pub";
    begin
        Pub.Raise('in');
    end;

    [TryFunction]
    local procedure TryCloseL(var T: TestPage "PVK L")
    begin
        T.Close();
    end;

    [PageHandler]
    procedure HandleHC(var P: TestPage "PVK HC")
    var
        Pub: Codeunit "PVK Pub";
    begin
        Pub.Raise('in');
    end;

    [TryFunction]
    local procedure TryCloseHC(var T: TestPage "PVK HC")
    begin
        T.Close();
    end;

    [PageHandler]
    procedure HandleHL(var P: TestPage "PVK HL")
    var
        Pub: Codeunit "PVK Pub";
    begin
        Pub.Raise('in');
    end;

    [TryFunction]
    local procedure TryCloseHL(var T: TestPage "PVK HL")
    begin
        T.Close();
    end;
}
