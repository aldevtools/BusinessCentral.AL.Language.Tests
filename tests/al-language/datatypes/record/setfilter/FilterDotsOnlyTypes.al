// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-entering-criteria-in-filters
// Scope: in-scope. SetFilter and FieldRef.SetFilter with a lone '..' (and '..|x', ' .. ') on Code, Integer, BigInteger, Decimal, Date, Time, DateTime, Option, Boolean and Guid fields (the Text field is pinned in datatypes/record/setfilter/RcAFilters.al).
// Fixtures used: Probe Observer (codeunit 69160), ALT Status (enum 60009); own objects 77811-77813 (FC Dots Row, Filter Dots Only Types, FC Dots Named Row and its
//   table extension)
// Probe: from al-runner issue 8213, part 1 (SetFilter '..'). The first three tests (SetFilter_DotsOnly_PerType, SetFilter_DotsOnly_Variants and
//   FieldRefSetFilter_DotsOnly) were observed on Windows BC containers 27.5, 28.5 and 29.0; every literal they assert is what BC produced.
//   The tests from SetFilter_DotsOnly_FieldKinds on were observed on a local BC 28.5 on Linux. The corpus CI measures all of them on 27.5, 28.5 and 29.0.
// Facts: SetFilter with '..' alone (and in or / and combinations, with spaces) on a Code, Integer, BigInteger, Decimal, Date, Time, DateTime, Option, Boolean and Guid field raises the error 'Both sides of the range cannot be empty' with the code Filter:CSide; 'A..' and '..A' on a Code field are accepted.
//   LoneRangeTexts: 28 texts whose first term is '..' without a value on either side raise that error, with the text as written, on every field type of the two
//   tables except the Blob field (also Enum, Duration, DateFormula and Text fields, FlowFields and FlowFilters), through Record.SetFilter and FieldRef.SetFilter: what follows is not read.
//   The error names the field and the table by their captions (also from CaptionML, CaptionClass, a table extension's modify and the system fields; SystemRowVersion is 'timestamp'). It is the same on a temporary record, in each of the filter groups -1 to 12 except 6, on a virtual table and
//   on a field of a table extension; the filters and the row the record had stay. In filter group 6 SetFilter raises no error and sets no filter, for '..' and for 'B'. That no MakeXxxFilter event is raised is in events/general/BdFilterEvents.al (BdFilter_Dots*).
// BC versions: 27, 28, 29

table 77811 "FC Dots Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Num; Integer) { }
        field(3; Big; BigInteger) { }
        field(4; Amt; Decimal) { }
        field(5; D; Date) { }
        field(6; T; Time) { }
        field(7; DT; DateTime) { }
        field(8; Opt; Option) { OptionMembers = A,B; }
        field(9; Flag; Boolean) { }
        field(10; G; Guid) { }
        field(11; Body; Blob) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

