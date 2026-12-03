// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 96915-96918 (REC G1W Row, REC G1W Holder, REC G1W Helper, REC G1W Setters)
// Probe: from al-runner issue 9977 (login matrix): three SingleInstance codeunits each set SetRange("No.", n) in filter group 1 on
//   their own global Record of one table, and every other Record variable of that table in the session (temporary ones too) then
//   counted only the rows of the last filter.
// Area: the setters and filters of filter group 1 (the global group) that record/filters/FilterGroupOtherVariable.al does not measure:
//   - a filter on the primary key field (FilterGroupOtherVariable.al filters a field outside the key);
//   - two setters on two fields (both filters stay) and two setters on one field (the later one replaces the earlier one);
//   - the setter is the global of a SingleInstance codeunit, read from another codeunit's local Record and temporary Record;
//   - the setter is a local of a procedure of another codeunit that has returned;
//   - SetFilter with an expression, and SetFilter(Field, '') by another variable;
//   - a reader that holds its own filter in group 0, and CopyFilters from such a reader;
//   - Reset while the setter's current group is 1, and Clear of the setter;
//   - groups 10 and 255 (FilterGroupOtherVariable.al measures 0 and 2 to 7).
// What BC did (local BC 27.5, 28.5 and 29.0 gave the same values):
//   - a key field filter in group 1 is seen by every other variable of the table, in its own group 1 (GetFilters 'Id: 2');
//     its group 0 stays empty;
//   - filters on two fields set by two variables both stay ('Id: 2..4, Tag: 0'); a second SetRange on the same field
//     replaces the first, for the first setter too;
//   - a SingleInstance codeunit's global, or a local of another codeunit's procedure that has returned, sets it for the test
//     codeunit's records, the other codeunit's records and a temporary record of the table filled there (Count 1 of 5);
//   - SetFilter(Id, '2|4') is shared the same way; SetFilter(Id, '') by another variable takes it back;
//   - a reader's own group 0 filter is applied on top of it (Id 3 inside: 1 row, Id 5 outside: 0 rows); CopyFilters copies
//     only the reader's group 0 filter, the copy still sees group 1;
//   - Reset of the setter while its current group is 1, and Clear of the setter, leave the filter on the table; after Reset the
//     setter's current group is 0;
//   - groups 10 and 255 are not shared.
// Every test starts and ends by taking group 1 back through a fresh variable (SetRange(Field) in its group 1), so no filter stays.
// Not measured here: whether the filter is still there in the next test codeunit (the order of test codeunits depends on the CI
//   shard; a local standalone run saw it there).
// Observation form: every test ends in Finish(); the values are what BC produced.
// BC versions: 27.5, 28.5, 29.0

table 96915 "REC G1W Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 96916 "REC G1W Holder"
{
    SingleInstance = true;

    var
        Held: Record "REC G1W Row";

    procedure SetIdInGroup1(NewId: Integer)
    begin
        Held.FilterGroup(1);
        Held.SetRange(Id, NewId);
        Held.FilterGroup(0);
    end;

    procedure HeldCount(): Integer
    begin
        exit(Held.Count());
    end;
}

codeunit 96917 "REC G1W Helper"
{
    procedure LocalCount(): Integer
    var
        Row: Record "REC G1W Row";
    begin
        exit(Row.Count());
    end;

    procedure LocalGroup1Filters(): Text
    var
        Row: Record "REC G1W Row";
        Filters: Text;
    begin
        Row.FilterGroup(1);
        Filters := Row.GetFilters();
        Row.FilterGroup(0);
        exit(Filters);
    end;

    procedure TemporaryCount(): Integer
    var
        TempRow: Record "REC G1W Row" temporary;
        I: Integer;
    begin
        for I := 1 to 5 do begin
            TempRow.Init();
            TempRow.Id := I;
            TempRow.Insert();
        end;
        exit(TempRow.Count());
    end;

    procedure SetIdInGroup1AndReturn(NewId: Integer)
    var
        Row: Record "REC G1W Row";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Id, NewId);
        Row.FilterGroup(0);
    end;
}

