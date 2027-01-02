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
// FlowFilter cells (al-runner issue 13037): a partner's item page hands its FlowFiltered Rec to its ListPart from a local
//   procedure its triggers call, and from a field's OnValidate. Cells: one and two FlowFilters, with and without a filter
//   on "No.", from such a procedure (the page run with the record and by SetTableView), from the OnValidate directly and
//   through the procedure, a local record, and a test method that hands a record to a page variable's procedure. The facts
//   above and the BC versions below speak of the other cells; these expect the same and are measured by this pull request's CI.
//   Not measured for these: OpenView with GoToRecord, and
//   SetTableView with a local record.
// Follow-up cells (al-runner issue 13037): a filter on "No." alone handed to the part from a field's OnValidate, and a
//   part procedure marked Obsolete. Measured by their pull request's CI; the facts and BC versions below speak of the
//   other cells, these expect the same.
// Skipped cells: a filter in another filter group, a secondary key, descending order, marks, SetLoadFields or
//   SetAutoCalcFields on the caller's record, and other page types and triggers (ByValuePageProcedureView.al measures
//   several of them for a page's own Rec); the reported shapes have none of them.
// BC versions: measured on 29.0 (local Windows BC tier, OnPrem w1) and by the pull request's CI on 27.5, 28.5 and 29.0,
//   with the same values on each.

table 79050 "REC BVPP Item"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Group Code"; Code[10]) { }
        field(3; "Location Filter"; Code[10]) { FieldClass = FlowFilter; }
        field(4; Inventory; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("REC BVPP Entry".Quantity where("Item No." = field("No."), "Location Code" = field("Location Filter")));
        }
        field(5; "Variant Filter"; Code[10]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByGroup; "Group Code", "No.") { }
    }
}

table 79051 "REC BVPP Entry"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Item No."; Code[10]) { }
        field(3; "Location Code"; Code[10]) { }
        field(4; Quantity; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 79052 "REC BVPP Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Item No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Description; Text[100]) { }
    }

    keys
    {
        key(PK; "Item No.", "Line No.") { Clustered = true; }
    }
}

// The readings of the pages, by slot; the last call wins. Mode steers the host's triggers.
codeunit 79053 "REC BVPP Log"
{
    SingleInstance = true;

    var
        Slots: Dictionary of [Text, Text];
        Mode: Integer;

    procedure Arm(NewMode: Integer)
    begin
        Clear(Slots);
        Mode := NewMode;
    end;

    procedure GetMode(): Integer
    begin
        exit(Mode);
    end;

    procedure SetSlot(Slot: Text; Entry: Text)
    begin
        Slots.Set(Slot, Entry);
    end;

    procedure GetSlot(Slot: Text): Text
    var
        Entry: Text;
    begin
        if Slots.Get(Slot, Entry) then
            exit(Entry);
        exit('(not logged)');
    end;
}

codeunit 79054 "REC BVPP Callee"
{
    // The record is the by-value parameter of a page procedure, passed on as var so it is not copied again.
    procedure Describe(var R: Record "REC BVPP Item"): Text
    var
        Group: Integer;
        Result: Text;
    begin
        Result := 'grp=' + Format(R.FilterGroup()) + ' key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending());
        foreach Group in GroupNos() do begin
            R.FilterGroup(Group);
            Result += ' ' + Format(Group) + '={' + R.GetFilters() + '}';
        end;
        R.FilterGroup(0);
        Result += ' n=' + Format(R.Count()) + ' holds=' + R."No.";
        R.SetFilter("Location Filter", 'L2');
        R.CalcFields(Inventory);
        Result += ' inv=' + Format(R.Inventory, 0, 9);
        R.SetFilter("Group Code", 'B');
        exit(Result + ' nB=' + Format(R.Count()));
    end;

    // The control: the same hand-over to a by-value parameter of a codeunit procedure.
    procedure DescribeByValue(Copy: Record "REC BVPP Item"): Text
    begin
        exit(Describe(Copy));
    end;

    procedure CallerView(var R: Record "REC BVPP Item"): Text
    var
        Saved: Integer;
        Group: Integer;
        Result: Text;
    begin
        Saved := R.FilterGroup();
        Result := 'grp=' + Format(Saved);
        foreach Group in GroupNos() do begin
            R.FilterGroup(Group);
            Result += ' ' + Format(Group) + '={' + R.GetFilters() + '}';
        end;
        R.FilterGroup(Saved);
        exit(Result + ' n=' + Format(R.Count()));
    end;

    procedure GroupNos(): List of [Integer]
    var
        Groups: List of [Integer];
        Group: Integer;
    begin
        for Group := -1 to 6 do
            Groups.Add(Group);
        exit(Groups);
    end;
}

