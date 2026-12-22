// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-readisolation-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 82010..82015 (BTD Line, BTD Poster, BTD Other, BTD Subscriber, BTD Log,
//   BTD Read Isolation Tests)
// local object: the caller's ReadIsolation, LockTable, Copy and SetAutoCalcFields before a by-value hand-off, and the copy's
//   hand-on by var, through a Variant and through a table event with IncludeSender, are what is under test.
// Probe (al-runner issue 8973, group D): a codeunit procedure takes a Record by value whose caller set ReadIsolation. The shape of
//   Base Application's codeunit 23 "Item Jnl.-Post Batch": the caller's record did Copy(Rec), SetAutoCalcFields(), ReadIsolation
//   (UpdLock) and two group 0 SetRange, then hands it to its own local ItemJnlPostSumLine by value; the copy reaches
//   RecordRef.GetTable through table 83's IncludeSender event and a Variant. The pinned by-value cells all use a caller with the
//   default isolation. Corpus pull request 1604 (ByValueHandOnView.al, group D) measures the caller as a GLOBAL record of the
//   codeunit (UpdLock, ReadCommitted, none, SetAutoCalcFields(Total)). Cells here, each with the caller a LOCAL record:
//   - UpdLock after Copy and SetAutoCalcFields() with two group 0 filters, to the codeunit's own local procedure (the issue's
//     shape with a local record); the same with no filters; the same to a procedure of another codeunit;
//   - ReadCommitted, RepeatableRead and ReadUncommitted in place of UpdLock (two filters, own local procedure);
//   - LockTable in place of ReadIsolation;
//   - UpdLock set by the test on its own record, handed straight to the codeunit procedure (no Copy).
//   Readings: caller (the caller's record before the hand-off), copy (the by-value parameter: ReadIsolation, filter group, filters
//   of groups -1 to 6, Count, key, order, fields, GetView), by var (the copy handed on by var to another procedure), ref (the copy
//   in a Variant, then RecordRef.GetTable: ReadIsolation, GetFilters, Count, GetView, RecordId), sender ref (the copy's table
//   procedure raises an IntegrationEvent(true, false); the subscriber's var Sender in a Variant, then RecordRef.GetTable), and
//   caller after (the caller's record after the call).
// Facts (observed on a local BC 29.0 W1 Linux container; 27.5 and 28.5 by the local observe runs and the corpus CI):
//   - the by-value copy's ReadIsolation is Default whatever the caller set (UpdLock, ReadCommitted, RepeatableRead,
//     ReadUncommitted, or LockTable, after which the caller's own ReadIsolation reads Default too);
//   - the copy has the view of a fresh record (no filter in groups -1 to 6, filter group 0, the primary key, ascending, Count of the
//     whole table) and the caller's current row; the same after a hand-on by var;
//   - RecordRef.GetTable of the copy through a Variant, and of the var Sender of the copy's IncludeSender table event: ReadIsolation
//     Default, no filters, Count of the whole table, the row's RecordId;
//   - the caller keeps its ReadIsolation and filters after the call; the same into another codeunit and straight from the test.
// BC versions: 27.5, 28.5, 29.0
table 82010 "BTD Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Batch; Code[10]) { }
        field(3; Kind; Code[10]) { }
        field(4; Qty; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    procedure CheckRestrictions()
    begin
        OnCheckRestrictions();
    end;

    [IntegrationEvent(true, false)]
    local procedure OnCheckRestrictions()
    begin
    end;
}

codeunit 82011 "BTD Poster"
{
    procedure Post(var Source: Record "BTD Line"; Iso: Text; WithFilters: Boolean; ToOther: Boolean)
    var
        Line: Record "BTD Line";
        Other: Codeunit "BTD Other";
        Log: Codeunit "BTD Log";
    begin
        Line.Copy(Source);
        Line.SetAutoCalcFields();
        case Iso of
            'UpdLock':
                Line.ReadIsolation := IsolationLevel::UpdLock;
            'ReadCommitted':
                Line.ReadIsolation := IsolationLevel::ReadCommitted;
            'RepeatableRead':
                Line.ReadIsolation := IsolationLevel::RepeatableRead;
            'ReadUncommitted':
                Line.ReadIsolation := IsolationLevel::ReadUncommitted;
            'LockTable':
                Line.LockTable();
        end;
        if WithFilters then begin
            Line.SetRange(Batch, 'B1');
            Line.SetRange(Kind, 'K1');
        end;
        Line.FindFirst();
        Log.Put('caller', Log.Describe(Line));
        if ToOther then
            Other.Take(Line)
        else
            PostSumLine(Line);
        Log.Put('caller after', Log.Describe(Line));
    end;

    local procedure PostSumLine(Copy: Record "BTD Line")
    var
        Log: Codeunit "BTD Log";
    begin
        Log.ReadCopy(Copy);
    end;
}