codeunit 77812 "Filter Dots Only Types"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TrySetFilter(var RecRef: RecordRef; FieldNo: Integer; Filter: Text)
    begin
        RecRef.Field(FieldNo).SetFilter(Filter);
    end;

    [TryFunction]
    local procedure TryRecordSetFilter(var Row: Record "FC Dots Row"; FieldNo: Integer; Filter: Text)
    begin
        case FieldNo of
            1:
                Row.SetFilter("Code", Filter);
            2:
                Row.SetFilter(Num, Filter);
            3:
                Row.SetFilter(Big, Filter);
            4:
                Row.SetFilter(Amt, Filter);
            5:
                Row.SetFilter(D, Filter);
            6:
                Row.SetFilter(T, Filter);
            7:
                Row.SetFilter(DT, Filter);
            8:
                Row.SetFilter(Opt, Filter);
            9:
                Row.SetFilter(Flag, Filter);
            10:
                Row.SetFilter(G, Filter);
        end;
    end;

    local procedure Seed()
    var
        Row: Record "FC Dots Row";
    begin
        Row.DeleteAll();
        Row."Code" := 'A';
        Row.Num := 1;
        Row.Insert();
        Row."Code" := 'B';
        Row.Num := 2;
        Row.Opt := Row.Opt::B;
        Row.Insert();
    end;

    local procedure ByRecord(FieldNo: Integer; Filter: Text): Text
    var
        Row: Record "FC Dots Row";
    begin
        if not TryRecordSetFilter(Row, FieldNo, Filter) then
            exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        exit('ok ' + Format(Row.Count()) + ' |' + Row.GetFilters());
    end;

    local procedure ByFieldRef(FieldNo: Integer; Filter: Text): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(Database::"FC Dots Row");
        if not TrySetFilter(RecRef, FieldNo, Filter) then
            exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        exit('ok ' + Format(RecRef.Count()) + ' |' + RecRef.GetFilters());
    end;

    [Test]
    procedure SetFilter_DotsOnly_PerType()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Observer.Observe('code', ByRecord(1, '..'));
        Observer.Observe('integer', ByRecord(2, '..'));
        Observer.Observe('bigInteger', ByRecord(3, '..'));
        Observer.Observe('decimal', ByRecord(4, '..'));
        Observer.Observe('date', ByRecord(5, '..'));
        Observer.Observe('time', ByRecord(6, '..'));
        Observer.Observe('dateTime', ByRecord(7, '..'));
        Observer.Observe('option', ByRecord(8, '..'));
        Observer.Observe('boolean', ByRecord(9, '..'));
        Observer.Observe('guid', ByRecord(10, '..'));
        Observer.Expect('code', 'error: The filter ".." is not valid for the Code field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('integer', 'error: The filter ".." is not valid for the Num field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('bigInteger', 'error: The filter ".." is not valid for the Big field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('decimal', 'error: The filter ".." is not valid for the Amt field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('date', 'error: The filter ".." is not valid for the D field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('time', 'error: The filter ".." is not valid for the T field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('dateTime', 'error: The filter ".." is not valid for the DT field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('option', 'error: The filter ".." is not valid for the Opt field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('boolean', 'error: The filter ".." is not valid for the Flag field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('guid', 'error: The filter ".." is not valid for the G field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_DotsOnly_Variants()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Observer.Observe('codeDotsOrB', ByRecord(1, '..|B'));
        Observer.Observe('codeSpacedDots', ByRecord(1, ' .. '));
        Observer.Observe('codeDotsAndB', ByRecord(1, '..&B'));
        Observer.Observe('integerDotsOr2', ByRecord(2, '..|2'));
        Observer.Observe('codeAOpen', ByRecord(1, 'A..'));
        Observer.Observe('codeOpenB', ByRecord(1, '..A'));
        Observer.Expect('codeDotsOrB', 'error: The filter "..|B" is not valid for the Code field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('codeSpacedDots', 'error: The filter " .. " is not valid for the Code field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('codeDotsAndB', 'error: The filter "..&B" is not valid for the Code field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('integerDotsOr2', 'error: The filter "..|2" is not valid for the Num field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('codeAOpen', 'ok 2 |Code: A..');
        Observer.Expect('codeOpenB', 'ok 1 |Code: ..A');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefSetFilter_DotsOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Observer.Observe('code', ByFieldRef(1, '..'));
        Observer.Observe('integer', ByFieldRef(2, '..'));
        Observer.Observe('date', ByFieldRef(5, '..'));
        Observer.Expect('code', 'error: The filter ".." is not valid for the Code field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('integer', 'error: The filter ".." is not valid for the Num field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('date', 'error: The filter ".." is not valid for the D field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Verify();
    end;

    local procedure ByFilteredRecord(Filter: Text): Text
    var
        Row: Record "FC Dots Row";
        Result: Text;
    begin
        Row.SetRange("Code", 'A');
        Row.SetRange(Num, 1);
        if TryRecordSetFilter(Row, 1, Filter) then
            exit('ok ' + Format(Row.Count()) + ' |' + Row.GetFilters());
        Result := GetLastErrorText() + ' | ' + GetLastErrorCode();
        exit('error: ' + Result + ' | kept ' + Format(Row.Count()) + ' |' + Row.GetFilters());
    end;

    local procedure ByNamedField(FieldNo: Integer; Filter: Text): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(Database::"FC Dots Named Row");
        if not TrySetFilter(RecRef, FieldNo, Filter) then
            exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        exit('ok ' + Format(RecRef.Count()) + ' |' + RecRef.GetFilters());
    end;

    [TryFunction]
    local procedure TryNamedSetFilter(var Row: Record "FC Dots Named Row"; FieldNo: Integer; Filter: Text)
    begin
        case FieldNo of
            1:
                Row.SetFilter("No.", Filter);
            2:
                Row.SetFilter("Customer Name", Filter);
            3:
                Row.SetFilter("Parent No.", Filter);
            4:
                Row.SetFilter(Kind, Filter);
            5:
                Row.SetFilter(Status, Filter);
            6:
                Row.SetFilter("Line Count", Filter);
            7:
                Row.SetFilter("Code Filter", Filter);
            8:
                Row.SetFilter("Wait Time", Filter);
            9:
                Row.SetFilter("Due Formula", Filter);
            10:
                Row.SetFilter("Quantity (Base)", Filter);
            11:
                Row.SetFilter("Description 2", Filter);
            12:
                Row.SetFilter("Posting Date", Filter);
        end;
    end;

    local procedure ByNamedRecord(FieldNo: Integer; Filter: Text): Text
    var
        Row: Record "FC Dots Named Row";
    begin
        if not TryNamedSetFilter(Row, FieldNo, Filter) then
            exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        exit('ok ' + Format(Row.Count()) + ' |' + Row.GetFilters());
    end;

    [Test]
    procedure SetFilter_DotsOnly_FieldKinds()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Observer.Observe('no', ByNamedRecord(1, '..'));
        Observer.Observe('caption', ByNamedRecord(2, '..'));
        Observer.Observe('relation', ByNamedRecord(3, '..'));
        Observer.Observe('decimalCaption', ByNamedRecord(10, '..'));
        Observer.Observe('textCaption', ByNamedRecord(11, '..'));
        Observer.Observe('dateCaption', ByNamedRecord(12, '..'));
        Observer.Expect('no', 'error: The filter ".." is not valid for the No. field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('caption', 'error: The filter ".." is not valid for the Shown Customer field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('relation', 'error: The filter ".." is not valid for the Parent No. field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('decimalCaption', 'error: The filter ".." is not valid for the Shown Quantity (Base) field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('textCaption', 'error: The filter ".." is not valid for the Shown Description 2 field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Expect('dateCaption', 'error: The filter ".." is not valid for the Shown Posting Date field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty. | Filter:CSide');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_DotsOnly_RecordStates()
    var
        Row: Record "FC Dots Row";
        TempRow: Record "FC Dots Row" temporary;
        RecRef: RecordRef;
        Group: Integer;
        Rejected: Text;
        DotsOnCodeErr: Label 'The filter ".." is not valid for the Code field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty.', Locked = true;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        if not TryRecordSetFilter(TempRow, 1, '..') then
            Observer.Observe('temporary', GetLastErrorText() + ' | ' + GetLastErrorCode() + ' |' + TempRow.GetFilters());
        RecRef.GetTable(TempRow);
        if not TrySetFilter(RecRef, 1, '..') then
            Observer.Observe('temporaryRef', GetLastErrorText() + ' | ' + GetLastErrorCode() + ' |' + RecRef.GetFilters());
        Row.FilterGroup(2);
        if not TryRecordSetFilter(Row, 1, '..') then
            Observer.Observe('group2', GetLastErrorText() + ' | ' + GetLastErrorCode() + ' |' + Row.GetFilters());
        for Group := -1 to 12 do begin
            Row.FilterGroup(Group);
            if Group <> 6 then
                if not TryRecordSetFilter(Row, 1, '..') then
                    if (GetLastErrorText() = DotsOnCodeErr) and (GetLastErrorCode() = 'Filter:CSide') then
                        Rejected += Format(Group) + ' '
                    else
                        Rejected += Format(Group) + ': ' + GetLastErrorText() + ' | ' + GetLastErrorCode() + ' ';
        end;
        Observer.Observe('rejectedInGroups', Rejected);
        Row.FilterGroup(0);
        Observer.Observe('filtered', ByFilteredRecord('..'));
        Observer.Observe('filteredDotsOrB', ByFilteredRecord('..|B'));
        Clear(Row);
        Row.Get('B');
        if not TryRecordSetFilter(Row, 2, '..') then
            Observer.Observe('afterGet', GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | row ' + Row."Code" + ' |' + Row.GetFilters());
        Row.FindSet();
        if not TryRecordSetFilter(Row, 2, '..') then
            Observer.Observe('afterFindSet', GetLastErrorText() + ' | ' + GetLastErrorCode() + ' | row ' + Row."Code" + ' | next ' + Format(Row.Next()) + ' ' + Row."Code");
        if not TryRecordSetFilter(Row, 2, '..') then
            Row.SetFilter(Num, '2..');
        Observer.Observe('thenAnother', Format(Row.Count()) + ' |' + Row.GetFilters());
        Observer.Expect('temporary', 'The filter ".." is not valid for the Code field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide |');
        Observer.Expect('temporaryRef', 'The filter ".." is not valid for the Code field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide |');
        Observer.Expect('group2', 'The filter ".." is not valid for the Code field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide |');
        Observer.Expect('rejectedInGroups', '-1 0 1 2 3 4 5 7 8 9 10 11 12 ');
        Observer.Expect('filtered', 'error: The filter ".." is not valid for the Code field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide | kept 1 |Code: A, Num: 1');
        Observer.Expect('filteredDotsOrB', 'error: The filter "..|B" is not valid for the Code field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide | kept 1 |Code: A, Num: 1');
        Observer.Expect('afterGet', 'The filter ".." is not valid for the Num field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide | row B |');
        Observer.Expect('afterFindSet', 'The filter ".." is not valid for the Num field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty. | Filter:CSide | row A | next 1 B');
        Observer.Expect('thenAnother', '1 |Num: 2..');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_FilterGroupSix_NoFilterNoError()
    var
        Row: Record "FC Dots Row";
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Row.FilterGroup(6);
        Observer.Observe('dots', Format(TryRecordSetFilter(Row, 1, '..')) + ' ' + Format(Row.Count()) + ' |' + Row.GetFilters());
        Observer.Observe('value', Format(TryRecordSetFilter(Row, 1, 'B')) + ' ' + Format(Row.Count()) + ' |' + Row.GetFilters());
        Observer.Observe('group', Format(Row.FilterGroup()));
        Observer.Expect('dots', 'Yes 2 |');
        Observer.Expect('value', 'Yes 2 |');
        Observer.Expect('group', '6');
        Observer.Verify();
    end;

    // The texts of LoneRangeTexts on one field: how many raise the error of '..' with the text as written, then every other answer.
    local procedure Grid(RecRef: RecordRef; FieldNo: Integer; FieldRefCall: Boolean): Text
    var
        Filter: Text;
        Answer: Text;
        Others: Text;
        Rejected: Integer;
    begin
        foreach Filter in LoneRangeTexts() do begin
            case true of
                FieldRefCall and (RecRef.Number = Database::"FC Dots Row"):
                    Answer := ByFieldRef(FieldNo, Filter);
                FieldRefCall:
                    Answer := ByNamedField(FieldNo, Filter);
                RecRef.Number = Database::"FC Dots Row":
                    Answer := ByRecord(FieldNo, Filter);
                else
                    Answer := ByNamedRecord(FieldNo, Filter);
            end;
            if Answer = 'error: The filter "' + Filter + '" is not valid for the ' + RecRef.Field(FieldNo).Caption + ' field on the ' + RecRef.Caption + ' table. Both sides of the range (''..'') cannot be empty. | Filter:CSide' then
                Rejected += 1
            else
                Others += ' [' + Filter + '] ' + Answer;
        end;
        exit(Format(Rejected) + ' of ' + Format(LoneRangeTexts().Count()) + ' rejected' + Others);
    end;

    // A range without a value on either side as the first term: alone, with blanks, and before any other term.
    local procedure LoneRangeTexts() Texts: List of [Text]
    begin
        Texts.Add('..');
        Texts.Add('.. ');
        Texts.Add(' ..');
        Texts.Add(' .. ');
        Texts.Add('  ..  ');
        Texts.Add('..|1');
        Texts.Add('..&1');
        Texts.Add('..|b');
        Texts.Add('.. | 1');
        Texts.Add(' .. & 1');
        Texts.Add('..|1|2');
        Texts.Add('..&1|2');
        Texts.Add('..|');
        Texts.Add('..&');
        Texts.Add('..|..');
        Texts.Add('..&..');
        Texts.Add('..|1..2');
        Texts.Add('..|1..');
        Texts.Add('..|<>');
        Texts.Add('..|<>1');
        Texts.Add('..&>=1');
        Texts.Add('..|A*');
        Texts.Add('..|@b');
        Texts.Add('..|''B''');
        Texts.Add('..|(1)');
        Texts.Add('....');
        Texts.Add('(..)');
        Texts.Add('..)');
    end;

    [Test]
    procedure SetFilter_LoneRangeTexts_EveryType()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RecRef.Open(Database::"FC Dots Row");
        Observer.Observe('code', Grid(RecRef, 1, false));
        Observer.Observe('integer', Grid(RecRef, 2, false));
        Observer.Observe('bigInteger', Grid(RecRef, 3, false));
        Observer.Observe('decimal', Grid(RecRef, 4, false));
        Observer.Observe('date', Grid(RecRef, 5, false));
        Observer.Observe('time', Grid(RecRef, 6, false));
        Observer.Observe('dateTime', Grid(RecRef, 7, false));
        Observer.Observe('option', Grid(RecRef, 8, false));
        Observer.Observe('boolean', Grid(RecRef, 9, false));
        Observer.Observe('guid', Grid(RecRef, 10, false));
        RecRef.Close();
        RecRef.Open(Database::"FC Dots Named Row");
        Observer.Observe('optionCaption', Grid(RecRef, 4, false));
        Observer.Observe('enum', Grid(RecRef, 5, false));
        Observer.Observe('duration', Grid(RecRef, 8, false));
        Observer.Observe('dateFormula', Grid(RecRef, 9, false));
        Observer.Observe('text', Grid(RecRef, 11, false));
        Observer.Observe('flowField', Grid(RecRef, 6, false));
        Observer.Observe('flowFilter', Grid(RecRef, 7, false));
        Observer.Expect('code', '28 of 28 rejected');
        Observer.Expect('integer', '28 of 28 rejected');
        Observer.Expect('bigInteger', '28 of 28 rejected');
        Observer.Expect('decimal', '28 of 28 rejected');
        Observer.Expect('date', '28 of 28 rejected');
        Observer.Expect('time', '28 of 28 rejected');
        Observer.Expect('dateTime', '28 of 28 rejected');
        Observer.Expect('option', '28 of 28 rejected');
        Observer.Expect('boolean', '28 of 28 rejected');
        Observer.Expect('guid', '28 of 28 rejected');
        Observer.Expect('optionCaption', '28 of 28 rejected');
        Observer.Expect('enum', '28 of 28 rejected');
        Observer.Expect('duration', '28 of 28 rejected');
        Observer.Expect('dateFormula', '28 of 28 rejected');
        Observer.Expect('text', '28 of 28 rejected');
        Observer.Expect('flowField', '28 of 28 rejected');
        Observer.Expect('flowFilter', '28 of 28 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefSetFilter_LoneRangeTexts_EveryType()
    var
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RecRef.Open(Database::"FC Dots Row");
        Observer.Observe('code', Grid(RecRef, 1, true));
        Observer.Observe('integer', Grid(RecRef, 2, true));
        Observer.Observe('bigInteger', Grid(RecRef, 3, true));
        Observer.Observe('decimal', Grid(RecRef, 4, true));
        Observer.Observe('date', Grid(RecRef, 5, true));
        Observer.Observe('time', Grid(RecRef, 6, true));
        Observer.Observe('dateTime', Grid(RecRef, 7, true));
        Observer.Observe('option', Grid(RecRef, 8, true));
        Observer.Observe('boolean', Grid(RecRef, 9, true));
        Observer.Observe('guid', Grid(RecRef, 10, true));
        RecRef.Close();
        RecRef.Open(Database::"FC Dots Named Row");
        Observer.Observe('optionCaption', Grid(RecRef, 4, true));
        Observer.Observe('enum', Grid(RecRef, 5, true));
        Observer.Observe('duration', Grid(RecRef, 8, true));
        Observer.Observe('dateFormula', Grid(RecRef, 9, true));
        Observer.Observe('text', Grid(RecRef, 11, true));
        Observer.Observe('flowField', Grid(RecRef, 6, true));
        Observer.Observe('flowFilter', Grid(RecRef, 7, true));
        Observer.Expect('code', '28 of 28 rejected');
        Observer.Expect('integer', '28 of 28 rejected');
        Observer.Expect('bigInteger', '28 of 28 rejected');
        Observer.Expect('decimal', '28 of 28 rejected');
        Observer.Expect('date', '28 of 28 rejected');
        Observer.Expect('time', '28 of 28 rejected');
        Observer.Expect('dateTime', '28 of 28 rejected');
        Observer.Expect('option', '28 of 28 rejected');
        Observer.Expect('boolean', '28 of 28 rejected');
        Observer.Expect('guid', '28 of 28 rejected');
        Observer.Expect('optionCaption', '28 of 28 rejected');
        Observer.Expect('enum', '28 of 28 rejected');
        Observer.Expect('duration', '28 of 28 rejected');
        Observer.Expect('dateFormula', '28 of 28 rejected');
        Observer.Expect('text', '28 of 28 rejected');
        Observer.Expect('flowField', '28 of 28 rejected');
        Observer.Expect('flowFilter', '28 of 28 rejected');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_DotsOnly_StatementsAndArguments()
    var
        Row: Record "FC Dots Row";
        Named: Record "FC Dots Named Row";
        Numbers: Record Integer;
        CodeFilter: Code[20];
        AnyFilter: Variant;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        asserterror Row.SetFilter("Code", '..');
        Observer.ObserveError('statement');
        CodeFilter := '..';
        asserterror Row.SetFilter("Code", CodeFilter);
        Observer.ObserveError('codeVariable');
        AnyFilter := '..';
        asserterror Row.SetFilter("Code", AnyFilter);
        Observer.ObserveError('variantOfText');
        asserterror Numbers.SetFilter(Number, '..');
        Observer.ObserveError('virtualTable');
        asserterror Named.SetFilter("Extension Code", '..');
        Observer.ObserveError('extensionField');
        Observer.Expect('statement|text', 'The filter ".." is not valid for the Code field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('statement|code', 'Filter:CSide');
        Observer.Expect('codeVariable|text', 'The filter ".." is not valid for the Code field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('codeVariable|code', 'Filter:CSide');
        Observer.Expect('variantOfText|text', 'The filter ".." is not valid for the Code field on the FC Dots Row table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('variantOfText|code', 'Filter:CSide');
        Observer.Expect('virtualTable|text', 'The filter ".." is not valid for the Number field on the Integer table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('virtualTable|code', 'Filter:CSide');
        Observer.Expect('extensionField|text', 'The filter ".." is not valid for the Shown Extension Code field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('extensionField|code', 'Filter:CSide');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_DotsOnly_CaptionClass()
    var
        Named: Record "FC Dots Named Row";
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        asserterror Named.SetFilter("Classed Code", '..');
        Observer.ObserveError('captionClass');
        Observer.Expect('captionClass|text', 'The filter ".." is not valid for the Shown Class field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('captionClass|code', 'Filter:CSide');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_DotsOnly_SystemFields()
    var
        Named: Record "FC Dots Named Row";
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        asserterror Named.SetFilter(SystemId, '..');
        Observer.ObserveError('systemId');
        asserterror Named.SetFilter(SystemCreatedAt, '..');
        Observer.ObserveError('systemCreatedAt');
        asserterror Named.SetFilter(SystemCreatedBy, '..');
        Observer.ObserveError('systemCreatedBy');
        asserterror Named.SetFilter(SystemModifiedAt, '..');
        Observer.ObserveError('systemModifiedAt');
        asserterror Named.SetFilter(SystemModifiedBy, '..');
        Observer.ObserveError('systemModifiedBy');
        asserterror Named.SetFilter(SystemRowVersion, '..');
        Observer.ObserveError('systemRowVersion');
        Observer.Expect('systemId|text', 'The filter ".." is not valid for the System ID field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('systemId|code', 'Filter:CSide');
        Observer.Expect('systemCreatedAt|text', 'The filter ".." is not valid for the Created At field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('systemCreatedAt|code', 'Filter:CSide');
        Observer.Expect('systemCreatedBy|text', 'The filter ".." is not valid for the Created By field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('systemCreatedBy|code', 'Filter:CSide');
        Observer.Expect('systemModifiedAt|text', 'The filter ".." is not valid for the Modified At field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('systemModifiedAt|code', 'Filter:CSide');
        Observer.Expect('systemModifiedBy|text', 'The filter ".." is not valid for the Modified By field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('systemModifiedBy|code', 'Filter:CSide');
        Observer.Expect('systemRowVersion|text', 'The filter ".." is not valid for the timestamp field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('systemRowVersion|code', 'Filter:CSide');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefSetFilter_DotsOnly_SystemFields()
    var
        Named: Record "FC Dots Named Row";
        RecRef: RecordRef;
        FldRef: FieldRef;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RecRef.Open(Database::"FC Dots Named Row");
        FldRef := RecRef.Field(Named.FieldNo(SystemId));
        asserterror FldRef.SetFilter('..');
        Observer.ObserveError('systemId');
        FldRef := RecRef.Field(Named.FieldNo(SystemCreatedAt));
        asserterror FldRef.SetFilter('..');
        Observer.ObserveError('systemCreatedAt');
        FldRef := RecRef.Field(Named.FieldNo(SystemCreatedBy));
        asserterror FldRef.SetFilter('..');
        Observer.ObserveError('systemCreatedBy');
        FldRef := RecRef.Field(Named.FieldNo(SystemModifiedAt));
        asserterror FldRef.SetFilter('..');
        Observer.ObserveError('systemModifiedAt');
        FldRef := RecRef.Field(Named.FieldNo(SystemModifiedBy));
        asserterror FldRef.SetFilter('..');
        Observer.ObserveError('systemModifiedBy');
        FldRef := RecRef.Field(Named.FieldNo(SystemRowVersion));
        asserterror FldRef.SetFilter('..');
        Observer.ObserveError('systemRowVersion');
        Observer.Expect('systemId|text', 'The filter ".." is not valid for the System ID field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('systemId|code', 'Filter:CSide');
        Observer.Expect('systemCreatedAt|text', 'The filter ".." is not valid for the Created At field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('systemCreatedAt|code', 'Filter:CSide');
        Observer.Expect('systemCreatedBy|text', 'The filter ".." is not valid for the Created By field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('systemCreatedBy|code', 'Filter:CSide');
        Observer.Expect('systemModifiedAt|text', 'The filter ".." is not valid for the Modified At field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('systemModifiedAt|code', 'Filter:CSide');
        Observer.Expect('systemModifiedBy|text', 'The filter ".." is not valid for the Modified By field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('systemModifiedBy|code', 'Filter:CSide');
        Observer.Expect('systemRowVersion|text', 'The filter ".." is not valid for the timestamp field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('systemRowVersion|code', 'Filter:CSide');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_DotsOnly_CaptionSources()
    var
        Named: Record "FC Dots Named Row";
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        asserterror Named.SetFilter("Multi Language Code", '..');
        Observer.ObserveError('captionML');
        asserterror Named.SetFilter("Modified Code", '..');
        Observer.ObserveError('modifiedCaption');
        Observer.Expect('captionML|text', 'The filter ".." is not valid for the Shown Multi Language field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('captionML|code', 'Filter:CSide');
        Observer.Expect('modifiedCaption|text', 'The filter ".." is not valid for the Shown Modified field on the Dots Named Rows table. Both sides of the range (''..'') cannot be empty.');
        Observer.Expect('modifiedCaption|code', 'Filter:CSide');
        Observer.Verify();
    end;
}

table 77813 "FC Dots Named Row"
{
    // local object: its own field names, captions, relation and field classes are under test
    Caption = 'Dots Named Rows';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Customer Name"; Code[50]) { Caption = 'Shown Customer'; }
        field(3; "Parent No."; Code[20]) { TableRelation = "FC Dots Named Row"."No."; }
        field(4; Kind; Option) { OptionMembers = A,B; OptionCaption = 'First,Second'; }
        field(5; Status; Enum "ALT Status") { }
        field(6; "Line Count"; Integer) { FieldClass = FlowField; CalcFormula = count("FC Dots Row"); }
        field(7; "Code Filter"; Code[20]) { FieldClass = FlowFilter; }
        field(8; "Wait Time"; Duration) { }
        field(9; "Due Formula"; DateFormula) { }
        field(10; "Quantity (Base)"; Decimal) { Caption = 'Shown Quantity (Base)'; }
        field(11; "Description 2"; Text[50]) { Caption = 'Shown Description 2'; }
        field(12; "Posting Date"; Date) { Caption = 'Shown Posting Date'; }
        field(13; "Classed Code"; Code[20]) { CaptionClass = '3,Shown Class'; }
        field(14; "Multi Language Code"; Code[20]) { CaptionML = ENU = 'Shown Multi Language', DEU = 'Mehrsprachig'; }
        field(15; "Modified Code"; Code[20]) { Caption = 'Shown Before'; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 77813 "FC Dots Named Row Ext" extends "FC Dots Named Row"
{
    fields
    {
        field(77813; "Extension Code"; Code[20]) { Caption = 'Shown Extension Code'; }
        modify("Modified Code") { Caption = 'Shown Modified'; }
    }
}
