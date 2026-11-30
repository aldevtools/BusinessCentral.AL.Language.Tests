// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-gettable-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 82000..82005 (BTC Head, BTC Line, BTC Publisher, BTC Subscriber,
//   BTC Log, BTC Four Param Event Tests)
// local object: the four-parameter integration event, the loop record handed to it and the subscriber's RecordRef are what is
//   under test.
// Probe (al-runner issue 8973, group C): an IntegrationEvent(false, false) with four parameters (a var Record, then three Records by
//   value of two tables) raised inside a FindSet loop: the by-value line is the loop record with two filters in group 0, the
//   header comes from Get. The subscriber takes all four and calls RecordRef.GetTable on the by-value line. The shape of Base
//   Application's codeunits 86 and 87 (OnAfterInsertSalesOrderLine) with codeunit 1173's subscriber. ByValueEventView.al and
//   ByValueSubscriberView.al measured events with one record parameter, or an Integer and a record. Cells:
//   - the issue's shape: RecordRef.GetTable(line) (and of the header) in the four-parameter subscriber;
//   - the line through a Variant to RecordRef.GetTable;
//   - a second subscriber that takes only the by-value line;
//   - the loop record on a declared secondary key, descending, with a filter in group 2 next to the group 0 filters;
//   - the header read by Get while it holds a group 0 filter.
//   The loop visits two lines; each reading is kept from the last line (the last raise wins). Readings in the subscriber: line and
//   head (the by-value records: filter group, filters of groups -1 to 6, Count, key, order, fields, GetView), ref line and ref head
//   (the RecordRef: Number, IsTemporary, GetFilters, Count, KeyIndex, GetView, the Line No. field, RecordId), var line (the var
//   parameter's fields); after the loop the publisher's own loop record (caller).
// Facts (observed on a local BC 29.0 W1 Linux container; 27.5 and 28.5 by the local observe runs and the corpus CI):
//   - the by-value line and header have the view of a fresh record (no filter in groups -1 to 6, filter group 0, the primary key,
//     ascending, Count of the whole table) and the fields of the loop's current row and of the header read by Get;
//   - RecordRef.GetTable of each (directly or through a Variant) gives the same: not temporary, no filters, Count of the whole table,
//     key index 1, the row's field values and RecordId;
//   - the same with four parameters or a subscriber that takes only the line, with a secondary key read descending and a group 2
//     filter on the loop record, and with a header read by Get under a filter; the publisher's loop record keeps its view.
// BC versions: 27.5, 28.5, 29.0
table 82000 "BTC Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Kind; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 82001 "BTC Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Kind; Code[10]) { }
        field(4; Qty; Decimal) { }
    }

    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
        key(ByKind; Kind, "Line No.") { }
    }
}

codeunit 82002 "BTC Publisher"
{
    procedure CopyLines(FromNo: Code[10]; ToNo: Code[10]; Shape: Text)
    var
        FromHead: Record "BTC Head";
        ToHead: Record "BTC Head";
        FromLine: Record "BTC Line";
        ToLine: Record "BTC Line";
        Log: Codeunit "BTC Log";
    begin
        if Shape = 'filtered head' then
            FromHead.SetRange(Kind, 'H');
        FromHead.Get(FromNo);
        ToHead.Get(ToNo);
        if Shape = 'rich' then begin
            FromLine.SetCurrentKey(Kind, "Line No.");
            FromLine.Ascending(false);
            FromLine.FilterGroup(2);
            FromLine.SetFilter(Qty, '>0');
            FromLine.FilterGroup(0);
        end;
        FromLine.SetRange("Doc No.", FromNo);
        FromLine.SetRange(Kind, 'K1');
        if FromLine.FindSet() then
            repeat
                ToLine.Init();
                ToLine."Doc No." := ToNo;
                ToLine."Line No." := FromLine."Line No.";
                ToLine.Kind := FromLine.Kind;
                ToLine.Qty := FromLine.Qty;
                ToLine.Insert(false);
                OnAfterInsertLine(ToLine, ToHead, FromLine, FromHead);
            until FromLine.Next() = 0;
        Log.Put('caller', Log.DescribeLine(FromLine));
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterInsertLine(var ToLine: Record "BTC Line"; ToHead: Record "BTC Head"; FromLine: Record "BTC Line"; FromHead: Record "BTC Head")
    begin
    end;
}

