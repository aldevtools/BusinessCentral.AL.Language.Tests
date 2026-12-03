// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 79050..79057 (REC BVPP Item, REC BVPP Entry, REC BVPP Line,
//   REC BVPP Log, REC BVPP Callee, REC BVPP Item Card, REC BVPP Lines Part, REC BVPP Tests)
// local object: a page that hands a record by value to a procedure of its own part page, or to a procedure of its own,
//   is what is under test; the item table carries a FlowFilter and a FlowField over the entry table, as Item does.
// Probe (follow-up of ByValuePageProcedureView.al, corpus pull request 1691, which measured a page's own Rec handed to
//   the page's own procedure and Rec.Proc(Rec); AL Runner issue 9839): the view a by-value record parameter of a page
//   procedure holds when
//   - the host page's Rec is handed to a procedure of the host's part page, CurrPage.Lines.Page.DescribeItem(Rec), from
//     the host's OnAfterGetRecord (host opened by Page.Run(page, Item) after Item.Get, without a filter, and after
//     SetRange("No."), and the trigger itself setting the FlowFilter "Location Filter" in filter group 0 first), from
//     an action's OnAction trigger and from its OnOpenPage trigger. A partner's item page hands its Rec this way to a
//     procedure of its ListPart, whose source table is temporary; the procedure sets FlowFilters on the copy and calls
//     CalcFields;
//   - a local record of the page, filtered in filter group 0 and read with FindSet, is handed to a procedure of the same
//     page from an action and from OnOpenPage (al-runner issue 9839's repro), or to a procedure of the part page;
//   - a global record of the page, filtered and read the same way, is handed to a procedure of the same page;
//   - (control) the same local record handed from the page's action to a by-value parameter of a codeunit procedure.
//   - (review of the pull request) the routes: the Rec to the part from OnAfterGetRecord with the trigger's FlowFilter,
//     and a local record to the Card's own procedure from OnOpenPage, with the Card opened by OpenView, OpenEdit,
//     Page.RunModal under a ModalPageHandler and Page.Run under a PageHandler, besides Page.Run behind TestPage.Trap.
//   - (review round 2) every other place on the same four routes (the Rec to the part from an action and from OnOpenPage, a
//     local and a global record to the Card's own procedure and a local record to the part from an action), and the
//     FlowFilter cell's OnAfterGetRecord after TestPage.Next.
//   - (review round 3 of runner PR 9868) a local record handed to a global procedure of the Card (the shape of al-runner
//     issue 9839's repro) from an action and from OnOpenPage, behind TestPage.Trap and on the four other routes.
//   Readings in the callee before it changes the copy: its filter group, key and order, its filters per filter group (-1
//   to 6), Count and the No. it holds. Then the partner's sequence on the copy: SetFilter("Location Filter", 'L2'),
//   CalcFields(Inventory), then SetFilter("Group Code", 'B') and Count. The caller's readings right after the call: its
//   filter group, filters per group and Count. Each reading goes to a slot of the SingleInstance log (the last call wins),
//   so a trigger that runs more than once logs its last run.
// Facts: in every cell the copy has the view of a fresh record (filter group 0, the primary key, ascending, no filter in
//   any group, Count over all five rows) and keeps the No. the caller's record held; the caller keeps its own view. The
//   partner's sequence then sums the L2 entries of I1 (7) and counts the two B rows.
// Skipped cells: a filter in another filter group, a secondary key, descending order, marks, SetLoadFields or
//   SetAutoCalcFields on the caller's record, and other page types and triggers (ByValuePageProcedureView.al measures
//   several of them for a page's own Rec); the reported shapes have none of them.
// BC versions: measured on 29.0 (local Windows BC tier, OnPrem w1) and by the pull request's CI on 27.5, 28.5 and 29.0,
//   with the same values on each.

