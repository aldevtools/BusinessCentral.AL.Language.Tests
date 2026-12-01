// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-copy-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 82030..82035 (BTS Line, BTS Head, BTS Poster, BTS Subscriber, BTS Log,
//   BTS Temp Hop Event Tests)
// local object: the poster codeunit's own local procedure that takes a temporary record by value into a parameter that is not
//   temporary, the events it raises with that parameter and the subscriber's RecordRef copy are what is under test.
// Probe (al-runner issue 8973, shape 2, the Quality Management tests): a codeunit holds a temporary line on an ad hoc key (fields no
//   key declares), reads it with FindSet, hands it by var to a procedure, which hands it by value to its own local procedure
//   (hand-off 1: the parameter is not declared temporary); that procedure raises an event with its by-value parameter (hand-off 2).
//   The subscriber puts its record in a Variant, RecordRef.GetTable, then copies it into a temporary RecordRef (Open(no, true),
//   Copy(Ref, false), Insert(false)). The shape of Base Application's codeunit 80 PostItemTrackingLine and OnBeforePostItemTrackingLine
//   with codeunit 20411's subscriber. Corpus pull request 1691 measured hand-off 1 from a test codeunit to another codeunit's
//   procedure; this file measures it inside one codeunit, and hand-off 2. Cells:
//   - ad hoc key, an IntegrationEvent(false, false) with one parameter; the same on the primary key (control);
//   - ad hoc key, no event (hand-off 1 alone);
//   - ad hoc key, an IntegrationEvent(true, false) with ten parameters of the Sales-Post shape (Record, Record, var temporary
//     Record, Boolean, var Boolean, var Integer, var Decimal, var Decimal, Record, Record);
//   - ad hoc key, a subscriber with SkipOnMissingLicense and SkipOnMissingPermission true;
//   - the temporary record also holding a group 0 filter on Kind (the ad hoc key field) and a group 2 filter on Qty.
//   The database holds rows of the same table with other values than the temporary rows. Readings: hop1 (the local procedure's
//   by-value parameter: IsTemporary, filter group, filters of groups -1 to 6, Count, key, order, fields, GetView), sub (the
//   subscriber's record), ref (the RecordRef after GetTable: IsTemporary, GetFilters, Count, GetView), tempref (the temporary
//   RecordRef after Copy and Insert: IsTemporary, GetFilters, Count, GetView, the inserted Line No.). The last loop row wins.
// Facts (observed on a local BC 29.0 W1 Linux container; 27.5 and 28.5 by the local observe runs and the corpus CI):
//   - hand-off 1 (the codeunit's own local procedure): the parameter is not temporary, has the primary key (not the ad hoc key),
//     ascending, no filter in groups -1 to 6 (also when the temporary record had a group 0 and a group 2 filter), Count of the
//     database rows (3), and the field values of the temporary loop row;
//   - hand-off 2 (the subscriber, one or ten parameters, IncludeSender, SkipOnMissing true or false): the same view and values;
//   - RecordRef.GetTable through a Variant: not temporary, no filters, Count 3, primary key; the temporary RecordRef after
//     Copy(Ref, false) and Insert(false): temporary, no filters, Count 1, the inserted row's Line No., primary key.
// BC versions: 27.5, 28.5, 29.0
table 82030 "BTS Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Kind; Option) { OptionMembers = A,B,C; }
        field(4; Qty; Decimal) { }
    }

    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }
}