codeunit 82003 "BTC Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BTC Publisher", 'OnAfterInsertLine', '', false, false)]
    local procedure HandleFour(var ToLine: Record "BTC Line"; ToHead: Record "BTC Head"; FromLine: Record "BTC Line"; FromHead: Record "BTC Head")
    var
        RecRef: RecordRef;
        HeadRef: RecordRef;
        V: Variant;
        Log: Codeunit "BTC Log";
    begin
        case Log.Mode() of
            'four':
                RecRef.GetTable(FromLine);
            'variant':
                begin
                    V := FromLine;
                    RecRef.GetTable(V);
                end;
            else
                exit;
        end;
        Log.Put('line', Log.DescribeLine(FromLine));
        Log.Put('head', Log.DescribeHead(FromHead));
        Log.Put('ref line', Log.DescribeRef(RecRef));
        HeadRef.GetTable(FromHead);
        Log.Put('ref head', Log.DescribeRef(HeadRef));
        Log.Put('var line', StrSubstNo('%1/%2 %3', ToLine."Doc No.", ToLine."Line No.", ToLine.Qty));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BTC Publisher", 'OnAfterInsertLine', '', false, false)]
    local procedure HandleLineOnly(FromLine: Record "BTC Line")
    var
        RecRef: RecordRef;
        Log: Codeunit "BTC Log";
    begin
        if Log.Mode() <> 'line only' then
            exit;
        RecRef.GetTable(FromLine);
        Log.Put('line', Log.DescribeLine(FromLine));
        Log.Put('ref line', Log.DescribeRef(RecRef));
    end;
}

codeunit 82004 "BTC Log"
{
    SingleInstance = true;

    var
        Entries: Dictionary of [Text, Text];
        CurrentMode: Text;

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

    procedure Reset(NewMode: Text)
    begin
        Clear(Entries);
        CurrentMode := NewMode;
    end;

    procedure Mode(): Text
    begin
        exit(CurrentMode);
    end;

    procedure DescribeLine(var R: Record "BTC Line"): Text
    var
        G: Integer;
        Grp: Integer;
        F: Text;
        Res: Text;
    begin
        Grp := R.FilterGroup();
        Res := 'temp=' + Format(R.IsTemporary());
        for G := -1 to 6 do begin
            R.FilterGroup(G);
            F := R.GetFilters();
            if F <> '' then
                Res += StrSubstNo(' g%1={%2}', G, F);
        end;
        R.FilterGroup(Grp);
        Res += StrSubstNo(' grp=%1 n=%2 key=%3 asc=%4', Grp, R.Count(), R.CurrentKey(), R.Ascending());
        Res += StrSubstNo(' row=%1/%2 kind=%3 qty=%4', R."Doc No.", R."Line No.", R.Kind, R.Qty);
        exit(Res + ' view=' + R.GetView());
    end;

    procedure DescribeHead(var R: Record "BTC Head"): Text
    var
        G: Integer;
        Grp: Integer;
        F: Text;
        Res: Text;
    begin
        Grp := R.FilterGroup();
        Res := 'temp=' + Format(R.IsTemporary());
        for G := -1 to 6 do begin
            R.FilterGroup(G);
            F := R.GetFilters();
            if F <> '' then
                Res += StrSubstNo(' g%1={%2}', G, F);
        end;
        R.FilterGroup(Grp);
        Res += StrSubstNo(' grp=%1 n=%2 key=%3 asc=%4 no=%5 kind=%6', Grp, R.Count(), R.CurrentKey(), R.Ascending(), R."No.", R.Kind);
        exit(Res + ' view=' + R.GetView());
    end;

    procedure DescribeRef(var RecRef: RecordRef): Text
    begin
        exit(StrSubstNo('no=%1 temp=%2 f={%3} n=%4 keyidx=%5 field2=%6 rid=%7 view=%8', RecRef.Number(), RecRef.IsTemporary(),
            RecRef.GetFilters(), RecRef.Count(), RecRef.CurrentKeyIndex(), RecRef.Field(2).Value(), Format(RecRef.RecordId()), RecRef.GetView()));
    end;
}

