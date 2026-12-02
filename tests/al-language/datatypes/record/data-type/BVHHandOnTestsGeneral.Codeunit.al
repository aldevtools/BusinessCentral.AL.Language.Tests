// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 89840..89853 (BVH Row, BVH Buffer, BVH Line, BVH Rows Report,
//   BVH Second Report, BVH Log, BVH Reader, BVH Copier, BVH Copy Subscriber, BVH RecRef Subscriber, BVH Batch, BVH Check Helper,
//   BVH Check Subscriber, BVH Hand On Tests)
// local object: what a by-value Record parameter holds of the caller's view, and what it hands on, in the shapes of Base Application
//   that pass such a copy along (al-runner issue 8973).
// Probe (al-runner issue 8973, follow-up of ByValueSubscriberView.al and ByValueTableProcedureView.al): one group per Base App shape.
//   - A: a field trigger (OnValidate) and the OnInsert/OnModify triggers (Insert(true), Modify(true)) of a table, and a non-trigger
//     procedure of that table, call a local procedure of the same table with Rec by value, as Proc(Rec) and as Rec.Proc(Rec)
//     (Base App table 7501 OnValidate -> CheckValueUniqueness(Rec, Value)). Caller views: none, a group-0 filter + FindFirst (Base
//     App shape), a secondary key with Ascending(false), SetAscending(Name, false), a filter in group 1, 2, 3, 4, -1, filters in
//     groups 5, 6 and 7, the caller standing in group 1, 2, 3, 4 and -1 (with its filter there), SetLoadFields + read, a marked row
//     with MarkedOnly, a rich view.
//   - E: a table procedure that gets a record of ANOTHER table by value, called from the callee table's own procedure and own
//     triggers (Base App table 175 ApplyStdCodesToPurchaseLines -> GetNextLineNo(PurchLine)), as Proc(X) and Rec.Proc(X); the local
//     record holds two group-0 SetRange + Init (Base App shape), no view, a secondary key descending, a group-2 filter, a current
//     row after FindFirst, SetLoadFields + read.
//   - B: a report IntegrationEvent(true, false) raised from OnAfterGetRecord with the data item (DataItemTableView with a secondary key
//     and two const filters, the caller's SetTableView filter in group 0); the subscriber reads its by-value copy (B1) and hands it by
//     var to a public procedure of the sender report, which does SetRecFilter, then SetTableView of a second report + RunModal (B2;
//     Base App report 5708 and codeunit 5995).
//   - C: a codeunit IntegrationEvent(false, false) with four parameters (var Line; Header; Line; Header; three by value) raised in a
//     FindSet loop over a local record with two group-0 SetRange, headers from Get (C1); a second subscriber does RecordRef.GetTable of
//     the by-value line and header (C2; Base App codeunits 87/86 and 1173).
//   - D: a codeunit's global record after Copy(Src), SetAutoCalcFields(), ReadIsolation(UpdLock) and two group-0 SetRange, its row set
//     by := in a loop, handed by value to a local procedure of the same codeunit; the copy goes by var into a table procedure that
//     raises an IncludeSender event; the subscriber does sender -> Variant -> RecordRef.GetTable (Base App codeunit 23, table 83,
//     codeunit 1550). Neighbors: no ReadIsolation, ReadCommitted, SetAutoCalcFields(Total).
//   The reader (BVH Reader.Describe) gets the record by var and reads: AreFieldsLoaded(Name) first, temp, same company, the filters of
//   every group -1..7 that has one, the filter group, Count, key, order, MarkedOnly, marked count, ReadIsolation, the FlowFilter, the
//   current Id and Name, the FlowField Total after CalcFields; GetView next to it. BVH Reader.Light reads a report data item without
//   Count, marks or CalcFields.
// Facts (observed, same on 27.5, 28.5 and 29.0; see the Expect lines):
//   - In every group the by-value copy (copy, subscriber, hand on, sender) has no filter in any group and the plain primary-key view:
//     no group-0 filter, no secondary key, no descending order, no marks, no filter in group 2 or higher, and the whole table
//     (Count 4 when the caller's group-0 filter had 3).
//   - A filter in group 1 is the session-wide filter of ByValueRecordView.al:36, not something the copy keeps: in
//     A_Validate_Proc_Group1Filter the copy and a fresh variable that never had a filter ('fresh') both show it. Seed and that test
//     clear it, so no other test sees it.
//   - A: inside the table's own triggers and procedures, Rec keeps the caller's view in full (group-0 filter, key, order, group 2+
//     filters, marks, FlowFilter), and the caller's view is unchanged afterwards. The copy handed to Proc(Rec) and Rec.Proc(Rec) is
//     view-less. The caller's filter group (-1..4) is kept on Rec.
//   - E: a record of another table that is a local of the callee procedure reaches Proc(X) view-less (key Id, no group-0 filter), and the
//     local record keeps its own view after the call.
//   - B: the report data item keeps its view; the subscriber copy is view-less; the hand-on to a var parameter stays view-less until the
//     sender sets SetRecFilter, which then stands in group 0 (Id of the current row: 3, then 1); the second report's SetTableView sees
//     that filter.
//   - C: in the four-parameter event the by-value Line and Header are view-less (no filter, key Id), the RecordRef from
//     GetTable has no filters and the row of the by-value record.
//   - D: a global record after Copy, SetAutoCalcFields and ReadIsolation: the copy is view-less with ReadIsolation Default whatever the
//     global's isolation (UpdLock, ReadCommitted, none); the global keeps its isolation and group-0 view; the FlowField is 0 with or
//     without SetAutoCalcFields(Total).
// BC versions: 27.5, 28.5, 29.0

