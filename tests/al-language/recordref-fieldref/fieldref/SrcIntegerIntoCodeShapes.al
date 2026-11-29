// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setrange-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 57410 and 57413, test codeunits 57411 and 57412
// local object: the table holds Code fields of three lengths (Code[20], Code[3], Code[5]), the property under test.
// Probe (follow-up of corpus pull request 1552, SrcSetRangeConvert.al and SrcFilterConvertKinds.al; the AL Runner assumption
//   setrange-other-type-convert refuses these shapes): an Integer (and a BigInteger and a Decimal) into a Code field in shapes 1552
//   does not measure. Record.SetRange and Record.SetFilter with a typed value of another type than the field do not compile
//   (AL0193, AL compiler 18.0, as SrcSetRangeConvert.al notes for its fields), so the Record forms take the value as a Variant:
//   - Record.SetRange(Cod, V) and Record.SetRange(Cod, V1, V2); Record.SetFilter(Cod, '%1', V), '%1..%2' with V1, V2, and '<>%1';
//   - FieldRef.SetFilter('<>%1', I) and FieldRef.SetFilter('%1|%2', I1, I2) with typed Integers;
//   - lengths: Code[3] with 5 (shorter), 123 (exactly 3) and 12345 (longer), and Code[5] with 12345 (exactly 5), through
//     Record.SetRange(Field, V); Code[3] with 12345 through FieldRef.SetRange(I);
//   - a negative Integer (-7), a BigInteger (123456789) and a Decimal with two decimals (1.25), through Record.SetRange(Cod, V) and
//     FieldRef.SetRange(X) typed;
//   - Record.SetRange(Cod, V) and FieldRef.SetRange(I) on a temporary record (the RecordRef through GetTable), and in filter group 1;
//   - FieldRef.Value() of an Integer field (5) as the value, in Record.SetRange and FieldRef.SetRange.
//   The table holds Id 1 (Cod '5', Cod3 '5', Cod5 '5'), 2 ('12', '123', '12345'), 3 ('-7'), 4 ('1.25'), 5 ('123456789') and 6
//   ('50'). Each cell runs in a TryFunction on a fresh Record or RecordRef and records "ok: <GetFilters> | rows <ids that match>"
//   or "E: <GetLastErrorText> | <GetLastErrorCode>". A test is named for its group.
//   Review cells of corpus pull request 1677 (TemporaryRecord, the Extra* tests, OpenTemporaryRecordRef and codeunit 57412; the
//   filter group 1 cells moved from TemporaryAndFilterGroup into codeunit 57412, and the temporary cells now run on rows of their
//   own, Id 1, 7 and 9, with the RecordRef's rows counted on the RecordRef): filter group 2; a temporary Record in SetFilter and
//   with a negative Integer; BigInteger 123456789 and 123456790 in Record.SetFilter('%1', V) and FieldRef.SetFilter('%1', X); a
//   negative Integer and a Variant in FieldRef.SetFilter('<>%1', ...); a Decimal through FieldRef.Value() (field Dec) and a
//   Decimal longer than Code[3]; Record.SetFilter('%1|%2', V1, V2); the length error through Record.SetFilter and
//   FieldRef.SetFilter; an Integer and BigInteger 123456789 into the Text[30] field Txt through Record.SetFilter; a range of a
//   Variant and a FieldRef.Value(); a RecordRef opened with Open(Table, true) on rows of its own; filter group 1 on a Record and on
//   a FieldRef, with the rows a fresh Record and a fresh RecordRef see before and after it and after it is cleared through another
//   Record (codeunit 57412, on its own table 57413; each test clears filter group 1 first). Every one of these compiles.
//   Measured on a local BC 29.0.54011.57673 (Linux, W1, en-US session). The first five tests hold on every version with no version
//   guard: CI on 27.5 gave the same readings. The review cells are asserted for BC 28 and later; on BC 27.5 they are an observe
//   round.
// BC versions: 27, 28, 29 by CI
table 57410 "REC SetRange Int Code Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Cod; Code[20]) { }
        field(3; Cod3; Code[3]) { }
        field(4; Cod5; Code[5]) { }
        field(5; Num; Integer) { }
        field(6; Dec; Decimal) { }
        field(7; Txt; Text[30]) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 57411 "REC SetRange Int Code Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        R: Record "REC SetRange Int Code Row";
    begin
        R.DeleteAll();
        Add(R, 1, '5', '5', '5');
        Add(R, 2, '12', '123', '12345');
        Add(R, 3, '-7', '', '');
        Add(R, 4, '1.25', '', '');
        Add(R, 5, '123456789', '', '');
        Add(R, 6, '50', '', '');
    end;

    local procedure Add(var R: Record "REC SetRange Int Code Row"; Id: Integer; C: Code[20]; C3: Code[3]; C5: Code[5])
    begin
        if R.Get(Id) then
            R.Delete();
        R.Init();
        R.Id := Id;
        R.Cod := C;
        R.Cod3 := C3;
        R.Cod5 := C5;
        R.Num := 5;
        R.Dec := 1.25;
        R.Txt := C;
        R.Insert();
    end;

    local procedure Rows(var R: Record "REC SetRange Int Code Row"): Text
    var
        T: Text;
    begin
        if R.FindSet() then
            repeat
                T += Format(R.Id) + ' ';
            until R.Next() = 0;
        exit(T.TrimEnd());
    end;

    local procedure Outcome(Ok: Boolean; var R: Record "REC SetRange Int Code Row"): Text
    var
        T: Text;
    begin
        if Ok then
            exit('ok: ' + R.GetFilters() + ' | rows ' + Rows(R));
        T := 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        ClearLastError();
        exit(T);
    end;

    local procedure RowsRef(var RR: RecordRef): Text
    var
        T: Text;
    begin
        if RR.FindSet() then
            repeat
                T += Format(RR.Field(1).Value()) + ' ';
            until RR.Next() = 0;
        exit(T.TrimEnd());
    end;

    // The rows are counted on the RecordRef itself.
    local procedure OutcomeRef(Ok: Boolean; var RR: RecordRef): Text
    var
        T: Text;
    begin
        if Ok then
            exit('ok: ' + RR.GetFilters() + ' | rows ' + RowsRef(RR));
        T := 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
        ClearLastError();
        exit(T);
    end;

    // Record forms: the value as a Variant V (and V2) holding an Integer, BigInteger or Decimal. With a typed value of another type
    // than the field, Record.SetRange and Record.SetFilter do not compile (AL0193, AL compiler 18.0).
    [TryFunction]
    local procedure TryRec(Cell: Text; var R: Record "REC SetRange Int Code Row")
    var
        I: Integer;
        B: BigInteger;
        D: Decimal;
        V: Variant;
        V2: Variant;
        Src: RecordRef;
    begin
        I := 5;
        V := I;
        I := 12;
        V2 := I;
        case Cell of
            'rec_filtergroup2':
                begin
                    R.FilterGroup(2);
                    R.SetRange(Cod, V);
                end;
            'rec_setfilter_big':
                begin
                    B := 123456789L;
                    V := B;
                    R.SetFilter(Cod, '%1', V);
                end;
            'rec_setfilter_big_norow':
                begin
                    B := 123456790L;
                    V := B;
                    R.SetFilter(Cod, '%1', V);
                end;
            'rec_decimal_cod3_longer':
                begin
                    D := 1.25;
                    V := D;
                    R.SetRange(Cod3, V);
                end;
            'rec_setfilter_or':
                R.SetFilter(Cod, '%1|%2', V, V2);
            'rec_setfilter_cod3_longer':
                begin
                    I := 12345;
                    V := I;
                    R.SetFilter(Cod3, '%1', V);
                end;
            'rec_txt_setfilter_int':
                R.SetFilter(Txt, '%1', V);
            'rec_txt_setfilter_big':
                begin
                    B := 123456789L;
                    V := B;
                    R.SetFilter(Txt, '%1', V);
                end;
            'rec_range_variant_fieldrefvalue':
                begin
                    Src.Open(Database::"REC SetRange Int Code Row");
                    Src.FindFirst();
                    R.SetRange(Cod, V, Src.Field(5).Value());
                end;
            'rec_fieldref_decimal':
                begin
                    Src.Open(Database::"REC SetRange Int Code Row");
                    Src.FindFirst();
                    R.SetRange(Cod, Src.Field(6).Value());
                end;
            'rec_setrange_int':
                R.SetRange(Cod, V);
            'rec_setrange_range':
                R.SetRange(Cod, V, V2);
            'rec_setfilter_pct1':
                R.SetFilter(Cod, '%1', V);
            'rec_setfilter_range':
                R.SetFilter(Cod, '%1..%2', V, V2);
            'rec_setfilter_ne':
                R.SetFilter(Cod, '<>%1', V);
            'rec_cod3_shorter':
                R.SetRange(Cod3, V);
            'rec_cod3_exact':
                begin
                    I := 123;
                    V := I;
                    R.SetRange(Cod3, V);
                end;
            'rec_cod3_longer':
                begin
                    I := 12345;
                    V := I;
                    R.SetRange(Cod3, V);
                end;
            'rec_cod5_exact':
                begin
                    I := 12345;
                    V := I;
                    R.SetRange(Cod5, V);
                end;
            'rec_negative':
                begin
                    I := -7;
                    V := I;
                    R.SetRange(Cod, V);
                end;
            'rec_biginteger':
                begin
                    B := 123456789L;
                    V := B;
                    R.SetRange(Cod, V);
                end;
            'rec_decimal':
                begin
                    D := 1.25;
                    V := D;
                    R.SetRange(Cod, V);
                end;
        end;
    end;

    [TryFunction]
    local procedure TryRef(Cell: Text; var RR: RecordRef)
    var
        I: Integer;
        I2: Integer;
        Src: RecordRef;
        V: Variant;
    begin
        I := 5;
        I2 := 12;
        case Cell of
            'fr_setfilter_big':
                RR.Field(2).SetFilter('%1', 123456789L);
            'fr_setfilter_big_norow':
                RR.Field(2).SetFilter('%1', 123456790L);
            'fr_setfilter_ne_negative':
                begin
                    I := -7;
                    RR.Field(2).SetFilter('<>%1', I);
                end;
            'fr_setfilter_ne_variant':
                begin
                    V := I;
                    RR.Field(2).SetFilter('<>%1', V);
                end;
            'fr_setfilter_cod3_longer':
                begin
                    I := 12345;
                    RR.Field(3).SetFilter('%1', I);
                end;
            'fr_setfilter_ne':
                RR.Field(2).SetFilter('<>%1', I);
            'fr_setfilter_or':
                RR.Field(2).SetFilter('%1|%2', I, I2);
            'fr_cod3_longer':
                begin
                    I := 12345;
                    RR.Field(3).SetRange(I);
                end;
            'fr_setrange_int':
                RR.Field(2).SetRange(I);
            'fr_negative':
                begin
                    I := -7;
                    RR.Field(2).SetRange(I);
                end;
            'fr_biginteger':
                RR.Field(2).SetRange(123456789L);
            'fr_decimal':
                RR.Field(2).SetRange(1.25);
            'fr_value_of_integer_field':
                begin
                    Src.Open(Database::"REC SetRange Int Code Row");
                    Src.FindFirst();
                    RR.Field(2).SetRange(Src.Field(5).Value());
                end;
        end;
    end;

    // The value FieldRef.Value() of the Integer field Num (5) in Record.SetRange.
    [TryFunction]
    local procedure TryRecFieldRefValue(var R: Record "REC SetRange Int Code Row")
    var
        Src: RecordRef;
    begin
        Src.Open(Database::"REC SetRange Int Code Row");
        Src.FindFirst();
        R.SetRange(Cod, Src.Field(5).Value());
    end;

    local procedure RecCell(var Observer: Codeunit "Probe Observer"; Cell: Text)
    var
        R: Record "REC SetRange Int Code Row";
    begin
        ClearLastError();
        Observer.Observe(Cell, Outcome(TryRec(Cell, R), R));
    end;

    local procedure RefCell(var Observer: Codeunit "Probe Observer"; Cell: Text)
    var
        RR: RecordRef;
    begin
        RR.Open(Database::"REC SetRange Int Code Row");
        ClearLastError();
        Observer.Observe(Cell, OutcomeRef(TryRef(Cell, RR), RR));
    end;

    [Test]
    procedure RecordForms()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RecCell(Observer, 'rec_setrange_int');
        RecCell(Observer, 'rec_setrange_range');
        RecCell(Observer, 'rec_setfilter_pct1');
        RecCell(Observer, 'rec_setfilter_range');
        RecCell(Observer, 'rec_setfilter_ne');
        Observer.Expect('rec_setrange_int', 'ok: Cod: 5 | rows 1');
        Observer.Expect('rec_setrange_range', 'ok: Cod: 5..12 | rows ');
        Observer.Expect('rec_setfilter_pct1', 'ok: Cod: 5 | rows 1');
        Observer.Expect('rec_setfilter_range', 'ok: Cod: 5..12 | rows ');
        Observer.Expect('rec_setfilter_ne', 'ok: Cod: <>5 | rows 2 3 4 5 6');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefForms()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RefCell(Observer, 'fr_setfilter_ne');
        RefCell(Observer, 'fr_setfilter_or');
        Observer.Expect('fr_setfilter_ne', 'ok: Cod: <>5 | rows 2 3 4 5 6');
        Observer.Expect('fr_setfilter_or', 'ok: Cod: 5|12 | rows 1 2');
        Observer.Verify();
    end;

    [Test]
    procedure Lengths()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RecCell(Observer, 'rec_cod3_shorter');
        RecCell(Observer, 'rec_cod3_exact');
        RecCell(Observer, 'rec_cod3_longer');
        RefCell(Observer, 'fr_cod3_longer');
        RecCell(Observer, 'rec_cod5_exact');
        Observer.Expect('rec_cod3_shorter', 'ok: Cod3: 5 | rows 1');
        Observer.Expect('rec_cod3_exact', 'ok: Cod3: 123 | rows 2');
        Observer.Expect('rec_cod3_longer', 'E: The length of the string is 5, but it must be less than or equal to 3 characters. Value: 12345 | StringLengthExceeded');
        Observer.Expect('fr_cod3_longer', 'E: The length of the string is 5, but it must be less than or equal to 3 characters. Value: 12345 | StringLengthExceeded');
        Observer.Expect('rec_cod5_exact', 'ok: Cod5: 12345 | rows 2');
        Observer.Verify();
    end;

    [Test]
    procedure ValueKinds()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RecCell(Observer, 'rec_negative');
        RecCell(Observer, 'rec_biginteger');
        RecCell(Observer, 'rec_decimal');
        RefCell(Observer, 'fr_negative');
        RefCell(Observer, 'fr_biginteger');
        RefCell(Observer, 'fr_decimal');
        Observer.Expect('rec_negative', 'ok: Cod: -7 | rows 3');
        Observer.Expect('rec_biginteger', 'ok: Cod: 123456789 | rows 5');
        Observer.Expect('rec_decimal', 'ok: Cod: 1.25 | rows 4');
        Observer.Expect('fr_negative', 'ok: Cod: -7 | rows 3');
        Observer.Expect('fr_biginteger', 'ok: Cod: 123456789 | rows 5');
        Observer.Expect('fr_decimal', 'ok: Cod: 1.25 | rows 4');
        Observer.Verify();
    end;

    // The temporary record holds its own rows: Id 1 and the temp-only Id 7 ('5'), and the temp-only Id 9 ('-7').
    [Test]
    procedure TemporaryRecord()
    var
        Observer: Codeunit "Probe Observer";
        Temp: Record "REC SetRange Int Code Row" temporary;
        TempRR: RecordRef;
    begin
        Seed();
        Add(Temp, 1, '5', '5', '5');
        Add(Temp, 7, '5', '', '');
        Add(Temp, 9, '-7', '', '');
        ClearLastError();
        Observer.Observe('temp_setrange_int', Outcome(TryRec('rec_setrange_int', Temp), Temp));
        Temp.Reset();
        ClearLastError();
        Observer.Observe('temp_setfilter_pct1', Outcome(TryRec('rec_setfilter_pct1', Temp), Temp));
        Temp.Reset();
        ClearLastError();
        Observer.Observe('temp_negative', Outcome(TryRec('rec_negative', Temp), Temp));
        Temp.Reset();
        TempRR.GetTable(Temp);
        ClearLastError();
        Observer.Observe('temp_fr_setrange_int', OutcomeRef(TryRef('fr_setrange_int', TempRR), TempRR));