codeunit 82005 "BTC Four Param Event Tests"
{
    Subtype = Test;

    local procedure Setup(NewMode: Text)
    var
        H: Record "BTC Head";
        L: Record "BTC Line";
        Log: Codeunit "BTC Log";
    begin
        Log.Reset(NewMode);
        H.DeleteAll();
        L.DeleteAll();
        H."No." := 'B1';
        H.Kind := 'H';
        H.Insert(false);
        H."No." := 'O1';
        H.Kind := 'O';
        H.Insert(false);
        AddLine('B1', 10000, 'K1', 2);
        AddLine('B1', 20000, 'K2', 3);
        AddLine('B1', 30000, 'K1', 4);
        AddLine('B2', 10000, 'K1', 5);
    end;

    local procedure AddLine(DocNo: Code[10]; LineNo: Integer; NewKind: Code[10]; NewQty: Decimal)
    var
        L: Record "BTC Line";
    begin
        L."Doc No." := DocNo;
        L."Line No." := LineNo;
        L.Kind := NewKind;
        L.Qty := NewQty;
        L.Insert(false);
    end;

    local procedure ObserveAll(var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "BTC Log";
    begin
        Observer.Observe('line', Log.Take('line'));
        Observer.Observe('head', Log.Take('head'));
        Observer.Observe('ref line', Log.Take('ref line'));
        Observer.Observe('ref head', Log.Take('ref head'));
        Observer.Observe('var line', Log.Take('var line'));
        Observer.Observe('caller', Log.Take('caller'));
    end;

    [Test]
    procedure FourParams_LoopLine_GetTable()
    var
        Publisher: Codeunit "BTC Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        Setup('four');
        Publisher.CopyLines('B1', 'O1', 'plain');
        ObserveAll(Observer);
        Observer.Expect('line', 'temp=No grp=0 n=6 key=Doc No.,Line No. asc=Yes row=B1/30000 kind=K1 qty=4 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('head', 'temp=No grp=0 n=2 key=No. asc=Yes no=B1 kind=H view=VERSION(1) SORTING(No.)');
        Observer.Expect('ref line', 'no=82001 temp=No f={} n=6 keyidx=1 field2=30000 rid=BTC Line: B1,30000 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('ref head', 'no=82000 temp=No f={} n=2 keyidx=1 field2=H rid=BTC Head: B1 view=VERSION(1) SORTING(No.)');
        Observer.Expect('var line', 'O1/30000 4');
        Observer.Expect('caller', 'temp=No g0={Doc No.: B1, Kind: K1} grp=0 n=2 key=Doc No.,Line No. asc=Yes row=B1/30000 kind=K1 qty=4 view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(B1),Kind=FILTER(K1))');
        Observer.Verify();
    end;

    [Test]
    procedure FourParams_LoopLine_VariantGetTable()
    var
        Publisher: Codeunit "BTC Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        Setup('variant');
        Publisher.CopyLines('B1', 'O1', 'plain');
        ObserveAll(Observer);
        Observer.Expect('line', 'temp=No grp=0 n=6 key=Doc No.,Line No. asc=Yes row=B1/30000 kind=K1 qty=4 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('head', 'temp=No grp=0 n=2 key=No. asc=Yes no=B1 kind=H view=VERSION(1) SORTING(No.)');
        Observer.Expect('ref line', 'no=82001 temp=No f={} n=6 keyidx=1 field2=30000 rid=BTC Line: B1,30000 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('ref head', 'no=82000 temp=No f={} n=2 keyidx=1 field2=H rid=BTC Head: B1 view=VERSION(1) SORTING(No.)');
        Observer.Expect('var line', 'O1/30000 4');
        Observer.Expect('caller', 'temp=No g0={Doc No.: B1, Kind: K1} grp=0 n=2 key=Doc No.,Line No. asc=Yes row=B1/30000 kind=K1 qty=4 view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(B1),Kind=FILTER(K1))');
        Observer.Verify();
    end;

    [Test]
    procedure LineOnlySubscriber_LoopLine_GetTable()
    var
        Publisher: Codeunit "BTC Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        Setup('line only');
        Publisher.CopyLines('B1', 'O1', 'plain');
        ObserveAll(Observer);
        Observer.Expect('line', 'temp=No grp=0 n=6 key=Doc No.,Line No. asc=Yes row=B1/30000 kind=K1 qty=4 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('head', '(not called)');
        Observer.Expect('ref line', 'no=82001 temp=No f={} n=6 keyidx=1 field2=30000 rid=BTC Line: B1,30000 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('ref head', '(not called)');
        Observer.Expect('var line', '(not called)');
        Observer.Expect('caller', 'temp=No g0={Doc No.: B1, Kind: K1} grp=0 n=2 key=Doc No.,Line No. asc=Yes row=B1/30000 kind=K1 qty=4 view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(B1),Kind=FILTER(K1))');
        Observer.Verify();
    end;

    [Test]
    procedure FourParams_RichLoopView_GetTable()
    var
        Publisher: Codeunit "BTC Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        Setup('four');
        Publisher.CopyLines('B1', 'O1', 'rich');
        ObserveAll(Observer);
        Observer.Expect('line', 'temp=No grp=0 n=6 key=Doc No.,Line No. asc=Yes row=B1/10000 kind=K1 qty=2 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('head', 'temp=No grp=0 n=2 key=No. asc=Yes no=B1 kind=H view=VERSION(1) SORTING(No.)');
        Observer.Expect('ref line', 'no=82001 temp=No f={} n=6 keyidx=1 field2=10000 rid=BTC Line: B1,10000 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('ref head', 'no=82000 temp=No f={} n=2 keyidx=1 field2=H rid=BTC Head: B1 view=VERSION(1) SORTING(No.)');
        Observer.Expect('var line', 'O1/10000 2');
        Observer.Expect('caller', 'temp=No g0={Doc No.: B1, Kind: K1} g2={Qty: >0} grp=0 n=2 key=Kind,Line No. asc=No row=B1/10000 kind=K1 qty=2 view=VERSION(1) SORTING(Kind,Line No.) ORDER(Descending) WHERE(Doc No.=FILTER(B1),Kind=FILTER(K1))');
        Observer.Verify();
    end;

    [Test]
    procedure FourParams_FilteredHeadGet_GetTable()
    var
        Publisher: Codeunit "BTC Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        Setup('four');
        Publisher.CopyLines('B1', 'O1', 'filtered head');
        ObserveAll(Observer);
        Observer.Expect('line', 'temp=No grp=0 n=6 key=Doc No.,Line No. asc=Yes row=B1/30000 kind=K1 qty=4 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('head', 'temp=No grp=0 n=2 key=No. asc=Yes no=B1 kind=H view=VERSION(1) SORTING(No.)');
        Observer.Expect('ref line', 'no=82001 temp=No f={} n=6 keyidx=1 field2=30000 rid=BTC Line: B1,30000 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('ref head', 'no=82000 temp=No f={} n=2 keyidx=1 field2=H rid=BTC Head: B1 view=VERSION(1) SORTING(No.)');
        Observer.Expect('var line', 'O1/30000 4');
        Observer.Expect('caller', 'temp=No g0={Doc No.: B1, Kind: K1} grp=0 n=2 key=Doc No.,Line No. asc=Yes row=B1/30000 kind=K1 qty=4 view=VERSION(1) SORTING(Doc No.,Line No.) WHERE(Doc No.=FILTER(B1),Kind=FILTER(K1))');
        Observer.Verify();
    end;
}