codeunit 56600 "REC BVPP Tests PageHandler"
{
    Subtype = Test;

    var
        Log: Codeunit "REC BVPP Log";

    local procedure Initialize()
    var
        Item: Record "REC BVPP Item";
        Entry: Record "REC BVPP Entry";
    begin
        Item.DeleteAll();
        Entry.DeleteAll();
        InsertItem('I1', 'A');
        InsertItem('I2', 'A');
        InsertItem('I3', 'B');
        InsertItem('I4', 'A');
        InsertItem('I5', 'B');
        InsertEntry(1, 'I1', 'L1', 5);
        InsertEntry(2, 'I1', 'L2', 7);
        InsertEntry(3, 'I3', 'L2', 11);
        Log.Arm(0);
    end;

    local procedure InsertItem(No: Code[10]; GroupCode: Code[10])
    var
        Item: Record "REC BVPP Item";
    begin
        Item."No." := No;
        Item."Group Code" := GroupCode;
        Item.Insert();
    end;

    local procedure InsertEntry(EntryNo: Integer; ItemNo: Code[10]; LocationCode: Code[10]; Qty: Decimal)
    var
        Entry: Record "REC BVPP Entry";
    begin
        Entry."Entry No." := EntryNo;
        Entry."Item No." := ItemNo;
        Entry."Location Code" := LocationCode;
        Entry.Quantity := Qty;
        Entry.Insert();
    end;

    [Test]
    [HandlerFunctions('CloseCard')]
    procedure ByValue_Route_RunPageHandler_HostRecToPartProc_FromOnAfterGetRecord_FlowFilterSetInTrigger()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Log.Arm(2);
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.Run(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('get record'));
        Observer.Observe('caller', Log.GetSlot('get record caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={No.: I1, Location Filter: L1} 1={} 2={} 3={} 4={} 5={} 6={} n=1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CloseCard')]
    procedure ByValue_Route_RunPageHandler_PageLocalRecToOwnProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Log.Arm(4);
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.Run(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('open page local'));
        Observer.Observe('caller', Log.GetSlot('open page local caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [PageHandler]
    procedure CloseCard(var Card: TestPage "REC BVPP Item Card")
    begin
    end;

    [Test]
    [HandlerFunctions('RunPageHandlerRecToPart')]
    procedure ByValue_Route2_RunPageHandler_HostRecToPartProc_FromOnAction()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.Run(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('action'));
        Observer.Observe('caller', Log.GetSlot('action caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={No.: I1} 1={} 2={} 3={} 4={} 5={} 6={} n=1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunPageHandlerLocalToOwn')]
    procedure ByValue_Route2_RunPageHandler_PageLocalRecToOwnProc()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.Run(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('local to own'));
        Observer.Observe('caller', Log.GetSlot('local to own caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunPageHandlerGlobalToOwn')]
    procedure ByValue_Route2_RunPageHandler_PageGlobalRecToOwnProc()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.Run(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('global to own'));
        Observer.Observe('caller', Log.GetSlot('global to own caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunPageHandlerLocalToPart')]
    procedure ByValue_Route2_RunPageHandler_PageLocalRecToPartProc()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.Run(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('local to part'));
        Observer.Observe('caller', Log.GetSlot('local to part caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunPageHandlerOpen')]
    procedure ByValue_Route2_RunPageHandler_HostRecToPartProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Log.Arm(3);
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.Run(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('open page'));
        Observer.Observe('caller', Log.GetSlot('open page caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={No.: I1} 1={} 2={} 3={} 4={} 5={} 6={} n=1');
        Observer.Verify();
    end;

    [PageHandler]
    procedure RunPageHandlerRecToPart(var Card: TestPage "REC BVPP Item Card")
    begin
        Card.RecToPart.Invoke();
    end;

    [PageHandler]
    procedure RunPageHandlerLocalToOwn(var Card: TestPage "REC BVPP Item Card")
    begin
        Card.LocalToOwn.Invoke();
    end;

    [PageHandler]
    procedure RunPageHandlerGlobalToOwn(var Card: TestPage "REC BVPP Item Card")
    begin
        Card.GlobalToOwn.Invoke();
    end;

    [PageHandler]
    procedure RunPageHandlerLocalToPart(var Card: TestPage "REC BVPP Item Card")
    begin
        Card.LocalToPart.Invoke();
    end;

    [PageHandler]
    procedure RunPageHandlerOpen(var Card: TestPage "REC BVPP Item Card")
    begin
    end;

    [Test]
    [HandlerFunctions('RunPageHandlerGlobalLocalToGlobalOwn')]
    procedure ByValue_Global_RunPageHandler_LocalToGlobalOwnProc_FromOnAction()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.Run(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('global own'));
        Observer.Observe('caller', Log.GetSlot('global own caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunPageHandlerGlobalOpen')]
    procedure ByValue_Global_RunPageHandler_LocalToGlobalOwnProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Log.Arm(9);
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.Run(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('open page global own'));
        Observer.Observe('caller', Log.GetSlot('open page global own caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [PageHandler]
    procedure RunPageHandlerGlobalLocalToGlobalOwn(var Card: TestPage "REC BVPP Item Card")
    begin
        Card.LocalToGlobalOwn.Invoke();
    end;

    [PageHandler]
    procedure RunPageHandlerGlobalOpen(var Card: TestPage "REC BVPP Item Card")
    begin
    end;
}