#if BC28PLUS
        Observer.Expect('temp_setrange_int', 'ok: Cod: 5 | rows 1 7');
        Observer.Expect('temp_setfilter_pct1', 'ok: Cod: 5 | rows 1 7');
        Observer.Expect('temp_negative', 'ok: Cod: -7 | rows 9');
        Observer.Expect('temp_fr_setrange_int', 'ok: Cod: 5 | rows 1 7');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure FieldRefValueAsValue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC SetRange Int Code Row";
    begin
        Seed();
        ClearLastError();
        Observer.Observe('rec_fieldref_value', Outcome(TryRecFieldRefValue(R), R));
        RefCell(Observer, 'fr_value_of_integer_field');
        Observer.Expect('rec_fieldref_value', 'ok: Cod: 5 | rows 1');
        Observer.Expect('fr_value_of_integer_field', 'ok: Cod: 5 | rows 1');
        Observer.Verify();
    end;

    // Review cells of corpus pull request 1677: the shapes the runner still refuses.
    [Test]
    procedure ExtraRecordShapes1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RecCell(Observer, 'rec_filtergroup2');
        RecCell(Observer, 'rec_setfilter_big');
        RecCell(Observer, 'rec_setfilter_big_norow');
        RecCell(Observer, 'rec_setfilter_or');
        RecCell(Observer, 'rec_range_variant_fieldrefvalue');
        RecCell(Observer, 'rec_fieldref_decimal');