codeunit 82012 "BTD Other"
{
    procedure Take(Copy: Record "BTD Line")
    var
        Log: Codeunit "BTD Log";
    begin
        Log.ReadCopy(Copy);
    end;
}

codeunit 82013 "BTD Subscriber"
{
    [EventSubscriber(ObjectType::Table, Database::"BTD Line", 'OnCheckRestrictions', '', false, false)]
    local procedure HandleCheck(var Sender: Record "BTD Line")
    var
        Log: Codeunit "BTD Log";
        V: Variant;
    begin
        V := Sender;
        Log.Put('sender ref', Log.DescribeVariant(V));
    end;
}

codeunit 82014 "BTD Log"
{
    SingleInstance = true;

    var
        Entries: Dictionary of [Text, Text];

    procedure Put(Slot: Text; Value: Text)
    begin
        Entries.Set(Slot, Value);
    end;

    procedure Take(Slot: Text): Text
    var
        Value: Text;
    begin
        if not Entries.Get(Slot, Value) then
            exit('(not called)');
        exit(Value);
    end;

    procedure Reset()
    begin
        Clear(Entries);
    end;

    procedure ReadCopy(var Copy: Record "BTD Line")
    var
        V: Variant;
    begin
        Put('copy', Describe(Copy));
        ByVar(Copy);
        V := Copy;
        Put('ref', DescribeVariant(V));
        Copy.CheckRestrictions();
    end;

    local procedure ByVar(var Copy: Record "BTD Line")
    begin
        Put('by var', Describe(Copy));
    end;

    procedure DescribeVariant(V: Variant): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(V);
        exit(StrSubstNo('iso=%1 f={%2} n=%3 rid=%4 view=%5', RecRef.ReadIsolation, RecRef.GetFilters(), RecRef.Count(),
            Format(RecRef.RecordId()), RecRef.GetView()));
    end;

    procedure Describe(var R: Record "BTD Line"): Text
    var
        G: Integer;
        Grp: Integer;
        F: Text;
        Res: Text;
    begin
        Grp := R.FilterGroup();
        Res := StrSubstNo('iso=%1 temp=%2', R.ReadIsolation, R.IsTemporary());
        for G := -1 to 6 do begin
            R.FilterGroup(G);
            F := R.GetFilters();
            if F <> '' then
                Res += StrSubstNo(' g%1={%2}', G, F);
        end;
        R.FilterGroup(Grp);
        Res += StrSubstNo(' grp=%1 n=%2 key=%3 asc=%4', Grp, R.Count(), R.CurrentKey(), R.Ascending());
        Res += StrSubstNo(' id=%1 batch=%2 kind=%3 qty=%4', R.Id, R.Batch, R.Kind, R.Qty);
        exit(Res + ' view=' + R.GetView());
    end;
}