table 82031 "BTS Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 82032 "BTS Poster"
{
    procedure Run(Shape: Text; AdHoc: Boolean)
    var
        TempLine: Record "BTS Line" temporary;
    begin
        AddTemp(TempLine, 10000, TempLine.Kind::B, 7);
        AddTemp(TempLine, 20000, TempLine.Kind::A, 8);
        if AdHoc then
            TempLine.SetCurrentKey(Kind, "Line No.");
        if Shape = 'rich' then begin
            TempLine.SetRange(Kind, TempLine.Kind::A, TempLine.Kind::B);
            TempLine.FilterGroup(2);
            TempLine.SetFilter(Qty, '>0');
            TempLine.FilterGroup(0);
        end;
        if TempLine.FindSet() then
            repeat
                PostLine(TempLine, Shape);
            until TempLine.Next() = 0;
    end;

    local procedure AddTemp(var TempLine: Record "BTS Line" temporary; LineNo: Integer; NewKind: Integer; NewQty: Decimal)
    begin
        TempLine."Doc No." := 'T1';
        TempLine."Line No." := LineNo;
        TempLine.Kind := NewKind;
        TempLine.Qty := NewQty;
        TempLine.Insert(false);
    end;

    local procedure PostLine(var Line: Record "BTS Line"; Shape: Text)
    var
        Head: Record "BTS Head";
    begin
        Head."No." := 'H1';
        PostTracking(Head, Line, Shape);
    end;

    local procedure PostTracking(Head: Record "BTS Head"; Line: Record "BTS Line"; Shape: Text)
    var
        TempOther: Record "BTS Line" temporary;
        Log: Codeunit "BTS Log";
        Flag: Boolean;
        Cnt: Integer;
        Amt1: Decimal;
        Amt2: Decimal;
    begin
        Log.Put('hop1', Log.Describe(Line));
        case Shape of
            'one', 'rich':
                OnOne(Line);
            'ten':
                OnTen(Head, Line, TempOther, true, Flag, Cnt, Amt1, Amt2, Head, Head);
            'skip':
                OnOneSkip(Line);
        end;
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOne(Line: Record "BTS Line")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOneSkip(Line: Record "BTS Line")
    begin
    end;

    [IntegrationEvent(true, false)]
    local procedure OnTen(Head: Record "BTS Head"; Line: Record "BTS Line"; var TempOther: Record "BTS Line" temporary; Flag: Boolean; var Flag2: Boolean; var Cnt: Integer; var Amt1: Decimal; var Amt2: Decimal; Head2: Record "BTS Head"; Head3: Record "BTS Head")
    begin
    end;
}

codeunit 82033 "BTS Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BTS Poster", 'OnOne', '', false, false)]
    local procedure HandleOne(Line: Record "BTS Line")
    var
        Log: Codeunit "BTS Log";
    begin
        Log.ReadSub(Line);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BTS Poster", 'OnOneSkip', '', true, true)]
    local procedure HandleOneSkip(Line: Record "BTS Line")
    var
        Log: Codeunit "BTS Log";
    begin
        Log.ReadSub(Line);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"BTS Poster", 'OnTen', '', true, true)]
    local procedure HandleTen(var Sender: Codeunit "BTS Poster"; Head: Record "BTS Head"; Line: Record "BTS Line"; var TempOther: Record "BTS Line" temporary; Flag: Boolean; var Flag2: Boolean; var Cnt: Integer; var Amt1: Decimal; var Amt2: Decimal; Head2: Record "BTS Head"; Head3: Record "BTS Head")
    var
        Log: Codeunit "BTS Log";
    begin
        Log.ReadSub(Line);
    end;
}

codeunit 82034 "BTS Log"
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

    procedure ReadSub(var Line: Record "BTS Line")
    var
        RecRef: RecordRef;
        TempRef: RecordRef;
        V: Variant;
    begin
        Put('sub', Describe(Line));
        V := Line;
        RecRef.GetTable(V);
        Put('ref', StrSubstNo('temp=%1 f={%2} n=%3 view=%4', RecRef.IsTemporary(), RecRef.GetFilters(), RecRef.Count(), RecRef.GetView()));
        TempRef.Open(RecRef.Number(), true);
        TempRef.Copy(RecRef, false);
        TempRef.Insert(false);
        Put('tempref', StrSubstNo('temp=%1 f={%2} n=%3 line=%4 view=%5', TempRef.IsTemporary(), TempRef.GetFilters(), TempRef.Count(),
            TempRef.Field(2).Value(), TempRef.GetView()));
    end;

    procedure Describe(var R: Record "BTS Line"): Text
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
}

