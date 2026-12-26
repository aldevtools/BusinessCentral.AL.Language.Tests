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
//     without SetAutoCalcFields(Total). Claim: the name of each test and its Observer.Expect lines are its claim; the tests carry no separate CLAIM line.
// BC versions: 27.5, 28.5, 29.0

table 89840 "BVH Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
        field(3; Status; Option) { OptionMembers = Open,Posted; }
        field(4; Amount; Decimal) { }
        field(5; Total; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("BVH Line".Amt where(RowId = field(Id), Day = field("Day Filter")));
        }
        field(6; "Day Filter"; Integer) { FieldClass = FlowFilter; }
        field(7; Flag; Boolean) { }
        field(8; Mode; Integer) { }
        field(9; Code; Code[10])
        {
            trigger OnValidate()
            begin
                if Mode = 0 then
                    exit;
                if Mode = 1 then
                    CheckValue(Rec, 'copy')
                else
                    Rec.CheckValueRec(Rec, 'copy');
                Reader.Record('trigger rec', Rec);
            end;
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
    }

    var
        Reader: Codeunit "BVH Reader";

    trigger OnInsert()
    begin
        if Mode = 0 then
            exit;
        if Mode = 1 then
            CheckValue(Rec, 'copy')
        else
            Rec.CheckValueRec(Rec, 'copy');
        Reader.Record('trigger rec', Rec);
    end;

    trigger OnModify()
    begin
        if Mode = 0 then
            exit;
        if Mode = 1 then
            CheckValue(Rec, 'copy')
        else
            Rec.CheckValueRec(Rec, 'copy');
        Reader.Record('trigger rec', Rec);
    end;

    procedure CallOwn()
    begin
        if Mode = 1 then
            CheckValue(Rec, 'copy')
        else
            Rec.CheckValueRec(Rec, 'copy');
        Reader.Record('trigger rec', Rec);
    end;

    local procedure CheckValue(R: Record "BVH Row"; Slot: Text)
    begin
        Reader.Record(Slot, R);
    end;

    // Rec.Proc(Rec) of a local procedure gives AL0161 under runtime 16.1 and 17.1 (BC 27, 28), so the Rec. form calls an internal one.
    internal procedure CheckValueRec(R: Record "BVH Row"; Slot: Text)
    begin
        Reader.Record(Slot, R);
    end;

    procedure RaiseCheck()
    begin
        OnCheckSender();
    end;

    [IntegrationEvent(true, false)]
    local procedure OnCheckSender()
    begin
    end;
}

table 89841 "BVH Buffer"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Mode; Integer) { }
        field(3; Code; Code[10])
        {
            trigger OnValidate()
            var
                Row: Record "BVH Row";
            begin
                Row.SetRange(Status, Row.Status::Open);
                Row.SetRange(Flag, true);
                Row.Init();
                if Mode = 1 then
                    GetNext(Row)
                else
                    Rec.GetNext(Row);
                Reader.Record('local after', Row);
            end;
        }
    }

    keys { key(PK; Id) { Clustered = true; } }

    var
        Reader: Codeunit "BVH Reader";

    trigger OnInsert()
    var
        Row: Record "BVH Row";
    begin
        Row.SetRange(Status, Row.Status::Open);
        Row.SetRange(Flag, true);
        Row.Init();
        if Mode = 1 then
            GetNext(Row)
        else
            Rec.GetNext(Row);
        Reader.Record('local after', Row);
    end;

    // Shape 0: two group-0 SetRange + Init (Base App); 1: no view; 2: key ByName descending + group-0 filter; 3: a filter in group 2;
    // 4: two group-0 SetRange + FindFirst (current row 1); 5: SetLoadFields(Id) + Get(1).
    procedure ApplyLines(Shape: Integer)
    var
        Row: Record "BVH Row";
    begin
        case Shape of
            0:
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    Row.SetRange(Flag, true);
                    Row.Init();
                end;
            1:
                ;
            2:
                begin
                    Row.SetCurrentKey(Name);
                    Row.Ascending(false);
                    Row.SetRange(Status, Row.Status::Open);
                end;
            3:
                begin
                    Row.FilterGroup(2);
                    Row.SetFilter(Amount, '>15');
                    Row.FilterGroup(0);
                end;
            4:
                begin
                    Row.SetRange(Status, Row.Status::Open);
                    Row.SetRange(Flag, true);
                    Row.FindFirst();
                end;
            5:
                begin
                    Row.SetLoadFields(Id);
                    Row.Get(1);
                end;
        end;
        if Mode = 1 then
            GetNext(Row)
        else
            Rec.GetNext(Row);
        Reader.Record('local after', Row);
    end;

    procedure GetNext(R: Record "BVH Row")
    begin
        Reader.Record('copy', R);
    end;
}

table 89842 "BVH Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; RowId; Integer) { }
        field(3; Day; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; Kind; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByRow; RowId, Day) { }
    }
}

report 89843 "BVH Rows Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "BVH Row")
        {
            DataItemTableView = sorting(Name) where(Status = const(Open), Flag = const(true));

            trigger OnAfterGetRecord()
            var
                Reader: Codeunit "BVH Reader";
            begin
                Reader.Light('item', Row);
                OnRowAfterGet(Row);
            end;
        }
    }

    procedure HandOn(var R: Record "BVH Row")
    var
        Reader: Codeunit "BVH Reader";
        Second: Report "BVH Second Report";
    begin
        Reader.Record('hand on', R);
        R.SetRecFilter();
        Reader.Record('after setrecfilter', R);
        Second.SetTableView(R);
        Second.UseRequestPage(false);
        Second.RunModal();
    end;

    [IntegrationEvent(true, false)]
    local procedure OnRowAfterGet(R: Record "BVH Row")
    begin
    end;
}

report 89844 "BVH Second Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(R2; "BVH Row")
        {
            trigger OnPreDataItem()
            var
                Reader: Codeunit "BVH Reader";
            begin
                Reader.Record('second item', R2);
            end;

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "BVH Log";
            begin
                Log.Put('second rows', Format(R2.Id));
            end;
        }
    }
}

codeunit 89845 "BVH Log"
{
    SingleInstance = true;

    var
        Entries: Dictionary of [Text, Text];

    procedure Put(Slot: Text; Value: Text)
    var
        Old: Text;
    begin
        if Entries.Get(Slot, Old) then
            Entries.Set(Slot, Old + ' | ' + Value)
        else
            Entries.Add(Slot, Value);
    end;

    procedure Take(Slot: Text): Text
    var
        Value: Text;
    begin
        if not Entries.Get(Slot, Value) then
            exit('(not raised)');
        Entries.Remove(Slot);
        exit(Value);
    end;

    procedure Reset()
    begin
        Clear(Entries);
    end;
}

codeunit 89846 "BVH Reader"
{
    // Reads the record it is given by var, so it reads the caller's own record. Leaves MarkedOnly and the filter group as it found them.
    procedure Describe(var R: Record "BVH Row"): Text
    var
        Other: Record "BVH Row";
        Result: Text;
        Group: Integer;
        WasMarkedOnly: Boolean;
    begin
        Result := 'ld=' + Format(R.AreFieldsLoaded(Name));
        Group := R.FilterGroup();
        WasMarkedOnly := R.MarkedOnly();
        Result += ' temp=' + Format(R.IsTemporary()) + ' same=' + Format(R.CurrentCompany() = CompanyName());
        Result += ' gs={' + Groups(R) + '}';
        R.FilterGroup(Group);
        Result += ' grp=' + Format(Group) + ' n=' + Format(R.Count()) + ' key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending());
        Result += ' iso=' + Format(R.ReadIsolation());
        Result += ' mo=' + Format(WasMarkedOnly);
        R.MarkedOnly(true);
        Result += ' m=' + Format(R.Count());
        R.MarkedOnly(WasMarkedOnly);
        R.CopyFilter("Day Filter", Other."Day Filter");
        Result += ' ff={' + R.GetFilter("Day Filter") + '} cf={' + Other.GetFilters() + '}';
        R.CalcFields(Total);
        exit(Result + ' id=' + Format(R.Id) + ' name=' + R.Name + ' total=' + Format(R.Total));
    end;

    // Every filter group -1..7 that holds a filter, as 'group:filters;'. Leaves the record in filter group 0; callers restore.
    local procedure Groups(var R: Record "BVH Row"): Text
    var
        G: Integer;
        Result: Text;
    begin
        for G := -1 to 7 do begin
            R.FilterGroup(G);
            if R.GetFilters() <> '' then
                Result += Format(G) + ':' + R.GetFilters() + ';';
        end;
        R.FilterGroup(0);
        exit(Result);
    end;

    procedure Record(Slot: Text; var R: Record "BVH Row")
    var
        Log: Codeunit "BVH Log";
    begin
        Log.Put(Slot, Describe(R));
        Log.Put(Slot + ' view', R.GetView());
    end;

    // For a report data item while it loops: no Count, marks or CalcFields.
    procedure Light(Slot: Text; var R: Record "BVH Row")
    var
        Log: Codeunit "BVH Log";
        Group: Integer;
        Result: Text;
    begin
        Group := R.FilterGroup();
        Result := 'gs={' + Groups(R) + '}';
        R.FilterGroup(Group);
        Log.Put(Slot, Result + ' grp=' + Format(Group) + ' key=' + R.CurrentKey() + ' id=' + Format(R.Id) + ' name=' + R.Name);
        Log.Put(Slot + ' view', R.GetView());
    end;

    procedure RecordLine(Slot: Text; var L: Record "BVH Line")
    var
        Log: Codeunit "BVH Log";
        G: Integer;
        Group: Integer;
        Result: Text;
    begin
        Group := L.FilterGroup();
        for G := -1 to 7 do begin
            L.FilterGroup(G);
            if L.GetFilters() <> '' then
                Result += Format(G) + ':' + L.GetFilters() + ';';
        end;
        L.FilterGroup(Group);
        Log.Put(Slot, 'temp=' + Format(L.IsTemporary()) + ' gs={' + Result + '} grp=' + Format(Group) + ' n=' + Format(L.Count()) +
            ' key=' + L.CurrentKey() + ' asc=' + Format(L.Ascending()) + ' iso=' + Format(L.ReadIsolation()) +
            ' id=' + Format(L.Id) + ' rowid=' + Format(L.RowId) + ' kind=' + Format(L.Kind));
        Log.Put(Slot + ' view', L.GetView());
    end;

    procedure RecRefFacts(Slot: Text; var RecRef: RecordRef)
    var
        Log: Codeunit "BVH Log";
    begin
        Log.Put(Slot, 'temp=' + Format(RecRef.IsTemporary()) + ' f={' + RecRef.GetFilters() + '} n=' + Format(RecRef.Count()) +
            ' rid=' + Format(RecRef.RecordId()) + ' f1=' + Format(RecRef.Field(1).Value()) + ' f2=' + Format(RecRef.Field(2).Value()) +
            ' iso=' + Format(RecRef.ReadIsolation()));
        Log.Put(Slot + ' view', RecRef.GetView());
    end;
}

codeunit 89847 "BVH Copier"
{
    // Base App codeunit 87 shape: a FindSet loop over a local line record with two group-0 SetRange; headers from Get.
    procedure Run(Rich: Boolean)
    var
        Header: Record "BVH Row";
        NewHeader: Record "BVH Row";
        Line: Record "BVH Line";
        NewLine: Record "BVH Line";
    begin
        Header.Get(1);
        NewHeader.Get(2);
        Line.SetRange(RowId, 1);
        Line.SetRange(Kind, 1);
        if Rich then begin
            Line.SetCurrentKey(RowId, Day);
            Line.Ascending(false);
            Line.FilterGroup(2);
            Line.SetFilter(Amt, '>1');
            Line.FilterGroup(0);
        end;
        if Line.FindSet() then
            repeat
                NewLine.Init();
                NewLine.Id := Line.Id + 100;
                NewLine.RowId := 2;
                NewLine.Kind := Line.Kind;
                NewLine.Insert();
                OnAfterInsertLine(NewLine, NewHeader, Line, Header);
            until Line.Next() = 0;
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterInsertLine(var NewLine: Record "BVH Line"; NewHeader: Record "BVH Row"; OldLine: Record "BVH Line"; OldHeader: Record "BVH Row")
    begin
    end;
}

codeunit 89848 "BVH Copy Subscriber"
{
    var
        Reader: Codeunit "BVH Reader";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVH Copier", 'OnAfterInsertLine', '', false, false)]
    local procedure HandleAfterInsertLine(var NewLine: Record "BVH Line"; NewHeader: Record "BVH Row"; OldLine: Record "BVH Line"; OldHeader: Record "BVH Row")
    begin
        Reader.RecordLine('new line', NewLine);
        Reader.RecordLine('old line', OldLine);
        Reader.Record('new header', NewHeader);
        Reader.Record('old header', OldHeader);
    end;
}

