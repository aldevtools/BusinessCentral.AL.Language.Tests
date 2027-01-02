// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 97445-97452 (REC FG1 Row 1 to 7, REC FG1 Other Variable) and 67487-67488 (REC FG1 Form Row, REC FG1 Form Kind)
//   and, for the FlowField questions, 68102-68106 (REC FG1 Lookup Parent, Lookup Row, Exist Denied, Exist Row, Flow Only Row)
// Probe: from al-runner issue 7586 item 3 (DeleteAll on a record while another variable of the same table holds a filter in filter
//   group 1; met in Microsoft's test apps). The FlowField questions are from al-runner issue 10646.
// Area: a filter that one variable sets in a filter group, seen from ANOTHER variable of the same table that never set a filter.
//   - groups 0, 2, 3, 4, 5, 6, 7 and -1 (the other variable's Count), then group 1;
//   - group 1 from a Record variable: the other variable's Count, IsEmpty, Get of a row outside the filter, the filter text it reads in
//     its own group 1, Count after Reset and after Clear, DeleteAll, and what is left once the first variable takes its filter back;
//   - group 1 set by a variable that then goes out of scope: FindSet, Get, Insert of a row outside the filter, Modify of a row so that
//     it leaves the filter, ModifyAll, and every row once the filter is taken back by a third variable;
//   - whether the filter is still there in the next test of the codeunit;
//   - group 1 set on a temporary record (database variable and second temporary variable), set through a RecordRef (Record variable and
//     second RecordRef), and set on a Record variable (RecordRef and temporary variable).
//   - group 1 filters on a lookup FlowField, on an exist FlowField that reads a FlowFilter, and on a FlowFilter alone: what another
//     variable sees after Init, its own SetRange, Clear, Get, FindFirst, FindLast, IsEmpty, Modify and Delete, CalcFields, and after
//     the row the FlowField reads changes (these tests start with Initialize, which takes the earlier filters back).
//   Every test reads the table through a fresh variable first ('base'), so a filter left by an earlier step shows.
// Already pinned elsewhere, not repeated: after Page.Run(Page, Rec) with a filter in group 1 of Rec, a later DeleteAll and Count of a
//   fresh variable see only the rows in that filter (types/text-code-char/P145PageRunView.al, SfSeed, seed_before); the filter groups
//   of one variable (P68F_FilterGroup.al, GetRangeFilterGroups.al).
// local object: a filter in group 1 can stay on the table for the session (P145PageRunView.al), so each question has its own table and
//   no shared fixture table is changed for other test codeunits.
// Observation form: every test ends in Finish(); the values are what BC produced.
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

table 97445 "REC FG1 Row 1"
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

table 97446 "REC FG1 Row 2"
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

table 97447 "REC FG1 Row 3"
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

table 97448 "REC FG1 Row 4"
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

table 97449 "REC FG1 Row 5"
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

table 97450 "REC FG1 Row 6"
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

table 97451 "REC FG1 Row 7"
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