codeunit 96918 "REC G1W Setters"
{
    Subtype = Test;

    local procedure Seed()
    var
        Row: Record "REC G1W Row";
        I: Integer;
    begin
        TakeBack();
        Row.DeleteAll();
        for I := 1 to 5 do begin
            Row.Init();
            Row.Id := I;
            Row.Tag := I mod 2;
            Row.Insert();
        end;
    end;

    local procedure TakeBack()
    var
        Row: Record "REC G1W Row";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Id);
        Row.SetRange(Tag);
        Row.FilterGroup(0);
    end;

    local procedure FreshCount(): Text
    var
        Row: Record "REC G1W Row";
    begin
        exit(Format(Row.Count()));
    end;

    local procedure FreshGroup1(): Text
    var
        Row: Record "REC G1W Row";
        Filters: Text;
    begin
        Row.FilterGroup(1);
        Filters := Row.GetFilters();
        Row.FilterGroup(0);
        exit(Filters);
    end;

    local procedure FreshGroup0(): Text
    var
        Row: Record "REC G1W Row";
    begin
        exit(Row.GetFilters());
    end;

    [Test]
    procedure KeyField_OtherVariable_Reads()
    var
        Observer: Codeunit "Probe Observer";
        Setter: Record "REC G1W Row";
    begin
        Seed();
        Observer.Observe('base', FreshCount());
        Setter.FilterGroup(1);
        Setter.SetRange(Id, 2);
        Setter.FilterGroup(0);
        Observer.Observe('setter_count', Format(Setter.Count()));
        Observer.Observe('other_count', FreshCount());
        Observer.Observe('other_group1', FreshGroup1());
        Observer.Observe('other_group0', FreshGroup0());
        TakeBack();
        Observer.Observe('after_takeback_count', FreshCount());
        Observer.Observe('after_takeback_setter_count', Format(Setter.Count()));
        Observer.Expect('base', '5');
        Observer.Expect('setter_count', '1');
        Observer.Expect('other_count', '1');
        Observer.Expect('other_group1', 'Id: 2');
        Observer.Expect('other_group0', '');
        Observer.Expect('after_takeback_count', '5');
        Observer.Expect('after_takeback_setter_count', '5');
        Observer.Verify();
    end;

    [Test]
    procedure TwoSetters_TwoFields_BothStay()
    var
        Observer: Codeunit "Probe Observer";
        First: Record "REC G1W Row";
        Second: Record "REC G1W Row";
    begin
        Seed();
        First.FilterGroup(1);
        First.SetRange(Id, 2, 4);
        First.FilterGroup(0);
        Second.FilterGroup(1);
        Second.SetRange(Tag, 0);
        Second.FilterGroup(0);
        Observer.Observe('other_count', FreshCount());
        Observer.Observe('other_group1', FreshGroup1());
        Observer.Observe('first_count', Format(First.Count()));
        First.FilterGroup(1);
        Observer.Observe('first_group1', First.GetFilters());
        First.FilterGroup(0);
        TakeBack();
        Observer.Observe('after_takeback_count', FreshCount());
        Observer.Expect('other_count', '2');
        Observer.Expect('other_group1', 'Id: 2..4, Tag: 0');
        Observer.Expect('first_count', '2');
        Observer.Expect('first_group1', 'Id: 2..4, Tag: 0');
        Observer.Expect('after_takeback_count', '5');
        Observer.Verify();
    end;

    [Test]
    procedure TwoSetters_OneField_LaterReplaces()
    var
        Observer: Codeunit "Probe Observer";
        First: Record "REC G1W Row";
        Second: Record "REC G1W Row";
    begin
        Seed();
        First.FilterGroup(1);
        First.SetRange(Id, 2);
        First.FilterGroup(0);
        Second.FilterGroup(1);
        Second.SetRange(Id, 3);
        Second.FilterGroup(0);
        Observer.Observe('other_count', FreshCount());
        Observer.Observe('other_group1', FreshGroup1());
        First.FilterGroup(1);
        Observer.Observe('first_group1', First.GetFilters());
        First.FilterGroup(0);
        Observer.Observe('first_count', Format(First.Count()));
        TakeBack();
        Observer.Observe('after_takeback_count', FreshCount());
        Observer.Expect('other_count', '1');
        Observer.Expect('other_group1', 'Id: 3');
        Observer.Expect('first_group1', 'Id: 3');
        Observer.Expect('first_count', '1');
        Observer.Expect('after_takeback_count', '5');
        Observer.Verify();
    end;

    [Test]
    procedure SingleInstanceGlobal_OtherCodeunit_Reads()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "REC G1W Holder";
        Helper: Codeunit "REC G1W Helper";
    begin
        Seed();
        Holder.SetIdInGroup1(2);
        Observer.Observe('holder_count', Format(Holder.HeldCount()));
        Observer.Observe('helper_local_count', Format(Helper.LocalCount()));
        Observer.Observe('helper_local_group1', Helper.LocalGroup1Filters());
        Observer.Observe('helper_temporary_count', Format(Helper.TemporaryCount()));
        Observer.Observe('test_count', FreshCount());
        Holder.SetIdInGroup1(4);
        Observer.Observe('second_set_helper_group1', Helper.LocalGroup1Filters());
        TakeBack();
        Observer.Observe('after_takeback_holder_count', Format(Holder.HeldCount()));
        Observer.Observe('after_takeback_helper_count', Format(Helper.LocalCount()));
        Observer.Expect('holder_count', '1');
        Observer.Expect('helper_local_count', '1');
        Observer.Expect('helper_local_group1', 'Id: 2');
        Observer.Expect('helper_temporary_count', '1');
        Observer.Expect('test_count', '1');
        Observer.Expect('second_set_helper_group1', 'Id: 4');
        Observer.Expect('after_takeback_holder_count', '5');
        Observer.Expect('after_takeback_helper_count', '5');
        Observer.Verify();
    end;

    [Test]
    procedure OtherCodeunitLocal_AfterReturn_Reads()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "REC G1W Helper";
    begin
        Seed();
        Helper.SetIdInGroup1AndReturn(3);
        Observer.Observe('test_count', FreshCount());
        Observer.Observe('test_group1', FreshGroup1());
        Observer.Observe('helper_local_count', Format(Helper.LocalCount()));
        TakeBack();
        Observer.Observe('after_takeback_count', FreshCount());
        Observer.Expect('test_count', '1');
        Observer.Expect('test_group1', 'Id: 3');
        Observer.Expect('helper_local_count', '1');
        Observer.Expect('after_takeback_count', '5');
        Observer.Verify();
    end;

    [Test]
    procedure SetFilter_Expression_And_EmptyByOther()
    var
        Observer: Codeunit "Probe Observer";
        Setter: Record "REC G1W Row";
        Other: Record "REC G1W Row";
    begin
        Seed();
        Setter.FilterGroup(1);
        Setter.SetFilter(Id, '2|4');
        Setter.FilterGroup(0);
        Observer.Observe('other_count', FreshCount());
        Observer.Observe('other_group1', FreshGroup1());
        Other.FilterGroup(1);
        Other.SetFilter(Id, '');
        Other.FilterGroup(0);
        Observer.Observe('after_empty_setfilter_count', FreshCount());
        Observer.Observe('after_empty_setfilter_group1', FreshGroup1());
        Observer.Observe('after_empty_setfilter_setter_count', Format(Setter.Count()));
        TakeBack();
        Observer.Expect('other_count', '2');
        Observer.Expect('other_group1', 'Id: 2|4');
        Observer.Expect('after_empty_setfilter_count', '5');
        Observer.Expect('after_empty_setfilter_group1', '');
        Observer.Expect('after_empty_setfilter_setter_count', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Reader_OwnGroup0Filter_And_CopyFilters()
    var
        Observer: Codeunit "Probe Observer";
        Setter: Record "REC G1W Row";
        Reader: Record "REC G1W Row";
        Copy: Record "REC G1W Row";
    begin
        Seed();
        Setter.FilterGroup(1);
        Setter.SetRange(Id, 2, 4);
        Setter.FilterGroup(0);
        Reader.SetRange(Id, 3);
        Observer.Observe('reader_inside_count', Format(Reader.Count()));
        Observer.Observe('reader_group0', Reader.GetFilters());
        Reader.FilterGroup(1);
        Observer.Observe('reader_group1', Reader.GetFilters());
        Reader.FilterGroup(0);
        Copy.CopyFilters(Reader);
        Observer.Observe('copy_count', Format(Copy.Count()));
        Observer.Observe('copy_group0', Copy.GetFilters());
        Reader.SetRange(Id, 5);
        Observer.Observe('reader_outside_count', Format(Reader.Count()));
        TakeBack();
        Observer.Observe('after_takeback_reader_count', Format(Reader.Count()));
        Observer.Expect('reader_inside_count', '1');
        Observer.Expect('reader_group0', 'Id: 3');
        Observer.Expect('reader_group1', 'Id: 2..4');
        Observer.Expect('copy_count', '1');
        Observer.Expect('copy_group0', 'Id: 3');
        Observer.Expect('reader_outside_count', '0');
        Observer.Expect('after_takeback_reader_count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Setter_ResetInGroup1_And_Clear()
    var
        Observer: Codeunit "Probe Observer";
        Setter: Record "REC G1W Row";
    begin
        Seed();
        Setter.FilterGroup(1);
        Setter.SetRange(Id, 2);
        Setter.Reset();
        Observer.Observe('after_reset_in_group1_count', FreshCount());
        Observer.Observe('after_reset_in_group1_group1', FreshGroup1());
        Observer.Observe('after_reset_in_group1_setter_group', Format(Setter.FilterGroup()));
        TakeBack();
        Setter.FilterGroup(1);
        Setter.SetRange(Id, 3);
        Setter.FilterGroup(0);
        Clear(Setter);
        Observer.Observe('after_clear_count', FreshCount());
        Observer.Observe('after_clear_group1', FreshGroup1());
        TakeBack();
        Observer.Observe('after_takeback_count', FreshCount());
        Observer.Expect('after_reset_in_group1_count', '1');
        Observer.Expect('after_reset_in_group1_group1', 'Id: 2');
        Observer.Expect('after_reset_in_group1_setter_group', '0');
        Observer.Expect('after_clear_count', '1');
        Observer.Expect('after_clear_group1', 'Id: 3');
        Observer.Expect('after_takeback_count', '5');
        Observer.Verify();
    end;

    [Test]
    procedure Groups10And255_NotShared()
    var
        Observer: Codeunit "Probe Observer";
        Setter: Record "REC G1W Row";
        Other: Record "REC G1W Row";
    begin
        Seed();
        Setter.FilterGroup(10);
        Setter.SetRange(Id, 2);
        Setter.FilterGroup(0);
        Observer.Observe('g10_setter_count', Format(Setter.Count()));
        Observer.Observe('g10_other_count', FreshCount());
        Other.FilterGroup(10);
        Observer.Observe('g10_other_group10', Other.GetFilters());
        Other.FilterGroup(0);
        Setter.Reset();
        Setter.FilterGroup(255);
        Setter.SetRange(Id, 2);
        Setter.FilterGroup(0);
        Observer.Observe('g255_setter_count', Format(Setter.Count()));
        Observer.Observe('g255_other_count', FreshCount());
        Other.FilterGroup(255);
        Observer.Observe('g255_other_group255', Other.GetFilters());
        Other.FilterGroup(0);
        Observer.Observe('fresh_group1', FreshGroup1());
        Observer.Expect('g10_setter_count', '1');
        Observer.Expect('g10_other_count', '5');
        Observer.Expect('g10_other_group10', '');
        Observer.Expect('g255_setter_count', '1');
        Observer.Expect('g255_other_count', '5');
        Observer.Expect('g255_other_group255', '');
        Observer.Expect('fresh_group1', '');
        Observer.Verify();
    end;
}