codeunit 56594 "BVH Hand On Tests General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Reader: Codeunit "BVH Reader";
        Log: Codeunit "BVH Log";

    // Rows 1 (C-NAME, Open, 30, Flag), 2 (B-NAME, Posted, 20, Flag), 3 (A-NAME, Open, 10, Flag), 4 (D-NAME, Open, 40, no Flag).
    // Lines: 1 (row 1, day 1, 5, kind 1), 2 (row 1, day 2, 7, kind 1), 3 (row 1, day 1, 3, kind 2).
    local procedure Seed()
    var
        Row: Record "BVH Row";
        Line: Record "BVH Line";
        Buffer: Record "BVH Buffer";
    begin
        // A filter in group 1 is session-wide (ByValueRecordView.al, ByValue_Group1Filter_OtherInstance). Clear it first, so a
        // filter that A_Validate_Proc_Group1Filter left after a failure cannot hide rows from DeleteAll or from any later test.
        Row.FilterGroup(1);
        Row.SetRange(Amount);
        Row.FilterGroup(0);
        Row.DeleteAll();
        Line.DeleteAll();
        Buffer.DeleteAll();
        AddRow(1, 'C-NAME', 0, 30, true);
        AddRow(2, 'B-NAME', 1, 20, true);
        AddRow(3, 'A-NAME', 0, 10, true);
        AddRow(4, 'D-NAME', 0, 40, false);
        AddLine(1, 1, 1, 5, 1);
        AddLine(2, 1, 2, 7, 1);
        AddLine(3, 1, 1, 3, 2);
        Log.Reset();
    end;

    local procedure AddRow(Id: Integer; Name: Text[20]; Status: Option; Amount: Decimal; Flag: Boolean)
    var
        Row: Record "BVH Row";
    begin
        Row.Init();
        Row.Id := Id;
        Row.Name := Name;
        Row.Status := Status;
        Row.Amount := Amount;
        Row.Flag := Flag;
        Row.Insert();
    end;

    local procedure AddLine(Id: Integer; RowId: Integer; Day: Integer; Amt: Decimal; Kind: Integer)
    var
        Line: Record "BVH Line";
    begin
        Line.Id := Id;
        Line.RowId := RowId;
        Line.Day := Day;
        Line.Amt := Amt;
        Line.Kind := Kind;
        Line.Insert();
    end;

    local procedure ObserveSlot(var Observer: Codeunit "Probe Observer"; Slot: Text)
    begin
        Observer.Observe(Slot, Log.Take(Slot));
        Observer.Observe(Slot + ' view', Log.Take(Slot + ' view'));
    end;

    // Group E: Buffer's own procedure, OnValidate and OnInsert hand a local BVH Row to Buffer.GetNext by value.
    local procedure Apply(var Observer: Codeunit "Probe Observer"; Shape: Integer; Mode: Integer)
    var
        Buffer: Record "BVH Buffer";
    begin
        Seed();
        Buffer.Id := 1;
        Buffer.Mode := Mode;
        Buffer.ApplyLines(Shape);
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'local after');
    end;

    [Test]
    procedure E_OwnProcedure_Proc_Group0Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Apply(Observer, 0, 1);
        Observer.Expect('copy', 'ld=No temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('local after', 'ld=No temp=No same=Yes gs={0:Status: Open, Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('local after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open),Flag=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure E_OwnProcedure_RecProc_Group0Init()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Apply(Observer, 0, 2);
        Observer.Expect('copy', 'ld=No temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('local after', 'ld=No temp=No same=Yes gs={0:Status: Open, Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('local after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open),Flag=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure E_OwnProcedure_Proc_NoView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Apply(Observer, 1, 1);
        Observer.Expect('copy', 'ld=No temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('local after', 'ld=No temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('local after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure E_OwnProcedure_Proc_SecondaryKeyDescending()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Apply(Observer, 2, 1);
        Observer.Expect('copy', 'ld=No temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('local after', 'ld=No temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Name asc=No iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('local after view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure E_OwnProcedure_Proc_Group2Filter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Apply(Observer, 3, 1);
        Observer.Expect('copy', 'ld=No temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('local after', 'ld=No temp=No same=Yes gs={2:Amount: >15;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('local after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    // Group B: the report raises OnRowAfterGet for rows 3 (A-NAME) and 1 (C-NAME); the subscriber reads and hands on its copy.
    [Test]
    procedure B_ReportSender_HandOn_Group0()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
        Rep: Report "BVH Rows Report";
    begin
        Seed();
        Row.SetFilter(Amount, '>5');
        Rep.SetTableView(Row);
        Rep.UseRequestPage(false);
        Rep.Run();
        ObserveSlot(Observer, 'item');
        ObserveSlot(Observer, 'subscriber');
        ObserveSlot(Observer, 'hand on');
        ObserveSlot(Observer, 'after setrecfilter');
        ObserveSlot(Observer, 'second item');
        Observer.Observe('second rows', Log.Take('second rows'));
        ObserveSlot(Observer, 'subscriber after');
        Observer.Expect('item', 'gs={0:Amount: >5;2:Status: Open, Flag: Yes;} grp=0 key=Name id=3 name=A-NAME | gs={0:Amount: >5;2:Status: Open, Flag: Yes;} grp=0 key=Name id=1 name=C-NAME');
        Observer.Expect('item view', 'VERSION(1) SORTING(Name) WHERE(Amount=FILTER(>5)) | VERSION(1) SORTING(Name) WHERE(Amount=FILTER(>5))');
        Observer.Expect('subscriber', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('subscriber view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('hand on', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('hand on view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('after setrecfilter', 'ld=Yes temp=No same=Yes gs={0:Id: 3;} grp=0 n=1 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0 | ld=Yes temp=No same=Yes gs={0:Id: 1;} grp=0 n=1 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('after setrecfilter view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(3)) | VERSION(1) SORTING(Id) WHERE(Id=FILTER(1))');
        Observer.Expect('second item', 'ld=No temp=No same=Yes gs={0:Id: 3;} grp=0 n=1 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0 | ld=No temp=No same=Yes gs={0:Id: 1;} grp=0 n=1 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('second item view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(3)) | VERSION(1) SORTING(Id) WHERE(Id=FILTER(1))');
        Observer.Expect('second rows', '3 | 1');
        Observer.Expect('subscriber after', 'ld=Yes temp=No same=Yes gs={0:Id: 3;} grp=0 n=1 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0 | ld=Yes temp=No same=Yes gs={0:Id: 1;} grp=0 n=1 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('subscriber after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(3)) | VERSION(1) SORTING(Id) WHERE(Id=FILTER(1))');
        Observer.Verify();
    end;

    [Test]
    procedure B_ReportSender_HandOn_Group2AndKey()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
        Rep: Report "BVH Rows Report";
    begin
        Seed();
        Row.SetCurrentKey(Name);
        Row.Ascending(false);
        Row.FilterGroup(2);
        Row.SetFilter(Amount, '>15');
        Row.FilterGroup(0);
        Rep.SetTableView(Row);
        Rep.UseRequestPage(false);
        Rep.Run();
        ObserveSlot(Observer, 'item');
        ObserveSlot(Observer, 'subscriber');
        ObserveSlot(Observer, 'after setrecfilter');
        ObserveSlot(Observer, 'second item');
        Observer.Observe('second rows', Log.Take('second rows'));
        Observer.Expect('item', 'gs={2:Status: Open, Amount: >15, Flag: Yes;} grp=0 key=Name id=1 name=C-NAME');
        Observer.Expect('item view', 'VERSION(1) SORTING(Name) ORDER(Descending)');
        Observer.Expect('subscriber', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('subscriber view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('after setrecfilter', 'ld=Yes temp=No same=Yes gs={0:Id: 1;} grp=0 n=1 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('after setrecfilter view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1))');
        Observer.Expect('second item', 'ld=No temp=No same=Yes gs={0:Id: 1;} grp=0 n=1 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('second item view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(1))');
        Observer.Expect('second rows', '1');
        Observer.Verify();
    end;

    // Group C: lines 1 and 2 (row 1, kind 1) are copied; four-parameter event, two subscribers.
    [Test]
    procedure C_FourParameters_Group0Loop()
    var
        Observer: Codeunit "Probe Observer";
        Copier: Codeunit "BVH Copier";
    begin
        Seed();
        Copier.Run(false);
        ObserveSlot(Observer, 'new line');
        ObserveSlot(Observer, 'old line');
        ObserveSlot(Observer, 'new header');
        ObserveSlot(Observer, 'old header');
        ObserveSlot(Observer, 'line ref');
        ObserveSlot(Observer, 'header ref');
        Observer.Expect('new line', 'temp=No gs={} grp=0 n=4 key=Id asc=Yes iso=Default id=101 rowid=2 kind=1 | temp=No gs={} grp=0 n=5 key=Id asc=Yes iso=Default id=102 rowid=2 kind=1');
        Observer.Expect('new line view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('old line', 'temp=No gs={} grp=0 n=4 key=Id asc=Yes iso=Default id=1 rowid=1 kind=1 | temp=No gs={} grp=0 n=5 key=Id asc=Yes iso=Default id=2 rowid=1 kind=1');
        Observer.Expect('old line view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('new header', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=2 name=B-NAME total=0 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=2 name=B-NAME total=0');
        Observer.Expect('new header view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('old header', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('old header view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('line ref', 'temp=No f={} n=4 rid=BVH Line: 1 f1=1 f2=1 iso=Default | temp=No f={} n=5 rid=BVH Line: 2 f1=2 f2=1 iso=Default');
        Observer.Expect('line ref view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('header ref', 'temp=No f={} n=4 rid=BVH Row: 1 f1=1 f2=C-NAME iso=Default | temp=No f={} n=4 rid=BVH Row: 1 f1=1 f2=C-NAME iso=Default');
        Observer.Expect('header ref view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure C_FourParameters_RichLoop()
    var
        Observer: Codeunit "Probe Observer";
        Copier: Codeunit "BVH Copier";
    begin
        Seed();
        Copier.Run(true);
        ObserveSlot(Observer, 'old line');
        ObserveSlot(Observer, 'old header');
        ObserveSlot(Observer, 'line ref');
        Observer.Expect('old line', 'temp=No gs={} grp=0 n=4 key=Id asc=Yes iso=Default id=2 rowid=1 kind=1 | temp=No gs={} grp=0 n=5 key=Id asc=Yes iso=Default id=1 rowid=1 kind=1');
        Observer.Expect('old line view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('old header', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('old header view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('line ref', 'temp=No f={} n=4 rid=BVH Line: 2 f1=2 f2=1 iso=Default | temp=No f={} n=5 rid=BVH Line: 1 f1=1 f2=1 iso=Default');
        Observer.Expect('line ref view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    // Group D: rows 1 and 3 (Open, Flag) go through SumLine; the caller's Src has Amount >= 10 in group 0.
    local procedure PostBatch(var Observer: Codeunit "Probe Observer"; Iso: Integer; AutoCalc: Integer)
    var
        Src: Record "BVH Row";
        Batch: Codeunit "BVH Batch";
    begin
        Seed();
        Src.SetFilter(Amount, '>=10');
        Batch.Post(Src, Iso, AutoCalc);
        Observer.Observe('total before find', Log.Take('total before find'));
        Observer.Observe('find', Log.Take('find'));
        Observer.Observe('total after find', Log.Take('total after find'));
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'sender');
        ObserveSlot(Observer, 'sender ref');
        ObserveSlot(Observer, 'global after');
    end;

    [Test]
    procedure D_GlobalCopy_UpdLock_NoAutoCalc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PostBatch(Observer, 1, 0);
        Observer.Expect('total before find', '0 | 0');
        Observer.Expect('find', 'Yes | Yes');
        Observer.Expect('total after find', '0 | 0');
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('sender', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('sender view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('sender ref', 'temp=No f={} n=4 rid=BVH Row: 1 f1=1 f2=C-NAME iso=Default | temp=No f={} n=4 rid=BVH Row: 3 f1=3 f2=A-NAME iso=Default');
        Observer.Expect('sender ref view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('global after', 'ld=Yes temp=No same=Yes gs={0:Status: Open, Amount: >=10, Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=UpdLock mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('global after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open),Amount=FILTER(>=10),Flag=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure D_GlobalCopy_NoIsolation_NoAutoCalc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PostBatch(Observer, 0, 0);
        Observer.Expect('total before find', '0 | 0');
        Observer.Expect('find', 'Yes | Yes');
        Observer.Expect('total after find', '0 | 0');
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('sender', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('sender view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('sender ref', 'temp=No f={} n=4 rid=BVH Row: 1 f1=1 f2=C-NAME iso=Default | temp=No f={} n=4 rid=BVH Row: 3 f1=3 f2=A-NAME iso=Default');
        Observer.Expect('sender ref view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('global after', 'ld=Yes temp=No same=Yes gs={0:Status: Open, Amount: >=10, Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('global after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open),Amount=FILTER(>=10),Flag=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure D_GlobalCopy_ReadCommitted_NoAutoCalc()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PostBatch(Observer, 2, 0);
        Observer.Expect('total before find', '0 | 0');
        Observer.Expect('find', 'Yes | Yes');
        Observer.Expect('total after find', '0 | 0');
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('sender', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('sender view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('sender ref', 'temp=No f={} n=4 rid=BVH Row: 1 f1=1 f2=C-NAME iso=Default | temp=No f={} n=4 rid=BVH Row: 3 f1=3 f2=A-NAME iso=Default');
        Observer.Expect('sender ref view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('global after', 'ld=Yes temp=No same=Yes gs={0:Status: Open, Amount: >=10, Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=ReadCommitted mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('global after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open),Amount=FILTER(>=10),Flag=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure D_GlobalCopy_UpdLock_AutoCalcTotal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        PostBatch(Observer, 1, 1);
        Observer.Expect('total before find', '0 | 0');
        Observer.Expect('find', 'Yes | Yes');
        Observer.Expect('total after find', '0 | 0');
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('sender', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('sender view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('sender ref', 'temp=No f={} n=4 rid=BVH Row: 1 f1=1 f2=C-NAME iso=Default | temp=No f={} n=4 rid=BVH Row: 3 f1=3 f2=A-NAME iso=Default');
        Observer.Expect('sender ref view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('global after', 'ld=Yes temp=No same=Yes gs={0:Status: Open, Amount: >=10, Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=UpdLock mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('global after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open),Amount=FILTER(>=10),Flag=FILTER(true))');
        Observer.Verify();
    end;
}