page 79055 "REC BVPP Item Card"
{
    PageType = Card;
    SourceTable = "REC BVPP Item";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(PickLocation; PickedLocation)
            {
                ApplicationArea = All;

                trigger OnValidate()
                var
                    Callee: Codeunit "REC BVPP Callee";
                begin
                    Rec.SetFilter("Location Filter", PickedLocation);
                    CurrPage.Lines.Page.SetSlot('validate');
                    case Log.GetMode() of
                        12:
                            ShowRows();
                        13:
                            CurrPage.Lines.Page.DescribeItem(Rec);
                        14:
                            begin
                                Rec.SetRange("Location Filter");
                                CurrPage.Lines.Page.DescribeItem(Rec);
                            end;
                    end;
                    Log.SetSlot('validate caller', Callee.CallerView(Rec));
                end;
            }
            part(Lines; "REC BVPP Lines Part")
            {
                ApplicationArea = All;
                SubPageLink = "Item No." = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RecToPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Callee: Codeunit "REC BVPP Callee";
                begin
                    CurrPage.Lines.Page.SetSlot('action');
                    CurrPage.Lines.Page.DescribeItem(Rec);
                    Log.SetSlot('action caller', Callee.CallerView(Rec));
                end;
            }
            action(LocalToOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Callee: Codeunit "REC BVPP Callee";
                    LocalItem: Record "REC BVPP Item";
                begin
                    LocalItem.SetFilter("Group Code", 'A');
                    LocalItem.FindSet();
                    Log.SetSlot('local to own', DescribeOwn(LocalItem));
                    Log.SetSlot('local to own caller', Callee.CallerView(LocalItem));
                end;
            }
            action(GlobalToOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Callee: Codeunit "REC BVPP Callee";
                begin
                    GlobalItem.SetFilter("Group Code", 'A');
                    GlobalItem.FindSet();
                    Log.SetSlot('global to own', DescribeOwn(GlobalItem));
                    Log.SetSlot('global to own caller', Callee.CallerView(GlobalItem));
                end;
            }
            action(LocalToGlobalOwn)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Callee: Codeunit "REC BVPP Callee";
                    LocalItem: Record "REC BVPP Item";
                begin
                    LocalItem.SetFilter("Group Code", 'A');
                    LocalItem.FindSet();
                    Log.SetSlot('global own', DescribeOwnGlobal(LocalItem));
                    Log.SetSlot('global own caller', Callee.CallerView(LocalItem));
                end;
            }
            action(LocalToCodeunit)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Callee: Codeunit "REC BVPP Callee";
                    LocalItem: Record "REC BVPP Item";
                begin
                    LocalItem.SetFilter("Group Code", 'A');
                    LocalItem.FindSet();
                    Log.SetSlot('local to codeunit', Callee.DescribeByValue(LocalItem));
                    Log.SetSlot('local to codeunit caller', Callee.CallerView(LocalItem));
                end;
            }
            action(LocalToPart)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Callee: Codeunit "REC BVPP Callee";
                    LocalItem: Record "REC BVPP Item";
                begin
                    LocalItem.SetFilter("Group Code", 'A');
                    LocalItem.FindSet();
                    CurrPage.Lines.Page.SetSlot('local to part');
                    CurrPage.Lines.Page.DescribeItem(LocalItem);
                    Log.SetSlot('local to part caller', Callee.CallerView(LocalItem));
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Callee: Codeunit "REC BVPP Callee";
        LocalItem: Record "REC BVPP Item";
    begin
        case Log.GetMode() of
            3:
                begin
                    CurrPage.Lines.Page.SetSlot('open page');
                    CurrPage.Lines.Page.DescribeItem(Rec);
                    Log.SetSlot('open page caller', Callee.CallerView(Rec));
                end;
            9:
                begin
                    LocalItem.SetFilter("Group Code", 'A');
                    LocalItem.FindSet();
                    Log.SetSlot('open page global own', DescribeOwnGlobal(LocalItem));
                    Log.SetSlot('open page global own caller', Callee.CallerView(LocalItem));
                end;
            4:
                begin
                    LocalItem.SetFilter("Group Code", 'A');
                    LocalItem.FindSet();
                    Log.SetSlot('open page local', DescribeOwn(LocalItem));
                    Log.SetSlot('open page local caller', Callee.CallerView(LocalItem));
                end;
        end;
    end;

    trigger OnAfterGetRecord()
    var
        Callee: Codeunit "REC BVPP Callee";
    begin
        case Log.GetMode() of
            1:
                begin
                    CurrPage.Lines.Page.SetSlot('get record');
                    CurrPage.Lines.Page.DescribeItem(Rec);
                    Log.SetSlot('get record caller', Callee.CallerView(Rec));
                end;
            2:
                begin
                    Rec.SetFilter("Location Filter", 'L1');
                    CurrPage.Lines.Page.SetSlot('get record');
                    CurrPage.Lines.Page.DescribeItem(Rec);
                    Log.SetSlot('get record caller', Callee.CallerView(Rec));
                end;
            10:
                ShowRows();
            11:
                ShowLocalRows();
        end;
    end;

    var
        Log: Codeunit "REC BVPP Log";
        GlobalItem: Record "REC BVPP Item";
        PickedLocation: Code[10];

    // A procedure between the trigger and the hand-over to the part.
    local procedure ShowRows()
    var
        Callee: Codeunit "REC BVPP Callee";
    begin
        if Log.GetMode() = 10 then
            CurrPage.Lines.Page.SetSlot('get record');
        CurrPage.Lines.Page.DescribeItem(Rec);
        if Log.GetMode() = 10 then
            Log.SetSlot('get record caller', Callee.CallerView(Rec));
    end;

    local procedure ShowLocalRows()
    var
        Callee: Codeunit "REC BVPP Callee";
        LocalItem: Record "REC BVPP Item";
    begin
        LocalItem.SetFilter("Location Filter", 'L1');
        LocalItem.SetFilter("Variant Filter", 'V1');
        LocalItem.Get('I1');
        CurrPage.Lines.Page.SetSlot('get record');
        CurrPage.Lines.Page.DescribeItem(LocalItem);
        Log.SetSlot('get record caller', Callee.CallerView(LocalItem));
    end;

    // A global procedure of the Card, the shape of al-runner issue 9839's repro.
    procedure DescribeOwnGlobal(Copy: Record "REC BVPP Item"): Text
    var
        Callee: Codeunit "REC BVPP Callee";
    begin
        exit(Callee.Describe(Copy));
    end;

    local procedure DescribeOwn(Copy: Record "REC BVPP Item"): Text
    var
        Callee: Codeunit "REC BVPP Callee";
    begin
        exit(Callee.Describe(Copy));
    end;
}

