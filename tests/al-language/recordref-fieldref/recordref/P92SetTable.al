// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-settable-method
// Scope: in-scope
// Fixtures used: tables 72200-72201, codeunit 72209 (P92Objects.al), Probe Observer
// The validation cases use a local table, a publisher and a subscriber to transfer a by-value row.
// Facts: RecordRef.SetTable into the same and a different table, filters and temporary state carried over, GetTable
// BC versions: 27.5, 28.5, 29.0

codeunit 72213 "LT P92 SetTable"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TrySetTableItem(var RecRef: RecordRef; var Item: Record "LT P92 Item")
    begin
        RecRef.SetTable(Item);
    end;

    [TryFunction]
    local procedure TrySetTablePair(var RecRef: RecordRef; var Pair: Record "LT P92 Pair")
    begin
        RecRef.SetTable(Pair);
    end;

    [Test]
    procedure SetTable_SameTable_CarriesRowAndFilters()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT P92 Helper";
        RecRef: RecordRef;
        Item: Record "LT P92 Item";
    begin
        Helper.SeedItems();
        RecRef.Open(72200);
        RecRef.Field(3).SetFilter('>=%1', 20);
        RecRef.FindFirst();
        RecRef.SetTable(Item);
        Observer.Observe('code', Item.Code);
        Observer.Observe('name', Item.Name);
        Observer.Observe('qty', Format(Item.Qty));
        Observer.Observe('hasfilter', Format(Item.HasFilter()));
        Observer.Observe('count_filtered', Format(Item.Count()));
        Observer.Observe('filter_qty', Item.GetFilter(Qty));
        Observer.Observe('istemp', Format(Item.IsTemporary()));
        RecRef.Close();
        Observer.Expect('code', 'A2');
        Observer.Expect('name', 'Beta');
        Observer.Expect('qty', '20');
        Observer.Expect('hasfilter', 'Yes');
        Observer.Expect('count_filtered', '2');
        Observer.Expect('filter_qty', '>=20');
        Observer.Expect('istemp', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_ReplacesPreviousRecordState()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT P92 Helper";
        RecRef: RecordRef;
        Item: Record "LT P92 Item";
    begin
        Helper.SeedItems();
        Item.SetRange(Code, 'B1');
        Item.Code := 'ZZZ';
        Item.Name := 'stale';
        RecRef.Open(72200);
        RecRef.FindFirst();
        RecRef.SetTable(Item);
        Observer.Observe('code', Item.Code);
        Observer.Observe('name', Item.Name);
        Observer.Observe('old_filter_kept', Format(Item.HasFilter()));
        Observer.Observe('old_filter_text', Item.GetFilter(Code));
        RecRef.Close();
        Observer.Expect('code', 'A1');
        Observer.Expect('name', 'Alpha');
        Observer.Expect('old_filter_kept', 'No');
        Observer.Expect('old_filter_text', '');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_Unopened()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Item: Record "LT P92 Item";
    begin
        asserterror RecRef.SetTable(Item);
        Observer.ObserveError('unopened');
        RecRef.Open(72200);
        RecRef.Close();
        asserterror RecRef.SetTable(Item);
        Observer.ObserveError('closed');
        Observer.Expect('unopened|text', 'The record is not open.');
        Observer.Expect('unopened|code', 'RecordNotOpened');
        Observer.Expect('closed|text', 'The record is not open.');
        Observer.Expect('closed|code', 'RecordNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure SetTable_TemporaryVariants()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT P92 Helper";
        RecRef: RecordRef;
        Real: Record "LT P92 Item";
        TempRec: Record "LT P92 Item" temporary;
    begin
        Helper.SeedItems();
        RecRef.Open(72200);
        RecRef.FindFirst();
        RecRef.SetTable(TempRec);
        Observer.Observe('real_into_temp_istemp', Format(TempRec.IsTemporary()));
        Observer.Observe('real_into_temp_code', TempRec.Code);
        Observer.Observe('real_into_temp_count', Format(TempRec.Count()));
        RecRef.Close();
        RecRef.Open(72200, true);
        RecRef.Field(1).Value := 'TT';
        RecRef.Insert();
        RecRef.SetTable(Real);
        Observer.Observe('temp_into_real_istemp', Format(Real.IsTemporary()));
        Observer.Observe('temp_into_real_code', Real.Code);
        Observer.Observe('temp_into_real_count', Format(Real.Count()));
        RecRef.Close();
        Observer.Expect('real_into_temp_istemp', 'Yes');
        Observer.Expect('real_into_temp_code', 'A1');
        Observer.Expect('real_into_temp_count', '0');
        Observer.Expect('temp_into_real_istemp', 'No');
        Observer.Expect('temp_into_real_code', 'TT');
        Observer.Expect('temp_into_real_count', '4');
        Observer.Verify();
    end;

    [Test]
    procedure GetTable_SetTable_RoundTripWrites()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT P92 Helper";
        RecRef: RecordRef;
        Item: Record "LT P92 Item";
        Check: Record "LT P92 Item";
    begin
        Helper.SeedItems();
        Item.Get('A1');
        RecRef.GetTable(Item);
        RecRef.Field(2).Value := 'ViaRef';
        Observer.Observe('item_before_settable', Item.Name);
        RecRef.SetTable(Item);
        Observer.Observe('item_after_settable', Item.Name);
        Item.Modify();
        Check.Get('A1');
        Observer.Observe('stored', Check.Name);
        RecRef.GetTable(Item);
        Observer.Observe('recref_number', Format(RecRef.Number()));
        RecRef.Close();
        Observer.Expect('item_before_settable', 'Alpha');
        Observer.Expect('item_after_settable', 'ViaRef');
        Observer.Expect('stored', 'ViaRef');
        Observer.Expect('recref_number', '72200');
        Observer.Verify();
    end;

    [Test]
    procedure GetTable_SecondCallSwitchesTable()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT P92 Helper";
        RecRef: RecordRef;
        Item: Record "LT P92 Item";
        Pair: Record "LT P92 Pair";
    begin
        Helper.SeedItems();
        Helper.SeedPairs();
        Item.FindFirst();
        Pair.FindFirst();
        RecRef.GetTable(Item);
        Observer.Observe('first_name', RecRef.Name());
        RecRef.GetTable(Pair);
        Observer.Observe('second_name', RecRef.Name());
        Observer.Observe('second_pos', RecRef.GetPosition());
        Item.SetRange(Code, 'A2');
        RecRef.GetTable(Item);
        Observer.Observe('filter_carried', Format(RecRef.HasFilter()));
        Observer.Observe('filter_count', Format(RecRef.Count()));
        RecRef.Close();
        Observer.Expect('first_name', 'LT P92 Item');
        Observer.Expect('second_name', 'LT P92 Pair');
        Observer.Expect('second_pos', 'Grp=CONST(A,B),Seq=CONST(3)');
        Observer.Expect('filter_carried', 'Yes');
        Observer.Expect('filter_count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_SetTable_LoadedXRec_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps xRec's fields and view for a row loaded by Get without filters.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.Get(1);
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_NewXRec_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps xRec's fields and view when validating a new unfiltered row.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.Id := 2;
        Row.Init();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_FilteredLoadedXRec_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps xRec's fields and view when validating a row loaded under a range.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange(Marker, 12);
        Row.FindLast();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_UnfilteredXRecAfterInit_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps xRec's fields and view after an unfiltered FindLast followed by Init.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.FindLast();
        Row.Id := 2;
        Row.Init();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_FilteredNewXRec_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps xRec's fields and view when validating a new row under a range.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange(Id, 2);
        if Row.IsEmpty() then
            Row.Id := 2;
        Row.Init();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_FilteredXRecAfterInit_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps xRec's fields and view after a filtered FindLast followed by Init.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange(Marker, 12);
        Row.FindLast();
        Row.Id := 2;
        Row.Init();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_XRecTwoCodeRanges_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps xRec's fields and fresh view for an initialized row under two Code key ranges.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange("Group Code", 'A');
        Row.SetRange("Batch Code", 'B');
        if not Row.IsEmpty() then
            Error('Expected an empty search.');
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Init();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_XRecTwoCodeRangesAfterInit_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps xRec's fields and fresh view after FindLast and Init under two Code key ranges.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Marker := 12;
        Row.Insert();
        Row.SetRange("Group Code", 'A');
        Row.SetRange("Batch Code", 'B');
        Row.FindLast();
        Row.Id += 1;
        Row.Init();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_RecTwoCodeRanges_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps the validated Decimal value and fresh view for an initialized row under two Code key ranges.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange("Group Code", 'A');
        Row.SetRange("Batch Code", 'B');
        if not Row.IsEmpty() then
            Error('Expected an empty search.');
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Init();
        Row.Validate(Amount, 21.5);
    end;

    [Test]
    procedure RecordRef_SetTable_RecTwoCodeRangesAfterInit_KeepsFieldsAndFreshView()
    // CLAIM: SetTable keeps the validated Decimal value and fresh view after FindLast and Init under two Code key ranges.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Insert();
        Row.SetRange("Group Code", 'A');
        Row.SetRange("Batch Code", 'B');
        Row.FindLast();
        Row.Id += 1;
        Row.Init();
        Row.Validate(Amount, 21.5);
    end;

    [Test]
    procedure RecordRef_SetTable_LocalRowEvent_KeepsMarker()
    // CLAIM: SetTable returns the stored marker via the same subscriber for an unfiltered local record.
    var
        Row: Record "REC SetTable Previous Row";
        Ref: RecordRef;
        Relay: Codeunit "REC SetTable Relay";
        ObservedId: Integer;
        Observed: Integer;
        ObservedView: Text;
        ObservedAmount: Decimal;
        ObservedToken: Code[20];
    begin
        Initialize();
        Row.Get(1);
        Ref.GetTable(Row);
        Relay.ReadThroughEvent(Ref, ObservedId, Observed, ObservedView, ObservedAmount, ObservedToken);
        if Observed <> 12 then
            Error('Expected the reference to preserve the stored marker.');
    end;

    [Test]
    procedure RecordRef_SetTable_RecOneCodeRange_KeepsFieldsAndFreshView()
    // CLAIM: A single Code range leaves the validated Decimal value and fresh view on the current copy.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange("Group Code", 'A');
        if not Row.IsEmpty() then
            Error('Expected an empty search.');
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Init();
        Row.Validate(Amount, 21.5);
    end;

    [Test]
    procedure RecordRef_SetTable_XRecGroupTwo_KeepsFieldsAndFreshView()
    // CLAIM: A group-two range leaves the previous fields and fresh view on the copy.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.FilterGroup(2);
        Row.SetRange(Marker, 12);
        Row.FindLast();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_XRecOpenEndedFilter_KeepsFieldsAndFreshView()
    // CLAIM: An open-ended filter leaves the previous fields and fresh view on the copy.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetFilter(Marker, '>=%1', 12);
        Row.FindLast();
        Row.Validate(Marker, 21);
    end;

    [Test]
    procedure RecordRef_SetTable_CodeValidateTwoRanges_KeepsXRecAndView()
    // CLAIM: The subscriber sees the previous Code value and default view without reading the view first.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange("Group Code", 'A');
        Row.SetRange("Batch Code", 'B');
        if not Row.IsEmpty() then
            Error('Expected an empty search.');
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Init();
        Row.Token := 'OLD';
        Row.Validate(Token, 'NEW');
    end;

    [Test]
    procedure RecordRef_SetTable_CodeValidateTwoRangesAfterFindLast_KeepsXRecAndView()
    // CLAIM: The subscriber sees the previous Code value and default view without reading the view first.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Insert();
        Row.SetRange("Group Code", 'A');
        Row.SetRange("Batch Code", 'B');
        Row.FindLast();
        Row.Id += 1;
        Row.Init();
        Row.Token := 'OLD';
        Row.Validate(Token, 'NEW');
    end;

    [Test]
    procedure RecordRef_SetTable_CodeValidateOneRange_KeepsXRecAndView()
    // CLAIM: The subscriber sees the previous Code value and default view without reading the view first.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange("Group Code", 'A');
        if not Row.IsEmpty() then
            Error('Expected an empty search.');
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Init();
        Row.Token := 'OLD';
        Row.Validate(Token, 'NEW');
    end;

    [Test]
    procedure RecordRef_SetTable_TagValidateTwoRanges_KeepsXRecAndView()
    // CLAIM: The subscriber sees the previous Code[10] value and default view without reading the view first.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange("Group Code", 'A');
        Row.SetRange("Batch Code", 'B');
        if not Row.IsEmpty() then
            Error('Expected an empty search.');
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Init();
        Row.Tag := 'OLD';
        Row.Validate(Tag, 'NEW');
    end;

    [Test]
    procedure RecordRef_SetTable_TagValidateTwoRangesAfterFindLast_KeepsXRecAndView()
    // CLAIM: The subscriber sees the previous Code[10] value and default view without reading the view first.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Insert();
        Row.SetRange("Group Code", 'A');
        Row.SetRange("Batch Code", 'B');
        Row.FindLast();
        Row.Id += 1;
        Row.Init();
        Row.Tag := 'OLD';
        Row.Validate(Tag, 'NEW');
    end;

    [Test]
    procedure RecordRef_SetTable_TagValidateOneRange_KeepsXRecAndView()
    // CLAIM: The subscriber sees the previous Code[10] value and default view without reading the view first.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange("Group Code", 'A');
        if not Row.IsEmpty() then
            Error('Expected an empty search.');
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Init();
        Row.Tag := 'OLD';
        Row.Validate(Tag, 'NEW');
    end;

    [Test]
    procedure RecordRef_SetTable_SuccessiveCodeValidations_KeepsXRecAndView()
    // CLAIM: Two successive validations each transfer their own previous code and a default view.
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Initialize();
        Row.SetRange("Group Code", 'A');
        Row.SetRange("Batch Code", 'B');
        if not Row.IsEmpty() then
            Error('Expected an empty search.');
        Row.Id := 2;
        Row."Group Code" := 'A';
        Row."Batch Code" := 'B';
        Row.Init();
        Row.Token := 'OLD';
        Row.Validate(Token, 'NEW');
        Row.Tag := 'OLD';
        Row.Validate(Tag, 'NEW');
    end;

    local procedure Initialize()
    var
        Row: Record "REC SetTable Previous Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Marker := 12;
        Row.Insert();
    end;
}