codeunit 97452 "REC FG1 Other Variable"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed1()
    var
        Row: Record "REC FG1 Row 1";
    begin
        Row.DeleteAll();
        Add1(1, 1);
        Add1(2, 2);
        Add1(3, 1);
        Add1(4, 2);
    end;

    local procedure Add1(NewId: Integer; NewTag: Integer)
    var
        Row: Record "REC FG1 Row 1";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        if Row.Insert() then;
    end;

    // Count and rows (id:tag) read through a variable that never set a filter.
    local procedure Fresh1(): Text
    var
        Row: Record "REC FG1 Row 1";
        Result: Text;
    begin
        Result := Format(Row.Count()) + ' [';
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + ':' + Format(Row.Tag) + ' ';
            until Row.Next() = 0;
        exit(Result + ']');
    end;

    // The filter text a variable that never set a filter reads in its own group 1.
    local procedure FreshGroup1Filter1(): Text
    var
        Row: Record "REC FG1 Row 1";
        Result: Text;
    begin
        Row.FilterGroup(1);
        Result := Row.GetFilters();
        Row.FilterGroup(0);
        exit(Result);
    end;

    local procedure SetGroup1In1(TagValue: Integer)
    var
        Row: Record "REC FG1 Row 1";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Tag, TagValue);
        Row.FilterGroup(0);
    end;

    local procedure ClearGroup1In1()
    var
        Row: Record "REC FG1 Row 1";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Tag);
        Row.FilterGroup(0);
    end;

    local procedure Seed2()
    var
        Row: Record "REC FG1 Row 2";
    begin
        Row.DeleteAll();
        Add2(1, 1);
        Add2(2, 2);
        Add2(3, 1);
        Add2(4, 2);
    end;

    local procedure Add2(NewId: Integer; NewTag: Integer)
    var
        Row: Record "REC FG1 Row 2";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        if Row.Insert() then;
    end;

    // Count and rows (id:tag) read through a variable that never set a filter.
    local procedure Fresh2(): Text
    var
        Row: Record "REC FG1 Row 2";
        Result: Text;
    begin
        Result := Format(Row.Count()) + ' [';
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + ':' + Format(Row.Tag) + ' ';
            until Row.Next() = 0;
        exit(Result + ']');
    end;

    // The filter text a variable that never set a filter reads in its own group 1.
    local procedure FreshGroup1Filter2(): Text
    var
        Row: Record "REC FG1 Row 2";
        Result: Text;
    begin
        Row.FilterGroup(1);
        Result := Row.GetFilters();
        Row.FilterGroup(0);
        exit(Result);
    end;

    local procedure SetGroup1In2(TagValue: Integer)
    var
        Row: Record "REC FG1 Row 2";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Tag, TagValue);
        Row.FilterGroup(0);
    end;

    local procedure ClearGroup1In2()
    var
        Row: Record "REC FG1 Row 2";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Tag);
        Row.FilterGroup(0);
    end;

    local procedure Seed3()
    var
        Row: Record "REC FG1 Row 3";
    begin
        Row.DeleteAll();
        Add3(1, 1);
        Add3(2, 2);
        Add3(3, 1);
        Add3(4, 2);
    end;

    local procedure Add3(NewId: Integer; NewTag: Integer)
    var
        Row: Record "REC FG1 Row 3";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        if Row.Insert() then;
    end;

    // Count and rows (id:tag) read through a variable that never set a filter.
    local procedure Fresh3(): Text
    var
        Row: Record "REC FG1 Row 3";
        Result: Text;
    begin
        Result := Format(Row.Count()) + ' [';
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + ':' + Format(Row.Tag) + ' ';
            until Row.Next() = 0;
        exit(Result + ']');
    end;

    // The filter text a variable that never set a filter reads in its own group 1.
    local procedure FreshGroup1Filter3(): Text
    var
        Row: Record "REC FG1 Row 3";
        Result: Text;
    begin
        Row.FilterGroup(1);
        Result := Row.GetFilters();
        Row.FilterGroup(0);
        exit(Result);
    end;

    local procedure SetGroup1In3(TagValue: Integer)
    var
        Row: Record "REC FG1 Row 3";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Tag, TagValue);
        Row.FilterGroup(0);
    end;

    local procedure ClearGroup1In3()
    var
        Row: Record "REC FG1 Row 3";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Tag);
        Row.FilterGroup(0);
    end;

    local procedure Seed4()
    var
        Row: Record "REC FG1 Row 4";
    begin
        Row.DeleteAll();
        Add4(1, 1);
        Add4(2, 2);
        Add4(3, 1);
        Add4(4, 2);
    end;

    local procedure Add4(NewId: Integer; NewTag: Integer)
    var
        Row: Record "REC FG1 Row 4";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        if Row.Insert() then;
    end;

    // Count and rows (id:tag) read through a variable that never set a filter.
    local procedure Fresh4(): Text
    var
        Row: Record "REC FG1 Row 4";
        Result: Text;
    begin
        Result := Format(Row.Count()) + ' [';
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + ':' + Format(Row.Tag) + ' ';
            until Row.Next() = 0;
        exit(Result + ']');
    end;

    // The filter text a variable that never set a filter reads in its own group 1.
    local procedure FreshGroup1Filter4(): Text
    var
        Row: Record "REC FG1 Row 4";
        Result: Text;
    begin
        Row.FilterGroup(1);
        Result := Row.GetFilters();
        Row.FilterGroup(0);
        exit(Result);
    end;

    local procedure SetGroup1In4(TagValue: Integer)
    var
        Row: Record "REC FG1 Row 4";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Tag, TagValue);
        Row.FilterGroup(0);
    end;

    local procedure ClearGroup1In4()
    var
        Row: Record "REC FG1 Row 4";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Tag);
        Row.FilterGroup(0);
    end;

    local procedure Seed5()
    var
        Row: Record "REC FG1 Row 5";
    begin
        Row.DeleteAll();
        Add5(1, 1);
        Add5(2, 2);
        Add5(3, 1);
        Add5(4, 2);
    end;

    local procedure Add5(NewId: Integer; NewTag: Integer)
    var
        Row: Record "REC FG1 Row 5";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        if Row.Insert() then;
    end;

    // Count and rows (id:tag) read through a variable that never set a filter.
    local procedure Fresh5(): Text
    var
        Row: Record "REC FG1 Row 5";
        Result: Text;
    begin
        Result := Format(Row.Count()) + ' [';
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + ':' + Format(Row.Tag) + ' ';
            until Row.Next() = 0;
        exit(Result + ']');
    end;

    // The filter text a variable that never set a filter reads in its own group 1.
    local procedure FreshGroup1Filter5(): Text
    var
        Row: Record "REC FG1 Row 5";
        Result: Text;
    begin
        Row.FilterGroup(1);
        Result := Row.GetFilters();
        Row.FilterGroup(0);
        exit(Result);
    end;

    local procedure SetGroup1In5(TagValue: Integer)
    var
        Row: Record "REC FG1 Row 5";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Tag, TagValue);
        Row.FilterGroup(0);
    end;

    local procedure ClearGroup1In5()
    var
        Row: Record "REC FG1 Row 5";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Tag);
        Row.FilterGroup(0);
    end;

    local procedure Seed6()
    var
        Row: Record "REC FG1 Row 6";
    begin
        Row.DeleteAll();
        Add6(1, 1);
        Add6(2, 2);
        Add6(3, 1);
        Add6(4, 2);
    end;

    local procedure Add6(NewId: Integer; NewTag: Integer)
    var
        Row: Record "REC FG1 Row 6";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        if Row.Insert() then;
    end;

    // Count and rows (id:tag) read through a variable that never set a filter.
    local procedure Fresh6(): Text
    var
        Row: Record "REC FG1 Row 6";
        Result: Text;
    begin
        Result := Format(Row.Count()) + ' [';
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + ':' + Format(Row.Tag) + ' ';
            until Row.Next() = 0;
        exit(Result + ']');
    end;

    // The filter text a variable that never set a filter reads in its own group 1.
    local procedure FreshGroup1Filter6(): Text
    var
        Row: Record "REC FG1 Row 6";
        Result: Text;
    begin
        Row.FilterGroup(1);
        Result := Row.GetFilters();
        Row.FilterGroup(0);
        exit(Result);
    end;

    local procedure SetGroup1In6(TagValue: Integer)
    var
        Row: Record "REC FG1 Row 6";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Tag, TagValue);
        Row.FilterGroup(0);
    end;

    local procedure ClearGroup1In6()
    var
        Row: Record "REC FG1 Row 6";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Tag);
        Row.FilterGroup(0);
    end;

    local procedure Seed7()
    var
        Row: Record "REC FG1 Row 7";
    begin
        Row.DeleteAll();
        Add7(1, 1);
        Add7(2, 2);
        Add7(3, 1);
        Add7(4, 2);
    end;

    local procedure Add7(NewId: Integer; NewTag: Integer)
    var
        Row: Record "REC FG1 Row 7";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        if Row.Insert() then;
    end;

    // Count and rows (id:tag) read through a variable that never set a filter.
    local procedure Fresh7(): Text
    var
        Row: Record "REC FG1 Row 7";
        Result: Text;
    begin
        Result := Format(Row.Count()) + ' [';
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + ':' + Format(Row.Tag) + ' ';
            until Row.Next() = 0;
        exit(Result + ']');
    end;

    // The filter text a variable that never set a filter reads in its own group 1.
    local procedure FreshGroup1Filter7(): Text
    var
        Row: Record "REC FG1 Row 7";
        Result: Text;
    begin
        Row.FilterGroup(1);
        Result := Row.GetFilters();
        Row.FilterGroup(0);
        exit(Result);
    end;

    local procedure SetGroup1In7(TagValue: Integer)
    var
        Row: Record "REC FG1 Row 7";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Tag, TagValue);
        Row.FilterGroup(0);
    end;

    local procedure ClearGroup1In7()
    var
        Row: Record "REC FG1 Row 7";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Tag);
        Row.FilterGroup(0);
    end;

    [Test]
    procedure Group1_OtherVariable_CountGetDeleteAll()
    var
        Observer: Codeunit "Probe Observer";
        A: Record "REC FG1 Row 1";
        B: Record "REC FG1 Row 1";
    begin
        // The reported shape: A sets Tag = 1 in group 1 and goes back to group 0, then B, which never set a filter, runs DeleteAll.
        Seed1();
        Observer.Observe('base', Fresh1());
        A.FilterGroup(1);
        A.SetRange(Tag, 1);
        A.FilterGroup(0);
        Observer.Observe('a filters in group 0', A.GetFilters());
        Observer.Observe('a count', Format(A.Count()));
        Observer.Observe('b count', Format(B.Count()));
        Observer.Observe('b isempty', Format(B.IsEmpty()));
        Observer.Observe('b filters in group 0', B.GetFilters());
        Observer.Observe('fresh group 1 filter', FreshGroup1Filter1());
        Observer.Observe('b get 2', Format(B.Get(2)));
        Observer.Observe('b get 1', Format(B.Get(1)));
        B.Reset();
        Observer.Observe('b count after reset', Format(B.Count()));
        Clear(B);
        Observer.Observe('b count after clear', Format(B.Count()));
        B.DeleteAll();
        Observer.Observe('b count after deleteall', Format(B.Count()));
        Observer.Observe('a count after deleteall', Format(A.Count()));
        A.FilterGroup(1);
        A.SetRange(Tag);
        A.FilterGroup(0);
        Observer.Observe('a count after a took the filter back', Format(A.Count()));
        Observer.Observe('fresh after a took the filter back', Fresh1());
        Observer.Observe('fresh group 1 filter at the end', FreshGroup1Filter1());
        Observer.Expect('base', '4 [1:1 2:2 3:1 4:2 ]');
        Observer.Expect('a filters in group 0', '');
        Observer.Expect('a count', '2');
        Observer.Expect('b count', '2');
        Observer.Expect('b isempty', 'No');
        Observer.Expect('b filters in group 0', '');
        Observer.Expect('fresh group 1 filter', 'Tag: 1');
        Observer.Expect('b get 2', 'Yes');
        Observer.Expect('b get 1', 'Yes');
        Observer.Expect('b count after reset', '2');
        Observer.Expect('b count after clear', '2');
        Observer.Expect('b count after deleteall', '0');
        Observer.Expect('a count after deleteall', '0');
        Observer.Expect('a count after a took the filter back', '2');
        Observer.Expect('fresh after a took the filter back', '2 [2:2 4:2 ]');
        Observer.Expect('fresh group 1 filter at the end', '');
        Observer.Verify();
    end;

    local procedure OtherGroup(GroupNo: Integer): Text
    var
        A: Record "REC FG1 Row 2";
        Result: Text;
    begin
        A.FilterGroup(GroupNo);
        A.SetRange(Tag, 1);
        A.FilterGroup(0);
        Result := 'setter ' + Format(A.Count()) + ' | other ' + Fresh2();
        A.FilterGroup(GroupNo);
        A.SetRange(Tag);
        A.FilterGroup(0);
        exit(Result + ' | after ' + Fresh2());
    end;

    [Test]
    procedure OtherGroups_OtherVariable_Count()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed2();
        Observer.Observe('base', Fresh2());
        Observer.Observe('group 0', OtherGroup(0));
        Observer.Observe('group 2', OtherGroup(2));
        Observer.Observe('group 3', OtherGroup(3));
        Observer.Observe('group 4', OtherGroup(4));
        Observer.Observe('group 5', OtherGroup(5));
        Observer.Observe('group 6', OtherGroup(6));
        Observer.Observe('group 7', OtherGroup(7));
        Observer.Observe('group -1', OtherGroup(-1));
        Observer.Observe('group 1', OtherGroup(1));
        Observer.Expect('base', '4 [1:1 2:2 3:1 4:2 ]');
        Observer.Expect('group 0', 'setter 2 | other 4 [1:1 2:2 3:1 4:2 ] | after 4 [1:1 2:2 3:1 4:2 ]');
        Observer.Expect('group 2', 'setter 2 | other 4 [1:1 2:2 3:1 4:2 ] | after 4 [1:1 2:2 3:1 4:2 ]');
        Observer.Expect('group 3', 'setter 2 | other 4 [1:1 2:2 3:1 4:2 ] | after 4 [1:1 2:2 3:1 4:2 ]');
        Observer.Expect('group 4', 'setter 2 | other 4 [1:1 2:2 3:1 4:2 ] | after 4 [1:1 2:2 3:1 4:2 ]');
        Observer.Expect('group 5', 'setter 2 | other 4 [1:1 2:2 3:1 4:2 ] | after 4 [1:1 2:2 3:1 4:2 ]');
        Observer.Expect('group 6', 'setter 2 | other 4 [1:1 2:2 3:1 4:2 ] | after 4 [1:1 2:2 3:1 4:2 ]');
        Observer.Expect('group 7', 'setter 2 | other 4 [1:1 2:2 3:1 4:2 ] | after 4 [1:1 2:2 3:1 4:2 ]');
        Observer.Expect('group -1', 'setter 2 | other 4 [1:1 2:2 3:1 4:2 ] | after 4 [1:1 2:2 3:1 4:2 ]');
        Observer.Expect('group 1', 'setter 2 | other 2 [1:1 3:1 ] | after 4 [1:1 2:2 3:1 4:2 ]');
        Observer.Verify();
    end;

    [Test]
    procedure OtherGroups_OtherVariable_DeleteAll()
    var
        Observer: Codeunit "Probe Observer";
        A: Record "REC FG1 Row 2";
        B: Record "REC FG1 Row 2";
    begin
        // The control of the reported shape: the same steps with the filter in group 2.
        Seed2();
        Observer.Observe('base', Fresh2());
        A.FilterGroup(2);
        A.SetRange(Tag, 1);
        A.FilterGroup(0);
        Observer.Observe('b count', Format(B.Count()));
        B.DeleteAll();
        Observer.Observe('a count after deleteall', Format(A.Count()));
        A.FilterGroup(2);
        A.SetRange(Tag);
        A.FilterGroup(0);
        Observer.Observe('fresh after', Fresh2());
        Observer.Expect('base', '4 [1:1 2:2 3:1 4:2 ]');
        Observer.Expect('b count', '4');
        Observer.Expect('a count after deleteall', '0');
        Observer.Expect('fresh after', '0 []');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_SetterOutOfScope_ReadsAndWrites()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC FG1 Row 3";
    begin
        Seed3();
        Observer.Observe('base', Fresh3());
        SetGroup1In3(1);
        Observer.Observe('fresh', Fresh3());
        Observer.Observe('fresh group 1 filter', FreshGroup1Filter3());
        Observer.Observe('get 2', Format(R.Get(2)));
        Observer.Observe('get 1', Format(R.Get(1)));
        R.Init();
        R.Id := 5;
        R.Tag := 2;
        Observer.Observe('insert 5 with tag 2', Format(R.Insert()));
        Observer.Observe('get 5', Format(R.Get(5)));
        Observer.Observe('fresh after insert', Fresh3());
        if R.Get(1) then begin
            R.Tag := 2;
            Observer.Observe('modify 1 to tag 2', Format(R.Modify()));
        end else
            Observer.Observe('modify 1 to tag 2', 'no get');
        Observer.Observe('fresh after modify', Fresh3());
        R.Reset();
        R.ModifyAll(Tag, 7);
        Observer.Observe('fresh after modifyall', Fresh3());
        ClearGroup1In3();
        Observer.Observe('fresh after a third variable took the filter back', Fresh3());
        Observer.Observe('fresh group 1 filter at the end', FreshGroup1Filter3());
        Observer.Expect('base', '4 [1:1 2:2 3:1 4:2 ]');
        Observer.Expect('fresh', '2 [1:1 3:1 ]');
        Observer.Expect('fresh group 1 filter', 'Tag: 1');
        Observer.Expect('get 2', 'Yes');
        Observer.Expect('get 1', 'Yes');
        Observer.Expect('insert 5 with tag 2', 'Yes');
        Observer.Expect('get 5', 'Yes');
        Observer.Expect('fresh after insert', '2 [1:1 3:1 ]');
        Observer.Expect('modify 1 to tag 2', 'Yes');
        Observer.Expect('fresh after modify', '1 [3:1 ]');
        Observer.Expect('fresh after modifyall', '0 []');
        Observer.Expect('fresh after a third variable took the filter back', '5 [1:2 2:2 3:7 4:2 5:2 ]');
        Observer.Expect('fresh group 1 filter at the end', '');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_NextTest_Part1_SetAndLeave()
    var
        Observer: Codeunit "Probe Observer";
    begin
        // Sets the filter and ends without taking it back; the next test reads what is left.
        Seed4();
        Observer.Observe('base', Fresh4());
        SetGroup1In4(1);
        Observer.Observe('fresh', Fresh4());
        Observer.Expect('base', '4 [1:1 2:2 3:1 4:2 ]');
        Observer.Expect('fresh', '2 [1:1 3:1 ]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_NextTest_Part2_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('fresh group 1 filter at start', FreshGroup1Filter4());
        Add4(1, 1);
        Add4(2, 2);
        Add4(3, 1);
        Add4(4, 2);
        Observer.Observe('fresh after the four rows were added again', Fresh4());
        ClearGroup1In4();
        Observer.Observe('fresh after the filter was taken back', Fresh4());
        Observer.Expect('fresh group 1 filter at start', 'Tag: 1');
        Observer.Expect('fresh after the four rows were added again', '2 [1:1 3:1 ]');
        Observer.Expect('fresh after the filter was taken back', '4 [1:1 2:2 3:1 4:2 ]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_OnTemporaryRecord_OtherVariables()
    var
        Observer: Codeunit "Probe Observer";
        T1: Record "REC FG1 Row 5" temporary;
        T2: Record "REC FG1 Row 5" temporary;
    begin
        Seed5();
        Observer.Observe('base', Fresh5());
        T1.Id := 1;
        T1.Tag := 1;
        T1.Insert();
        T1.Id := 2;
        T1.Tag := 2;
        T1.Insert();
        T2.Id := 1;
        T2.Tag := 1;
        T2.Insert();
        T2.Id := 2;
        T2.Tag := 2;
        T2.Insert();
        T1.FilterGroup(1);
        T1.SetRange(Tag, 1);
        T1.FilterGroup(0);
        Observer.Observe('setter temporary count', Format(T1.Count()));
        Observer.Observe('other temporary count', Format(T2.Count()));
        Observer.Observe('database', Fresh5());
        Observer.Observe('database group 1 filter', FreshGroup1Filter5());
        T1.FilterGroup(1);
        T1.SetRange(Tag);
        T1.FilterGroup(0);
        Observer.Observe('database after', Fresh5());
        Observer.Expect('base', '4 [1:1 2:2 3:1 4:2 ]');
        Observer.Expect('setter temporary count', '1');
        Observer.Expect('other temporary count', '1');
        Observer.Expect('database', '2 [1:1 3:1 ]');
        Observer.Expect('database group 1 filter', 'Tag: 1');
        Observer.Expect('database after', '4 [1:1 2:2 3:1 4:2 ]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ThroughRecordRef_OtherVariables()
    var
        Observer: Codeunit "Probe Observer";
        Setter: RecordRef;
        Other: RecordRef;
        TagRef: FieldRef;
    begin
        Seed6();
        Observer.Observe('base', Fresh6());
        Setter.Open(Database::"REC FG1 Row 6");
        Setter.FilterGroup(1);
        TagRef := Setter.Field(2);
        TagRef.SetRange(1);
        Setter.FilterGroup(0);
        Observer.Observe('setter recordref count', Format(Setter.Count()));
        Other.Open(Database::"REC FG1 Row 6");
        Observer.Observe('other recordref count', Format(Other.Count()));
        Observer.Observe('record variable', Fresh6());
        Observer.Observe('record variable group 1 filter', FreshGroup1Filter6());
        Setter.FilterGroup(1);
        TagRef := Setter.Field(2);
        TagRef.SetRange();
        Setter.FilterGroup(0);
        Observer.Observe('record variable after', Fresh6());
        Observer.Expect('base', '4 [1:1 2:2 3:1 4:2 ]');
        Observer.Expect('setter recordref count', '2');
        Observer.Expect('other recordref count', '2');
        Observer.Expect('record variable', '2 [1:1 3:1 ]');
        Observer.Expect('record variable group 1 filter', 'Tag: 1');
        Observer.Expect('record variable after', '4 [1:1 2:2 3:1 4:2 ]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_OnRecordVariable_RecordRefAndTemporary()
    var
        Observer: Codeunit "Probe Observer";
        A: Record "REC FG1 Row 7";
        T: Record "REC FG1 Row 7" temporary;
        Other: RecordRef;
    begin
        Seed7();
        Observer.Observe('base', Fresh7());
        T.Id := 1;
        T.Tag := 1;
        T.Insert();
        T.Id := 2;
        T.Tag := 2;
        T.Insert();
        A.FilterGroup(1);
        A.SetRange(Tag, 1);
        A.FilterGroup(0);
        Other.Open(Database::"REC FG1 Row 7");
        Observer.Observe('recordref count', Format(Other.Count()));
        Other.FilterGroup(1);
        Observer.Observe('recordref group 1 filter', Other.GetFilters());
        Other.FilterGroup(0);
        Observer.Observe('temporary count', Format(T.Count()));
        A.FilterGroup(1);
        A.SetRange(Tag);
        A.FilterGroup(0);
        Observer.Observe('record variable after', Fresh7());
        Observer.Expect('base', '4 [1:1 2:2 3:1 4:2 ]');
        Observer.Expect('recordref count', '2');
        Observer.Expect('recordref group 1 filter', 'Tag: 1');
        Observer.Expect('temporary count', '1');
        Observer.Expect('record variable after', '4 [1:1 2:2 3:1 4:2 ]');
        Observer.Verify();
    end;

    // Area (filter forms): the forms a filter in group 1 takes beyond SetRange of one Integer on a non-key field, set by a local variable of
    //   a procedure that has returned and read by a new variable of the table that has no filter of its own (table "REC FG1 Form Row",
    //   5 rows). Setter forms: SetRange of a Boolean (also through a var parameter with the group in an Integer variable), an Option,
    //   an Enum, SetFilter of an Option with %1|%2 and with <>%1&<>%2, a Code with a wildcard and SetRange of a Code, SetFilter of a
    //   FlowFilter field alone and with a Boolean, SetRange from..to of an Integer and of a Date, SetRange of one Date, SetFilter
    //   with | on an Integer, and two filters of which one is taken back. Reads of the other variable: Count, IsEmpty, FindFirst and
    //   FindLast, a FindSet loop, Get of rows 1 to 5, Init, Clear, Reset, its own SetRange, Insert, Get and Modify, DeleteAll,
    //   GetFilters in groups 0 and 1, GetFilter of the filtered field, FilterGroup, CopyFilters, a RecordRef, and a temporary copy.
    //   Group 1 of one Integer on a field of the key (and its Count and GetFilters) is pinned by RECG1WHolder.Codeunit.al.

    // ---- Filter forms of group 1 read by another variable (table "REC FG1 Form Row") ----
    // Rows 1 to 5 (id:tag, flag, kind, name, date): 1:1 No A A1 2 Jan | 2:2 Yes B A2 3 Jan | 3:3 No C B1 4 Jan | 4:4 Yes A A1 5 Jan | 5:5 No B B2 6 Jan
    // (kind2 holds the same value as kind). A setter is a local variable of a procedure that has returned; every reader is a new
    // variable with no filter of its own. Form numbers: see FormSetGroup1; read numbers: see FormReadName.

    local procedure FormAdd(NewId: Integer; NewTag: Integer; NewFlag: Boolean; KindNo: Integer; NewName: Code[20]; Day: Integer)
    var
        Row: Record "REC FG1 Form Row";
    begin
        Row.Init();
        Row.Id := NewId;
        Row.Tag := NewTag;
        Row.Flag := NewFlag;
        Row.Kind := KindNo;
        Row.Kind2 := Enum::"REC FG1 Form Kind".FromInteger(KindNo);
        Row.Name := NewName;
        Row.Dt := DMY2Date(Day, 1, 2026);
        Row.Insert();
    end;

    // Takes every filter the forms set in group 1 back, through a new variable.
    local procedure FormTakeBack()
    var
        Row: Record "REC FG1 Form Row";
    begin
        Row.FilterGroup(1);
        Row.SetRange(Id);
        Row.SetRange(Tag);
        Row.SetRange(Flag);
        Row.SetRange(Kind);
        Row.SetRange(Kind2);
        Row.SetRange(Name);
        Row.SetRange(Dt);
        Row.SetRange(Fl);
        Row.FilterGroup(0);
    end;

    local procedure FormSeed()
    var
        Row: Record "REC FG1 Form Row";
    begin
        FormTakeBack();
        Row.DeleteAll();
        FormAdd(1, 1, false, 0, 'A1', 2);
        FormAdd(2, 2, true, 1, 'A2', 3);
        FormAdd(3, 3, false, 2, 'B1', 4);
        FormAdd(4, 4, true, 0, 'A1', 5);
        FormAdd(5, 5, false, 1, 'B2', 6);
    end;

    local procedure FormSetFlagThrough(var Setter: Record "REC FG1 Form Row"; var GroupNo: Integer)
    begin
        Setter.FilterGroup(GroupNo);
        Setter.SetRange(Flag, false);
        Setter.FilterGroup(0);
    end;

    local procedure FormSetGroup1(FormNo: Integer)
    var
        Setter: Record "REC FG1 Form Row";
        GroupNo: Integer;
    begin
        if FormNo = 2 then begin
            GroupNo := 1;
            FormSetFlagThrough(Setter, GroupNo);
            exit;
        end;
        Setter.FilterGroup(1);
        case FormNo of
            1:
                Setter.SetRange(Flag, false);
            3:
                Setter.SetRange(Kind, Setter.Kind::B);
            4:
                Setter.SetRange(Kind2, "REC FG1 Form Kind"::B);
            5:
                Setter.SetFilter(Kind, '%1|%2', Setter.Kind::A, Setter.Kind::C);
            6:
                Setter.SetFilter(Kind, '<>%1&<>%2', Setter.Kind::A, Setter.Kind::C);
            7:
                Setter.SetFilter(Name, 'A*');
            8:
                Setter.SetRange(Name, 'A1');
            9:
                Setter.SetFilter(Fl, 'X');
            10:
                begin
                    Setter.SetFilter(Fl, 'X');
                    Setter.SetRange(Flag, false);
                end;
            11:
                Setter.SetRange(Tag, 2, 4);
            12:
                Setter.SetRange(Dt, DMY2Date(3, 1, 2026));
            13:
                Setter.SetRange(Dt, DMY2Date(3, 1, 2026), DMY2Date(5, 1, 2026));
            14:
                Setter.SetFilter(Tag, '1|3');
            15:
                begin
                    Setter.SetRange(Flag, false);
                    Setter.SetFilter(Kind, '<>%1&<>%2', Setter.Kind::A, Setter.Kind::C);
                    Setter.SetRange(Flag);
                end;
        end;
        Setter.FilterGroup(0);
    end;

    local procedure FormGetFilterOf(var Reader: Record "REC FG1 Form Row"; FormNo: Integer): Text
    begin
        case FormNo of
            1, 2:
                exit(Reader.GetFilter(Flag));
            3, 5, 6, 15:
                exit(Reader.GetFilter(Kind));
            4:
                exit(Reader.GetFilter(Kind2));
            7, 8:
                exit(Reader.GetFilter(Name));
            9, 10:
                exit(Reader.GetFilter(Fl));
            11, 14:
                exit(Reader.GetFilter(Tag));
            12, 13:
                exit(Reader.GetFilter(Dt));
        end;
    end;

    local procedure FormIds(var Reader: Record "REC FG1 Form Row"): Text
    var
        Result: Text;
    begin
        Result := '[';
        if Reader.FindSet() then
            repeat
                Result += Format(Reader.Id) + ' ';
            until Reader.Next() = 0;
        exit(Result + ']');
    end;

    // Every row (id:tag) and the filter text in group 1, read through a new variable.
    local procedure FormAll(): Text
    var
        Row: Record "REC FG1 Form Row";
        Result: Text;
        Group1: Text;
    begin
        Result := '[';
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + ':' + Format(Row.Tag) + ' ';
            until Row.Next() = 0;
        Row.FilterGroup(1);
        Group1 := Row.GetFilters();
        Row.FilterGroup(0);
        exit(Result + '] g1 [' + Group1 + ']');
    end;

    // A date is written as the session language writes it: D2 to D6 stand for 2 to 6 January 2026.
    local procedure FormMaskDates(Text: Text): Text
    var
        Day: Integer;
    begin
        for Day := 2 to 6 do
            Text := Text.Replace(Format(DMY2Date(Day, 1, 2026)), 'D' + Format(Day));
        exit(Text);
    end;

    local procedure FormReadName(ReadNo: Integer): Text
    begin
        case ReadNo of
            1:
                exit('count');
            2:
                exit('isempty');
            3:
                exit('findfirst findlast');
            4:
                exit('findset');
            5:
                exit('get 1 to 5');
            6:
                exit('init');
            7:
                exit('clear');
            8:
                exit('reset');
            9:
                exit('setrange tag 1..3');
            10:
                exit('insert id 9');
            11:
                exit('get 2 modify');
            12:
                exit('deleteall');
            13:
                exit('filters');
            14:
                exit('copyfilters');
            15:
                exit('recordref');
            16:
                exit('temporary copy');
        end;
    end;

    local procedure FormCell(FormNo: Integer; ReadNo: Integer): Text
    var
        Loader: Record "REC FG1 Form Row";
        TempRow: Record "REC FG1 Form Row" temporary;
        Reader: Record "REC FG1 Form Row";
        Source: Record "REC FG1 Form Row";
        Copied: Record "REC FG1 Form Row";
        RecRef: RecordRef;
        Result: Text;
        I: Integer;
    begin
        FormSeed();
        if Loader.FindSet() then
            repeat
                TempRow := Loader;
                TempRow.Insert();
            until Loader.Next() = 0;
        FormSetGroup1(FormNo);
        case ReadNo of
            1:
                Result := Format(Reader.Count());
            2:
                Result := Format(Reader.IsEmpty());
            3:
                begin
                    if Reader.FindFirst() then
                        Result := 'first ' + Format(Reader.Id)
                    else
                        Result := 'first none';
                    if Reader.FindLast() then
                        Result += ' last ' + Format(Reader.Id)
                    else
                        Result += ' last none';
                end;
            4:
                Result := FormIds(Reader);
            5:
                for I := 1 to 5 do
                    if Reader.Get(I) then
                        Result += 'Y'
                    else
                        Result += 'N';
            6:
                begin
                    Reader.Init();
                    Result := 'count ' + Format(Reader.Count()) + ' id ' + Format(Reader.Id) + ' tag ' + Format(Reader.Tag) + ' flag ' + Format(Reader.Flag) + ' kind ' + Format(Reader.Kind);
                end;
            7:
                begin
                    Clear(Reader);
                    Result := 'count ' + Format(Reader.Count()) + ' f0 [' + Reader.GetFilters() + ']';
                end;
            8:
                begin
                    Reader.Reset();
                    Result := 'count ' + Format(Reader.Count());
                end;
            9:
                begin
                    Reader.SetRange(Tag, 1, 3);
                    Result := 'count ' + Format(Reader.Count()) + ' f0 [' + Reader.GetFilters() + ']';
                end;
            10:
                begin
                    Reader.Init();
                    Reader.Id := 9;
                    Reader.Tag := 9;
                    Result := 'insert ' + Format(Reader.Insert()) + ' count ' + Format(Reader.Count());
                    FormTakeBack();
                    Result += ' all ' + FormAll();
                end;
            11:
                begin
                    if Reader.Get(2) then begin
                        Reader.Tag := 7;
                        Result := 'get Yes modify ' + Format(Reader.Modify());
                    end else
                        Result := 'get No';
                    FormTakeBack();
                    Result += ' all ' + FormAll();
                end;
            12:
                begin
                    Reader.DeleteAll();
                    Result := 'count ' + Format(Reader.Count());
                    FormTakeBack();
                    Result += ' all ' + FormAll();
                end;
            13:
                begin
                    Result := 'f0 [' + Reader.GetFilters() + ']';
                    Reader.FilterGroup(1);
                    Result += ' f1 [' + Reader.GetFilters() + '] getfilter [' + FormGetFilterOf(Reader, FormNo) + '] group ' + Format(Reader.FilterGroup());
                    Reader.FilterGroup(0);
                end;
            14:
                begin
                    Source.SetRange(Tag, 1, 3);
                    Copied.CopyFilters(Source);
                    Result := 'count ' + Format(Copied.Count()) + ' f0 [' + Copied.GetFilters() + ']';
                    Copied.FilterGroup(1);
                    Result += ' f1 [' + Copied.GetFilters() + ']';
                    Copied.FilterGroup(0);
                end;
            15:
                begin
                    RecRef.Open(Database::"REC FG1 Form Row");
                    Result := 'count ' + Format(RecRef.Count());
                    RecRef.FilterGroup(1);
                    Result += ' f1 [' + RecRef.GetFilters() + ']';
                    RecRef.FilterGroup(0);
                    RecRef.Close();
                end;
            16:
                Result := 'count ' + Format(TempRow.Count()) + ' ' + FormIds(TempRow);
        end;
        FormTakeBack();
        exit(FormMaskDates(Result));
    end;

    local procedure FormObserve(Observer: Codeunit "Probe Observer"; FormNo: Integer)
    var
        ReadNo: Integer;
    begin
        for ReadNo := 1 to 16 do
            Observer.Observe(FormReadName(ReadNo), FormCell(FormNo, ReadNo));
        Observer.Observe('left', FormAll());
    end;

    [Test]
    procedure Group1_BooleanSetRange_OtherVariableReads()
    // CLAIM: a SetRange of a Boolean to No in group 1, set by a variable that has gone out of scope, restricts another variable to rows 1, 3 and 5 in Count, FindSet, DeleteAll, RecordRef.Count and a temporary variable, Get still finds all five rows, and the filter text "Flag: No" is readable in its group 1.
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormObserve(Observer, 1);
        Observer.Expect('count', '3');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst findlast', 'first 1 last 5');
        Observer.Expect('findset', '[1 3 5 ]');
        Observer.Expect('get 1 to 5', 'YYYYY');
        Observer.Expect('init', 'count 3 id 0 tag 0 flag No kind A');
        Observer.Expect('clear', 'count 3 f0 []');
        Observer.Expect('reset', 'count 3');
        Observer.Expect('setrange tag 1..3', 'count 2 f0 [Tag: 1..3]');
        Observer.Expect('insert id 9', 'insert Yes count 4 all [1:1 2:2 3:3 4:4 5:5 9:9 ] g1 []');
        Observer.Expect('get 2 modify', 'get Yes modify Yes all [1:1 2:7 3:3 4:4 5:5 ] g1 []');
        Observer.Expect('deleteall', 'count 0 all [2:2 4:4 ] g1 []');
        Observer.Expect('filters', 'f0 [] f1 [Flag: No] getfilter [No] group 1');
        Observer.Expect('copyfilters', 'count 2 f0 [Tag: 1..3] f1 [Flag: No]');
        Observer.Expect('recordref', 'count 3 f1 [Flag: No]');
        Observer.Expect('temporary copy', 'count 3 [1 3 5 ]');
        Observer.Expect('left', '[1:1 2:2 3:3 4:4 5:5 ] g1 []');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_BooleanSetRangeThroughVarParameterAndGroupVariable_OtherVariableReads()
    // CLAIM: the same SetRange of a Boolean to No gives the same rows, texts and DeleteAll result when it is set through a var parameter with the group number in an Integer variable.
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormObserve(Observer, 2);
        Observer.Expect('count', '3');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst findlast', 'first 1 last 5');
        Observer.Expect('findset', '[1 3 5 ]');
        Observer.Expect('get 1 to 5', 'YYYYY');
        Observer.Expect('init', 'count 3 id 0 tag 0 flag No kind A');
        Observer.Expect('clear', 'count 3 f0 []');
        Observer.Expect('reset', 'count 3');
        Observer.Expect('setrange tag 1..3', 'count 2 f0 [Tag: 1..3]');
        Observer.Expect('insert id 9', 'insert Yes count 4 all [1:1 2:2 3:3 4:4 5:5 9:9 ] g1 []');
        Observer.Expect('get 2 modify', 'get Yes modify Yes all [1:1 2:7 3:3 4:4 5:5 ] g1 []');
        Observer.Expect('deleteall', 'count 0 all [2:2 4:4 ] g1 []');
        Observer.Expect('filters', 'f0 [] f1 [Flag: No] getfilter [No] group 1');
        Observer.Expect('copyfilters', 'count 2 f0 [Tag: 1..3] f1 [Flag: No]');
        Observer.Expect('recordref', 'count 3 f1 [Flag: No]');
        Observer.Expect('temporary copy', 'count 3 [1 3 5 ]');
        Observer.Expect('left', '[1:1 2:2 3:3 4:4 5:5 ] g1 []');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_OptionSetRange_OtherVariableReads()
    // CLAIM: a SetRange of an Option to B in group 1 restricts another variable to rows 2 and 5 (Count, FindSet, DeleteAll), Get still finds all five rows, and the filter text "Kind: B" is readable in its group 1.
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormObserve(Observer, 3);
        Observer.Expect('count', '2');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst findlast', 'first 2 last 5');
        Observer.Expect('findset', '[2 5 ]');
        Observer.Expect('get 1 to 5', 'YYYYY');
        Observer.Expect('init', 'count 2 id 0 tag 0 flag No kind A');
        Observer.Expect('clear', 'count 2 f0 []');
        Observer.Expect('reset', 'count 2');
        Observer.Expect('setrange tag 1..3', 'count 1 f0 [Tag: 1..3]');
        Observer.Expect('insert id 9', 'insert Yes count 2 all [1:1 2:2 3:3 4:4 5:5 9:9 ] g1 []');
        Observer.Expect('get 2 modify', 'get Yes modify Yes all [1:1 2:7 3:3 4:4 5:5 ] g1 []');
        Observer.Expect('deleteall', 'count 0 all [1:1 3:3 4:4 ] g1 []');
        Observer.Expect('filters', 'f0 [] f1 [Kind: B] getfilter [B] group 1');
        Observer.Expect('copyfilters', 'count 1 f0 [Tag: 1..3] f1 [Kind: B]');
        Observer.Expect('recordref', 'count 2 f1 [Kind: B]');
        Observer.Expect('temporary copy', 'count 2 [2 5 ]');
        Observer.Expect('left', '[1:1 2:2 3:3 4:4 5:5 ] g1 []');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_EnumSetRange_OtherVariableReads()
    // CLAIM: a SetRange of an Enum to B in group 1 gives the same rows as the Option form (2 and 5), with the filter text "Kind2: B" in group 1.
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormObserve(Observer, 4);
        Observer.Expect('count', '2');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst findlast', 'first 2 last 5');
        Observer.Expect('findset', '[2 5 ]');
        Observer.Expect('get 1 to 5', 'YYYYY');
        Observer.Expect('init', 'count 2 id 0 tag 0 flag No kind A');
        Observer.Expect('clear', 'count 2 f0 []');
        Observer.Expect('reset', 'count 2');
        Observer.Expect('setrange tag 1..3', 'count 1 f0 [Tag: 1..3]');
        Observer.Expect('insert id 9', 'insert Yes count 2 all [1:1 2:2 3:3 4:4 5:5 9:9 ] g1 []');
        Observer.Expect('get 2 modify', 'get Yes modify Yes all [1:1 2:7 3:3 4:4 5:5 ] g1 []');
        Observer.Expect('deleteall', 'count 0 all [1:1 3:3 4:4 ] g1 []');
        Observer.Expect('filters', 'f0 [] f1 [Kind2: B] getfilter [B] group 1');
        Observer.Expect('copyfilters', 'count 1 f0 [Tag: 1..3] f1 [Kind2: B]');
        Observer.Expect('recordref', 'count 2 f1 [Kind2: B]');
        Observer.Expect('temporary copy', 'count 2 [2 5 ]');
        Observer.Expect('left', '[1:1 2:2 3:3 4:4 5:5 ] g1 []');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_OptionSetFilterOr_OtherVariableReads()
    // CLAIM: a SetFilter of an Option with %1|%2 (A and C) in group 1 restricts another variable to rows 1, 3 and 4, with the filter text "Kind: A|C" in group 1.
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormObserve(Observer, 5);
        Observer.Expect('count', '3');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst findlast', 'first 1 last 4');
        Observer.Expect('findset', '[1 3 4 ]');
        Observer.Expect('get 1 to 5', 'YYYYY');
        Observer.Expect('init', 'count 3 id 0 tag 0 flag No kind A');
        Observer.Expect('clear', 'count 3 f0 []');
        Observer.Expect('reset', 'count 3');
        Observer.Expect('setrange tag 1..3', 'count 2 f0 [Tag: 1..3]');
        Observer.Expect('insert id 9', 'insert Yes count 4 all [1:1 2:2 3:3 4:4 5:5 9:9 ] g1 []');
        Observer.Expect('get 2 modify', 'get Yes modify Yes all [1:1 2:7 3:3 4:4 5:5 ] g1 []');
        Observer.Expect('deleteall', 'count 0 all [2:2 5:5 ] g1 []');
        Observer.Expect('filters', 'f0 [] f1 [Kind: A|C] getfilter [A|C] group 1');
        Observer.Expect('copyfilters', 'count 2 f0 [Tag: 1..3] f1 [Kind: A|C]');
        Observer.Expect('recordref', 'count 3 f1 [Kind: A|C]');
        Observer.Expect('temporary copy', 'count 3 [1 3 4 ]');
        Observer.Expect('left', '[1:1 2:2 3:3 4:4 5:5 ] g1 []');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_OptionSetFilterNotEqualAnd_OtherVariableReads()
    // CLAIM: a SetFilter of an Option with <>%1&<>%2 (A and C) in group 1 restricts another variable to rows 2 and 5, with the filter text "Kind: <>A&<>C" in group 1.
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormObserve(Observer, 6);
        Observer.Expect('count', '2');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst findlast', 'first 2 last 5');
        Observer.Expect('findset', '[2 5 ]');
        Observer.Expect('get 1 to 5', 'YYYYY');
        Observer.Expect('init', 'count 2 id 0 tag 0 flag No kind A');
        Observer.Expect('clear', 'count 2 f0 []');
        Observer.Expect('reset', 'count 2');
        Observer.Expect('setrange tag 1..3', 'count 1 f0 [Tag: 1..3]');
        Observer.Expect('insert id 9', 'insert Yes count 2 all [1:1 2:2 3:3 4:4 5:5 9:9 ] g1 []');
        Observer.Expect('get 2 modify', 'get Yes modify Yes all [1:1 2:7 3:3 4:4 5:5 ] g1 []');
        Observer.Expect('deleteall', 'count 0 all [1:1 3:3 4:4 ] g1 []');
        Observer.Expect('filters', 'f0 [] f1 [Kind: <>A&<>C] getfilter [<>A&<>C] group 1');
        Observer.Expect('copyfilters', 'count 1 f0 [Tag: 1..3] f1 [Kind: <>A&<>C]');
        Observer.Expect('recordref', 'count 2 f1 [Kind: <>A&<>C]');
        Observer.Expect('temporary copy', 'count 2 [2 5 ]');
        Observer.Expect('left', '[1:1 2:2 3:3 4:4 5:5 ] g1 []');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_CodeSetFilterWildcard_OtherVariableReads()
    // CLAIM: a SetFilter of a Code with the wildcard A* in group 1 restricts another variable to rows 1, 2 and 4, with the filter text "Name: A*" in group 1.
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormObserve(Observer, 7);
        Observer.Expect('count', '3');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst findlast', 'first 1 last 4');
        Observer.Expect('findset', '[1 2 4 ]');
        Observer.Expect('get 1 to 5', 'YYYYY');
        Observer.Expect('init', 'count 3 id 0 tag 0 flag No kind A');
        Observer.Expect('clear', 'count 3 f0 []');
        Observer.Expect('reset', 'count 3');
        Observer.Expect('setrange tag 1..3', 'count 2 f0 [Tag: 1..3]');
        Observer.Expect('insert id 9', 'insert Yes count 3 all [1:1 2:2 3:3 4:4 5:5 9:9 ] g1 []');
        Observer.Expect('get 2 modify', 'get Yes modify Yes all [1:1 2:7 3:3 4:4 5:5 ] g1 []');
        Observer.Expect('deleteall', 'count 0 all [3:3 5:5 ] g1 []');
        Observer.Expect('filters', 'f0 [] f1 [Name: A*] getfilter [A*] group 1');
        Observer.Expect('copyfilters', 'count 2 f0 [Tag: 1..3] f1 [Name: A*]');
        Observer.Expect('recordref', 'count 3 f1 [Name: A*]');
        Observer.Expect('temporary copy', 'count 3 [1 2 4 ]');
        Observer.Expect('left', '[1:1 2:2 3:3 4:4 5:5 ] g1 []');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_CodeSetRange_OtherVariableReads()
    // CLAIM: a SetRange of a Code to A1 in group 1 restricts another variable to rows 1 and 4, with the filter text "Name: A1" in group 1.
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormObserve(Observer, 8);
        Observer.Expect('count', '2');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst findlast', 'first 1 last 4');
        Observer.Expect('findset', '[1 4 ]');
        Observer.Expect('get 1 to 5', 'YYYYY');
        Observer.Expect('init', 'count 2 id 0 tag 0 flag No kind A');
        Observer.Expect('clear', 'count 2 f0 []');
        Observer.Expect('reset', 'count 2');
        Observer.Expect('setrange tag 1..3', 'count 1 f0 [Tag: 1..3]');
        Observer.Expect('insert id 9', 'insert Yes count 2 all [1:1 2:2 3:3 4:4 5:5 9:9 ] g1 []');
        Observer.Expect('get 2 modify', 'get Yes modify Yes all [1:1 2:7 3:3 4:4 5:5 ] g1 []');
        Observer.Expect('deleteall', 'count 0 all [2:2 3:3 5:5 ] g1 []');
        Observer.Expect('filters', 'f0 [] f1 [Name: A1] getfilter [A1] group 1');
        Observer.Expect('copyfilters', 'count 1 f0 [Tag: 1..3] f1 [Name: A1]');
        Observer.Expect('recordref', 'count 2 f1 [Name: A1]');
        Observer.Expect('temporary copy', 'count 2 [1 4 ]');
        Observer.Expect('left', '[1:1 2:2 3:3 4:4 5:5 ] g1 []');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_FlowFilterSetFilter_OtherVariableReads()
    // CLAIM: a SetFilter of a FlowFilter field in group 1 hides no row from another variable (Count 5, DeleteAll removes all five), while the filter text "Fl: X" is still readable in its group 1.
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormObserve(Observer, 9);
        Observer.Expect('count', '5');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst findlast', 'first 1 last 5');
        Observer.Expect('findset', '[1 2 3 4 5 ]');
        Observer.Expect('get 1 to 5', 'YYYYY');
        Observer.Expect('init', 'count 5 id 0 tag 0 flag No kind A');
        Observer.Expect('clear', 'count 5 f0 []');
        Observer.Expect('reset', 'count 5');
        Observer.Expect('setrange tag 1..3', 'count 3 f0 [Tag: 1..3]');
        Observer.Expect('insert id 9', 'insert Yes count 6 all [1:1 2:2 3:3 4:4 5:5 9:9 ] g1 []');
        Observer.Expect('get 2 modify', 'get Yes modify Yes all [1:1 2:7 3:3 4:4 5:5 ] g1 []');
        Observer.Expect('deleteall', 'count 0 all [] g1 []');
        Observer.Expect('filters', 'f0 [] f1 [Fl: X] getfilter [X] group 1');
        Observer.Expect('copyfilters', 'count 3 f0 [Tag: 1..3] f1 [Fl: X]');
        Observer.Expect('recordref', 'count 5 f1 [Fl: X]');
        Observer.Expect('temporary copy', 'count 5 [1 2 3 4 5 ]');
        Observer.Expect('left', '[1:1 2:2 3:3 4:4 5:5 ] g1 []');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_FlowFilterAndBooleanSetRange_OtherVariableReads()
    // CLAIM: a FlowFilter and a Boolean SetRange together in group 1 restrict another variable to rows 1, 3 and 5 (the Boolean alone does it), and both filters are readable in its group 1.
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormObserve(Observer, 10);
        Observer.Expect('count', '3');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst findlast', 'first 1 last 5');
        Observer.Expect('findset', '[1 3 5 ]');
        Observer.Expect('get 1 to 5', 'YYYYY');
        Observer.Expect('init', 'count 3 id 0 tag 0 flag No kind A');
        Observer.Expect('clear', 'count 3 f0 []');
        Observer.Expect('reset', 'count 3');
        Observer.Expect('setrange tag 1..3', 'count 2 f0 [Tag: 1..3]');
        Observer.Expect('insert id 9', 'insert Yes count 4 all [1:1 2:2 3:3 4:4 5:5 9:9 ] g1 []');
        Observer.Expect('get 2 modify', 'get Yes modify Yes all [1:1 2:7 3:3 4:4 5:5 ] g1 []');
        Observer.Expect('deleteall', 'count 0 all [2:2 4:4 ] g1 []');
        Observer.Expect('filters', 'f0 [] f1 [Flag: No, Fl: X] getfilter [X] group 1');
        Observer.Expect('copyfilters', 'count 2 f0 [Tag: 1..3] f1 [Flag: No, Fl: X]');
        Observer.Expect('recordref', 'count 3 f1 [Flag: No, Fl: X]');
        Observer.Expect('temporary copy', 'count 3 [1 3 5 ]');
        Observer.Expect('left', '[1:1 2:2 3:3 4:4 5:5 ] g1 []');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_IntegerSetRangeFromTo_OtherVariableReads()
    // CLAIM: a SetRange from..to of an Integer in group 1 restricts another variable to rows 2, 3 and 4, with the filter text "Tag: 2..4" in group 1.
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormObserve(Observer, 11);
        Observer.Expect('count', '3');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst findlast', 'first 2 last 4');
        Observer.Expect('findset', '[2 3 4 ]');
        Observer.Expect('get 1 to 5', 'YYYYY');
        Observer.Expect('init', 'count 3 id 0 tag 0 flag No kind A');
        Observer.Expect('clear', 'count 3 f0 []');
        Observer.Expect('reset', 'count 3');
        Observer.Expect('setrange tag 1..3', 'count 2 f0 [Tag: 1..3]');
        Observer.Expect('insert id 9', 'insert Yes count 3 all [1:1 2:2 3:3 4:4 5:5 9:9 ] g1 []');
        Observer.Expect('get 2 modify', 'get Yes modify Yes all [1:1 2:7 3:3 4:4 5:5 ] g1 []');
        Observer.Expect('deleteall', 'count 0 all [1:1 5:5 ] g1 []');
        Observer.Expect('filters', 'f0 [] f1 [Tag: 2..4] getfilter [2..4] group 1');
        Observer.Expect('copyfilters', 'count 2 f0 [Tag: 1..3] f1 [Tag: 2..4]');
        Observer.Expect('recordref', 'count 3 f1 [Tag: 2..4]');
        Observer.Expect('temporary copy', 'count 3 [2 3 4 ]');
        Observer.Expect('left', '[1:1 2:2 3:3 4:4 5:5 ] g1 []');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_DateSetRange_OtherVariableReads()
    // CLAIM: a SetRange of one Date in group 1 restricts another variable to row 2, with the filter text of that date in its group 1.
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormObserve(Observer, 12);
        Observer.Expect('count', '1');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst findlast', 'first 2 last 2');
        Observer.Expect('findset', '[2 ]');
        Observer.Expect('get 1 to 5', 'YYYYY');
        Observer.Expect('init', 'count 1 id 0 tag 0 flag No kind A');
        Observer.Expect('clear', 'count 1 f0 []');
        Observer.Expect('reset', 'count 1');
        Observer.Expect('setrange tag 1..3', 'count 1 f0 [Tag: 1..3]');
        Observer.Expect('insert id 9', 'insert Yes count 1 all [1:1 2:2 3:3 4:4 5:5 9:9 ] g1 []');
        Observer.Expect('get 2 modify', 'get Yes modify Yes all [1:1 2:7 3:3 4:4 5:5 ] g1 []');
        Observer.Expect('deleteall', 'count 0 all [1:1 3:3 4:4 5:5 ] g1 []');
        Observer.Expect('filters', 'f0 [] f1 [Dt: D3] getfilter [D3] group 1');
        Observer.Expect('copyfilters', 'count 1 f0 [Tag: 1..3] f1 [Dt: D3]');
        Observer.Expect('recordref', 'count 1 f1 [Dt: D3]');
        Observer.Expect('temporary copy', 'count 1 [2 ]');
        Observer.Expect('left', '[1:1 2:2 3:3 4:4 5:5 ] g1 []');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_DateSetRangeFromTo_OtherVariableReads()
    // CLAIM: a SetRange from..to of a Date in group 1 restricts another variable to rows 2, 3 and 4, with the filter text of both dates in its group 1.
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormObserve(Observer, 13);
        Observer.Expect('count', '3');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst findlast', 'first 2 last 4');
        Observer.Expect('findset', '[2 3 4 ]');
        Observer.Expect('get 1 to 5', 'YYYYY');
        Observer.Expect('init', 'count 3 id 0 tag 0 flag No kind A');
        Observer.Expect('clear', 'count 3 f0 []');
        Observer.Expect('reset', 'count 3');
        Observer.Expect('setrange tag 1..3', 'count 2 f0 [Tag: 1..3]');
        Observer.Expect('insert id 9', 'insert Yes count 3 all [1:1 2:2 3:3 4:4 5:5 9:9 ] g1 []');
        Observer.Expect('get 2 modify', 'get Yes modify Yes all [1:1 2:7 3:3 4:4 5:5 ] g1 []');
        Observer.Expect('deleteall', 'count 0 all [1:1 5:5 ] g1 []');
        Observer.Expect('filters', 'f0 [] f1 [Dt: D3..D5] getfilter [D3..D5] group 1');
        Observer.Expect('copyfilters', 'count 2 f0 [Tag: 1..3] f1 [Dt: D3..D5]');
        Observer.Expect('recordref', 'count 3 f1 [Dt: D3..D5]');
        Observer.Expect('temporary copy', 'count 3 [2 3 4 ]');
        Observer.Expect('left', '[1:1 2:2 3:3 4:4 5:5 ] g1 []');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_IntegerSetFilterOr_OtherVariableReads()
    // CLAIM: a SetFilter of an Integer with 1|3 in group 1 restricts another variable to rows 1 and 3, with the filter text "Tag: 1|3" in group 1.
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormObserve(Observer, 14);
        Observer.Expect('count', '2');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst findlast', 'first 1 last 3');
        Observer.Expect('findset', '[1 3 ]');
        Observer.Expect('get 1 to 5', 'YYYYY');
        Observer.Expect('init', 'count 2 id 0 tag 0 flag No kind A');
        Observer.Expect('clear', 'count 2 f0 []');
        Observer.Expect('reset', 'count 2');
        Observer.Expect('setrange tag 1..3', 'count 2 f0 [Tag: 1..3]');
        Observer.Expect('insert id 9', 'insert Yes count 2 all [1:1 2:2 3:3 4:4 5:5 9:9 ] g1 []');
        Observer.Expect('get 2 modify', 'get Yes modify Yes all [1:1 2:7 3:3 4:4 5:5 ] g1 []');
        Observer.Expect('deleteall', 'count 0 all [2:2 4:4 5:5 ] g1 []');
        Observer.Expect('filters', 'f0 [] f1 [Tag: 1|3] getfilter [1|3] group 1');
        Observer.Expect('copyfilters', 'count 2 f0 [Tag: 1..3] f1 [Tag: 1|3]');
        Observer.Expect('recordref', 'count 2 f1 [Tag: 1|3]');
        Observer.Expect('temporary copy', 'count 2 [1 3 ]');
        Observer.Expect('left', '[1:1 2:2 3:3 4:4 5:5 ] g1 []');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_BooleanAndOptionOneTakenBack_OtherVariableReads()
    // CLAIM: of two filters set in group 1 (Boolean, then Option), the one taken back with SetRange(Flag) no longer restricts: another variable sees rows 2 and 5 and only the Option filter text.
    var
        Observer: Codeunit "Probe Observer";
    begin
        FormObserve(Observer, 15);
        Observer.Expect('count', '2');
        Observer.Expect('isempty', 'No');
        Observer.Expect('findfirst findlast', 'first 2 last 5');
        Observer.Expect('findset', '[2 5 ]');
        Observer.Expect('get 1 to 5', 'YYYYY');
        Observer.Expect('init', 'count 2 id 0 tag 0 flag No kind A');
        Observer.Expect('clear', 'count 2 f0 []');
        Observer.Expect('reset', 'count 2');
        Observer.Expect('setrange tag 1..3', 'count 1 f0 [Tag: 1..3]');
        Observer.Expect('insert id 9', 'insert Yes count 2 all [1:1 2:2 3:3 4:4 5:5 9:9 ] g1 []');
        Observer.Expect('get 2 modify', 'get Yes modify Yes all [1:1 2:7 3:3 4:4 5:5 ] g1 []');
        Observer.Expect('deleteall', 'count 0 all [1:1 3:3 4:4 ] g1 []');
        Observer.Expect('filters', 'f0 [] f1 [Kind: <>A&<>C] getfilter [<>A&<>C] group 1');
        Observer.Expect('copyfilters', 'count 1 f0 [Tag: 1..3] f1 [Kind: <>A&<>C]');
        Observer.Expect('recordref', 'count 2 f1 [Kind: <>A&<>C]');
        Observer.Expect('temporary copy', 'count 2 [2 5 ]');
        Observer.Expect('left', '[1:1 2:2 3:3 4:4 5:5 ] g1 []');
        Observer.Verify();
    end;

    // Group 1 filters on a FlowField. Rows 1 to 6 have the parents PB, PA, PB, PA, PC, PB (PA and PC are kind A, PB is kind B), and
    // "Denied" has (1,ME), (3,ME), (4,OTHER), (6,ME). Both forms leave rows 2, 4 and 5: the lookup form by the kind of the parent,
    // the other form by the FlowFilter "User Filter" = ME together with Denied = false (row 4 passes only because of the FlowFilter).
    local procedure Initialize()
    var
        Parent: Record "REC FG1 Lookup Parent";
        LookupRow: Record "REC FG1 Lookup Row";
        Denied: Record "REC FG1 Exist Denied";
        ExistRow: Record "REC FG1 Exist Row";
        FlowOnlyRow: Record "REC FG1 Flow Only Row";
    begin
        // A filter in group 1 can stay for the session, so take back the earlier ones before the rows are deleted.
        LookupRow.FilterGroup(1);
        LookupRow.SetRange("Lookup Kind");
        LookupRow.FilterGroup(0);
        ExistRow.FilterGroup(1);
        ExistRow.SetRange("User Filter");
        ExistRow.SetRange(Denied);
        ExistRow.FilterGroup(0);
        FlowOnlyRow.FilterGroup(1);
        FlowOnlyRow.SetRange("User Filter");
        FlowOnlyRow.FilterGroup(0);

        Parent.DeleteAll();
        LookupRow.DeleteAll();
        Denied.DeleteAll();
        ExistRow.DeleteAll();
        FlowOnlyRow.DeleteAll();

        AddParent('PA', Enum::"REC FG1 Form Kind"::A);
        AddParent('PB', Enum::"REC FG1 Form Kind"::B);
        AddParent('PC', Enum::"REC FG1 Form Kind"::A);
        AddFlowRows(1, 'PB');
        AddFlowRows(2, 'PA');
        AddFlowRows(3, 'PB');
        AddFlowRows(4, 'PA');
        AddFlowRows(5, 'PC');
        AddFlowRows(6, 'PB');
        AddDenied(1, 'ME');
        AddDenied(3, 'ME');
        AddDenied(4, 'OTHER');
        AddDenied(6, 'ME');
    end;

    local procedure AddParent(ParentNo: Code[10]; Kind: Enum "REC FG1 Form Kind")
    var
        Parent: Record "REC FG1 Lookup Parent";
    begin
        Parent."No." := ParentNo;
        Parent.Kind := Kind;
        Parent.Insert();
    end;

    local procedure AddFlowRows(NewId: Integer; ParentNo: Code[10])
    var
        LookupRow: Record "REC FG1 Lookup Row";
        ExistRow: Record "REC FG1 Exist Row";
        FlowOnlyRow: Record "REC FG1 Flow Only Row";
    begin
        LookupRow.Id := NewId;
        LookupRow."Parent No." := ParentNo;
        LookupRow.Insert();
        ExistRow.Id := NewId;
        ExistRow.Insert();
        FlowOnlyRow.Id := NewId;
        FlowOnlyRow.Insert();
    end;

    local procedure AddDenied(NewId: Integer; UserCode: Code[10])
    var
        Denied: Record "REC FG1 Exist Denied";
    begin
        Denied.Id := NewId;
        Denied."User" := UserCode;
        Denied.Insert();
    end;

    // The filter is set by a local variable of a procedure that has returned.
    local procedure SetLookupGroup1()
    var
        Row: Record "REC FG1 Lookup Row";
    begin
        Row.FilterGroup(1);
        Row.SetFilter("Lookup Kind", '<>%1&<>%2', Row."Lookup Kind"::B, Row."Lookup Kind"::C);
        Row.FilterGroup(0);
    end;

    local procedure SetExistGroup1()
    var
        Row: Record "REC FG1 Exist Row";
    begin
        Row.FilterGroup(1);
        Row.SetFilter("User Filter", 'ME');
        Row.SetRange(Denied, false);
        Row.FilterGroup(0);
    end;

    local procedure SetFlowOnlyGroup1()
    var
        Row: Record "REC FG1 Flow Only Row";
    begin
        Row.FilterGroup(1);
        Row.SetFilter("User Filter", 'ME');
        Row.FilterGroup(0);
    end;

    // Count, the ids a FindSet/Next loop returns, and the filter text in groups 0 and 1.
    local procedure LookupState(var Row: Record "REC FG1 Lookup Row") Result: Text
    begin
        Result := 'count ' + Format(Row.Count()) + ' [';
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + ' ';
            until Row.Next() = 0;
        Result += '] g0 [' + Row.GetFilters() + ']';
        Row.FilterGroup(1);
        Result += ' g1 [' + Row.GetFilters() + ']';
        Row.FilterGroup(0);
    end;

    local procedure ExistState(var Row: Record "REC FG1 Exist Row") Result: Text
    begin
        Result := 'count ' + Format(Row.Count()) + ' [';
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + ' ';
            until Row.Next() = 0;
        Result += '] g0 [' + Row.GetFilters() + ']';
        Row.FilterGroup(1);
        Result += ' g1 [' + Row.GetFilters() + ']';
        Row.FilterGroup(0);
    end;

    local procedure FlowOnlyState(var Row: Record "REC FG1 Flow Only Row") Result: Text
    begin
        Result := 'count ' + Format(Row.Count()) + ' [';
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + ' ';
            until Row.Next() = 0;
        Result += '] g0 [' + Row.GetFilters() + ']';
        Row.FilterGroup(1);
        Result += ' g1 [' + Row.GetFilters() + ']';
        Row.FilterGroup(0);
    end;

    [Test]
    procedure Group1_LookupFlowField_OtherVariableInit_KeepsFilter()
    // CLAIM: after Init a variable without an own filter still counts and reads only rows 2, 4 and 5, which a group 1 filter on a lookup FlowField leaves, and reads that filter in its group 1.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Lookup Row";
    begin
        Initialize();
        Observer.Observe('base', LookupState(Row));
        SetLookupGroup1();
        Row.Init();
        Observer.Observe('after init', LookupState(Row));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('after init', 'count 3 [2 4 5 ] g0 [] g1 [Lookup Kind: <>B&<>C]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_LookupFlowField_OtherVariableSetRange_AppliesBothFilters()
    // CLAIM: an own SetRange(Id, 3, 5) applies together with the group 1 filter on a lookup FlowField and leaves rows 4 and 5.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Lookup Row";
    begin
        Initialize();
        Observer.Observe('base', LookupState(Row));
        SetLookupGroup1();
        Row.SetRange(Id, 3, 5);
        Observer.Observe('after setrange', LookupState(Row));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('after setrange', 'count 2 [4 5 ] g0 [Id: 3..5] g1 [Lookup Kind: <>B&<>C]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_LookupFlowField_OtherVariableClear_KeepsFilter()
    // CLAIM: Clear removes the own SetRange of a variable but not the group 1 filter on a lookup FlowField, so rows 2, 4 and 5 remain.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Lookup Row";
    begin
        Initialize();
        Observer.Observe('base', LookupState(Row));
        SetLookupGroup1();
        Row.SetRange(Id, 3, 5);
        Clear(Row);
        Observer.Observe('after clear', LookupState(Row));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('after clear', 'count 3 [2 4 5 ] g0 [] g1 [Lookup Kind: <>B&<>C]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_LookupFlowField_OtherVariableGet_FindsRowsOutsideFilter()
    // CLAIM: Get finds rows 1 and 3, which the group 1 filter on a lookup FlowField leaves out, as well as row 2, and the filter stays on afterwards.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Lookup Row";
    begin
        Initialize();
        Observer.Observe('base', LookupState(Row));
        SetLookupGroup1();
        Observer.Observe('get 1', Format(Row.Get(1)));
        Observer.Observe('get 2', Format(Row.Get(2)));
        Observer.Observe('get 3', Format(Row.Get(3)));
        Observer.Observe('after get', LookupState(Row));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('get 1', 'Yes');
        Observer.Expect('get 2', 'Yes');
        Observer.Expect('get 3', 'Yes');
        Observer.Expect('after get', 'count 3 [2 4 5 ] g0 [] g1 [Lookup Kind: <>B&<>C]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_LookupFlowField_OtherVariableFindAndIsEmpty_SeeOnlyFilteredRows()
    // CLAIM: FindFirst, FindLast and IsEmpty see only the rows of a group 1 filter on a lookup FlowField, so an own filter on rows 1, 3 and 6 is empty.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Lookup Row";
    begin
        Initialize();
        Observer.Observe('base', LookupState(Row));
        SetLookupGroup1();
        Observer.Observe('findfirst', Format(Row.FindFirst()) + ' ' + Format(Row.Id));
        Observer.Observe('findlast', Format(Row.FindLast()) + ' ' + Format(Row.Id));
        Observer.Observe('isempty', Format(Row.IsEmpty()));
        Row.SetFilter(Id, '1|3|6');
        Observer.Observe('isempty of rows 1, 3, 6', Format(Row.IsEmpty()));
        Observer.Observe('findfirst of rows 1, 3, 6', Format(Row.FindFirst()));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('findfirst', 'Yes 2');
        Observer.Expect('findlast', 'Yes 5');
        Observer.Expect('isempty', 'No');
        Observer.Expect('isempty of rows 1, 3, 6', 'Yes');
        Observer.Expect('findfirst of rows 1, 3, 6', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_LookupFlowField_OtherVariableModifyAndDelete_ReachRowsOutsideFilter()
    // CLAIM: after Get of a row the group 1 filter on a lookup FlowField leaves out, Modify and Delete of that row return true and take effect.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Lookup Row";
        Check: Record "REC FG1 Lookup Row";
    begin
        Initialize();
        Observer.Observe('base', LookupState(Row));
        SetLookupGroup1();
        Observer.Observe('get 3', Format(Row.Get(3)));
        Row.Tag := 7;
        Observer.Observe('modify 3', Format(Row.Modify()));
        Observer.Observe('get 3 again', Format(Check.Get(3)) + ' tag ' + Format(Check.Tag));
        Observer.Observe('get 6', Format(Row.Get(6)));
        Observer.Observe('delete 6', Format(Row.Delete()));
        Observer.Observe('get 6 again', Format(Check.Get(6)));
        Observer.Observe('after', LookupState(Row));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('get 3', 'Yes');
        Observer.Expect('modify 3', 'Yes');
        Observer.Expect('get 3 again', 'Yes tag 7');
        Observer.Expect('get 6', 'Yes');
        Observer.Expect('delete 6', 'Yes');
        Observer.Expect('get 6 again', 'No');
        Observer.Expect('after', 'count 3 [2 4 5 ] g0 [] g1 [Lookup Kind: <>B&<>C]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_LookupFlowField_OtherVariableCalcFields_ReturnsValueOfRow()
    // CLAIM: CalcFields of the filtered lookup FlowField returns the parent's kind also on a row the group 1 filter leaves out.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Lookup Row";
    begin
        Initialize();
        Observer.Observe('base', LookupState(Row));
        SetLookupGroup1();
        Row.Get(3);
        Row.CalcFields("Lookup Kind");
        Observer.Observe('row 3', Format(Row."Lookup Kind"));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('row 3', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_LookupFlowField_ParentModifiedAfterFilter_ChangesFilteredRows()
    // CLAIM: a group 1 filter on a lookup FlowField follows the parent row, so changing the kind of parent PC after the filter was set takes row 5 out.
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "REC FG1 Lookup Parent";
        Row: Record "REC FG1 Lookup Row";
    begin
        Initialize();
        Observer.Observe('base', LookupState(Row));
        SetLookupGroup1();
        Observer.Observe('before', LookupState(Row));
        Parent.Get('PC');
        Parent.Kind := Parent.Kind::B;
        Parent.Modify();
        Observer.Observe('after', LookupState(Row));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('before', 'count 3 [2 4 5 ] g0 [] g1 [Lookup Kind: <>B&<>C]');
        Observer.Expect('after', 'count 2 [2 4 ] g0 [] g1 [Lookup Kind: <>B&<>C]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ExistFlowFieldAndFlowFilter_OtherVariableInit_KeepsFilter()
    // CLAIM: after Init a variable without an own filter still counts and reads only rows 2, 4 and 5, which a FlowFilter and an exist FlowField filter in group 1 leave, and reads both filters in its group 1.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Exist Row";
    begin
        Initialize();
        Observer.Observe('base', ExistState(Row));
        SetExistGroup1();
        Row.Init();
        Observer.Observe('after init', ExistState(Row));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('after init', 'count 3 [2 4 5 ] g0 [] g1 [User Filter: ME, Denied: No]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ExistFlowFieldAndFlowFilter_OtherVariableSetRange_AppliesBothFilters()
    // CLAIM: an own SetRange(Id, 3, 5) applies together with the group 1 filters on a FlowFilter and an exist FlowField and leaves rows 4 and 5.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Exist Row";
    begin
        Initialize();
        Observer.Observe('base', ExistState(Row));
        SetExistGroup1();
        Row.SetRange(Id, 3, 5);
        Observer.Observe('after setrange', ExistState(Row));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('after setrange', 'count 2 [4 5 ] g0 [Id: 3..5] g1 [User Filter: ME, Denied: No]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ExistFlowFieldAndFlowFilter_OtherVariableClear_KeepsFilter()
    // CLAIM: Clear removes the own SetRange of a variable but not the group 1 filters on a FlowFilter and an exist FlowField, so rows 2, 4 and 5 remain.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Exist Row";
    begin
        Initialize();
        Observer.Observe('base', ExistState(Row));
        SetExistGroup1();
        Row.SetRange(Id, 3, 5);
        Clear(Row);
        Observer.Observe('after clear', ExistState(Row));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('after clear', 'count 3 [2 4 5 ] g0 [] g1 [User Filter: ME, Denied: No]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ExistFlowFieldAndFlowFilter_OtherVariableGet_FindsRowsOutsideFilter()
    // CLAIM: Get finds rows 1 and 3, which the group 1 filters on a FlowFilter and an exist FlowField leave out, as well as row 2, and the filters stay on afterwards.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Exist Row";
    begin
        Initialize();
        Observer.Observe('base', ExistState(Row));
        SetExistGroup1();
        Observer.Observe('get 1', Format(Row.Get(1)));
        Observer.Observe('get 2', Format(Row.Get(2)));
        Observer.Observe('get 3', Format(Row.Get(3)));
        Observer.Observe('after get', ExistState(Row));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('get 1', 'Yes');
        Observer.Expect('get 2', 'Yes');
        Observer.Expect('get 3', 'Yes');
        Observer.Expect('after get', 'count 3 [2 4 5 ] g0 [] g1 [User Filter: ME, Denied: No]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ExistFlowFieldAndFlowFilter_OtherVariableFindAndIsEmpty_SeeOnlyFilteredRows()
    // CLAIM: FindFirst, FindLast and IsEmpty see only the rows of the group 1 filters on a FlowFilter and an exist FlowField, so an own filter on rows 1, 3 and 6 is empty.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Exist Row";
    begin
        Initialize();
        Observer.Observe('base', ExistState(Row));
        SetExistGroup1();
        Observer.Observe('findfirst', Format(Row.FindFirst()) + ' ' + Format(Row.Id));
        Observer.Observe('findlast', Format(Row.FindLast()) + ' ' + Format(Row.Id));
        Observer.Observe('isempty', Format(Row.IsEmpty()));
        Row.SetFilter(Id, '1|3|6');
        Observer.Observe('isempty of rows 1, 3, 6', Format(Row.IsEmpty()));
        Observer.Observe('findfirst of rows 1, 3, 6', Format(Row.FindFirst()));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('findfirst', 'Yes 2');
        Observer.Expect('findlast', 'Yes 5');
        Observer.Expect('isempty', 'No');
        Observer.Expect('isempty of rows 1, 3, 6', 'Yes');
        Observer.Expect('findfirst of rows 1, 3, 6', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ExistFlowFieldAndFlowFilter_OtherVariableModifyAndDelete_ReachRowsOutsideFilter()
    // CLAIM: after Get of a row the group 1 filters on a FlowFilter and an exist FlowField leave out, Modify and Delete of that row return true and take effect.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Exist Row";
        Check: Record "REC FG1 Exist Row";
    begin
        Initialize();
        Observer.Observe('base', ExistState(Row));
        SetExistGroup1();
        Observer.Observe('get 3', Format(Row.Get(3)));
        Row.Tag := 7;
        Observer.Observe('modify 3', Format(Row.Modify()));
        Observer.Observe('get 3 again', Format(Check.Get(3)) + ' tag ' + Format(Check.Tag));
        Observer.Observe('get 6', Format(Row.Get(6)));
        Observer.Observe('delete 6', Format(Row.Delete()));
        Observer.Observe('get 6 again', Format(Check.Get(6)));
        Observer.Observe('after', ExistState(Row));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('get 3', 'Yes');
        Observer.Expect('modify 3', 'Yes');
        Observer.Expect('get 3 again', 'Yes tag 7');
        Observer.Expect('get 6', 'Yes');
        Observer.Expect('delete 6', 'Yes');
        Observer.Expect('get 6 again', 'No');
        Observer.Expect('after', 'count 3 [2 4 5 ] g0 [] g1 [User Filter: ME, Denied: No]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ExistFlowFieldAndFlowFilter_OtherVariableCalcFields_AppliesFlowFilter()
    // CLAIM: CalcFields of the exist FlowField applies the FlowFilter another variable set in group 1: row 3 (ME) is Yes, row 4 (OTHER only) is No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Exist Row";
    begin
        Initialize();
        Observer.Observe('base', ExistState(Row));
        SetExistGroup1();
        Row.Get(3);
        Row.CalcFields(Denied);
        Observer.Observe('row 3', Format(Row.Denied));
        Row.Get(4);
        Row.CalcFields(Denied);
        Observer.Observe('row 4', Format(Row.Denied));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('row 3', 'Yes');
        Observer.Expect('row 4', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_ExistFlowFieldAndFlowFilter_RowAddedToExistTableAfterFilter_ChangesFilteredRows()
    // CLAIM: a group 1 filter on an exist FlowField follows the table it reads, so adding (2, ME) after the filter was set takes row 2 out.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Exist Row";
    begin
        Initialize();
        Observer.Observe('base', ExistState(Row));
        SetExistGroup1();
        Observer.Observe('before', ExistState(Row));
        AddDenied(2, 'ME');
        Observer.Observe('after', ExistState(Row));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('before', 'count 3 [2 4 5 ] g0 [] g1 [User Filter: ME, Denied: No]');
        Observer.Expect('after', 'count 2 [4 5 ] g0 [] g1 [User Filter: ME, Denied: No]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_OnlyFlowFilter_OtherVariableCalls_HideNoRow()
    // CLAIM: a FlowFilter that a FlowField (exist, Denied) reads hides no row either when it is the only filter in group 1: all six rows after Init and after Clear, the three rows of an own SetRange, Get finds row 3, and group 1 reads the FlowFilter. The same calls with a FlowFilter that no FlowField reads are in Group1_FlowFilterSetFilter_OtherVariableReads.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Flow Only Row";
    begin
        Initialize();
        Observer.Observe('base', FlowOnlyState(Row));
        SetFlowOnlyGroup1();
        Row.Init();
        Observer.Observe('after init', FlowOnlyState(Row));
        Row.SetRange(Id, 3, 5);
        Observer.Observe('after setrange', FlowOnlyState(Row));
        Clear(Row);
        Observer.Observe('after clear', FlowOnlyState(Row));
        Observer.Observe('get 3', Format(Row.Get(3)));
        Observer.Observe('after get', FlowOnlyState(Row));
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('after init', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 [User Filter: ME]');
        Observer.Expect('after setrange', 'count 3 [3 4 5 ] g0 [Id: 3..5] g1 [User Filter: ME]');
        Observer.Expect('after clear', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 [User Filter: ME]');
        Observer.Expect('get 3', 'Yes');
        Observer.Expect('after get', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 [User Filter: ME]');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_OnlyFlowFilter_OtherVariableCalcFields_AppliesFlowFilter()
    // CLAIM: CalcFields through a variable that never set a filter applies the FlowFilter in group 1 on every row: rows 1, 3 and 6 are Yes, row 4 (OTHER only) is No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC FG1 Flow Only Row";
        Result: Text;
    begin
        Initialize();
        Observer.Observe('base', FlowOnlyState(Row));
        SetFlowOnlyGroup1();
        if Row.FindSet() then
            repeat
                Row.CalcFields(Denied);
                Result += Format(Row.Id) + ':' + Format(Row.Denied) + ' ';
            until Row.Next() = 0;
        Observer.Observe('denied by row', Result);
        Observer.Expect('base', 'count 6 [1 2 3 4 5 6 ] g0 [] g1 []');
        Observer.Expect('denied by row', '1:Yes 2:No 3:Yes 4:No 5:No 6:Yes ');
        Observer.Verify();
    end;

    // The count, the rows of a FindSet loop and the group 0 filter text of the variable.
    local procedure FormOwnState(var Reader: Record "REC FG1 Form Row"): Text
    begin
        exit('count ' + Format(Reader.Count()) + ' ' + FormIds(Reader) + ' f0 [' + Reader.GetFilters() + ']');
    end;

    [Test]
    procedure Group1_BooleanSetRange_ReaderOwnFiltersAndTakeBack()
    // CLAIM: with a SetRange of a Boolean to No in group 1 set by a variable that has gone out of scope, another variable's own SetFilter and SetRange of one value in group 0 restrict it further, a filter on the same field leaves no row, GetFilter in group 0 reads only the variable's own filter, and SetRange(Field) in group 1 on a field that holds no filter there leaves the Boolean filter.
    var
        Observer: Codeunit "Probe Observer";
        SetFilterReader: Record "REC FG1 Form Row";
        OneValueReader: Record "REC FG1 Form Row";
        ClearedReader: Record "REC FG1 Form Row";
        SameFieldReader: Record "REC FG1 Form Row";
        TextReader: Record "REC FG1 Form Row";
        OtherField: Record "REC FG1 Form Row";
        AfterReader: Record "REC FG1 Form Row";
        Texts: Text;
    begin
        FormSeed();
        FormSetGroup1(1);

        SetFilterReader.SetFilter(Tag, '2..5');
        Observer.Observe('own setfilter', FormOwnState(SetFilterReader));
        OneValueReader.SetRange(Tag, 3);
        Observer.Observe('own setrange one value', FormOwnState(OneValueReader));
        ClearedReader.SetRange(Tag, 3);
        ClearedReader.SetRange(Tag);
        Observer.Observe('own setrange cleared', FormOwnState(ClearedReader));
        SameFieldReader.SetRange(Flag, true);
        Observer.Observe('own filter on the same field', FormOwnState(SameFieldReader));

        Texts := 'none tag <' + TextReader.GetFilter(Tag) + '> flag <' + TextReader.GetFilter(Flag) + '>';
        TextReader.SetRange(Tag, 1, 3);
        Texts += ' own tag <' + TextReader.GetFilter(Tag) + '> flag <' + TextReader.GetFilter(Flag) + '> group ' + Format(TextReader.FilterGroup());
        Observer.Observe('getfilter group 0', Texts);

        OtherField.FilterGroup(1);
        OtherField.SetRange(Tag);
        OtherField.FilterGroup(0);
        Observer.Observe('other field taken back', FormOwnState(AfterReader));

        FormTakeBack();

        Observer.Expect('own setfilter', 'count 2 [3 5 ] f0 [Tag: 2..5]');
        Observer.Expect('own setrange one value', 'count 1 [3 ] f0 [Tag: 3]');
        Observer.Expect('own setrange cleared', 'count 3 [1 3 5 ] f0 []');
        Observer.Expect('own filter on the same field', 'count 0 [] f0 [Flag: Yes]');
        Observer.Expect('getfilter group 0', 'none tag <> flag <> own tag <1..3> flag <> group 0');
        Observer.Expect('other field taken back', 'count 3 [1 3 5 ] f0 []');
        Observer.Verify();
    end;
}

// local object: a filter in group 1 can stay on the table for the session (P145PageRunView.al), so these questions have their own
//   table and no shared fixture table is changed for other test codeunits. Boolean, Option, Enum, Code, Date and FlowFilter fields
//   are what the questions need.
enum 67488 "REC FG1 Form Kind"
{
    Extensible = false;

    value(0; A) { }
    value(1; B) { }
    value(2; C) { }
}

// local object: see enum 67488.
table 67487 "REC FG1 Form Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Kind; Option) { OptionMembers = A,B,C; }
        field(5; Kind2; Enum "REC FG1 Form Kind") { }
        field(6; Name; Code[20]) { }
        field(7; Dt; Date) { }
        field(8; Fl; Code[20]) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: see enum 67488; the parent of the lookup FlowField form.
table 68102 "REC FG1 Lookup Parent"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Kind; Enum "REC FG1 Form Kind") { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: see enum 67488; the question needs a lookup FlowField.
table 68103 "REC FG1 Lookup Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; "Parent No."; Code[10]) { }
        field(4; "Lookup Kind"; Enum "REC FG1 Form Kind")
        {
            FieldClass = FlowField;
            CalcFormula = lookup("REC FG1 Lookup Parent".Kind where("No." = field("Parent No.")));
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: see enum 67488; the rows the exist FlowField looks for.
table 68104 "REC FG1 Exist Denied"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; "User"; Code[10]) { }
    }

    keys
    {
        key(PK; Id, "User") { Clustered = true; }
    }
}

// local object: see enum 67488; the question needs a FlowFilter and an exist FlowField that reads it.
table 68105 "REC FG1 Exist Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; "User Filter"; Code[10]) { FieldClass = FlowFilter; }
        field(4; Denied; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("REC FG1 Exist Denied" where(Id = field(Id), "User" = field("User Filter")));
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// local object: see enum 67488; only the FlowFilter is filtered in group 1 here, so it cannot share the table above.
table 68106 "REC FG1 Flow Only Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; "User Filter"; Code[10]) { FieldClass = FlowFilter; }
        field(4; Denied; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("REC FG1 Exist Denied" where(Id = field(Id), "User" = field("User Filter")));
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