#if BC28PLUS
        Observer.Expect('rec_filtergroup2', 'ok: Cod: 5 | rows 1');
        Observer.Expect('rec_setfilter_big', 'ok: Cod: 123456789 | rows 5');
        Observer.Expect('rec_setfilter_big_norow', 'ok: Cod: 123456790 | rows ');
        Observer.Expect('rec_setfilter_or', 'ok: Cod: 5|12 | rows 1 2');
        Observer.Expect('rec_range_variant_fieldrefvalue', 'ok: Cod: 5 | rows 1');
        Observer.Expect('rec_fieldref_decimal', 'ok: Cod: 1.25 | rows 4');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure ExtraRecordShapes2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RecCell(Observer, 'rec_decimal_cod3_longer');
        RecCell(Observer, 'rec_setfilter_cod3_longer');
        RecCell(Observer, 'rec_txt_setfilter_int');
        RecCell(Observer, 'rec_txt_setfilter_big');
#if BC28PLUS
        Observer.Expect('rec_decimal_cod3_longer', 'E: The length of the string is 4, but it must be less than or equal to 3 characters. Value: 1.25 | StringLengthExceeded');
        Observer.Expect('rec_setfilter_cod3_longer', 'E: The length of the string is 5, but it must be less than or equal to 3 characters. Value: 12345 | StringLengthExceeded');
        Observer.Expect('rec_txt_setfilter_int', 'ok: Txt: 5 | rows 1');
        Observer.Expect('rec_txt_setfilter_big', 'ok: Txt: 123456789 | rows 5');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure ExtraFieldRefShapes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RefCell(Observer, 'fr_setfilter_big');
        RefCell(Observer, 'fr_setfilter_big_norow');
        RefCell(Observer, 'fr_setfilter_ne_negative');
        RefCell(Observer, 'fr_setfilter_ne_variant');
        RefCell(Observer, 'fr_setfilter_cod3_longer');