codeunit 82035 "BTS Temp Hop Event Tests"
{
    Subtype = Test;

    local procedure Setup()
    var
        L: Record "BTS Line";
        Log: Codeunit "BTS Log";
    begin
        Log.Reset();
        L.DeleteAll();
        L."Doc No." := 'D1';
        L."Line No." := 10000;
        L.Kind := L.Kind::C;
        L.Qty := 1;
        L.Insert(false);
        L."Line No." := 30000;
        L.Insert(false);
        L."Line No." := 40000;
        L.Insert(false);
    end;

    local procedure ObserveAll(var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "BTS Log";
    begin
        Observer.Observe('hop1', Log.Take('hop1'));
        Observer.Observe('sub', Log.Take('sub'));
        Observer.Observe('ref', Log.Take('ref'));
        Observer.Observe('tempref', Log.Take('tempref'));
    end;

    [Test]
    procedure TempHop_AdHocKey_ThenRaise_OneParam()
    var
        Poster: Codeunit "BTS Poster";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        Poster.Run('one', true);
        ObserveAll(Observer);
        Observer.Expect('hop1', 'temp=No grp=0 n=3 key=Doc No.,Line No. asc=Yes row=T1/10000 kind=B qty=7 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('sub', 'temp=No grp=0 n=3 key=Doc No.,Line No. asc=Yes row=T1/10000 kind=B qty=7 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('ref', 'temp=No f={} n=3 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('tempref', 'temp=Yes f={} n=1 line=10000 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Verify();
    end;

    [Test]
    procedure TempHop_PrimaryKey_ThenRaise_OneParam()
    var
        Poster: Codeunit "BTS Poster";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        Poster.Run('one', false);
        ObserveAll(Observer);
        Observer.Expect('hop1', 'temp=No grp=0 n=3 key=Doc No.,Line No. asc=Yes row=T1/20000 kind=A qty=8 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('sub', 'temp=No grp=0 n=3 key=Doc No.,Line No. asc=Yes row=T1/20000 kind=A qty=8 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('ref', 'temp=No f={} n=3 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('tempref', 'temp=Yes f={} n=1 line=20000 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Verify();
    end;

    [Test]
    procedure TempHop_AdHocKey_NoEvent()
    var
        Poster: Codeunit "BTS Poster";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        Poster.Run('none', true);
        ObserveAll(Observer);
        Observer.Expect('hop1', 'temp=No grp=0 n=3 key=Doc No.,Line No. asc=Yes row=T1/10000 kind=B qty=7 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('sub', '(not called)');
        Observer.Expect('ref', '(not called)');
        Observer.Expect('tempref', '(not called)');
        Observer.Verify();
    end;

    [Test]
    procedure TempHop_AdHocKey_ThenRaise_IncludeSender_TenParams()
    var
        Poster: Codeunit "BTS Poster";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        Poster.Run('ten', true);
        ObserveAll(Observer);
        Observer.Expect('hop1', 'temp=No grp=0 n=3 key=Doc No.,Line No. asc=Yes row=T1/10000 kind=B qty=7 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('sub', 'temp=No grp=0 n=3 key=Doc No.,Line No. asc=Yes row=T1/10000 kind=B qty=7 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('ref', 'temp=No f={} n=3 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('tempref', 'temp=Yes f={} n=1 line=10000 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Verify();
    end;

    [Test]
    procedure TempHop_AdHocKey_ThenRaise_SkipOnMissingTrue()
    var
        Poster: Codeunit "BTS Poster";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        Poster.Run('skip', true);
        ObserveAll(Observer);
        Observer.Expect('hop1', 'temp=No grp=0 n=3 key=Doc No.,Line No. asc=Yes row=T1/10000 kind=B qty=7 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('sub', 'temp=No grp=0 n=3 key=Doc No.,Line No. asc=Yes row=T1/10000 kind=B qty=7 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('ref', 'temp=No f={} n=3 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('tempref', 'temp=Yes f={} n=1 line=10000 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Verify();
    end;

    [Test]
    procedure TempHop_AdHocKey_Group0Group2Filters_ThenRaise()
    var
        Poster: Codeunit "BTS Poster";
        Observer: Codeunit "Probe Observer";
    begin
        Setup();
        Poster.Run('rich', true);
        ObserveAll(Observer);
        Observer.Expect('hop1', 'temp=No grp=0 n=3 key=Doc No.,Line No. asc=Yes row=T1/10000 kind=B qty=7 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('sub', 'temp=No grp=0 n=3 key=Doc No.,Line No. asc=Yes row=T1/10000 kind=B qty=7 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('ref', 'temp=No f={} n=3 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Expect('tempref', 'temp=Yes f={} n=1 line=10000 view=VERSION(1) SORTING(Doc No.,Line No.)');
        Observer.Verify();
    end;
}