codeunit 82015 "BTD Read Isolation Tests"
{
    Subtype = Test;

    local procedure Setup()
    var
        L: Record "BTD Line";
        Log: Codeunit "BTD Log";
    begin
        Log.Reset();
        L.DeleteAll();
        AddLine(1, 'B2', 'K1', 1);
        AddLine(2, 'B1', 'K2', 2);
        AddLine(3, 'B1', 'K1', 3);
        AddLine(4, 'B1', 'K1', 4);
    end;

    local procedure AddLine(NewId: Integer; NewBatch: Code[10]; NewKind: Code[10]; NewQty: Decimal)
    var
        L: Record "BTD Line";
    begin
        L.Id := NewId;
        L.Batch := NewBatch;
        L.Kind := NewKind;
        L.Qty := NewQty;
        L.Insert(false);
    end;

    local procedure ObserveAll(var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "BTD Log";
    begin
        Observer.Observe('caller', Log.Take('caller'));
        Observer.Observe('copy', Log.Take('copy'));
        Observer.Observe('by var', Log.Take('by var'));
        Observer.Observe('ref', Log.Take('ref'));
        Observer.Observe('sender ref', Log.Take('sender ref'));
        Observer.Observe('caller after', Log.Take('caller after'));
    end;

    local procedure RunCell(var Observer: Codeunit "Probe Observer"; Iso: Text; WithFilters: Boolean; ToOther: Boolean)
    var
        Source: Record "BTD Line";
        Poster: Codeunit "BTD Poster";
    begin
        Setup();
        Poster.Post(Source, Iso, WithFilters, ToOther);
        ObserveAll(Observer);
    end;

    [Test]
    procedure UpdLock_CopyAutoCalc_TwoFilters_OwnLocal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell(Observer, 'UpdLock', true, false);
        Observer.Expect('caller', 'iso=UpdLock temp=No g0={Batch: B1, Kind: K1} grp=0 n=2 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id) WHERE(Batch=FILTER(B1),Kind=FILTER(K1))');
        Observer.Expect('copy', 'iso=Default temp=No grp=0 n=4 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('by var', 'iso=Default temp=No grp=0 n=4 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('ref', 'iso=Default f={} n=4 rid=BTD Line: 3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('sender ref', 'iso=Default f={} n=4 rid=BTD Line: 3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'iso=UpdLock temp=No g0={Batch: B1, Kind: K1} grp=0 n=2 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id) WHERE(Batch=FILTER(B1),Kind=FILTER(K1))');
        Observer.Verify();
    end;

    [Test]
    procedure UpdLock_CopyAutoCalc_NoFilters_OwnLocal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell(Observer, 'UpdLock', false, false);
        Observer.Expect('caller', 'iso=UpdLock temp=No grp=0 n=4 key=Id asc=Yes id=1 batch=B2 kind=K1 qty=1 view=VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'iso=Default temp=No grp=0 n=4 key=Id asc=Yes id=1 batch=B2 kind=K1 qty=1 view=VERSION(1) SORTING(Id)');
        Observer.Expect('by var', 'iso=Default temp=No grp=0 n=4 key=Id asc=Yes id=1 batch=B2 kind=K1 qty=1 view=VERSION(1) SORTING(Id)');
        Observer.Expect('ref', 'iso=Default f={} n=4 rid=BTD Line: 1 view=VERSION(1) SORTING(Id)');
        Observer.Expect('sender ref', 'iso=Default f={} n=4 rid=BTD Line: 1 view=VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'iso=UpdLock temp=No grp=0 n=4 key=Id asc=Yes id=1 batch=B2 kind=K1 qty=1 view=VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure UpdLock_CopyAutoCalc_TwoFilters_OtherCodeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell(Observer, 'UpdLock', true, true);
        Observer.Expect('caller', 'iso=UpdLock temp=No g0={Batch: B1, Kind: K1} grp=0 n=2 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id) WHERE(Batch=FILTER(B1),Kind=FILTER(K1))');
        Observer.Expect('copy', 'iso=Default temp=No grp=0 n=4 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('by var', 'iso=Default temp=No grp=0 n=4 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('ref', 'iso=Default f={} n=4 rid=BTD Line: 3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('sender ref', 'iso=Default f={} n=4 rid=BTD Line: 3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'iso=UpdLock temp=No g0={Batch: B1, Kind: K1} grp=0 n=2 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id) WHERE(Batch=FILTER(B1),Kind=FILTER(K1))');
        Observer.Verify();
    end;

    [Test]
    procedure ReadCommitted_TwoFilters_OwnLocal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell(Observer, 'ReadCommitted', true, false);
        Observer.Expect('caller', 'iso=ReadCommitted temp=No g0={Batch: B1, Kind: K1} grp=0 n=2 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id) WHERE(Batch=FILTER(B1),Kind=FILTER(K1))');
        Observer.Expect('copy', 'iso=Default temp=No grp=0 n=4 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('by var', 'iso=Default temp=No grp=0 n=4 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('ref', 'iso=Default f={} n=4 rid=BTD Line: 3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('sender ref', 'iso=Default f={} n=4 rid=BTD Line: 3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'iso=ReadCommitted temp=No g0={Batch: B1, Kind: K1} grp=0 n=2 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id) WHERE(Batch=FILTER(B1),Kind=FILTER(K1))');
        Observer.Verify();
    end;

    [Test]
    procedure RepeatableRead_TwoFilters_OwnLocal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell(Observer, 'RepeatableRead', true, false);
        Observer.Expect('caller', 'iso=RepeatableRead temp=No g0={Batch: B1, Kind: K1} grp=0 n=2 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id) WHERE(Batch=FILTER(B1),Kind=FILTER(K1))');
        Observer.Expect('copy', 'iso=Default temp=No grp=0 n=4 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('by var', 'iso=Default temp=No grp=0 n=4 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('ref', 'iso=Default f={} n=4 rid=BTD Line: 3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('sender ref', 'iso=Default f={} n=4 rid=BTD Line: 3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'iso=RepeatableRead temp=No g0={Batch: B1, Kind: K1} grp=0 n=2 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id) WHERE(Batch=FILTER(B1),Kind=FILTER(K1))');
        Observer.Verify();
    end;

    [Test]
    procedure ReadUncommitted_TwoFilters_OwnLocal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell(Observer, 'ReadUncommitted', true, false);
        Observer.Expect('caller', 'iso=ReadUncommitted temp=No g0={Batch: B1, Kind: K1} grp=0 n=2 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id) WHERE(Batch=FILTER(B1),Kind=FILTER(K1))');
        Observer.Expect('copy', 'iso=Default temp=No grp=0 n=4 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('by var', 'iso=Default temp=No grp=0 n=4 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('ref', 'iso=Default f={} n=4 rid=BTD Line: 3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('sender ref', 'iso=Default f={} n=4 rid=BTD Line: 3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'iso=ReadUncommitted temp=No g0={Batch: B1, Kind: K1} grp=0 n=2 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id) WHERE(Batch=FILTER(B1),Kind=FILTER(K1))');
        Observer.Verify();
    end;

    [Test]
    procedure LockTable_TwoFilters_OwnLocal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunCell(Observer, 'LockTable', true, false);
        Observer.Expect('caller', 'iso=Default temp=No g0={Batch: B1, Kind: K1} grp=0 n=2 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id) WHERE(Batch=FILTER(B1),Kind=FILTER(K1))');
        Observer.Expect('copy', 'iso=Default temp=No grp=0 n=4 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('by var', 'iso=Default temp=No grp=0 n=4 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('ref', 'iso=Default f={} n=4 rid=BTD Line: 3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('sender ref', 'iso=Default f={} n=4 rid=BTD Line: 3 view=VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'iso=Default temp=No g0={Batch: B1, Kind: K1} grp=0 n=2 key=Id asc=Yes id=3 batch=B1 kind=K1 qty=3 view=VERSION(1) SORTING(Id) WHERE(Batch=FILTER(B1),Kind=FILTER(K1))');
        Observer.Verify();
    end;

    [Test]
    procedure UpdLock_TestRecordStraightToCodeunit()
    var
        L: Record "BTD Line";
        Other: Codeunit "BTD Other";
        Log: Codeunit "BTD Log";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        L.ReadIsolation := IsolationLevel::UpdLock;
        L.SetRange(Batch, 'B1');
        L.FindFirst();
        Log.Put('caller', Log.Describe(L));
        Other.Take(L);
        Log.Put('caller after', Log.Describe(L));
        ObserveAll(Observer);
        Observer.Expect('caller', 'iso=UpdLock temp=No g0={Batch: B1} grp=0 n=3 key=Id asc=Yes id=2 batch=B1 kind=K2 qty=2 view=VERSION(1) SORTING(Id) WHERE(Batch=FILTER(B1))');
        Observer.Expect('copy', 'iso=Default temp=No grp=0 n=4 key=Id asc=Yes id=2 batch=B1 kind=K2 qty=2 view=VERSION(1) SORTING(Id)');
        Observer.Expect('by var', 'iso=Default temp=No grp=0 n=4 key=Id asc=Yes id=2 batch=B1 kind=K2 qty=2 view=VERSION(1) SORTING(Id)');
        Observer.Expect('ref', 'iso=Default f={} n=4 rid=BTD Line: 2 view=VERSION(1) SORTING(Id)');
        Observer.Expect('sender ref', 'iso=Default f={} n=4 rid=BTD Line: 2 view=VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'iso=UpdLock temp=No g0={Batch: B1} grp=0 n=3 key=Id asc=Yes id=2 batch=B1 kind=K2 qty=2 view=VERSION(1) SORTING(Id) WHERE(Batch=FILTER(B1))');
        Observer.Verify();
    end;
}