#if BC28PLUS
        Observer.Expect('fr_setfilter_big', 'ok: Cod: 123456789 | rows 5');
        Observer.Expect('fr_setfilter_big_norow', 'ok: Cod: 123456790 | rows ');
        Observer.Expect('fr_setfilter_ne_negative', 'ok: Cod: <>-7 | rows 1 2 4 5 6');
        Observer.Expect('fr_setfilter_ne_variant', 'ok: Cod: <>5 | rows 2 3 4 5 6');
        Observer.Expect('fr_setfilter_cod3_longer', 'E: The length of the string is 5, but it must be less than or equal to 3 characters. Value: 12345 | StringLengthExceeded');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    // A RecordRef opened with Open(Table, true): its own rows Id 7 ('5') and Id 8 ('6'), then FieldRef.SetRange(5).
    [Test]
    procedure OpenTemporaryRecordRef()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
    begin
        Seed();
        RR.Open(Database::"REC SetRange Int Code Row", true);
        RR.Init();
        RR.Field(1).Value := 7;
        RR.Field(2).Value := '5';
        RR.Insert();
        RR.Init();
        RR.Field(1).Value := 8;
        RR.Field(2).Value := '6';
        RR.Insert();
        ClearLastError();
        Observer.Observe('open_temp_fr_setrange_int', OutcomeRef(TryRef('fr_setrange_int', RR), RR));