codeunit 89849 "BVH RecRef Subscriber"
{
    var
        Reader: Codeunit "BVH Reader";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BVH Copier", 'OnAfterInsertLine', '', false, false)]
    local procedure HandleAfterInsertLine(var NewLine: Record "BVH Line"; NewHeader: Record "BVH Row"; OldLine: Record "BVH Line"; OldHeader: Record "BVH Row")
    var
        LineRef: RecordRef;
        HeaderRef: RecordRef;
    begin
        LineRef.GetTable(OldLine);
        Reader.RecRefFacts('line ref', LineRef);
        HeaderRef.GetTable(OldHeader);
        Reader.RecRefFacts('header ref', HeaderRef);
    end;

    [EventSubscriber(ObjectType::Report, Report::"BVH Rows Report", 'OnRowAfterGet', '', false, false)]
    local procedure HandleRowAfterGet(var Sender: Report "BVH Rows Report"; R: Record "BVH Row")
    begin
        Reader.Record('subscriber', R);
        Sender.HandOn(R);
        Reader.Record('subscriber after', R);
    end;
}

codeunit 89850 "BVH Batch"
{
    var
        GRow: Record "BVH Row";
        Reader: Codeunit "BVH Reader";
        Log: Codeunit "BVH Log";

    // Base App codeunit 23 shape. Iso: 0 none, 1 UpdLock, 2 ReadCommitted. AutoCalc: 0 SetAutoCalcFields(), 1 SetAutoCalcFields(Total).
    procedure Post(var Src: Record "BVH Row"; Iso: Integer; AutoCalc: Integer)
    var
        Other: Record "BVH Row";
    begin
        GRow.Copy(Src);
        if AutoCalc = 0 then
            GRow.SetAutoCalcFields()
        else
            GRow.SetAutoCalcFields(Total);
        case Iso of
            1:
                GRow.ReadIsolation(IsolationLevel::UpdLock);
            2:
                GRow.ReadIsolation(IsolationLevel::ReadCommitted);
        end;
        GRow.SetRange(Status, GRow.Status::Open);
        GRow.SetRange(Flag, true);
        Other.SetRange(Status, Other.Status::Open);
        Other.SetRange(Flag, true);
        if Other.FindSet() then
            repeat
                GRow := Other;
                SumLine(GRow);
            until Other.Next() = 0;
        Reader.Record('global after', GRow);
    end;

    local procedure SumLine(R: Record "BVH Row")
    var
        Helper: Codeunit "BVH Check Helper";
    begin
        Log.Put('total before find', Format(R.Total));
        Log.Put('find', Format(R.Find('=')));
        Log.Put('total after find', Format(R.Total));
        Reader.Record('copy', R);
        Helper.CheckVar(R);
    end;
}

codeunit 89851 "BVH Check Helper"
{
    procedure CheckVar(var R: Record "BVH Row")
    begin
        R.RaiseCheck();
    end;
}

codeunit 89852 "BVH Check Subscriber"
{
    var
        Reader: Codeunit "BVH Reader";

    [EventSubscriber(ObjectType::Table, Database::"BVH Row", 'OnCheckSender', '', false, false)]
    local procedure HandleCheckSender(var Sender: Record "BVH Row")
    var
        RecRef: RecordRef;
        V: Variant;
    begin
        Reader.Record('sender', Sender);
        V := Sender;
        RecRef.GetTable(V);
        Reader.RecRefFacts('sender ref', RecRef);
    end;
}