page 79056 "REC BVPP Lines Part"
{
    PageType = ListPart;
    SourceTable = "REC BVPP Line";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "REC BVPP Log";
        Slot: Text;

    // One parameter, as the partner's procedure: the slot comes from SetSlot.
    procedure DescribeItem(Copy: Record "REC BVPP Item")
    var
        Callee: Codeunit "REC BVPP Callee";
    begin
        Log.SetSlot(Slot, Callee.Describe(Copy));
    end;

    [Obsolete('A probe cell: the callee carries this attribute.', '1.0')]
    procedure DescribeItemObsolete(Copy: Record "REC BVPP Item")
    var
        Callee: Codeunit "REC BVPP Callee";
    begin
        Log.SetSlot(Slot, Callee.Describe(Copy));
    end;

    procedure SetSlot(NewSlot: Text)
    begin
        Slot := NewSlot;
    end;
}

codeunit 79057 "REC BVPP Tests"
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

    local procedure OpenCard(var Card: TestPage "REC BVPP Item Card"; FilterOnNo: Boolean)
    var
        Item: Record "REC BVPP Item";
    begin
        Item.Get('I1');
        if FilterOnNo then
            Item.SetRange("No.", 'I1');
        Card.Trap();
        Page.Run(Page::"REC BVPP Item Card", Item);
    end;

    [Test]
    procedure ByValue_HostRecToPartProc_FromOnAfterGetRecord_HostOpenedWithoutFilter()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Log.Arm(1);
        OpenCard(Card, false);
        Observer.Observe('callee', Log.GetSlot('get record'));
        Observer.Observe('caller', Log.GetSlot('get record caller'));
        Card.Close();
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_HostRecToPartProc_FromOnAfterGetRecord_HostOpenedWithRangeOnNo()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Log.Arm(1);
        OpenCard(Card, true);
        Observer.Observe('callee', Log.GetSlot('get record'));
        Observer.Observe('caller', Log.GetSlot('get record caller'));
        Card.Close();
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={No.: I1} 1={} 2={} 3={} 4={} 5={} 6={} n=1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_HostRecToPartProc_FromOnAfterGetRecord_FlowFilterSetInTrigger()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Log.Arm(2);
        OpenCard(Card, true);
        Observer.Observe('callee', Log.GetSlot('get record'));
        Observer.Observe('caller', Log.GetSlot('get record caller'));
        Card.Close();
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={No.: I1, Location Filter: L1} 1={} 2={} 3={} 4={} 5={} 6={} n=1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_HostRecToPartProc_FromOnAction()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        OpenCard(Card, true);
        Card.RecToPart.Invoke();
        Observer.Observe('callee', Log.GetSlot('action'));
        Observer.Observe('caller', Log.GetSlot('action caller'));
        Card.Close();
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={No.: I1} 1={} 2={} 3={} 4={} 5={} 6={} n=1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_PageLocalRecToOwnProc()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        OpenCard(Card, true);
        Card.LocalToOwn.Invoke();
        Observer.Observe('callee', Log.GetSlot('local to own'));
        Observer.Observe('caller', Log.GetSlot('local to own caller'));
        Card.Close();
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_PageGlobalRecToOwnProc()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        OpenCard(Card, true);
        Card.GlobalToOwn.Invoke();
        Observer.Observe('callee', Log.GetSlot('global to own'));
        Observer.Observe('caller', Log.GetSlot('global to own caller'));
        Card.Close();
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_PageLocalRecToPartProc()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        OpenCard(Card, true);
        Card.LocalToPart.Invoke();
        Observer.Observe('callee', Log.GetSlot('local to part'));
        Observer.Observe('caller', Log.GetSlot('local to part caller'));
        Card.Close();
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_PageLocalRecToCodeunitProc_Control()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        OpenCard(Card, true);
        Card.LocalToCodeunit.Invoke();
        Observer.Observe('callee', Log.GetSlot('local to codeunit'));
        Observer.Observe('caller', Log.GetSlot('local to codeunit caller'));
        Card.Close();
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_HostRecToPartProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Log.Arm(3);
        OpenCard(Card, true);
        Observer.Observe('callee', Log.GetSlot('open page'));
        Observer.Observe('caller', Log.GetSlot('open page caller'));
        Card.Close();
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={No.: I1} 1={} 2={} 3={} 4={} 5={} 6={} n=1');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_PageLocalRecToOwnProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Log.Arm(4);
        OpenCard(Card, true);
        Observer.Observe('callee', Log.GetSlot('open page local'));
        Observer.Observe('caller', Log.GetSlot('open page local caller'));
        Card.Close();
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Route_OpenView_HostRecToPartProc_FromOnAfterGetRecord_FlowFilterSetInTrigger()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Log.Arm(2);
        Card.OpenView();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('get record'));
        Observer.Observe('caller', Log.GetSlot('get record caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Location Filter: L1} 1={} 2={} 3={} 4={} 5={} 6={} n=5');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Route_OpenEdit_HostRecToPartProc_FromOnAfterGetRecord_FlowFilterSetInTrigger()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Log.Arm(2);
        Card.OpenEdit();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('get record'));
        Observer.Observe('caller', Log.GetSlot('get record caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Location Filter: L1} 1={} 2={} 3={} 4={} 5={} 6={} n=5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CloseCardModal')]
    procedure ByValue_Route_RunModal_HostRecToPartProc_FromOnAfterGetRecord_FlowFilterSetInTrigger()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Log.Arm(2);
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.RunModal(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('get record'));
        Observer.Observe('caller', Log.GetSlot('get record caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={No.: I1, Location Filter: L1} 1={} 2={} 3={} 4={} 5={} 6={} n=1');
        Observer.Verify();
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
    procedure ByValue_Route_OpenView_PageLocalRecToOwnProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Log.Arm(4);
        Card.OpenView();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('open page local'));
        Observer.Observe('caller', Log.GetSlot('open page local caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Route_OpenEdit_PageLocalRecToOwnProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Log.Arm(4);
        Card.OpenEdit();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('open page local'));
        Observer.Observe('caller', Log.GetSlot('open page local caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CloseCardModal')]
    procedure ByValue_Route_RunModal_PageLocalRecToOwnProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Log.Arm(4);
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.RunModal(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('open page local'));
        Observer.Observe('caller', Log.GetSlot('open page local caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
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

    [ModalPageHandler]
    procedure CloseCardModal(var Card: TestPage "REC BVPP Item Card")
    begin
    end;

    [PageHandler]
    procedure CloseCard(var Card: TestPage "REC BVPP Item Card")
    begin
    end;

    [Test]
    procedure ByValue_Route2_OpenView_HostRecToPartProc_FromOnAction()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Card.OpenView();
        Card.RecToPart.Invoke();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('action'));
        Observer.Observe('caller', Log.GetSlot('action caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Route2_OpenEdit_HostRecToPartProc_FromOnAction()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.RecToPart.Invoke();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('action'));
        Observer.Observe('caller', Log.GetSlot('action caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunModalRecToPart')]
    procedure ByValue_Route2_RunModal_HostRecToPartProc_FromOnAction()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.RunModal(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('action'));
        Observer.Observe('caller', Log.GetSlot('action caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={No.: I1} 1={} 2={} 3={} 4={} 5={} 6={} n=1');
        Observer.Verify();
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
    procedure ByValue_Route2_OpenView_PageLocalRecToOwnProc()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Card.OpenView();
        Card.LocalToOwn.Invoke();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('local to own'));
        Observer.Observe('caller', Log.GetSlot('local to own caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Route2_OpenEdit_PageLocalRecToOwnProc()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.LocalToOwn.Invoke();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('local to own'));
        Observer.Observe('caller', Log.GetSlot('local to own caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunModalLocalToOwn')]
    procedure ByValue_Route2_RunModal_PageLocalRecToOwnProc()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.RunModal(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('local to own'));
        Observer.Observe('caller', Log.GetSlot('local to own caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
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
    procedure ByValue_Route2_OpenView_PageGlobalRecToOwnProc()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Card.OpenView();
        Card.GlobalToOwn.Invoke();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('global to own'));
        Observer.Observe('caller', Log.GetSlot('global to own caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Route2_OpenEdit_PageGlobalRecToOwnProc()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.GlobalToOwn.Invoke();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('global to own'));
        Observer.Observe('caller', Log.GetSlot('global to own caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunModalGlobalToOwn')]
    procedure ByValue_Route2_RunModal_PageGlobalRecToOwnProc()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.RunModal(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('global to own'));
        Observer.Observe('caller', Log.GetSlot('global to own caller'));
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
    procedure ByValue_Route2_OpenView_PageLocalRecToPartProc()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Card.OpenView();
        Card.LocalToPart.Invoke();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('local to part'));
        Observer.Observe('caller', Log.GetSlot('local to part caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Route2_OpenEdit_PageLocalRecToPartProc()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.LocalToPart.Invoke();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('local to part'));
        Observer.Observe('caller', Log.GetSlot('local to part caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunModalLocalToPart')]
    procedure ByValue_Route2_RunModal_PageLocalRecToPartProc()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.RunModal(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('local to part'));
        Observer.Observe('caller', Log.GetSlot('local to part caller'));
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
    procedure ByValue_Route2_OpenView_HostRecToPartProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Log.Arm(3);
        Card.OpenView();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('open page'));
        Observer.Observe('caller', Log.GetSlot('open page caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds= inv=0 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Route2_OpenEdit_HostRecToPartProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Log.Arm(3);
        Card.OpenEdit();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('open page'));
        Observer.Observe('caller', Log.GetSlot('open page caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds= inv=0 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunModalOpen')]
    procedure ByValue_Route2_RunModal_HostRecToPartProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Log.Arm(3);
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.RunModal(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('open page'));
        Observer.Observe('caller', Log.GetSlot('open page caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={No.: I1} 1={} 2={} 3={} 4={} 5={} 6={} n=1');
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

    [Test]
    procedure ByValue_Route2_OpenView_HostRecToPartProc_FromOnAfterGetRecord_AfterNext()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Log.Arm(2);
        Card.OpenView();
        Card.First();
        Card.Next();
        Observer.Observe('No.', Card."No.".Value());
        Observer.Observe('callee', Log.GetSlot('get record'));
        Observer.Observe('caller', Log.GetSlot('get record caller'));
        Card.Close();
        Observer.Expect('No.', 'I2');
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I2 inv=0 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Location Filter: L1} 1={} 2={} 3={} 4={} 5={} 6={} n=5');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure RunModalRecToPart(var Card: TestPage "REC BVPP Item Card")
    begin
        Card.RecToPart.Invoke();
    end;

    [PageHandler]
    procedure RunPageHandlerRecToPart(var Card: TestPage "REC BVPP Item Card")
    begin
        Card.RecToPart.Invoke();
    end;

    [ModalPageHandler]
    procedure RunModalLocalToOwn(var Card: TestPage "REC BVPP Item Card")
    begin
        Card.LocalToOwn.Invoke();
    end;

    [PageHandler]
    procedure RunPageHandlerLocalToOwn(var Card: TestPage "REC BVPP Item Card")
    begin
        Card.LocalToOwn.Invoke();
    end;

    [ModalPageHandler]
    procedure RunModalGlobalToOwn(var Card: TestPage "REC BVPP Item Card")
    begin
        Card.GlobalToOwn.Invoke();
    end;

    [PageHandler]
    procedure RunPageHandlerGlobalToOwn(var Card: TestPage "REC BVPP Item Card")
    begin
        Card.GlobalToOwn.Invoke();
    end;

    [ModalPageHandler]
    procedure RunModalLocalToPart(var Card: TestPage "REC BVPP Item Card")
    begin
        Card.LocalToPart.Invoke();
    end;

    [PageHandler]
    procedure RunPageHandlerLocalToPart(var Card: TestPage "REC BVPP Item Card")
    begin
        Card.LocalToPart.Invoke();
    end;

    [ModalPageHandler]
    procedure RunModalOpen(var Card: TestPage "REC BVPP Item Card")
    begin
    end;

    [PageHandler]
    procedure RunPageHandlerOpen(var Card: TestPage "REC BVPP Item Card")
    begin
    end;

    [Test]
    procedure ByValue_Global_RunTrap_LocalToGlobalOwnProc_FromOnAction()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Card.Trap();
        Page.Run(Page::"REC BVPP Item Card", Item);
        Card.LocalToGlobalOwn.Invoke();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('global own'));
        Observer.Observe('caller', Log.GetSlot('global own caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Global_OpenView_LocalToGlobalOwnProc_FromOnAction()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Card.OpenView();
        Card.LocalToGlobalOwn.Invoke();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('global own'));
        Observer.Observe('caller', Log.GetSlot('global own caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Global_OpenEdit_LocalToGlobalOwnProc_FromOnAction()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Card.OpenEdit();
        Card.LocalToGlobalOwn.Invoke();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('global own'));
        Observer.Observe('caller', Log.GetSlot('global own caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunModalGlobalLocalToGlobalOwn')]
    procedure ByValue_Global_RunModal_LocalToGlobalOwnProc_FromOnAction()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.RunModal(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('global own'));
        Observer.Observe('caller', Log.GetSlot('global own caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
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
    procedure ByValue_Global_RunTrap_LocalToGlobalOwnProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Log.Arm(9);
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Card.Trap();
        Page.Run(Page::"REC BVPP Item Card", Item);
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('open page global own'));
        Observer.Observe('caller', Log.GetSlot('open page global own caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Global_OpenView_LocalToGlobalOwnProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Log.Arm(9);
        Card.OpenView();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('open page global own'));
        Observer.Observe('caller', Log.GetSlot('open page global own caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Global_OpenEdit_LocalToGlobalOwnProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Log.Arm(9);
        Card.OpenEdit();
        Card.Close();
        Observer.Observe('callee', Log.GetSlot('open page global own'));
        Observer.Observe('caller', Log.GetSlot('open page global own caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={Group Code: A} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunModalGlobalOpen')]
    procedure ByValue_Global_RunModal_LocalToGlobalOwnProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "REC BVPP Item";
    begin
        Initialize();
        Log.Arm(9);
        Item.Get('I1');
        Item.SetRange("No.", 'I1');
        Page.RunModal(Page::"REC BVPP Item Card", Item);
        Observer.Observe('callee', Log.GetSlot('open page global own'));
        Observer.Observe('caller', Log.GetSlot('open page global own caller'));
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

    [ModalPageHandler]
    procedure RunModalGlobalLocalToGlobalOwn(var Card: TestPage "REC BVPP Item Card")
    begin
        Card.LocalToGlobalOwn.Invoke();
    end;

    [PageHandler]
    procedure RunPageHandlerGlobalLocalToGlobalOwn(var Card: TestPage "REC BVPP Item Card")
    begin
        Card.LocalToGlobalOwn.Invoke();
    end;

    [ModalPageHandler]
    procedure RunModalGlobalOpen(var Card: TestPage "REC BVPP Item Card")
    begin
    end;

    [PageHandler]
    procedure RunPageHandlerGlobalOpen(var Card: TestPage "REC BVPP Item Card")
    begin
    end;

    // FlowFilters on the record, and a caller that is a procedure of the page, a field's OnValidate or a test.

    local procedure FlowFilteredItem(var Item: Record "REC BVPP Item"; Location: Text; Variant: Text; OnNo: Boolean)
    begin
        Item.Get('I1');
        if Location <> '' then
            Item.SetFilter("Location Filter", Location);
        if Variant <> '' then
            Item.SetFilter("Variant Filter", Variant);
        if OnNo then
            Item.SetRange("No.", 'I1');
    end;

    local procedure ExpectFreshCopy(Slot: Text; CallerFilters: Text; CallerCount: Integer)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('callee', Log.GetSlot(Slot));
        Observer.Observe('caller', Log.GetSlot(Slot + ' caller'));
        Observer.Expect('callee', 'grp=0 key=No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=5 holds=I1 inv=7 nB=2');
        Observer.Expect('caller', 'grp=0 -1={} 0={' + CallerFilters + '} 1={} 2={} 3={} 4={} 5={} 6={} n=' + Format(CallerCount));
        Observer.Verify();
    end;

    local procedure RunCard(Mode: Integer; Location: Text; Variant: Text; OnNo: Boolean; var Card: TestPage "REC BVPP Item Card")
    var
        Item: Record "REC BVPP Item";
    begin
        Log.Arm(Mode);
        FlowFilteredItem(Item, Location, Variant, OnNo);
        Card.Trap();
        Page.Run(Page::"REC BVPP Item Card", Item);
    end;

    [Test]
    procedure ByValue_FlowFilters_HostRecToPartProc_FromProcedureOfOnAfterGetRecord_CopyIsFresh()
    // CLAIM: the by-value copy has no filter, while the caller keeps its filters.
    var
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        RunCard(10, 'L1', 'V1', false, Card);
        ExpectFreshCopy('get record', 'Location Filter: L1, Variant Filter: V1', 5);
        Card.Close();
    end;

    [Test]
    procedure ByValue_FlowFiltersAndNo_HostRecToPartProc_FromProcedureOfOnAfterGetRecord_CopyIsFresh()
    // CLAIM: the by-value copy has no filter, while the caller keeps its filters.
    var
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        RunCard(10, 'L1', 'V1', true, Card);
        ExpectFreshCopy('get record', 'No.: I1, Location Filter: L1, Variant Filter: V1', 1);
        Card.Close();
    end;

    [Test]
    procedure ByValue_OneFlowFilter_HostRecToPartProc_FromProcedureOfOnAfterGetRecord_CopyIsFresh()
    // CLAIM: the by-value copy has no filter, while the caller keeps its filters.
    var
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        RunCard(10, 'L1', '', false, Card);
        ExpectFreshCopy('get record', 'Location Filter: L1', 5);
        Card.Close();
    end;

    [Test]
    procedure ByValue_NoOnly_HostRecToPartProc_FromProcedureOfOnAfterGetRecord_CopyIsFresh()
    // CLAIM: the by-value copy has no filter, while the caller keeps its filters.
    var
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        RunCard(10, '', '', true, Card);
        ExpectFreshCopy('get record', 'No.: I1', 1);
        Card.Close();
    end;

    [Test]
    procedure ByValue_FlowFiltersAndNo_HostRecToPartProc_SetTableViewRun_CopyIsFresh()
    // CLAIM: the by-value copy has no filter, while the caller keeps its filters.
    var
        Item: Record "REC BVPP Item";
        CardPage: Page "REC BVPP Item Card";
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        Log.Arm(10);
        FlowFilteredItem(Item, 'L1', 'V1', true);
        CardPage.SetTableView(Item);
        Card.Trap();
        CardPage.Run();
        ExpectFreshCopy('get record', 'No.: I1, Location Filter: L1, Variant Filter: V1', 1);
        Card.Close();
    end;

    [Test]
    procedure ByValue_FlowFilters_LocalToPartProc_FromProcedureOfOnAfterGetRecord_CopyIsFresh()
    // CLAIM: the by-value copy has no filter, while the caller keeps its filters.
    var
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        RunCard(11, '', '', false, Card);
        ExpectFreshCopy('get record', 'Location Filter: L1, Variant Filter: V1', 5);
        Card.Close();
    end;

    [Test]
    procedure ByValue_FlowFilter_HostRecToPartProc_FromProcedureOfFieldOnValidate_CopyIsFresh()
    // CLAIM: the by-value copy has no filter, while the caller keeps its filters.
    var
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        RunCard(12, '', '', true, Card);
        Card.PickLocation.SetValue('L1');
        ExpectFreshCopy('validate', 'No.: I1, Location Filter: L1', 1);
        Card.Close();
    end;

    [Test]
    procedure ByValue_FlowFilter_HostRecToPartProc_FromFieldOnValidate_CopyIsFresh()
    // CLAIM: the by-value copy has no filter, while the caller keeps its filters.
    var
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        RunCard(13, '', '', true, Card);
        Card.PickLocation.SetValue('L1');
        ExpectFreshCopy('validate', 'No.: I1, Location Filter: L1', 1);
        Card.Close();
    end;

    [Test]
    procedure ByValue_FlowFilters_LocalToPageVariableProc_FromTestMethod_CopyIsFresh()
    // CLAIM: the by-value copy has no filter, while the caller keeps its filters.
    var
        Item: Record "REC BVPP Item";
        Callee: Codeunit "REC BVPP Callee";
        Part: Page "REC BVPP Lines Part";
    begin
        Initialize();
        FlowFilteredItem(Item, 'L1', 'V1', false);
        Part.SetSlot('test');
        Part.DescribeItem(Item);
        Log.SetSlot('test caller', Callee.CallerView(Item));
        ExpectFreshCopy('test', 'Location Filter: L1, Variant Filter: V1', 5);
    end;

    [Test]
    procedure ByValue_NoOnly_HostRecToPartProc_FromFieldOnValidate_CopyIsFresh()
    // CLAIM: the by-value copy has no filter, while the caller keeps its filter on "No.".
    var
        Card: TestPage "REC BVPP Item Card";
    begin
        Initialize();
        RunCard(14, '', '', true, Card);
        Card.PickLocation.SetValue('L1');
        ExpectFreshCopy('validate', 'No.: I1', 1);
        Card.Close();
    end;

    [Test]
    procedure ByValue_FlowFilters_LocalToObsoletePartProc_FromTestMethod_CopyIsFresh()
    // CLAIM: the by-value copy of a procedure marked Obsolete has no filter, while the caller keeps its filters.
    var
        Item: Record "REC BVPP Item";
        Callee: Codeunit "REC BVPP Callee";
        Part: Page "REC BVPP Lines Part";
    begin
        Initialize();
        FlowFilteredItem(Item, 'L1', 'V1', false);
        Part.SetSlot('test');
#pragma warning disable AL0432
        Part.DescribeItemObsolete(Item);
#pragma warning restore AL0432
        Log.SetSlot('test caller', Callee.CallerView(Item));
        ExpectFreshCopy('test', 'Location Filter: L1, Variant Filter: V1', 5);
    end;
}