#if BC28PLUS
        Observer.Expect('open_temp_fr_setrange_int', 'ok: Cod: 5 | rows 7');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;
}

// Filter group 1 in its own codeunit (review of corpus pull request 1677), on a table of its own (57413): the rows a fresh Record
// and a fresh RecordRef see before the group 1 filter, the filter, the rows they see after it, and after the filter is cleared
// through another Record. Each test clears filter group 1 through a fresh Record first, so its readings do not depend on whether
// the other test passed.
table 57413 "REC SetRange Int Code FG Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Cod; Code[20]) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 57412 "REC SetRange Int Code FG Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Clears the filter on Cod in filter group 1 through a fresh Record.
    local procedure ClearGroup1()
    var
        R: Record "REC SetRange Int Code FG Row";
    begin
        R.FilterGroup(1);
        R.SetRange(Cod);
    end;

    local procedure Seed()
    var
        R: Record "REC SetRange Int Code FG Row";
    begin
        ClearGroup1();
        R.DeleteAll();
        R.Init();
        R.Id := 1;
        R.Cod := '5';
        R.Insert();
        R.Init();
        R.Id := 2;
        R.Cod := '12';
        R.Insert();
    end;

    local procedure Rows(var R: Record "REC SetRange Int Code FG Row"): Text
    var
        T: Text;
    begin
        if R.FindSet() then
            repeat
                T += Format(R.Id) + ' ';
            until R.Next() = 0;
        exit(T.TrimEnd());
    end;

    local procedure RowsRef(var RR: RecordRef): Text
    var
        T: Text;
    begin
        if RR.FindSet() then
            repeat
                T += Format(RR.Field(1).Value()) + ' ';
            until RR.Next() = 0;
        exit(T.TrimEnd());
    end;

    local procedure Fresh(var Observer: Codeunit "Probe Observer"; Prefix: Text)
    var
        R2: Record "REC SetRange Int Code FG Row";
        RR2: RecordRef;
    begin
        Observer.Observe(Prefix + 'fresh_record', 'rows ' + Rows(R2) + ' | filters ' + R2.GetFilters());
        RR2.Open(Database::"REC SetRange Int Code FG Row");
        Observer.Observe(Prefix + 'fresh_recordref', 'rows ' + RowsRef(RR2) + ' | filters ' + RR2.GetFilters());
    end;

    [Test]
    procedure FilterGroup1_Record()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC SetRange Int Code FG Row";
        I: Integer;
        V: Variant;
    begin
        Seed();
        I := 5;
        V := I;
        Fresh(Observer, 'before_');
        R.FilterGroup(1);
        R.SetRange(Cod, V);
        Observer.Observe('rec_filtergroup1', R.GetFilters() + ' | rows ' + Rows(R));
        Fresh(Observer, 'after_');
        ClearGroup1();
        Fresh(Observer, 'cleared_');