codeunit 89853 "BVH Hand On Tests"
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

    local procedure ObserveCaller(var Observer: Codeunit "Probe Observer"; var Row: Record "BVH Row")
    begin
        Observer.Observe('caller after', Reader.Describe(Row));
        Observer.Observe('caller after view', Row.GetView());
    end;

    // Group A: validate Code with Mode 1 (Proc(Rec)) or 2 (Rec.Proc(Rec)) on row 1 after the view is set; observe copy, trigger rec, caller.
    local procedure ValidateRow1(var Observer: Codeunit "Probe Observer"; var Row: Record "BVH Row"; Mode: Integer)
    begin
        Row.Mode := Mode;
        Row.Validate(Code, 'X');
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'trigger rec');
        ObserveCaller(Observer, Row);
    end;

    [Test]
    procedure A_Validate_Proc_Group0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Open);
        Row.FindFirst();
        ValidateRow1(Observer, Row, 1);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_RecProc_Group0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Open);
        Row.FindFirst();
        ValidateRow1(Observer, Row, 2);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Insert_Proc_Group0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Open);
        Row.FindFirst();
        Row.Id := 9;
        Row.Name := 'NEW';
        Row.Mode := 1;
        Row.Insert(true);
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'trigger rec');
        ObserveCaller(Observer, Row);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Insert_RecProc_Group0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Open);
        Row.FindFirst();
        Row.Id := 9;
        Row.Name := 'NEW';
        Row.Mode := 2;
        Row.Insert(true);
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'trigger rec');
        ObserveCaller(Observer, Row);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Modify_Proc_Group0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Open);
        Row.FindFirst();
        Row.Mode := 1;
        Row.Modify(true);
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'trigger rec');
        ObserveCaller(Observer, Row);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Modify_RecProc_Group0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Open);
        Row.FindFirst();
        Row.Mode := 2;
        Row.Modify(true);
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'trigger rec');
        ObserveCaller(Observer, Row);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_OwnProcedure_Proc_Group0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Open);
        Row.FindFirst();
        Row.Mode := 1;
        Row.CallOwn();
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'trigger rec');
        ObserveCaller(Observer, Row);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_OwnProcedure_RecProc_Group0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.SetRange(Status, Row.Status::Open);
        Row.FindFirst();
        Row.Mode := 2;
        Row.CallOwn();
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'trigger rec');
        ObserveCaller(Observer, Row);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_NoView()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.Get(1);
        ValidateRow1(Observer, Row, 1);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_SecondaryKeyDescending()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.SetCurrentKey(Name);
        Row.Ascending(false);
        Row.SetRange(Status, Row.Status::Open);
        Row.Get(1);
        ValidateRow1(Observer, Row, 1);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Name asc=No iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Name asc=No iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_SetAscendingField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.SetCurrentKey(Name);
        Row.SetAscending(Name, false);
        Row.Get(1);
        ValidateRow1(Observer, Row, 1);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Name asc=No iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) ORDER(Descending)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Name asc=No iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) ORDER(Descending)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_Group1Filter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
        Fresh: Record "BVH Row";
    begin
        Seed();
        Row.FilterGroup(1);
        Row.SetFilter(Amount, '>15');
        Row.FilterGroup(0);
        Row.Get(1);
        ValidateRow1(Observer, Row, 1);
        // Control: a record variable that never had a filter, read while the group-1 filter is set. If it shows the same
        // group-1 filter, the copy's group 1 is the session-wide filter of ByValueRecordView.al, not something the copy keeps.
        Fresh.Get(1);
        Observer.Observe('fresh', Reader.Describe(Fresh));
        Observer.Observe('fresh view', Fresh.GetView());
        // Clear the session-wide filter, so no later test sees it.
        Row.FilterGroup(1);
        Row.SetRange(Amount);
        Row.FilterGroup(0);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={1:Amount: >15;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={1:Amount: >15;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={1:Amount: >15;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('fresh', 'ld=Yes temp=No same=Yes gs={1:Amount: >15;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('fresh view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_Group2Filter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.FilterGroup(2);
        Row.SetFilter(Amount, '>15');
        Row.FilterGroup(0);
        Row.Get(1);
        ValidateRow1(Observer, Row, 1);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={2:Amount: >15;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={2:Amount: >15;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_Group3Filter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.FilterGroup(3);
        Row.SetFilter(Amount, '>15');
        Row.FilterGroup(0);
        Row.Get(1);
        ValidateRow1(Observer, Row, 1);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={3:Amount: >15;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={3:Amount: >15;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_Group4Filter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.FilterGroup(4);
        Row.SetFilter(Amount, '>15');
        Row.FilterGroup(0);
        Row.Get(1);
        ValidateRow1(Observer, Row, 1);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={4:Amount: >15;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={4:Amount: >15;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_GroupMinus1Filter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.FilterGroup(-1);
        Row.SetFilter(Amount, '>15');
        Row.FilterGroup(0);
        Row.Get(1);
        ValidateRow1(Observer, Row, 1);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={-1:Amount: >15;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={-1:Amount: >15;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_Groups567Filters()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.FilterGroup(5);
        Row.SetFilter(Amount, '>5');
        Row.FilterGroup(6);
        Row.SetRange(Flag, true);
        Row.FilterGroup(7);
        Row.SetRange(Status, Row.Status::Open);
        Row.FilterGroup(0);
        Row.Get(1);
        ValidateRow1(Observer, Row, 1);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={5:Amount: >5;6:Flag: Yes;7:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={5:Amount: >5;6:Flag: Yes;7:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    local procedure CallerInGroup(var Observer: Codeunit "Probe Observer"; Group: Integer)
    var
        Row: Record "BVH Row";
    begin
        Seed();
        Row.FilterGroup(Group);
        Row.SetFilter(Amount, '>15');
        Row.Get(1);
        ValidateRow1(Observer, Row, 1);
    end;

    [Test]
    procedure A_Validate_Proc_CallerInGroup1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CallerInGroup(Observer, 1);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={1:Amount: >15;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={1:Amount: >15;} grp=1 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Amount=FILTER(>15))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={1:Amount: >15;} grp=1 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Amount=FILTER(>15))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_CallerInGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CallerInGroup(Observer, 2);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={2:Amount: >15;} grp=2 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Amount=FILTER(>15))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={2:Amount: >15;} grp=2 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Amount=FILTER(>15))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_CallerInGroup3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CallerInGroup(Observer, 3);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={3:Amount: >15;} grp=3 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Amount=FILTER(>15))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={3:Amount: >15;} grp=3 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Amount=FILTER(>15))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_CallerInGroup4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CallerInGroup(Observer, 4);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={4:Amount: >15;} grp=4 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Amount=FILTER(>15))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={4:Amount: >15;} grp=4 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Amount=FILTER(>15))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_CallerInGroupMinus1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        CallerInGroup(Observer, -1);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={-1:Amount: >15;} grp=-1 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Amount=FILTER(>15))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={-1:Amount: >15;} grp=-1 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Amount=FILTER(>15))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_SetLoadFieldsRead()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.SetLoadFields(Id, Mode);
        Row.Get(1);
        ValidateRow1(Observer, Row, 1);
        Observer.Expect('copy', 'ld=No temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=No temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_MarkedOnly()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.Get(3);
        Row.Mark(true);
        Row.Get(1);
        Row.Mark(true);
        Row.MarkedOnly(true);
        ValidateRow1(Observer, Row, 1);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={-1:Marked: Yes;0:Marked: Yes;1:Marked: Yes;2:Marked: Yes;3:Marked: Yes;4:Marked: Yes;5:Marked: Yes;6:Marked: Yes;7:Marked: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=Yes m=2 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={-1:Marked: Yes;0:Marked: Yes;1:Marked: Yes;2:Marked: Yes;3:Marked: Yes;4:Marked: Yes;5:Marked: Yes;6:Marked: Yes;7:Marked: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=Yes m=2 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    // Key ByName descending, Status = Open and Day Filter = 1 in group 0, Amount > 15 in group 2, current row 1, row 1 marked.
    local procedure SetRichView(var Row: Record "BVH Row")
    begin
        Row.SetCurrentKey(Name);
        Row.Ascending(false);
        Row.SetRange(Status, Row.Status::Open);
        Row.SetFilter("Day Filter", '1');
        Row.FilterGroup(2);
        Row.SetFilter(Amount, '>15');
        Row.FilterGroup(0);
        Row.Get(1);
        Row.Mark(true);
    end;

    [Test]
    procedure A_Validate_Proc_RichView()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        SetRichView(Row);
        ValidateRow1(Observer, Row, 1);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open, Day Filter: 1;2:Amount: >15;} grp=0 n=2 key=Name asc=No iso=Default mo=No m=1 ff={1} cf={Day Filter: 1} id=1 name=C-NAME total=8');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open),Day Filter=FILTER(1))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open, Day Filter: 1;2:Amount: >15;} grp=0 n=2 key=Name asc=No iso=Default mo=No m=1 ff={1} cf={Day Filter: 1} id=1 name=C-NAME total=8');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open),Day Filter=FILTER(1))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_RecProc_RichView()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        SetRichView(Row);
        ValidateRow1(Observer, Row, 2);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open, Day Filter: 1;2:Amount: >15;} grp=0 n=2 key=Name asc=No iso=Default mo=No m=1 ff={1} cf={Day Filter: 1} id=1 name=C-NAME total=8');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open),Day Filter=FILTER(1))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open, Day Filter: 1;2:Amount: >15;} grp=0 n=2 key=Name asc=No iso=Default mo=No m=1 ff={1} cf={Day Filter: 1} id=1 name=C-NAME total=8');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open),Day Filter=FILTER(1))');
        Observer.Verify();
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

    [Test]
    procedure E_OwnProcedure_Proc_Group0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Apply(Observer, 4, 1);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('local after', 'ld=Yes temp=No same=Yes gs={0:Status: Open, Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('local after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open),Flag=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure E_OwnProcedure_Proc_SetLoadFieldsRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Apply(Observer, 5, 1);
        Observer.Expect('copy', 'ld=No temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('local after', 'ld=No temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('local after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure E_OwnValidate_Proc_Group0Init()
    var
        Observer: Codeunit "Probe Observer";
        Buffer: Record "BVH Buffer";
    begin
        Seed();
        Buffer.Id := 1;
        Buffer.Mode := 1;
        Buffer.Validate(Code, 'X');
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'local after');
        Observer.Expect('copy', 'ld=No temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('local after', 'ld=No temp=No same=Yes gs={0:Status: Open, Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('local after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open),Flag=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure E_OwnInsert_RecProc_Group0Init()
    var
        Observer: Codeunit "Probe Observer";
        Buffer: Record "BVH Buffer";
    begin
        Seed();
        Buffer.Id := 1;
        Buffer.Mode := 2;
        Buffer.Insert(true);
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'local after');
        Observer.Expect('copy', 'ld=No temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('local after', 'ld=No temp=No same=Yes gs={0:Status: Open, Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('local after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open),Flag=FILTER(true))');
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

    // ---- Group A with the Validate outside the test codeunit (al-runner: by-value-validate-from-codeunit) ----
    // The OnValidate of Code hands Rec on as in ValidateRow1, but the Validate statement is in a codeunit that is not a test codeunit
    // (BVH Validate Helper): Base App's shape (Item Attribute and Item Attribute Value: SetRange on the name, a FindFirst that finds
    // nothing, Init, Validate), a group-0 read, a filter without a read, a read then Init, a secondary key, an assignment after the
    // read, a group-2 filter; a second helper level, a TryFunction, a subscriber to the OnAfterInsertEvent of BVH Line, and Base App's
    // shape in the test method itself. The helper records the caller's record after the Validate as 'caller after'.

    local procedure ObserveValidate(var Observer: Codeunit "Probe Observer")
    begin
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'trigger rec');
        ObserveSlot(Observer, 'caller after');
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_FailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.FailedFindInit(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_RecProc_HelperCodeunit_FailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.FailedFindInit(2);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_Group0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.Group0FindFirst(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_FilterNoRead()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.FilterNoRead(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open, Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open),Flag=FILTER(true))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open, Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open),Flag=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_ReadThenInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.ReadThenInit(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name= total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name= total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name= total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_SecondaryKeyRead()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.SecondaryKeyRead(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_AssignAfterRead()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.AssignAfterRead(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=CHANGED total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=CHANGED total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=CHANGED total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_Group2Filter()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.Group2Filter(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={2:Flag: Yes;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={2:Flag: Yes;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_SecondHelperLevel_FailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Outer: Codeunit "BVH Validate Outer";
    begin
        Seed();
        Outer.FailedFindInit(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TryFunction_FailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Observer.Observe('try', Format(Helper.TryFailedFindInit(1)));
        ObserveValidate(Observer);
        Observer.Expect('try', 'Yes');
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TableEventSubscriber_FailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Line: Record "BVH Line";
    begin
        Seed();
        Line.Id := 10;
        Line.RowId := 1;
        Line.Kind := 9;
        Line.Insert(true);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TestMethod_FailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Row";
    begin
        Seed();
        Row.SetRange(Name, 'NEW-NAME');
        if Row.FindFirst() then
            Error('NEW-NAME exists');
        Row.Init();
        Row.Id := 9;
        Row.Name := 'NEW-NAME';
        Row.Mode := 1;
        Row.Validate(Code, 'X');
        Reader.Record('caller after', Row);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    // ---- Group A, more cells for the Validate outside the test codeunit (al-runner issue 10500) ----
    // Fixtures of these cells: own objects 67863..67872 (BVH Validate Helper, BVH Validate Outer, BVH Validate Subscriber, BVH Own Row,
    // BVH Own Reader, BVH Own Helper, BVH Own List, BVH Own Flag List, BVH Own Card, BVH Modal Page).
    // Probe (follow-up of the cells above): the Validate statement is in a codeunit that is not a test codeunit (BVH Validate Helper) and
    // the OnValidate of Code hands Rec on as in ValidateRow1. Each cell reads what the cells above read: the copy the OnValidate hands
    // on, Rec in the trigger, the caller afterwards (record 'caller after' is read in the helper, the page or the test).
    //   - A_Validate_Proc_HelperCodeunit_*: the Validate in the helper, over a row just written by Insert or Modify (*_InsertedRow*,
    //     *_ModifiedRow*), a temporary record (*_Temp*), a filter in group -1 or 4 and the caller standing in group 2 when it validates
    //     (*_GroupMinus1Filter, *_Group4Filter, *_StandingInGroup2*), a secondary or the primary key descending (*_SecondaryKeyDescending,
    //     *_PrimaryKeyDescending), a global Record variable of the helper (*_Global*; _GlobalKeptView sets the view in one call and
    //     validates in the next), Rec filled by Copy or by := from a filtered record (*_CopyFrom*, *_AssignFrom*).
    //   - A_Validate_Proc_OwnTable_*: a table whose OnValidate hands Rec or xRec on by value (*_Xrec*) to a procedure of its own table.
    //   - A_Validate_Proc_ModifySubscriber_*: the Validate started from a subscriber to OnAfterModifyEvent (Modify(true));
    //     A_Validate_Proc_ModalPageHandler_*: from a ModalPageHandler.
    //   - A_Validate_Proc_PageAction_*: the Validate statement in an action of a list page (filtered by the Page.Run record, or by a
    //     group-2 filter of its OnOpenPage) and a card page, on the page's own Rec; A_Validate_Proc_TableTrigger_*: on the table's own
    //     Rec in OnInsert, OnModify, the OnValidate of another field and a table procedure.
    // What BC does: in every cell the copy handed on is the fresh view of the table (no filter in any group, primary key ascending, filter
    // group 0, the rows of the whole table in Count, view VERSION(1) SORTING(Id)). Rec in the trigger and the caller afterwards keep the
    // caller's view in full: group-0 filters, filters in groups -1, 2 and 4, key, order and the group the caller stands in (the view text
    // holds the filters of the group the record stands in). Exceptions: after Rec := Source the record holds the field values only, no
    // filter and no key (the Copy variants keep the view); the copy of a temporary Rec is not temporary: it reads the table, not the
    // temporary rows (temp=No, id and Count of the table); xRec in the trigger holds the same view as Rec.

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_InsertedRow()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.InsertedRow(1, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=5 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=20 name=INS-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={} grp=0 n=5 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=20 name=INS-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={} grp=0 n=5 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=20 name=INS-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_InsertedRowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.InsertedRow(1, true);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=5 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=20 name=INS-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=20 name=INS-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=20 name=INS-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_ModifiedRow()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.ModifiedRow(1, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_ModifiedRowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.ModifiedRow(1, true);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_TempGroup0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.TempGroup0FindFirst(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_TempFailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.TempFailedFindInit(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_GroupMinus1Filter()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.GroupMinus1Filter(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={-1:Flag: Yes;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={-1:Flag: Yes;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_Group4Filter()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.Group4Filter(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={4:Flag: Yes;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={4:Flag: Yes;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_StandingInGroup2()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.StandingInGroup2(1, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={2:Flag: Yes;} grp=2 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={2:Flag: Yes;} grp=2 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_StandingInGroup2Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.StandingInGroup2(1, true);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;2:Flag: Yes;} grp=2 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;2:Flag: Yes;} grp=2 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_SecondaryKeyDescending()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.KeyDescending(1, true);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=4 name=D-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Name asc=No iso=Default mo=No m=0 ff={} cf={} id=4 name=D-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Name asc=No iso=Default mo=No m=0 ff={} cf={} id=4 name=D-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_PrimaryKeyDescending()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.KeyDescending(1, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=4 name=D-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=No iso=Default mo=No m=0 ff={} cf={} id=4 name=D-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=No iso=Default mo=No m=0 ff={} cf={} id=4 name=D-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_GlobalGroup0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.GlobalGroup0FindFirst(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_GlobalFailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.GlobalFailedFindInit(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_CopyFromFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.FromSource(1, true, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_CopyFromRichView()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.FromSource(1, true, true);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;2:Flag: Yes;} grp=0 n=2 key=Name asc=No iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;2:Flag: Yes;} grp=0 n=2 key=Name asc=No iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_AssignFromFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.FromSource(1, false, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_AssignFromRichView()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.FromSource(1, false, true);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_GlobalKeptView()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.GlobalSetView();
        Helper.GlobalValidate(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_ModifySubscriber_FailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Line: Record "BVH Line";
    begin
        Seed();
        Line.Get(1);
        Line.Kind := 8;
        Line.Modify(true);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_ModifySubscriber_Group0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Line: Record "BVH Line";
    begin
        Seed();
        Line.Get(1);
        Line.Kind := 7;
        Line.Modify(true);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ValidateFromModalHandler')]
    procedure A_Validate_Proc_ModalPageHandler_FailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Page.RunModal(Page::"BVH Modal Page");
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ValidateFromModalHandler(var ModalPage: TestPage "BVH Modal Page")
    var
        Helper: Codeunit "BVH Validate Helper";
    begin
        Helper.FailedFindInit(1);
        ModalPage.OK().Invoke();
    end;

    local procedure SeedOwn()
    var
        Row: Record "BVH Own Row";
    begin
        Row.DeleteAll();
        AddOwnRow(1, 'C-NAME', 0, true);
        AddOwnRow(2, 'B-NAME', 1, true);
        AddOwnRow(3, 'A-NAME', 0, false);
        Log.Reset();
    end;

    local procedure AddOwnRow(Id: Integer; Name: Text[20]; Status: Option; Flag: Boolean)
    var
        Row: Record "BVH Own Row";
    begin
        Row.Init();
        Row.Id := Id;
        Row.Name := Name;
        Row.Status := Status;
        Row.Flag := Flag;
        Row.Insert();
    end;

    // Records of table BVH Own Row, whose Code.OnValidate hands Rec (Mode 1) or xRec (Mode 3) on by value.
    local procedure ObserveOwn(var Observer: Codeunit "Probe Observer"; WithXrec: Boolean)
    begin
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'trigger rec');
        if WithXrec then
            ObserveSlot(Observer, 'trigger xrec');
        ObserveSlot(Observer, 'caller after');
    end;

    [Test]
    procedure A_Validate_Proc_OwnTable_FailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Own Helper";
    begin
        SeedOwn();
        Helper.FailedFindInit(1);
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_OwnTable_Group0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Own Helper";
    begin
        SeedOwn();
        Helper.Group0FindFirst(1);
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_OwnTable_XrecFailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Own Helper";
    begin
        SeedOwn();
        Helper.FailedFindInit(3);
        ObserveOwn(Observer, true);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('trigger xrec', 'ld=Yes temp=No gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('trigger xrec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_OwnTable_XrecGroup0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Own Helper";
    begin
        SeedOwn();
        Helper.Group0FindFirst(3);
        ObserveOwn(Observer, true);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('trigger xrec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger xrec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_OwnTable_XrecRichView()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Own Helper";
    begin
        SeedOwn();
        Helper.RichView(3);
        ObserveOwn(Observer, true);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;2:Flag: Yes;} grp=0 n=1 key=Name asc=No iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Expect('trigger xrec', 'ld=Yes temp=No gs={0:Status: Open;2:Flag: Yes;} grp=0 n=1 key=Name asc=No iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger xrec view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;2:Flag: Yes;} grp=0 n=1 key=Name asc=No iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_PageAction_ListRunFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Own Row";
        ListPage: TestPage "BVH Own List";
    begin
        SeedOwn();
        Row.SetRange(Status, Row.Status::Open);
        ListPage.Trap();
        Page.Run(Page::"BVH Own List", Row);
        ListPage.GoToKey(1);
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_PageAction_ListFilteredInOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Own Flag List";
    begin
        SeedOwn();
        ListPage.OpenView();
        ListPage.GoToKey(1);
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={2:Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={2:Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_PageAction_CardRunFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Own Row";
        CardPage: TestPage "BVH Own Card";
    begin
        SeedOwn();
        Row.SetRange(Status, Row.Status::Open);
        CardPage.Trap();
        Page.Run(Page::"BVH Own Card", Row);
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TableTrigger_OnInsert()
    var
        Observer: Codeunit "Probe Observer";
        Reader2: Codeunit "BVH Own Reader";
        Row: Record "BVH Own Row";
    begin
        SeedOwn();
        Row.SetRange(Status, Row.Status::Open);
        Row.Init();
        Row.Id := 30;
        Row.Name := 'INS-NAME';
        Row.Mode := 1;
        Row.Starter := 1;
        Row.Insert(true);
        Reader2.Record('caller after', Row);
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=30 name=INS-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=30 name=INS-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=30 name=INS-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TableTrigger_OnModify()
    var
        Observer: Codeunit "Probe Observer";
        Reader2: Codeunit "BVH Own Reader";
        Row: Record "BVH Own Row";
    begin
        SeedOwn();
        Row.SetRange(Status, Row.Status::Open);
        Row.FindFirst();
        Row.Mode := 1;
        Row.Starter := 2;
        Row.Name := 'MOD-NAME';
        Row.Modify(true);
        Reader2.Record('caller after', Row);
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=MOD-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=MOD-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=MOD-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TableTrigger_OnValidateOfOtherField()
    var
        Observer: Codeunit "Probe Observer";
        Reader2: Codeunit "BVH Own Reader";
        Row: Record "BVH Own Row";
    begin
        SeedOwn();
        Row.SetRange(Status, Row.Status::Open);
        Row.FindFirst();
        Row.Mode := 1;
        Row.Starter := 3;
        Row.Validate(Other, 'OTHER');
        Reader2.Record('caller after', Row);
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TableTrigger_TableProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Reader2: Codeunit "BVH Own Reader";
        Row: Record "BVH Own Row";
    begin
        SeedOwn();
        Row.SetRange(Status, Row.Status::Open);
        Row.FindFirst();
        Row.Mode := 1;
        Row.RunValidate();
        Reader2.Record('caller after', Row);
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    // ---- Group A, more cells for the Validate in the helper codeunit (al-runner issue 10500) ----
    // Same helper, same reads. New shapes of the caller before the Validate: SetFilter instead of SetRange (*_SetFilter*), the row read by Get
    // (*_GetRow*), Reset or Clear of the record before the Validate (*_ResetBefore*, *_ClearBefore*), a Validate of another field before
    // the one that hands Rec on (*_SecondValidate*), rows read by FindSet and Next with the Validate inside the loop (*_FindSet*), and a
    // TestField in the OnValidate before the hand-on call (A_Validate_Proc_OwnTable_TestField*, table BVH Own Row, Mode 4).
    // What BC does: the copy handed on is the fresh view of the table in every one of these cells (gs={} grp=0 key=Id asc=Yes, Count of the
    // whole table, view VERSION(1) SORTING(Id)), also in each pass of a FindSet loop and with SetFilter. Rec in the trigger and the caller
    // afterwards hold the caller's view: after SetFilter the filter text of the expression ('Id: 3|4'), after Get the filter of the
    // caller if it had one, and none if it had none. Reset and Clear(R) before the Validate remove the caller's own view too (no filter,
    // key Id; after Clear also Id 0 and an empty Name), so Rec and the copy agree there. A Validate of another field before the hand-on
    // Validate changes nothing in the view. A FindSet(true) loop gives Rec the isolation UpdLock in the trigger and for the caller; the
    // copy has Default. TestField before the hand-on call changes nothing either.

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_SetFilterGroup0()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.SetFilterGroup0(1, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_SetFilterKeyExpression()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.SetFilterGroup0(1, true);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Id: 3|4;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(3|4))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Id: 3|4;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(3|4))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_GetRow()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.GetRow(1, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_GetRowGroup0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.GetRow(1, true);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_ResetBefore()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.ResetBefore(1, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_ClearBefore()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.ResetBefore(1, true);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_SecondValidateNameFailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.SecondValidate(1, 1, 1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_SecondValidateCodeFailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.SecondValidate(1, 2, 1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name= total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name= total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name= total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_SecondValidateNameGroup0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.SecondValidate(1, 1, 2);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=NEW-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=NEW-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=NEW-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_FindSetLoop()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.FindSetLoop(1, false, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=4 name=D-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0 | ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=4 name=D-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0 | ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=4 name=D-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_FindSetForUpdateLoop()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.FindSetLoop(1, true, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=4 name=D-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=UpdLock mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=UpdLock mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0 | ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=UpdLock mo=No m=0 ff={} cf={} id=4 name=D-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=UpdLock mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=UpdLock mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0 | ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=UpdLock mo=No m=0 ff={} cf={} id=4 name=D-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_FindSetSecondaryKeyLoop()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.FindSetLoop(1, false, true);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=4 name=D-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0 | ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=4 name=D-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=3 name=A-NAME total=0 | ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15 | ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=4 name=D-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_OwnTable_TestFieldFailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Own Helper";
    begin
        SeedOwn();
        Helper.FailedFindInit(4);
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_OwnTable_TestFieldGroup0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Own Helper";
    begin
        SeedOwn();
        Helper.Group0FindFirst(4);
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    // ---- Group A, three more cells for the Validate in the helper codeunit (al-runner issue 10500) ----
    // TestField of a field on the caller's record right before the Validate (*_TestFieldBefore*, BVH Row, Mode 1), Reset and then Init of the
    // record before the Validate (*_ResetInitBefore*, BVH Row, Mode 1), and two Validates in a row whose OnValidate both hand Rec on by value
    // (*_TwoValidates*, table BVH Own Row: the field First hands Rec on as slot 'first copy', then Code as slot 'copy'). The copy of each
    // hand-on is read in its own slot.

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_TestFieldBeforeFailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.TestFieldBefore(1, 1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_TestFieldBeforeGroup0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.TestFieldBefore(1, 2);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=1 name=C-NAME total=15');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_HelperCodeunit_ResetInitBefore()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Validate Helper";
    begin
        Seed();
        Helper.ResetInitBefore(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    local procedure ObserveOwnTwo(var Observer: Codeunit "Probe Observer")
    begin
        ObserveSlot(Observer, 'first copy');
        ObserveSlot(Observer, 'first trigger rec');
        ObserveSlot(Observer, 'caller after first');
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'trigger rec');
        ObserveSlot(Observer, 'caller after');
    end;

    [Test]
    procedure A_Validate_Proc_OwnTable_TwoValidatesFailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Own Helper";
    begin
        SeedOwn();
        Helper.TwoValidates(1, 1);
        ObserveOwnTwo(Observer);
        Observer.Expect('first copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('first copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('first trigger rec', 'ld=Yes temp=No gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('first trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after first', 'ld=Yes temp=No gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('caller after first view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_OwnTable_TwoValidatesGroup0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Own Helper";
    begin
        SeedOwn();
        Helper.TwoValidates(1, 2);
        ObserveOwnTwo(Observer);
        Observer.Expect('first copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('first copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('first trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('first trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after first', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after first view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=No gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=1 name=C-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;
    // ---- Group A, the Validate on a TEMPORARY record in the helper codeunit (al-runner issue 10500) ----
    // Same OnValidate (BVH Row, BVH Own Row), same reads as the cells above, but the caller's Rec is a temporary record (five rows, ids 11 to
    // 15, names *-TEMP; the stored table has four rows, ids 1 to 4, names *-NAME), so the count, the ids and the names of the copy say which
    // table the copy reads. BVH Temp Helper holds the shapes; A_Validate_Proc_TempRec_* use table BVH Row, A_Validate_Proc_TempOwnTable_*
    // table BVH Own Row (xRec; the own triggers and a table procedure on a temporary Rec) and A_Validate_Proc_TempPageAction_* the pages
    // with SourceTableTemporary = true (the rows are inserted in OnOpenPage).
    // What BC does (29.0): in every cell the copy that the OnValidate hands on is NOT temporary and reads the stored table, not the temporary
    // rows: temp=No, no filter in any group, filter group 0, key Id ascending, view VERSION(1) SORTING(Id), Count of the stored table (4 rows of
    // BVH Row, 3 of BVH Own Row; the temporary Rec holds 5 and 4 and shows those in its own Count). Its field values are those of Rec's current
    // row (the id and the name of the temporary row), the FlowField Total is 0. This holds for every shape: a filter in group -1, 2 or 4, the
    // caller standing in group 2, a secondary or the primary key, either descending, Get, SetFilter, a row just inserted or modified, Copy and :=,
    // Reset, Clear and Init, FindSet loops, a global temporary Record of the helper (also when the view is set in one call and the Validate is
    // another), a Validate of another field before, a temporary BVH Own Row (xRec handed on, the own OnInsert, OnModify, OnValidate and a table
    // procedure) and the action of a page with SourceTableTemporary = true. Rec in the trigger and the caller afterwards stay temporary and hold
    // the caller's view as in the stored-record cells (the filters of each group, the key, the order, the group the caller stands in).
    // Where a temporary Rec differs from a stored one: Clear(R) removes the view but not the temporary rows (Count 5); R.Copy(Source) of a
    // temporary Source gives R the view and the current row of Source but its own, empty table (Count 0), R.Copy(Source, true) shares the rows;
    // R := Source gives the row only, no view and an empty table; FindSet(true) leaves the isolation of Rec at Default (a stored Rec has
    // UpdLock in the trigger); xRec in the trigger of a temporary Rec is temporary with no filter, key Id ascending and all temporary rows
    // (Count 4), where the xRec of a stored Rec holds the view of Rec.

    [Test]
    procedure A_Validate_Proc_TempRec_Group2Filter()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={2:Flag: Yes;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={2:Flag: Yes;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_GroupMinus1Filter()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 2);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={-1:Flag: Yes;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={-1:Flag: Yes;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_Group4Filter()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 3);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={4:Flag: Yes;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={4:Flag: Yes;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_StandingInGroup2()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 4);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={2:Flag: Yes;} grp=2 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={2:Flag: Yes;} grp=2 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_StandingInGroup2Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 5);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;2:Flag: Yes;} grp=2 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;2:Flag: Yes;} grp=2 n=3 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Flag=FILTER(true))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_SecondaryKeyRead()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 6);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_SecondaryKeyDescending()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 7);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=15 name=E-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Name asc=No iso=Default mo=No m=0 ff={} cf={} id=15 name=E-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Name asc=No iso=Default mo=No m=0 ff={} cf={} id=15 name=E-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_PrimaryKeyDescending()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 8);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=15 name=E-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=No iso=Default mo=No m=0 ff={} cf={} id=15 name=E-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=No iso=Default mo=No m=0 ff={} cf={} id=15 name=E-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_GetRow()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 9);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={} grp=0 n=5 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={} grp=0 n=5 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_GetRowGroup0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 10);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_SetFilterGroup0()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 11);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_SetFilterKeyExpression()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 12);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Id: 13|14;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(13|14))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Id: 13|14;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(13|14))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_InsertedRow()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 13);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=20 name=INS-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={} grp=0 n=6 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=20 name=INS-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={} grp=0 n=6 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=20 name=INS-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_InsertedRowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 14);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=20 name=INS-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=5 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=20 name=INS-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=5 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=20 name=INS-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_ModifiedRow()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 15);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={} grp=0 n=5 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={} grp=0 n=5 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_ModifiedRowFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 16);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_CopyFromFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.FromSource(1, true, false, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_CopyFromRichView()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.FromSource(1, true, true, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=14 name=D-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;2:Flag: Yes;} grp=0 n=0 key=Name asc=No iso=Default mo=No m=0 ff={} cf={} id=14 name=D-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;2:Flag: Yes;} grp=0 n=0 key=Name asc=No iso=Default mo=No m=0 ff={} cf={} id=14 name=D-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_CopyShareTableFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.FromSource(1, true, false, true);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_AssignFromFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.FromSource(1, false, false, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_AssignFromRichView()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.FromSource(1, false, true, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=14 name=D-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=14 name=D-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=14 name=D-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_ResetBefore()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.ResetBefore(1, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={} grp=0 n=5 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={} grp=0 n=5 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_ClearBefore()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.ResetBefore(1, true);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={} grp=0 n=5 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={} grp=0 n=5 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=0 name= total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_ReadThenInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.View(1, 17);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name= total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name= total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name= total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_ResetInitBefore()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.ResetInitBefore(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={} grp=0 n=5 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={} grp=0 n=5 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_FindSetLoop()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.FindSetLoop(1, false, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0 | ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0 | ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_FindSetForUpdateLoop()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.FindSetLoop(1, true, false);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0 | ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0 | ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_FindSetSecondaryKeyLoop()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.FindSetLoop(1, false, true);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0 | ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=2 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0 | ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=2 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=2 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0 | ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=2 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open)) | VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_GlobalGroup0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.GlobalGroup0FindFirst(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=C-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_GlobalFailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.GlobalFailedFindInit(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_GlobalKeptView()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.GlobalSetView();
        Helper.GlobalValidate(1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Name asc=Yes iso=Default mo=No m=0 ff={} cf={} id=13 name=A-TEMP total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_SecondValidateNameFailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.SecondValidate(1, 1, 1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_SecondValidateCodeFailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.SecondValidate(1, 2, 1);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name= total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name= total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=9 name= total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempRec_SecondValidateNameGroup0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        Seed();
        Helper.SecondValidate(1, 1, 2);
        ObserveValidate(Observer);
        Observer.Expect('copy', 'ld=Yes temp=No same=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=NEW-NAME total=0');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=NEW-NAME total=0');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes same=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No m=0 ff={} cf={} id=11 name=NEW-NAME total=0');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempOwnTable_FailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        SeedOwn();
        Helper.OwnFailedFindInit(1);
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempOwnTable_Group0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        SeedOwn();
        Helper.OwnGroup0FindFirst(1);
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempOwnTable_XrecFailedFindInit()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        SeedOwn();
        Helper.OwnFailedFindInit(3);
        ObserveOwn(Observer, true);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Expect('trigger xrec', 'ld=Yes temp=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('trigger xrec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=Yes gs={0:Name: NEW-NAME;} grp=0 n=0 key=Id asc=Yes iso=Default mo=No id=9 name=NEW-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Name=FILTER(NEW-NAME))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempOwnTable_XrecGroup0FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        SeedOwn();
        Helper.OwnGroup0FindFirst(3);
        ObserveOwn(Observer, true);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('trigger xrec', 'ld=Yes temp=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('trigger xrec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempOwnTable_XrecRichView()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
    begin
        SeedOwn();
        Helper.OwnRichView(3);
        ObserveOwn(Observer, true);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes gs={0:Status: Open;2:Flag: Yes;} grp=0 n=1 key=Name asc=No iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Expect('trigger xrec', 'ld=Yes temp=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('trigger xrec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=Yes gs={0:Status: Open;2:Flag: Yes;} grp=0 n=1 key=Name asc=No iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempOwnTable_TableTrigger_OnInsert()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
        Reader2: Codeunit "BVH Own Reader";
        Row: Record "BVH Own Row" temporary;
    begin
        SeedOwn();
        Helper.FillOwn(Row);
        Row.SetRange(Status, Row.Status::Open);
        Row.Init();
        Row.Id := 30;
        Row.Name := 'INS-NAME';
        Row.Mode := 1;
        Row.Starter := 1;
        Row.Insert(true);
        Reader2.Record('caller after', Row);
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=30 name=INS-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=30 name=INS-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes gs={0:Status: Open;} grp=0 n=4 key=Id asc=Yes iso=Default mo=No id=30 name=INS-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempOwnTable_TableTrigger_OnModify()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
        Reader2: Codeunit "BVH Own Reader";
        Row: Record "BVH Own Row" temporary;
    begin
        SeedOwn();
        Helper.FillOwn(Row);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindFirst();
        Row.Mode := 1;
        Row.Starter := 2;
        Row.Name := 'MOD-NAME';
        Row.Modify(true);
        Reader2.Record('caller after', Row);
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=MOD-NAME');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=MOD-NAME');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=MOD-NAME');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempOwnTable_TableTrigger_OnValidateOfOtherField()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
        Reader2: Codeunit "BVH Own Reader";
        Row: Record "BVH Own Row" temporary;
    begin
        SeedOwn();
        Helper.FillOwn(Row);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindFirst();
        Row.Mode := 1;
        Row.Starter := 3;
        Row.Validate(Other, 'OTHER');
        Reader2.Record('caller after', Row);
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempOwnTable_TableTrigger_TableProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Temp Helper";
        Reader2: Codeunit "BVH Own Reader";
        Row: Record "BVH Own Row" temporary;
    begin
        SeedOwn();
        Helper.FillOwn(Row);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindFirst();
        Row.Mode := 1;
        Row.RunValidate();
        Reader2.Record('caller after', Row);
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempPageAction_ListGroup0Filter()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Own Temp List";
    begin
        SeedOwn();
        ListPage.OpenView();
        ListPage.GoToKey(11);
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempPageAction_ListNoFilter()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Own Temp Plain List";
    begin
        SeedOwn();
        ListPage.OpenView();
        ListPage.GoToKey(11);
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=Yes gs={} grp=0 n=4 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempPageAction_ListGroup2FilterInOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Own Temp Flag List";
    begin
        SeedOwn();
        ListPage.OpenView();
        ListPage.GoToKey(11);
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes gs={2:Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=Yes temp=Yes gs={2:Flag: Yes;} grp=0 n=2 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_Proc_TempPageAction_CardGroup0Filter()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Own Temp Card";
    begin
        SeedOwn();
        CardPage.Trap();
        Page.Run(Page::"BVH Own Temp Card");
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveOwn(Observer, false);
        Observer.Expect('copy', 'ld=Yes temp=No gs={} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=Yes temp=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=Yes temp=Yes gs={0:Status: Open;} grp=0 n=3 key=Id asc=Yes iso=Default mo=No id=11 name=C-TEMP');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    // ---- Group A, page routes and reads for the Validate in a helper (al-runner issue 10500, review round 4 of the runner pull request) ----
    // Fixtures: own objects BVH Hop Row (table, Code.OnValidate hands Rec on by value to BVH Hop Helper.Take), BVH Hop Reader, BVH Hop Reads,
    // pages BVH Hop Card View and BVH Hop List View (SourceTableView sorting(Name) where(Status = const(Open))), BVH Hop Card, BVH Hop List.
    // Rows 1 (C-NAME, Open), 2 (B-NAME, Posted), 3 (A-NAME, Open), 4 (D-NAME, Posted); lines for the FlowField Total.
    // Slots: 'page rec' is the page's Rec when its action starts, 'copy' the by-value copy in the helper codeunit, 'trigger rec' Rec in the
    // trigger, 'caller after' Rec after the Validate. A_Validate_HopPage_*: the action of the page validates Code on its Rec;
    // A_Validate_HopRead_*: a helper codeunit reads a row (stored record, or temporary record with the rows 11 to 15) and validates.

    [Test]
    procedure A_Validate_HopPage_CardSourceTableView_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Hop Card View";
    begin
        SeedHop();
        CardPage.OpenEdit();
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopPage_CardSourceTableView_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Hop Card View";
    begin
        SeedHop();
        CardPage.OpenView();
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopPage_CardSourceTableView_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Hop Card View";
    begin
        SeedHop();
        CardPage.OpenNew();
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=0 name= status=0 amt=0 total=0 code= pos=Id=CONST(0)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopPage_CardSourceTableView_OpenNewIdTyped()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Hop Card View";
    begin
        SeedHop();
        CardPage.OpenNew();
        CardPage.Id.SetValue(7);
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=3 key=Name asc=true mo=false id=7 name= status=0 amt=0 total=0 code= pos=Id=CONST(7)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=3 key=Name asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=3 key=Name asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopPage_Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Hop Card";
    begin
        SeedHop();
        CardPage.OpenEdit();
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopPage_Card_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Hop Card";
    begin
        SeedHop();
        CardPage.OpenNew();
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code= pos=Id=CONST(0)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=0 name= status=0 amt=0 total=0 code=X pos=Id=CONST(0)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopPage_Card_OpenNewIdTyped()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Hop Card";
    begin
        SeedHop();
        CardPage.OpenNew();
        CardPage.Id.SetValue(7);
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code= pos=Id=CONST(7)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 amt=0 total=0 code=X pos=Id=CONST(7)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopPage_CardSourceTableView_OpenEditGoToKey()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Hop Card View";
    begin
        SeedHop();
        CardPage.OpenEdit();
        CardPage.GoToKey(1);
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopPage_ListSourceTableView_OpenEditGoToKeySecondRow()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Hop List View";
    begin
        SeedHop();
        ListPage.OpenEdit();
        ListPage.GoToKey(1);
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopPage_ListSourceTableView_OpenEditFirstRow()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Hop List View";
    begin
        SeedHop();
        ListPage.OpenEdit();
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopPage_ListSourceTableView_OpenViewGoToKeySecondRow()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Hop List View";
    begin
        SeedHop();
        ListPage.OpenView();
        ListPage.GoToKey(1);
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopPage_List_OpenEditGoToKeySecondRow()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Hop List";
    begin
        SeedHop();
        ListPage.OpenEdit();
        ListPage.GoToKey(2);
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopPage_List_OpenEditFirstRow()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Hop List";
    begin
        SeedHop();
        ListPage.OpenEdit();
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopPage_List_OpenEditNext()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Hop List";
    begin
        SeedHop();
        ListPage.OpenEdit();
        ListPage.Next();
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopPage_List_OpenEditLast()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Hop List";
    begin
        SeedHop();
        ListPage.OpenEdit();
        ListPage.Last();
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code= pos=Id=CONST(4)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopPage_List_OpenEditGoToKeyThirdRow()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Hop List";
    begin
        SeedHop();
        ListPage.OpenEdit();
        ListPage.GoToKey(3);
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopPage_List_RunFilteredGoToKeyThirdRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Hop Row";
        ListPage: TestPage "BVH Hop List";
    begin
        SeedHop();
        Row.SetRange(Status, Row.Status::Open);
        ListPage.Trap();
        Page.Run(Page::"BVH Hop List", Row);
        ListPage.GoToKey(3);
        ListPage.ValidateCode.Invoke();
        ListPage.Close();
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HopCardHandler')]
    procedure A_Validate_HopPage_Card_RunModalFiltered()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Hop Row";
    begin
        SeedHop();
        Row.SetRange(Status, Row.Status::Open);
        Page.RunModal(Page::"BVH Hop Card", Row);
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HopCardHandler')]
    procedure A_Validate_HopPage_Card_RunModalFilteredAfterGet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Hop Row";
    begin
        SeedHop();
        Row.SetRange(Status, Row.Status::Open);
        Row.Get(3);
        Page.RunModal(Page::"BVH Hop Card", Row);
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HopCardHandler')]
    procedure A_Validate_HopPage_Card_RunModalUnfilteredAfterGet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Hop Row";
    begin
        SeedHop();
        Row.Get(2);
        Page.RunModal(Page::"BVH Hop Card", Row);
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HopListHandler')]
    procedure A_Validate_HopPage_List_RunModalFilteredGoToKeyThirdRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Hop Row";
    begin
        SeedHop();
        Row.SetRange(Status, Row.Status::Open);
        Page.RunModal(Page::"BVH Hop List", Row);
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HopListHandler')]
    procedure A_Validate_HopPage_List_RunModalUnfilteredGoToKeyThirdRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Hop Row";
    begin
        SeedHop();
        Page.RunModal(Page::"BVH Hop List", Row);
        ObserveHop(Observer, true);
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindLast()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(1, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindPlus()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(2, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindGreaterFromRow2()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(3, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindLessFromRow2()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(4, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindMinus()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(5, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindFirstThenNext()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(6, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindLastThenNextFails()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(7, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=0 code=X pos=Id=CONST(4)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_GetSetRecFilterFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(8, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Id: 2;} grp=0 n=1 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Id: 2;} grp=0 n=1 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_GetSetRecFilterNoRead()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(9, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Id: 2;} grp=0 n=1 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Id: 2;} grp=0 n=1 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindFirstCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(10, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=12 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=12 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=12 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindLastCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(11, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=17 code=X pos=Id=CONST(4)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=17 code=X pos=Id=CONST(4)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 amt=40 total=17 code=X pos=Id=CONST(4)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindLast_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(1, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindPlus_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(2, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindGreaterFromRow2_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(3, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindLessFromRow2_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(4, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindMinus_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(5, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindFirstThenNext_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(6, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindLastThenNextFails_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(7, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_GetSetRecFilterFindFirst_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(8, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Id: 2, Status: Open;} grp=0 n=0 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2),Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Id: 2, Status: Open;} grp=0 n=0 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2),Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_GetSetRecFilterNoRead_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(9, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Id: 2, Status: Open;} grp=0 n=0 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2),Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Id: 2, Status: Open;} grp=0 n=0 key=Id asc=true mo=false id=2 name=B-NAME status=1 amt=20 total=0 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(2),Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindFirstCalcFields_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(10, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=12 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=12 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 amt=30 total=12 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Stored_FindLastCalcFields_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Stored(11, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=3 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=3 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 amt=10 total=3 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindLast()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(1, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindPlus()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(2, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindGreaterFromRow2()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(3, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindLessFromRow2()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(4, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindMinus()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(5, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindFirstThenNext()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(6, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindLastThenNextFails()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(7, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(15)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_GetSetRecFilterFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(8, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Id: 12;} grp=0 n=1 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(12))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Id: 12;} grp=0 n=1 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(12))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_GetSetRecFilterNoRead()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(9, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Id: 12;} grp=0 n=1 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(12))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Id: 12;} grp=0 n=1 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(12))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindFirstCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(10, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=11 code=X pos=Id=CONST(11)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=11 code=X pos=Id=CONST(11)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=11 code=X pos=Id=CONST(11)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindLastCalcFields()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(11, false);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=13 code=X pos=Id=CONST(15)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=13 code=X pos=Id=CONST(15)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=true gs={} grp=0 n=5 key=Id asc=true mo=false id=15 name=E-TEMP status=1 amt=0 total=13 code=X pos=Id=CONST(15)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindLast_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(1, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindPlus_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(2, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindGreaterFromRow2_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(3, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindLessFromRow2_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(4, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindMinus_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(5, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(11)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindFirstThenNext_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(6, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindLastThenNextFails_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(7, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_GetSetRecFilterFindFirst_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(8, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Id: 12, Status: Open;} grp=0 n=0 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(12),Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Id: 12, Status: Open;} grp=0 n=0 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(12),Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_GetSetRecFilterNoRead_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(9, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Id: 12, Status: Open;} grp=0 n=0 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(12),Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Id: 12, Status: Open;} grp=0 n=0 key=Id asc=true mo=false id=12 name=B-TEMP status=1 amt=0 total=0 code=X pos=Id=CONST(12)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Id=FILTER(12),Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindFirstCalcFields_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(10, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=11 code=X pos=Id=CONST(11)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=11 code=X pos=Id=CONST(11)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=11 name=C-TEMP status=0 amt=0 total=11 code=X pos=Id=CONST(11)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_HopRead_Temp_FindLastCalcFields_Group0Filter()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "BVH Hop Reads";
    begin
        SeedHop();
        Reads.Temp(11, true);
        ObserveHop(Observer, false);
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=true gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=13 name=A-TEMP status=0 amt=0 total=0 code=X pos=Id=CONST(13)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HopCardHandler(var ModalPage: TestPage "BVH Hop Card")
    begin
        ModalPage.ValidateCode.Invoke();
        ModalPage.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure HopListHandler(var ModalPage: TestPage "BVH Hop List")
    begin
        ModalPage.GoToKey(3);
        ModalPage.ValidateCode.Invoke();
        ModalPage.OK().Invoke();
    end;

    // Rows 1 (C-NAME, Open), 2 (B-NAME, Posted), 3 (A-NAME, Open), 4 (D-NAME, Posted); lines: row 1 twice, rows 3 and 4, rows 11 and 15 (temporary ids).
    local procedure SeedHop()
    var
        Row: Record "BVH Hop Row";
        Line: Record "BVH Line";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        AddHopRow(1, 'C-NAME', 0, 30);
        AddHopRow(2, 'B-NAME', 1, 20);
        AddHopRow(3, 'A-NAME', 0, 10);
        AddHopRow(4, 'D-NAME', 1, 40);
        AddHopLine(1, 1, 5);
        AddHopLine(2, 1, 7);
        AddHopLine(3, 3, 3);
        AddHopLine(6, 4, 17);
        AddHopLine(4, 11, 11);
        AddHopLine(5, 15, 13);
        Log.Reset();
    end;

    local procedure AddHopRow(Id: Integer; Name: Text[20]; Status: Option; Amount: Decimal)
    var
        Row: Record "BVH Hop Row";
    begin
        Row.Init();
        Row.Id := Id;
        Row.Name := Name;
        Row.Status := Status;
        Row.Amount := Amount;
        Row.Insert();
    end;

    local procedure AddHopLine(Id: Integer; RowId: Integer; Amt: Decimal)
    var
        Line: Record "BVH Line";
    begin
        Line.Init();
        Line.Id := Id;
        Line.RowId := RowId;
        Line.Day := 1;
        Line.Amt := Amt;
        Line.Insert();
    end;

    local procedure ObserveHop(var Observer: Codeunit "Probe Observer"; WithPage: Boolean)
    begin
        if WithPage then
            ObserveSlot(Observer, 'page rec');
        ObserveSlot(Observer, 'copy');
        ObserveSlot(Observer, 'trigger rec');
        ObserveSlot(Observer, 'caller after');
    end;
}

// Validates Code of BVH Row (whose OnValidate hands Rec on by value) from a codeunit that is not a test codeunit, after the views of
// the A_Validate_*_HelperCodeunit_* cells; records the caller's record afterwards as 'caller after'.
codeunit 67863 "BVH Validate Helper"
{
    var
        Reader: Codeunit "BVH Reader";
        Global: Record "BVH Row";

    // Base App's shape (Item Attribute, Item Attribute Value): a filter on the name, a FindFirst that finds nothing, Init, Validate.
    procedure FailedFindInit(Mode: Integer)
    var
        R: Record "BVH Row";
    begin
        R.SetRange(Name, 'NEW-NAME');
        if R.FindFirst() then
            exit;
        R.Init();
        R.Id := 9;
        R.Name := 'NEW-NAME';
        ValidateCode(R, Mode);
    end;

    [TryFunction]
    procedure TryFailedFindInit(Mode: Integer)
    begin
        FailedFindInit(Mode);
    end;

    procedure Group0FindFirst(Mode: Integer)
    var
        R: Record "BVH Row";
    begin
        R.SetRange(Status, R.Status::Open);
        R.FindFirst();
        ValidateCode(R, Mode);
    end;

    procedure FilterNoRead(Mode: Integer)
    var
        R: Record "BVH Row";
    begin
        R.SetRange(Status, R.Status::Open);
        R.SetRange(Flag, true);
        ValidateCode(R, Mode);
    end;

    procedure ReadThenInit(Mode: Integer)
    var
        R: Record "BVH Row";
    begin
        R.SetRange(Status, R.Status::Open);
        R.FindFirst();
        R.Init();
        ValidateCode(R, Mode);
    end;

    procedure SecondaryKeyRead(Mode: Integer)
    var
        R: Record "BVH Row";
    begin
        R.SetCurrentKey(Name);
        R.SetRange(Status, R.Status::Open);
        R.FindFirst();
        ValidateCode(R, Mode);
    end;

    procedure AssignAfterRead(Mode: Integer)
    var
        R: Record "BVH Row";
    begin
        R.FindFirst();
        R.Name := 'CHANGED';
        ValidateCode(R, Mode);
    end;

    procedure Group2Filter(Mode: Integer)
    var
        R: Record "BVH Row";
    begin
        R.FilterGroup(2);
        R.SetRange(Flag, true);
        R.FilterGroup(0);
        R.FindFirst();
        ValidateCode(R, Mode);
    end;

    // A row Rec holds just after it was written: Insert (a new row) or Modify (a changed row), with a group-0 filter on Status or none.
    procedure InsertedRow(Mode: Integer; Filtered: Boolean)
    var
        R: Record "BVH Row";
    begin
        if Filtered then
            R.SetRange(Status, R.Status::Open);
        R.Init();
        R.Id := 20;
        R.Name := 'INS-NAME';
        R.Insert();
        ValidateCode(R, Mode);
    end;

    procedure ModifiedRow(Mode: Integer; Filtered: Boolean)
    var
        R: Record "BVH Row";
    begin
        if Filtered then
            R.SetRange(Status, R.Status::Open);
        R.FindFirst();
        R.Amount := 99;
        R.Modify();
        ValidateCode(R, Mode);
    end;

    // A temporary record.
    procedure TempGroup0FindFirst(Mode: Integer)
    var
        R: Record "BVH Row" temporary;
    begin
        FillTemp(R);
        R.SetRange(Status, R.Status::Open);
        R.FindFirst();
        ValidateCode(R, Mode);
    end;

    procedure TempFailedFindInit(Mode: Integer)
    var
        R: Record "BVH Row" temporary;
    begin
        FillTemp(R);
        R.SetRange(Name, 'NEW-NAME');
        if R.FindFirst() then
            exit;
        R.Init();
        R.Id := 9;
        R.Name := 'NEW-NAME';
        ValidateCode(R, Mode);
    end;

    local procedure FillTemp(var R: Record "BVH Row" temporary)
    begin
        R.Init();
        R.Id := 1;
        R.Name := 'C-NAME';
        R.Flag := true;
        R.Insert();
        R.Init();
        R.Id := 2;
        R.Name := 'B-NAME';
        R.Status := R.Status::Posted;
        R.Insert();
        R.Init();
        R.Id := 3;
        R.Name := 'A-NAME';
        R.Insert();
    end;

    // A filter in group -1 or 4; the caller standing in group 2 when it validates (with a group-0 filter or without).
    procedure GroupMinus1Filter(Mode: Integer)
    var
        R: Record "BVH Row";
    begin
        R.FilterGroup(-1);
        R.SetRange(Flag, true);
        R.FilterGroup(0);
        R.FindFirst();
        ValidateCode(R, Mode);
    end;

    procedure Group4Filter(Mode: Integer)
    var
        R: Record "BVH Row";
    begin
        R.FilterGroup(4);
        R.SetRange(Flag, true);
        R.FilterGroup(0);
        R.FindFirst();
        ValidateCode(R, Mode);
    end;

    procedure StandingInGroup2(Mode: Integer; Group0Filter: Boolean)
    var
        R: Record "BVH Row";
    begin
        if Group0Filter then
            R.SetRange(Status, R.Status::Open);
        R.FilterGroup(2);
        R.SetRange(Flag, true);
        R.FindFirst();
        ValidateCode(R, Mode);
    end;

    // A descending key: the secondary key Name or the primary key.
    procedure KeyDescending(Mode: Integer; Secondary: Boolean)
    var
        R: Record "BVH Row";
    begin
        if Secondary then
            R.SetCurrentKey(Name);
        R.Ascending(false);
        R.SetRange(Status, R.Status::Open);
        R.FindFirst();
        ValidateCode(R, Mode);
    end;

    // A global Record variable of this codeunit.
    procedure GlobalGroup0FindFirst(Mode: Integer)
    begin
        Global.SetRange(Status, Global.Status::Open);
        Global.FindFirst();
        ValidateGlobal(Mode);
    end;

    procedure GlobalFailedFindInit(Mode: Integer)
    begin
        Global.SetRange(Name, 'NEW-NAME');
        if Global.FindFirst() then
            exit;
        Global.Init();
        Global.Id := 9;
        Global.Name := 'NEW-NAME';
        ValidateGlobal(Mode);
    end;

    // The view is set by one call and the Validate is another call of the same instance.
    procedure GlobalSetView()
    begin
        Global.SetCurrentKey(Name);
        Global.SetRange(Status, Global.Status::Open);
        Global.FindFirst();
    end;

    procedure GlobalValidate(Mode: Integer)
    begin
        ValidateGlobal(Mode);
    end;

    local procedure ValidateGlobal(Mode: Integer)
    begin
        Global.Mode := Mode;
        Global.Validate(Code, 'X');
        Reader.Record('caller after', Global);
    end;

    // Rec filled from a source record that holds a group-0 filter (and, rich: a secondary key descending and a group-2 filter) by Copy
    // or by :=.
    procedure FromSource(Mode: Integer; UseCopy: Boolean; Rich: Boolean)
    var
        Source: Record "BVH Row";
        R: Record "BVH Row";
    begin
        if Rich then begin
            Source.SetCurrentKey(Name);
            Source.Ascending(false);
        end;
        Source.SetRange(Status, Source.Status::Open);
        if Rich then begin
            Source.FilterGroup(2);
            Source.SetRange(Flag, true);
            Source.FilterGroup(0);
        end;
        Source.FindFirst();
        if UseCopy then
            R.Copy(Source)
        else
            R := Source;
        ValidateCode(R, Mode);
    end;

    // SetFilter instead of SetRange: a filter on the option with a %1 placeholder, or an expression on the key ('3|4').
    procedure SetFilterGroup0(Mode: Integer; Expression: Boolean)
    var
        R: Record "BVH Row";
    begin
        if Expression then
            R.SetFilter(Id, '3|4')
        else
            R.SetFilter(Status, '%1', R.Status::Open);
        R.FindFirst();
        ValidateCode(R, Mode);
    end;

    // The row is read by Get (with or without a group-0 filter) before the Validate.
    procedure GetRow(Mode: Integer; Filtered: Boolean)
    var
        R: Record "BVH Row";
    begin
        if Filtered then
            R.SetRange(Status, R.Status::Open);
        R.Get(3);
        ValidateCode(R, Mode);
    end;

    // Reset (or Clear of the record) after the filters were set and the row was read, then the Validate.
    procedure ResetBefore(Mode: Integer; ClearRec: Boolean)
    var
        R: Record "BVH Row";
    begin
        R.SetCurrentKey(Name);
        R.SetRange(Status, R.Status::Open);
        R.FindFirst();
        if ClearRec then
            Clear(R)
        else
            R.Reset();
        ValidateCode(R, Mode);
    end;

    // A second Validate before the one that hands Rec on (Base App's Item Attribute Value: "Attribute ID", then Value). Second 1: the
    // field Name (no trigger), 2: Code with Mode 0 (its OnValidate runs and hands nothing on). Shape 1: the failed FindFirst + Init of
    // FailedFindInit, 2: a group-0 FindFirst.
    procedure SecondValidate(Mode: Integer; Second: Integer; Shape: Integer)
    var
        R: Record "BVH Row";
    begin
        if Shape = 1 then begin
            R.SetRange(Name, 'NEW-NAME');
            if R.FindFirst() then
                exit;
            R.Init();
            R.Id := 9;
        end else begin
            R.SetRange(Status, R.Status::Open);
            R.FindFirst();
        end;
        if Second = 1 then
            R.Validate(Name, 'NEW-NAME')
        else begin
            R.Mode := 0;
            R.Validate(Code, 'Y');
        end;
        ValidateCode(R, Mode);
    end;

    // The rows are read by FindSet (ForUpdate: FindSet(true)) over a group-0 filter, in the primary key or the key Name, and the Validate
    // is on the current row inside the loop (rows 1, 3, 4 in the key Id; 3, 1, 4 in the key Name).
    procedure FindSetLoop(Mode: Integer; ForUpdate: Boolean; SecondaryKey: Boolean)
    var
        R: Record "BVH Row";
    begin
        if SecondaryKey then
            R.SetCurrentKey(Name);
        R.SetRange(Status, R.Status::Open);
        if R.FindSet(ForUpdate) then
            repeat
                ValidateCode(R, Mode);
            until R.Next() = 0;
    end;

    // TestField of a field of the caller's record right before the Validate. Shape 1: the failed FindFirst + Init of FailedFindInit (Name set),
    // 2: a group-0 FindFirst.
    procedure TestFieldBefore(Mode: Integer; Shape: Integer)
    var
        R: Record "BVH Row";
    begin
        if Shape = 1 then begin
            R.SetRange(Name, 'NEW-NAME');
            if R.FindFirst() then
                exit;
            R.Init();
            R.Id := 9;
            R.Name := 'NEW-NAME';
        end else begin
            R.SetRange(Status, R.Status::Open);
            R.FindFirst();
        end;
        R.TestField(Name);
        ValidateCode(R, Mode);
    end;

    // A key, a filter and a find are set, then Reset and Init of the record (Id and Name assigned afterwards), then the Validate.
    procedure ResetInitBefore(Mode: Integer)
    var
        R: Record "BVH Row";
    begin
        R.SetCurrentKey(Name);
        R.SetRange(Status, R.Status::Open);
        R.FindFirst();
        R.Reset();
        R.Init();
        R.Id := 9;
        R.Name := 'NEW-NAME';
        ValidateCode(R, Mode);
    end;

    local procedure ValidateCode(var R: Record "BVH Row"; Mode: Integer)
    begin
        R.Mode := Mode;
        R.Validate(Code, 'X');
        Reader.Record('caller after', R);
    end;
}

// A second codeunit level above BVH Validate Helper.
codeunit 67864 "BVH Validate Outer"
{
    procedure FailedFindInit(Mode: Integer)
    var
        Helper: Codeunit "BVH Validate Helper";
    begin
        Helper.FailedFindInit(Mode);
    end;
}

// Runs BVH Validate Helper's FailedFindInit when a BVH Line of Kind 9 is inserted; only
// A_Validate_Proc_TableEventSubscriber_FailedFindInit inserts one.
codeunit 67865 "BVH Validate Subscriber"
{
    [EventSubscriber(ObjectType::Table, Database::"BVH Line", 'OnAfterInsertEvent', '', false, false)]
    local procedure ValidateOnLineInsert(var Rec: Record "BVH Line"; RunTrigger: Boolean)
    var
        Helper: Codeunit "BVH Validate Helper";
    begin
        if Rec.Kind <> 9 then
            exit;
        Helper.FailedFindInit(1);
    end;

    // The Validate runs when a BVH Line is modified with Modify(true) to Kind 8 (FailedFindInit) or 7 (Group0FindFirst).
    [EventSubscriber(ObjectType::Table, Database::"BVH Line", 'OnAfterModifyEvent', '', false, false)]
    local procedure ValidateOnLineModify(var Rec: Record "BVH Line"; var xRec: Record "BVH Line"; RunTrigger: Boolean)
    var
        Helper: Codeunit "BVH Validate Helper";
    begin
        if Rec.Kind = 8 then
            Helper.FailedFindInit(1);
        if Rec.Kind = 7 then
            Helper.Group0FindFirst(1);
    end;
}

// A table whose Code.OnValidate hands Rec (Mode 1) or xRec (Mode 3) on by value to a procedure of its own table, and whose own triggers
// and procedure validate Code on Rec (Starter 1: OnInsert, 2: OnModify, 3: OnValidate of Other).
table 67866 "BVH Own Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
        field(3; Status; Option) { OptionMembers = Open,Posted; }
        field(4; Flag; Boolean) { }
        field(5; Mode; Integer) { }
        field(6; Starter; Integer) { }
        field(7; Other; Text[20])
        {
            trigger OnValidate()
            begin
                if Starter = 3 then
                    Validate(Code, 'X');
            end;
        }
        field(8; First; Text[20])
        {
            trigger OnValidate()
            begin
                if Mode = 0 then
                    exit;
                CheckValue(Rec, 'first copy');
                Reader.Record('first trigger rec', Rec);
            end;
        }
        field(9; Code; Code[10])
        {
            trigger OnValidate()
            begin
                if Mode = 0 then
                    exit;
                if Mode = 4 then
                    TestField(Name);
                if Mode = 3 then begin
                    CheckValue(xRec, 'copy');
                    Reader.Record('trigger xrec', xRec);
                end else
                    CheckValue(Rec, 'copy');
                Reader.Record('trigger rec', Rec);
            end;
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
    }

    var
        Reader: Codeunit "BVH Own Reader";

    trigger OnInsert()
    begin
        if Starter = 1 then
            Validate(Code, 'X');
    end;

    trigger OnModify()
    begin
        if Starter = 2 then
            Validate(Code, 'X');
    end;

    procedure RunValidate()
    begin
        Validate(Code, 'X');
    end;

    local procedure CheckValue(R: Record "BVH Own Row"; Slot: Text)
    begin
        Reader.Record(Slot, R);
    end;
}

// BVH Reader for BVH Own Row.
codeunit 67867 "BVH Own Reader"
{
    procedure Describe(var R: Record "BVH Own Row"): Text
    var
        Result: Text;
        Group: Integer;
        WasMarkedOnly: Boolean;
    begin
        Result := 'ld=' + Format(R.AreFieldsLoaded(Name));
        Group := R.FilterGroup();
        WasMarkedOnly := R.MarkedOnly();
        Result += ' temp=' + Format(R.IsTemporary());
        Result += ' gs={' + Groups(R) + '}';
        R.FilterGroup(Group);
        Result += ' grp=' + Format(Group) + ' n=' + Format(R.Count()) + ' key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending());
        Result += ' iso=' + Format(R.ReadIsolation());
        Result += ' mo=' + Format(WasMarkedOnly);
        exit(Result + ' id=' + Format(R.Id) + ' name=' + R.Name);
    end;

    local procedure Groups(var R: Record "BVH Own Row"): Text
    var
        G: Integer;
        Result: Text;
    begin
        for G := -1 to 7 do begin
            R.FilterGroup(G);
            if R.GetFilters() <> '' then
                Result += Format(G) + ':' + R.GetFilters() + ';';
        end;
        R.FilterGroup(0);
        exit(Result);
    end;

    procedure Record(Slot: Text; var R: Record "BVH Own Row")
    var
        Log: Codeunit "BVH Log";
    begin
        Log.Put(Slot, Describe(R));
        Log.Put(Slot + ' view', R.GetView());
    end;
}

// BVH Validate Helper for BVH Own Row: the Base App shape (a filter, a failed FindFirst, Init), a group-0 read, a rich view.
codeunit 67868 "BVH Own Helper"
{
    var
        Reader: Codeunit "BVH Own Reader";

    procedure FailedFindInit(Mode: Integer)
    var
        R: Record "BVH Own Row";
    begin
        R.SetRange(Name, 'NEW-NAME');
        if R.FindFirst() then
            exit;
        R.Init();
        R.Id := 9;
        R.Name := 'NEW-NAME';
        ValidateCode(R, Mode);
    end;

    procedure Group0FindFirst(Mode: Integer)
    var
        R: Record "BVH Own Row";
    begin
        R.SetRange(Status, R.Status::Open);
        R.FindFirst();
        ValidateCode(R, Mode);
    end;

    procedure RichView(Mode: Integer)
    var
        R: Record "BVH Own Row";
    begin
        R.SetCurrentKey(Name);
        R.Ascending(false);
        R.SetRange(Status, R.Status::Open);
        R.FilterGroup(2);
        R.SetRange(Flag, true);
        R.FilterGroup(0);
        R.FindFirst();
        ValidateCode(R, Mode);
    end;

    // Two Validates in a row, each OnValidate hands Rec on by value: First, then Code. Shape 1: the failed FindFirst + Init of
    // FailedFindInit, 2: a group-0 FindFirst.
    procedure TwoValidates(Mode: Integer; Shape: Integer)
    var
        R: Record "BVH Own Row";
    begin
        if Shape = 1 then begin
            R.SetRange(Name, 'NEW-NAME');
            if R.FindFirst() then
                exit;
            R.Init();
            R.Id := 9;
            R.Name := 'NEW-NAME';
        end else begin
            R.SetRange(Status, R.Status::Open);
            R.FindFirst();
        end;
        R.Mode := Mode;
        R.Validate(First, 'F');
        Reader.Record('caller after first', R);
        ValidateCode(R, Mode);
    end;

    local procedure ValidateCode(var R: Record "BVH Own Row"; Mode: Integer)
    begin
        R.Mode := Mode;
        R.Validate(Code, 'X');
        Reader.Record('caller after', R);
    end;
}

page 67869 "BVH Own List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Own Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Rec.Mode := 1;
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Own Reader";
}

// The list page that filters itself: a group-2 filter set in OnOpenPage.
page 67870 "BVH Own Flag List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Own Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Rec.Mode := 1;
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Own Reader";

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Flag, true);
        Rec.FilterGroup(0);
    end;
}

page 67871 "BVH Own Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Own Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Rec.Mode := 1;
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Own Reader";
}

// A modal page whose handler (in BVH Hand On Tests) starts the Validate.
page 67872 "BVH Modal Page"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Line";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
            }
        }
    }
}

// BVH Validate Helper and BVH Own Helper for a TEMPORARY record: five rows (ids 11 to 15; the stored table has ids 1 to 4), then a view shape,
// then the Validate of Code (Mode: 1 hands Rec on, 3 hands xRec on). The caller's record is read afterwards as 'caller after'.
codeunit 67873 "BVH Temp Helper"
{
    var
        Reader: Codeunit "BVH Reader";
        OwnReader: Codeunit "BVH Own Reader";
        GlobalTemp: Record "BVH Row" temporary;

    // Rows: 11 (C-TEMP, Open, Flag), 12 (B-TEMP, Posted, Flag), 13 (A-TEMP, Open, Flag), 14 (D-TEMP, Open, Flag), 15 (E-TEMP, Open, no Flag).
    local procedure Fill(var R: Record "BVH Row" temporary)
    begin
        AddRow(R, 11, 'C-TEMP', 0, true);
        AddRow(R, 12, 'B-TEMP', 1, true);
        AddRow(R, 13, 'A-TEMP', 0, true);
        AddRow(R, 14, 'D-TEMP', 0, true);
        AddRow(R, 15, 'E-TEMP', 0, false);
    end;

    local procedure AddRow(var R: Record "BVH Row" temporary; Id: Integer; Name: Text[20]; Status: Option; Flag: Boolean)
    begin
        R.Init();
        R.Id := Id;
        R.Name := Name;
        R.Status := Status;
        R.Flag := Flag;
        R.Insert();
    end;

    // Rows of BVH Own Row: 11 (C-TEMP, Open, Flag), 12 (B-TEMP, Posted, Flag), 13 (A-TEMP, Open), 14 (D-TEMP, Open); the stored table has three.
    procedure FillOwn(var R: Record "BVH Own Row" temporary)
    begin
        AddOwnRow(R, 11, 'C-TEMP', 0, true);
        AddOwnRow(R, 12, 'B-TEMP', 1, true);
        AddOwnRow(R, 13, 'A-TEMP', 0, false);
        AddOwnRow(R, 14, 'D-TEMP', 0, false);
    end;

    local procedure AddOwnRow(var R: Record "BVH Own Row" temporary; Id: Integer; Name: Text[20]; Status: Option; Flag: Boolean)
    begin
        R.Init();
        R.Id := Id;
        R.Name := Name;
        R.Status := Status;
        R.Flag := Flag;
        R.Insert();
    end;

    // Shape: 1 filter in group 2; 2 group -1; 3 group 4; 4 standing in group 2; 5 standing in group 2 over a group-0 filter; 6 SetCurrentKey(Name)
    // + group-0 filter; 7 key Name descending; 8 primary key descending; 9 Get(13); 10 Get(13) over a group-0 filter; 11 SetFilter with a
    // placeholder; 12 SetFilter with the expression '13|14'; 13 a row just inserted; 14 the same over a group-0 filter; 15 a row just modified;
    // 16 the same over a group-0 filter; 17 a read, then Init.
    procedure View(Mode: Integer; Shape: Integer)
    var
        R: Record "BVH Row" temporary;
    begin
        Fill(R);
        case Shape of
            1:
                begin
                    R.FilterGroup(2);
                    R.SetRange(Flag, true);
                    R.FilterGroup(0);
                    R.FindFirst();
                end;
            2:
                begin
                    R.FilterGroup(-1);
                    R.SetRange(Flag, true);
                    R.FilterGroup(0);
                    R.FindFirst();
                end;
            3:
                begin
                    R.FilterGroup(4);
                    R.SetRange(Flag, true);
                    R.FilterGroup(0);
                    R.FindFirst();
                end;
            4:
                begin
                    R.FilterGroup(2);
                    R.SetRange(Flag, true);
                    R.FindFirst();
                end;
            5:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.FilterGroup(2);
                    R.SetRange(Flag, true);
                    R.FindFirst();
                end;
            6:
                begin
                    R.SetCurrentKey(Name);
                    R.SetRange(Status, R.Status::Open);
                    R.FindFirst();
                end;
            7:
                begin
                    R.SetCurrentKey(Name);
                    R.Ascending(false);
                    R.SetRange(Status, R.Status::Open);
                    R.FindFirst();
                end;
            8:
                begin
                    R.Ascending(false);
                    R.SetRange(Status, R.Status::Open);
                    R.FindFirst();
                end;
            9:
                R.Get(13);
            10:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.Get(13);
                end;
            11:
                begin
                    R.SetFilter(Status, '%1', R.Status::Open);
                    R.FindFirst();
                end;
            12:
                begin
                    R.SetFilter(Id, '13|14');
                    R.FindFirst();
                end;
            13:
                begin
                    R.Init();
                    R.Id := 20;
                    R.Name := 'INS-TEMP';
                    R.Insert();
                end;
            14:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.Init();
                    R.Id := 20;
                    R.Name := 'INS-TEMP';
                    R.Insert();
                end;
            15:
                begin
                    R.FindFirst();
                    R.Amount := 99;
                    R.Modify();
                end;
            16:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.FindFirst();
                    R.Amount := 99;
                    R.Modify();
                end;
            17:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.FindFirst();
                    R.Init();
                end;
        end;
        ValidateCode(R, Mode);
    end;

    // Rec filled from a temporary source that holds a group-0 filter (and, Rich: key Name descending and a group-2 filter) by Copy (ShareTable:
    // Copy(Source, true)) or by :=.
    procedure FromSource(Mode: Integer; UseCopy: Boolean; Rich: Boolean; ShareTable: Boolean)
    var
        Source: Record "BVH Row" temporary;
        R: Record "BVH Row" temporary;
    begin
        Fill(Source);
        if Rich then begin
            Source.SetCurrentKey(Name);
            Source.Ascending(false);
        end;
        Source.SetRange(Status, Source.Status::Open);
        if Rich then begin
            Source.FilterGroup(2);
            Source.SetRange(Flag, true);
            Source.FilterGroup(0);
        end;
        Source.FindFirst();
        if UseCopy then
            R.Copy(Source, ShareTable)
        else
            R := Source;
        ValidateCode(R, Mode);
    end;

    procedure ResetBefore(Mode: Integer; ClearRec: Boolean)
    var
        R: Record "BVH Row" temporary;
    begin
        Fill(R);
        R.SetCurrentKey(Name);
        R.SetRange(Status, R.Status::Open);
        R.FindFirst();
        if ClearRec then
            Clear(R)
        else
            R.Reset();
        ValidateCode(R, Mode);
    end;

    procedure ResetInitBefore(Mode: Integer)
    var
        R: Record "BVH Row" temporary;
    begin
        Fill(R);
        R.SetCurrentKey(Name);
        R.SetRange(Status, R.Status::Open);
        R.FindFirst();
        R.Reset();
        R.Init();
        R.Id := 9;
        R.Name := 'NEW-NAME';
        ValidateCode(R, Mode);
    end;

    // The rows 14 and 15 are deleted first: the loop runs over the Open rows 11 and 13.
    procedure FindSetLoop(Mode: Integer; ForUpdate: Boolean; SecondaryKey: Boolean)
    var
        R: Record "BVH Row" temporary;
    begin
        Fill(R);
        R.SetFilter(Id, '14|15');
        R.DeleteAll();
        R.Reset();
        if SecondaryKey then
            R.SetCurrentKey(Name);
        R.SetRange(Status, R.Status::Open);
        if R.FindSet(ForUpdate) then
            repeat
                ValidateCode(R, Mode);
            until R.Next() = 0;
    end;

    // A global temporary Record variable of this codeunit.
    procedure GlobalGroup0FindFirst(Mode: Integer)
    begin
        Fill(GlobalTemp);
        GlobalTemp.SetRange(Status, GlobalTemp.Status::Open);
        GlobalTemp.FindFirst();
        ValidateGlobal(Mode);
    end;

    procedure GlobalFailedFindInit(Mode: Integer)
    begin
        Fill(GlobalTemp);
        GlobalTemp.SetRange(Name, 'NEW-NAME');
        if GlobalTemp.FindFirst() then
            exit;
        GlobalTemp.Init();
        GlobalTemp.Id := 9;
        GlobalTemp.Name := 'NEW-NAME';
        ValidateGlobal(Mode);
    end;

    // The view is set by one call and the Validate is another call of the same instance.
    procedure GlobalSetView()
    begin
        Fill(GlobalTemp);
        GlobalTemp.SetCurrentKey(Name);
        GlobalTemp.SetRange(Status, GlobalTemp.Status::Open);
        GlobalTemp.FindFirst();
    end;

    procedure GlobalValidate(Mode: Integer)
    begin
        ValidateGlobal(Mode);
    end;

    local procedure ValidateGlobal(Mode: Integer)
    begin
        GlobalTemp.Mode := Mode;
        GlobalTemp.Validate(Code, 'X');
        Reader.Record('caller after', GlobalTemp);
    end;

    // A second Validate before the one that hands Rec on. Second 1: the field Name, 2: Code with Mode 0. Shape 1: a failed FindFirst + Init,
    // 2: a group-0 FindFirst.
    procedure SecondValidate(Mode: Integer; Second: Integer; Shape: Integer)
    var
        R: Record "BVH Row" temporary;
    begin
        Fill(R);
        if Shape = 1 then begin
            R.SetRange(Name, 'NEW-NAME');
            if R.FindFirst() then
                exit;
            R.Init();
            R.Id := 9;
        end else begin
            R.SetRange(Status, R.Status::Open);
            R.FindFirst();
        end;
        if Second = 1 then
            R.Validate(Name, 'NEW-NAME')
        else begin
            R.Mode := 0;
            R.Validate(Code, 'Y');
        end;
        ValidateCode(R, Mode);
    end;

    local procedure ValidateCode(var R: Record "BVH Row" temporary; Mode: Integer)
    begin
        R.Mode := Mode;
        R.Validate(Code, 'X');
        Reader.Record('caller after', R);
    end;

    // BVH Own Row, temporary: the Base App shape (a filter, a failed FindFirst, Init), a group-0 read, a rich view.
    procedure OwnFailedFindInit(Mode: Integer)
    var
        R: Record "BVH Own Row" temporary;
    begin
        FillOwn(R);
        R.SetRange(Name, 'NEW-NAME');
        if R.FindFirst() then
            exit;
        R.Init();
        R.Id := 9;
        R.Name := 'NEW-NAME';
        ValidateOwn(R, Mode);
    end;

    procedure OwnGroup0FindFirst(Mode: Integer)
    var
        R: Record "BVH Own Row" temporary;
    begin
        FillOwn(R);
        R.SetRange(Status, R.Status::Open);
        R.FindFirst();
        ValidateOwn(R, Mode);
    end;

    procedure OwnRichView(Mode: Integer)
    var
        R: Record "BVH Own Row" temporary;
    begin
        FillOwn(R);
        R.SetCurrentKey(Name);
        R.Ascending(false);
        R.SetRange(Status, R.Status::Open);
        R.FilterGroup(2);
        R.SetRange(Flag, true);
        R.FilterGroup(0);
        R.FindFirst();
        ValidateOwn(R, Mode);
    end;

    local procedure ValidateOwn(var R: Record "BVH Own Row" temporary; Mode: Integer)
    begin
        R.Mode := Mode;
        R.Validate(Code, 'X');
        OwnReader.Record('caller after', R);
    end;
}

// The pages of A_Validate_Proc_TempPageAction_*: SourceTableTemporary = true, the rows inserted in OnOpenPage (BVH Temp Helper.FillOwn), the action
// validates Code on the page's own Rec. List with a group-0 filter set in OnOpenPage, list without a filter, list with a group-2 filter set in
// OnOpenPage, card with a group-0 filter.
page 67874 "BVH Own Temp List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Own Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Rec.Mode := 1;
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Own Reader";

    trigger OnOpenPage()
    var
        Helper: Codeunit "BVH Temp Helper";
    begin
        Helper.FillOwn(Rec);
        Rec.SetRange(Status, Rec.Status::Open);
    end;
}

page 67875 "BVH Own Temp Plain List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Own Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Rec.Mode := 1;
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Own Reader";

    trigger OnOpenPage()
    var
        Helper: Codeunit "BVH Temp Helper";
    begin
        Helper.FillOwn(Rec);
    end;
}

page 67876 "BVH Own Temp Flag List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Own Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Rec.Mode := 1;
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Own Reader";

    trigger OnOpenPage()
    var
        Helper: Codeunit "BVH Temp Helper";
    begin
        Helper.FillOwn(Rec);
        Rec.FilterGroup(2);
        Rec.SetRange(Flag, true);
        Rec.FilterGroup(0);
    end;
}

page 67877 "BVH Own Temp Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Own Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Rec.Mode := 1;
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Own Reader";

    trigger OnOpenPage()
    var
        Helper: Codeunit "BVH Temp Helper";
    begin
        Helper.FillOwn(Rec);
        Rec.SetRange(Status, Rec.Status::Open);
        Rec.FindFirst();
    end;
}

// Objects of the cells A_Validate_HopPage_* and A_Validate_HopRead_* (al-runner issue 10500, review round 4 of the runner pull request):
// a table whose OnValidate of Code hands Rec on by value to a procedure of a helper codeunit (BVH Hop Helper), its reader, the helper
// that reads a row in a given way and validates (BVH Hop Reads), and four pages with an action that validates Code on the page's Rec.
table 67878 "BVH Hop Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
        field(3; Status; Option) { OptionMembers = Open,Posted; }
        field(4; Amount; Decimal) { }
        field(5; Total; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = sum("BVH Line".Amt where(RowId = field(Id)));
        }
        field(6; Code; Code[10])
        {
            trigger OnValidate()
            var
                Helper: Codeunit "BVH Hop Helper";
                Reader: Codeunit "BVH Hop Reader";
            begin
                Helper.Take(Rec, 'copy');
                Reader.Record('trigger rec', Rec);
            end;
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
    }
}

// The procedure the OnValidate of BVH Hop Row.Code hands Rec on to by value.
codeunit 67880 "BVH Hop Helper"
{
    procedure Take(R: Record "BVH Hop Row"; Slot: Text)
    var
        Reader: Codeunit "BVH Hop Reader";
    begin
        Reader.Record(Slot, R);
    end;
}

codeunit 67879 "BVH Hop Reader"
{
    procedure Describe(var R: Record "BVH Hop Row"): Text
    var
        Result: Text;
        Group: Integer;
        WasMarkedOnly: Boolean;
    begin
        Result := 'ld=' + Format(R.AreFieldsLoaded(Name), 0, 9);
        Group := R.FilterGroup();
        WasMarkedOnly := R.MarkedOnly();
        Result += ' temp=' + Format(R.IsTemporary(), 0, 9);
        Result += ' gs={' + Groups(R) + '}';
        R.FilterGroup(Group);
        Result += ' grp=' + Format(Group) + ' n=' + Format(R.Count()) + ' key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending(), 0, 9);
        Result += ' mo=' + Format(WasMarkedOnly, 0, 9);
        Result += ' id=' + Format(R.Id) + ' name=' + R.Name + ' status=' + Format(R.Status, 0, 9) + ' amt=' + Format(R.Amount, 0, 9);
        Result += ' total=' + Format(R.Total, 0, 9) + ' code=' + R.Code + ' pos=' + R.GetPosition();
        exit(Result);
    end;

    local procedure Groups(var R: Record "BVH Hop Row"): Text
    var
        G: Integer;
        Result: Text;
    begin
        for G := -1 to 7 do begin
            R.FilterGroup(G);
            if R.GetFilters() <> '' then
                Result += Format(G) + ':' + R.GetFilters() + ';';
        end;
        R.FilterGroup(0);
        exit(Result);
    end;

    procedure Record(Slot: Text; var R: Record "BVH Hop Row")
    var
        Log: Codeunit "BVH Log";
    begin
        Log.Put(Slot, Describe(R));
        Log.Put(Slot + ' view', R.GetView());
    end;
}

// Reads a row of BVH Hop Row in the way Shape says, on a record variable of the procedure (Stored) or on a temporary one filled with the
// rows 11 (C-TEMP, Open) to 15 (E-TEMP, Posted) (Temp; the stored table has 4 rows), then validates Code in the helper. Group0Filter:
// SetRange(Status, Open) before the read. Shapes: 1 FindLast, 2 Find('+'), 3 Find('>') from Id 2 (12), 4 Find('<') from Id 2 (12),
// 5 Find('-'), 6 FindFirst then Next, 7 FindLast then Next (finds nothing), 8 Get(2) (12), SetRecFilter, FindFirst (the result is not
// checked: with Group0Filter it finds nothing), 9 Get(2) (12), SetRecFilter without a read, 10 FindFirst then CalcFields(Total),
// 11 FindLast then CalcFields(Total).
codeunit 67881 "BVH Hop Reads"
{
    var
        Reader: Codeunit "BVH Hop Reader";

    procedure Stored(Shape: Integer; Group0Filter: Boolean)
    var
        R: Record "BVH Hop Row";
    begin
        ReadShape(R, Shape, Group0Filter, 0);
        ValidateCode(R);
    end;

    procedure Temp(Shape: Integer; Group0Filter: Boolean)
    var
        R: Record "BVH Hop Row" temporary;
    begin
        AddRow(R, 11, 'C-TEMP', 0);
        AddRow(R, 12, 'B-TEMP', 1);
        AddRow(R, 13, 'A-TEMP', 0);
        AddRow(R, 14, 'D-TEMP', 1);
        AddRow(R, 15, 'E-TEMP', 1);
        ReadShape(R, Shape, Group0Filter, 10);
        ValidateCode(R);
    end;

    local procedure AddRow(var R: Record "BVH Hop Row" temporary; Id: Integer; Name: Text[20]; Status: Option)
    begin
        R.Init();
        R.Id := Id;
        R.Name := Name;
        R.Status := Status;
        R.Insert();
    end;

    local procedure ReadShape(var R: Record "BVH Hop Row"; Shape: Integer; Group0Filter: Boolean; Base: Integer)
    begin
        if Group0Filter then
            R.SetRange(Status, R.Status::Open);
        case Shape of
            1:
                R.FindLast();
            2:
                R.Find('+');
            3:
                begin
                    R.Id := Base + 2;
                    R.Find('>');
                end;
            4:
                begin
                    R.Id := Base + 2;
                    R.Find('<');
                end;
            5:
                R.Find('-');
            6:
                begin
                    R.FindFirst();
                    R.Next();
                end;
            7:
                begin
                    R.FindLast();
                    if R.Next() <> 0 then
                        exit;
                end;
            8:
                begin
                    R.Get(Base + 2);
                    R.SetRecFilter();
                    if R.FindFirst() then;
                end;
            9:
                begin
                    R.Get(Base + 2);
                    R.SetRecFilter();
                end;
            10:
                begin
                    R.FindFirst();
                    R.CalcFields(Total);
                end;
            11:
                begin
                    R.FindLast();
                    R.CalcFields(Total);
                end;
        end;
    end;

    local procedure ValidateCode(var R: Record "BVH Hop Row")
    begin
        R.Validate(Code, 'X');
        Reader.Record('caller after', R);
    end;
}

page 67882 "BVH Hop Card View"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Hop Row";
    SourceTableView = sorting(Name) where(Status = const(Open));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Hop Reader";
}

page 67883 "BVH Hop Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Hop Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Hop Reader";
}

page 67884 "BVH Hop List View"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Hop Row";
    SourceTableView = sorting(Name) where(Status = const(Open));

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Hop Reader";
}

page 67885 "BVH Hop List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Hop Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Hop Reader";
}