#if BC28PLUS
        Observer.Expect('before_fresh_record', 'rows 1 2 | filters ');
        Observer.Expect('before_fresh_recordref', 'rows 1 2 | filters ');
        Observer.Expect('rec_filtergroup1', 'Cod: 5 | rows 1');
        Observer.Expect('after_fresh_record', 'rows 1 | filters ');
        Observer.Expect('after_fresh_recordref', 'rows 1 | filters ');
        Observer.Expect('cleared_fresh_record', 'rows 1 2 | filters ');
        Observer.Expect('cleared_fresh_recordref', 'rows 1 2 | filters ');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;

    [Test]
    procedure FilterGroup1_FieldRef()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        I: Integer;
    begin
        Seed();
        I := 5;
        Fresh(Observer, 'before_');
        RR.Open(Database::"REC SetRange Int Code FG Row");
        RR.FilterGroup(1);
        RR.Field(2).SetRange(I);
        Observer.Observe('fr_filtergroup1', RR.GetFilters() + ' | rows ' + RowsRef(RR));
        Fresh(Observer, 'after_');
        ClearGroup1();
        Fresh(Observer, 'cleared_');
#if BC28PLUS
        Observer.Expect('before_fresh_record', 'rows 1 2 | filters ');
        Observer.Expect('before_fresh_recordref', 'rows 1 2 | filters ');
        Observer.Expect('fr_filtergroup1', 'Cod: 5 | rows 1');
        Observer.Expect('after_fresh_record', 'rows 1 | filters ');
        Observer.Expect('after_fresh_recordref', 'rows 1 | filters ');
        Observer.Expect('cleared_fresh_record', 'rows 1 2 | filters ');
        Observer.Expect('cleared_fresh_recordref', 'rows 1 2 | filters ');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;
}
