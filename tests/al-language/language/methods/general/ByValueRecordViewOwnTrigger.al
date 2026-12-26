// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 96171..96176 (BVN Row, BVN Callee, BVN By Value View,
//   BVN Own Trigger, BVN Job Shape, BVN Job Shape Tests)
// local object: the view (filters, key, order, position, values) that a Record parameter without var gets, and whether the callee's
//   changes reach the caller, is what is under test.
// Probe (al-runner issues 10125 and 8814): shapes that ByValueRecordView.al does not cover. That file pins a record handed to a
//   codeunit procedure with one or two filters, in the filter groups, with keys, marks and the hand-on to Copy, CopyFilters and
//   RecordRef.GetTable. This file adds, per number of filters (0, 1, 2, 3, 5 filters of five different fields; one field with a
//   multi-range filter and a field filtered twice; a secondary key with two filters):
//   - what the callee sees (GetFilters, Count, CurrentKey, Ascending, FilterGroup, GetPosition, field values);
//   - Copy and CopyFilters of the parameter into another record; RecordRef.GetTable of the parameter with GetFilters, Count,
//     CurrentKey, GetPosition(false) and GetPosition(true), FindLast; the parameter handed on by value to a second procedure;
//   - Next and FindFirst on the parameter; Copy into the parameter from a filtered record of the callee; SetRange, a field
//     assignment, SetCurrentKey and Modify on the parameter, and a var procedure that filters it;
//   - in every cell, the caller's view and values after the call, and the row in the database after a Modify of the copy.
//   The same cells from the table's own triggers: Validate of a field whose OnValidate calls Callee.Proc(Rec), Rec.Proc(Rec) and
//   Proc(Rec) of the table itself with Rec by value (the shape of "Item Attribute Value".CheckValueUniqueness(Rec)), with 0 to 3
//   filters set on the record in filter group 0, and OnModify calling Callee.Proc(Rec).
//   The call shapes of NP Retail's POS entry export: a record with SetCurrentKey, ReadIsolation and a filter (on a declared key,
//   and on SystemRowVersion) walked by FindSet/Next in a codeunit with TableNo (Codeunit.Run(Record)) and in a procedure with a
//   var record, each row handed by value to a procedure, on by value to a second procedure, and there to a RecordRef with
//   GetPosition(false) and GetPosition(true), and to Copy.
// Facts (measured on 27.5, 28.5 and 29.0 by a local run of the same tests; the corpus CI pins them):
//   - a Record parameter without var holds the row the caller stood on (the field values, the position) and none of the caller's
//     filters: GetFilters is empty and Count is the whole table (5 rows) with 0, 1, 2, 3 and 5 filters, with a multi-range filter, a
//     field filtered twice and a secondary key with two filters. The key is the primary key, ascending, filter group 0, whatever key
//     the caller used (also SystemRowVersion, or a declared key with ReadIsolation set); the caller's filters, key and values are the
//     same after every call;
//   - Copy and CopyFilters of the parameter carry no filters, a RecordRef of it has no filters and the whole table as Count, and
//     GetPosition(false) reads 'Field1=0(<id>)', GetPosition(true) 'Id=CONST(<id>)' of the row held; FindLast moves the RecordRef only;
//   - Next on the parameter moves to the next row of the whole table (Next returns 1), FindFirst to the first row of the table;
//   - SetRange, SetCurrentKey, a field assignment on the parameter, and a var procedure that filters it stay in the copy (the caller
//     sees none of them); Copy into the parameter takes the other record's whole state (id 0, its filter); Modify on the copy writes
//     the row, the caller's variable keeps the old value;
//   - the same holds when the call comes from OnValidate or OnModify of the table with Rec by value, called as Rec.Proc(Rec), as
//     Proc(Rec) and as Callee.Proc(Rec), with any number of filters on the record;
//   - Codeunit.Run(Record) of a record with a key, ReadIsolation and a filter on SystemRowVersion or a declared key: the loop in
//     OnRun sees every row the filter lets through, and the copy of each row handed by value (to a second procedure too) has no
//     filters, the primary key, the whole table as Count, and its RecordRef reads the row's position.
// BC versions: 27.5, 28.5, 29.0

table 96171 "BVN Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
        field(3; Status; Option) { OptionMembers = Open,Posted; }
        field(4; Amount; Decimal)
        {
            trigger OnValidate()
            var
                Callee: Codeunit "BVN Callee";
            begin
                case Mode of
                    10:
                        Trace := CopyStr(TableDescribe(Rec), 1, MaxStrLen(Trace));
                    11:
                        Trace := CopyStr(Rec.TableDescribe(Rec), 1, MaxStrLen(Trace));
                    12:
                        Trace := CopyStr(TableMutate(Rec), 1, MaxStrLen(Trace));
                    else
                        Trace := CopyStr(Callee.Dispatch(Rec, Mode), 1, MaxStrLen(Trace));
                end;
            end;
        }
        field(5; Region; Code[10]) { }
        field(6; Mode; Integer) { }
        field(7; Trace; Text[2000]) { }
        field(8; Trace2; Text[2000]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
        key(ByRegion; Region, Id) { }
    }

    trigger OnModify()
    var
        Callee: Codeunit "BVN Callee";
    begin
        if Mode in [1 .. 8] then
            Trace2 := CopyStr(Callee.Dispatch(Rec, Mode), 1, MaxStrLen(Trace2));
    end;

    procedure TableDescribe(R: Record "BVN Row"): Text
    begin
        exit(DescribeInline(R));
    end;

    procedure TableMutate(R: Record "BVN Row"): Text
    begin
        R.SetRange(Id, 99);
        R.Name := 'M';
        exit(DescribeInline(R) + ' | name=' + R.Name);
    end;

    local procedure DescribeInline(var R: Record "BVN Row"): Text
    var
        Pos: RecordRef;
    begin
        Pos.GetTable(R);
        exit('id=' + Format(R.Id) + ' name=' + R.Name + ' f={' + R.GetFilters() + '} n=' + Format(R.Count()) + ' key=' + R.CurrentKey() +
            ' asc=' + Format(R.Ascending()) + ' grp=' + Format(R.FilterGroup()) + ' pos=' + Pos.GetPosition(false));
    end;
}

codeunit 96172 "BVN Callee"
{
    // Describe what a procedure sees of a record it got by value.
    procedure Describe(var R: Record "BVN Row"): Text
    var
        Pos: RecordRef;
    begin
        Pos.GetTable(R);
        exit('id=' + Format(R.Id) + ' name=' + R.Name + ' f={' + R.GetFilters() + '} n=' + Format(R.Count()) + ' key=' + R.CurrentKey() +
            ' asc=' + Format(R.Ascending()) + ' grp=' + Format(R.FilterGroup()) + ' pos=' + Pos.GetPosition(false));
    end;

    procedure DescribeRef(var Ref: RecordRef): Text
    begin
        exit('f={' + Ref.GetFilters() + '} n=' + Format(Ref.Count()) + ' key=' + Ref.CurrentKey() + ' asc=' + Format(Ref.Ascending()) +
            ' pos=' + Ref.GetPosition(false) + ' posNames=' + Ref.GetPosition(true));
    end;

    procedure Dispatch(R: Record "BVN Row"; Mode: Integer): Text
    var
        Other: Record "BVN Row";
        Third: Record "BVN Row";
        Ref: RecordRef;
        Result: Text;
    begin
        case Mode of
            0, 10:
                exit(Describe(R));
            1:
                begin
                    // The callee changes its copy: a filter, a field value, the key.
                    R.SetRange(Id, 99);
                    R.Name := 'M';
                    R.SetCurrentKey(Name);
                    exit(Describe(R) + ' | name=' + R.Name);
                end;
            2:
                begin
                    // The copy handed on with Copy and CopyFilters.
                    Other.Copy(R);
                    Result := 'copy {' + Describe(Other) + '}';
                    Clear(Third);
                    Third.CopyFilters(R);
                    exit(Result + ' copyFilters {f=' + Third.GetFilters() + ' n=' + Format(Third.Count()) + '}');
                end;
            3:
                begin
                    // The copy read through RecordRef.
                    Ref.GetTable(R);
                    exit(DescribeRef(Ref));
                end;
            4:
                exit('hop {' + Hop(R) + '}');
            5:
                begin
                    SetOnVar(R);
                    exit('after var {' + Describe(R) + '}');
                end;
            6:
                begin
                    // Moves on from the row the copy holds.
                    Result := 'next=' + Format(R.Next()) + ' ' + Describe(R);
                    R.FindFirst();
                    exit(Result + ' first {' + Describe(R) + '}');
                end;
            7:
                begin
                    // Copy into the parameter from a filtered record of the callee, then read the parameter.
                    Other.SetRange(Id, 3, 4);
                    R.Copy(Other);
                    exit('copied-in {' + Describe(R) + '}');
                end;
            8:
                begin
                    // A copy of the copy takes a RecordRef and GetPosition after it moved.
                    Other.Copy(R);
                    Ref.GetTable(Other);
                    Result := 'ref {' + DescribeRef(Ref) + '}';
                    Ref.FindLast();
                    exit(Result + ' last pos=' + Ref.GetPosition(false));
                end;
            9:
                begin
                    // The copy is written to the database; the caller's variable is not refreshed.
                    R.Name := 'Z9';
                    R.Modify();
                    exit('modified {' + Describe(R) + '}');
                end;
            else
                exit('mode?');
        end;
    end;

    procedure DbName(Id: Integer): Text
    var
        Row: Record "BVN Row";
    begin
        Row.Get(Id);
        exit(Row.Name);
    end;

    local procedure Hop(R: Record "BVN Row"): Text
    var
        Ref: RecordRef;
    begin
        Ref.GetTable(R);
        exit(Describe(R) + ' ref {' + DescribeRef(Ref) + '}');
    end;

    local procedure SetOnVar(var R: Record "BVN Row")
    begin
        R.SetRange(Id, 1);
    end;
}

codeunit 96173 "BVN By Value View"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "BVN Row";
        Index: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for Index := 1 to 5 do begin
            Row.Init();
            Row.Id := Index;
            Row.Name := CopyStr('N' + Format(6 - Index), 1, MaxStrLen(Row.Name));
            Row.Status := Index mod 2;
            Row.Amount := Index * 10;
            Row.Region := CopyStr('R' + Format(Index mod 2), 1, MaxStrLen(Row.Region));
            Row.Insert();
        end;
    end;

    local procedure Filters(var Row: Record "BVN Row"; Count: Integer)
    begin
        Row.Reset();
        if Count >= 1 then
            Row.SetRange(Id, 1, 4);
        if Count >= 2 then
            Row.SetFilter(Name, '<>%1', 'N1');
        if Count >= 3 then
            Row.SetRange(Status, Row.Status::Open, Row.Status::Posted);
        if Count >= 4 then
            Row.SetFilter(Amount, '>%1', 5);
        if Count >= 5 then
            Row.SetFilter(Region, 'R*');
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; Count: Integer; FromMode: Integer; ToMode: Integer)
    var
        Row: Record "BVN Row";
        Callee: Codeunit "BVN Callee";
        Mode: Integer;
    begin
        Seed();
        Filters(Row, Count);
        Row.FindFirst();
        Row.Next();
        Observer.Observe('caller_before', Callee.Describe(Row));
        for Mode := FromMode to ToMode do begin
            Observer.Observe('mode' + Format(Mode), Callee.Dispatch(Row, Mode));
            Observer.Observe('caller_after' + Format(Mode), Callee.Describe(Row));
        end;
        if ToMode = 9 then
            Observer.Observe('db_name', Callee.DbName(Row.Id));
    end;

    [Test]
    procedure ByValue_Filters0_ModesA()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 0, 0, 4);
        Observer.Expect('caller_before', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode0', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('caller_after0', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode1', 'id=2 name=M f={Id: 99} n=0 key=Name asc=Yes grp=0 pos=Field1=0(2) | name=M');
        Observer.Expect('caller_after1', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode2', 'copy {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)} copyFilters {f= n=5}');
        Observer.Expect('caller_after2', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode3', 'f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)');
        Observer.Expect('caller_after3', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode4', 'hop {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2) ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)}}');
        Observer.Expect('caller_after4', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Filters0_ModesB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 0, 5, 9);
        Observer.Expect('caller_before', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode5', 'after var {id=2 name=N4 f={Id: 1} n=1 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after5', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode6', 'next=1 id=3 name=N3 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(3) first {id=1 name=N5 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(1)}');
        Observer.Expect('caller_after6', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode7', 'copied-in {id=0 name= f={Id: 3..4} n=2 key=Id asc=Yes grp=0 pos=Field1=0(0)}');
        Observer.Expect('caller_after7', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode8', 'ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)} last pos=Field1=0(5)');
        Observer.Expect('caller_after8', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode9', 'modified {id=2 name=Z9 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after9', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('db_name', 'Z9');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Filters1_ModesA()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 0, 4);
        Observer.Expect('caller_before', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode0', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('caller_after0', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode1', 'id=2 name=M f={Id: 99} n=0 key=Name asc=Yes grp=0 pos=Field1=0(2) | name=M');
        Observer.Expect('caller_after1', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode2', 'copy {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)} copyFilters {f= n=5}');
        Observer.Expect('caller_after2', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode3', 'f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)');
        Observer.Expect('caller_after3', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode4', 'hop {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2) ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)}}');
        Observer.Expect('caller_after4', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Filters1_ModesB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 5, 9);
        Observer.Expect('caller_before', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode5', 'after var {id=2 name=N4 f={Id: 1} n=1 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after5', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode6', 'next=1 id=3 name=N3 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(3) first {id=1 name=N5 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(1)}');
        Observer.Expect('caller_after6', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode7', 'copied-in {id=0 name= f={Id: 3..4} n=2 key=Id asc=Yes grp=0 pos=Field1=0(0)}');
        Observer.Expect('caller_after7', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode8', 'ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)} last pos=Field1=0(5)');
        Observer.Expect('caller_after8', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode9', 'modified {id=2 name=Z9 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after9', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('db_name', 'Z9');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Filters2_ModesA()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 0, 4);
        Observer.Expect('caller_before', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode0', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('caller_after0', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode1', 'id=2 name=M f={Id: 99} n=0 key=Name asc=Yes grp=0 pos=Field1=0(2) | name=M');
        Observer.Expect('caller_after1', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode2', 'copy {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)} copyFilters {f= n=5}');
        Observer.Expect('caller_after2', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode3', 'f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)');
        Observer.Expect('caller_after3', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode4', 'hop {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2) ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)}}');
        Observer.Expect('caller_after4', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Filters2_ModesB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 5, 9);
        Observer.Expect('caller_before', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode5', 'after var {id=2 name=N4 f={Id: 1} n=1 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after5', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode6', 'next=1 id=3 name=N3 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(3) first {id=1 name=N5 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(1)}');
        Observer.Expect('caller_after6', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode7', 'copied-in {id=0 name= f={Id: 3..4} n=2 key=Id asc=Yes grp=0 pos=Field1=0(0)}');
        Observer.Expect('caller_after7', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode8', 'ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)} last pos=Field1=0(5)');
        Observer.Expect('caller_after8', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode9', 'modified {id=2 name=Z9 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after9', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('db_name', 'Z9');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Filters3_ModesA()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 3, 0, 4);
        Observer.Expect('caller_before', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode0', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('caller_after0', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode1', 'id=2 name=M f={Id: 99} n=0 key=Name asc=Yes grp=0 pos=Field1=0(2) | name=M');
        Observer.Expect('caller_after1', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode2', 'copy {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)} copyFilters {f= n=5}');
        Observer.Expect('caller_after2', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode3', 'f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)');
        Observer.Expect('caller_after3', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode4', 'hop {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2) ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)}}');
        Observer.Expect('caller_after4', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Filters3_ModesB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 3, 5, 9);
        Observer.Expect('caller_before', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode5', 'after var {id=2 name=N4 f={Id: 1} n=1 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after5', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode6', 'next=1 id=3 name=N3 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(3) first {id=1 name=N5 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(1)}');
        Observer.Expect('caller_after6', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode7', 'copied-in {id=0 name= f={Id: 3..4} n=2 key=Id asc=Yes grp=0 pos=Field1=0(0)}');
        Observer.Expect('caller_after7', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode8', 'ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)} last pos=Field1=0(5)');
        Observer.Expect('caller_after8', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode9', 'modified {id=2 name=Z9 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after9', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('db_name', 'Z9');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Filters5_ModesA()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 5, 0, 4);
        Observer.Expect('caller_before', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted, Amount: >5, Region: R*} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode0', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('caller_after0', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted, Amount: >5, Region: R*} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode1', 'id=2 name=M f={Id: 99} n=0 key=Name asc=Yes grp=0 pos=Field1=0(2) | name=M');
        Observer.Expect('caller_after1', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted, Amount: >5, Region: R*} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode2', 'copy {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)} copyFilters {f= n=5}');
        Observer.Expect('caller_after2', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted, Amount: >5, Region: R*} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode3', 'f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)');
        Observer.Expect('caller_after3', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted, Amount: >5, Region: R*} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode4', 'hop {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2) ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)}}');
        Observer.Expect('caller_after4', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted, Amount: >5, Region: R*} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_Filters5_ModesB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 5, 5, 9);
        Observer.Expect('caller_before', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted, Amount: >5, Region: R*} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode5', 'after var {id=2 name=N4 f={Id: 1} n=1 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after5', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted, Amount: >5, Region: R*} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode6', 'next=1 id=3 name=N3 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(3) first {id=1 name=N5 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(1)}');
        Observer.Expect('caller_after6', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted, Amount: >5, Region: R*} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode7', 'copied-in {id=0 name= f={Id: 3..4} n=2 key=Id asc=Yes grp=0 pos=Field1=0(0)}');
        Observer.Expect('caller_after7', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted, Amount: >5, Region: R*} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode8', 'ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)} last pos=Field1=0(5)');
        Observer.Expect('caller_after8', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted, Amount: >5, Region: R*} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('mode9', 'modified {id=2 name=Z9 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after9', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted, Amount: >5, Region: R*} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('db_name', 'Z9');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_OneFieldSeveralFilters_Matrix()
    var
        Row: Record "BVN Row";
        Callee: Codeunit "BVN Callee";
        Observer: Codeunit "Probe Observer";
        Mode: Integer;
    begin
        // One field with a filter expression of several ranges and one field with two SetFilter calls (the second replaces the first).
        Seed();
        Row.SetFilter(Id, '1..2|4');
        Row.SetFilter(Name, 'N*');
        Row.SetFilter(Name, '<>%1&<>%2', 'N1', 'N2');
        Row.FindFirst();
        Observer.Observe('caller_before', Callee.Describe(Row));
        for Mode := 0 to 3 do
            Observer.Observe('mode' + Format(Mode), Callee.Dispatch(Row, Mode));
        Observer.Observe('caller_after', Callee.Describe(Row));
        Observer.Expect('caller_before', 'id=1 name=N5 f={Id: 1..2|4, Name: <>N1&<>N2} n=2 key=Id asc=Yes grp=0 pos=Field1=0(1)');
        Observer.Expect('mode0', 'id=1 name=N5 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(1)');
        Observer.Expect('mode1', 'id=1 name=M f={Id: 99} n=0 key=Name asc=Yes grp=0 pos=Field1=0(1) | name=M');
        Observer.Expect('mode2', 'copy {id=1 name=N5 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(1)} copyFilters {f= n=5}');
        Observer.Expect('mode3', 'f={} n=5 key=Id asc=Yes pos=Field1=0(1) posNames=Id=CONST(1)');
        Observer.Expect('caller_after', 'id=1 name=N5 f={Id: 1..2|4, Name: <>N1&<>N2} n=2 key=Id asc=Yes grp=0 pos=Field1=0(1)');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_SecondaryKey_TwoFilters_Matrix()
    var
        Row: Record "BVN Row";
        Callee: Codeunit "BVN Callee";
        Observer: Codeunit "Probe Observer";
        Mode: Integer;
    begin
        Seed();
        Row.SetCurrentKey(Region, Id);
        Row.SetRange(Region, 'R1');
        Row.SetFilter(Id, '>%1', 1);
        Row.FindFirst();
        Observer.Observe('caller_before', Callee.Describe(Row));
        for Mode := 0 to 3 do
            Observer.Observe('mode' + Format(Mode), Callee.Dispatch(Row, Mode));
        Observer.Observe('caller_after', Callee.Describe(Row));
        Observer.Expect('caller_before', 'id=3 name=N3 f={Id: >1, Region: R1} n=2 key=Region,Id asc=Yes grp=0 pos=Field1=0(3)');
        Observer.Expect('mode0', 'id=3 name=N3 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(3)');
        Observer.Expect('mode1', 'id=3 name=M f={Id: 99} n=0 key=Name asc=Yes grp=0 pos=Field1=0(3) | name=M');
        Observer.Expect('mode2', 'copy {id=3 name=N3 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(3)} copyFilters {f= n=5}');
        Observer.Expect('mode3', 'f={} n=5 key=Id asc=Yes pos=Field1=0(3) posNames=Id=CONST(3)');
        Observer.Expect('caller_after', 'id=3 name=N3 f={Id: >1, Region: R1} n=2 key=Region,Id asc=Yes grp=0 pos=Field1=0(3)');
        Observer.Verify();
    end;
}

codeunit 96174 "BVN Own Trigger"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "BVN Row";
        Index: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for Index := 1 to 5 do begin
            Row.Init();
            Row.Id := Index;
            Row.Name := CopyStr('N' + Format(6 - Index), 1, MaxStrLen(Row.Name));
            Row.Status := Index mod 2;
            Row.Amount := Index * 10;
            Row.Region := CopyStr('R' + Format(Index mod 2), 1, MaxStrLen(Row.Region));
            Row.Insert();
        end;
    end;

    local procedure Filters(var Row: Record "BVN Row"; Count: Integer)
    begin
        Row.Reset();
        if Count >= 1 then
            Row.SetRange(Id, 1, 4);
        if Count >= 2 then
            Row.SetFilter(Name, '<>%1', 'N1');
        if Count >= 3 then
            Row.SetRange(Status, Row.Status::Open, Row.Status::Posted);
    end;

    local procedure Run(var Observer: Codeunit "Probe Observer"; Count: Integer; FromMode: Integer; ToMode: Integer)
    var
        Row: Record "BVN Row";
        Callee: Codeunit "BVN Callee";
        Mode: Integer;
    begin
        Seed();
        Filters(Row, Count);
        Row.FindFirst();
        Row.Next();
        Observer.Observe('caller_before', Callee.Describe(Row));
        for Mode := FromMode to ToMode do begin
            Row.Mode := Mode;
            Row.Trace := '';
            Row.Validate(Amount, 100 + Mode);
            Observer.Observe('validate_mode' + Format(Mode), Row.Trace);
            Observer.Observe('caller_after' + Format(Mode), Callee.Describe(Row));
        end;
        if ToMode = 9 then
            Observer.Observe('db_name', Callee.DbName(Row.Id));
    end;

    [Test]
    procedure OwnTrigger_Filters0_ModesA()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 0, 0, 4);
        Observer.Expect('caller_before', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode0', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('caller_after0', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode1', 'id=2 name=M f={Id: 99} n=0 key=Name asc=Yes grp=0 pos=Field1=0(2) | name=M');
        Observer.Expect('caller_after1', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode2', 'copy {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)} copyFilters {f= n=5}');
        Observer.Expect('caller_after2', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode3', 'f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)');
        Observer.Expect('caller_after3', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode4', 'hop {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2) ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)}}');
        Observer.Expect('caller_after4', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTrigger_Filters0_ModesB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 0, 5, 9);
        Observer.Expect('caller_before', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode5', 'after var {id=2 name=N4 f={Id: 1} n=1 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after5', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode6', 'next=1 id=3 name=N3 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(3) first {id=1 name=N5 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(1)}');
        Observer.Expect('caller_after6', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode7', 'copied-in {id=0 name= f={Id: 3..4} n=2 key=Id asc=Yes grp=0 pos=Field1=0(0)}');
        Observer.Expect('caller_after7', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode8', 'ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)} last pos=Field1=0(5)');
        Observer.Expect('caller_after8', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode9', 'modified {id=2 name=Z9 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after9', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('db_name', 'Z9');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTrigger_Filters1_ModesA()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 0, 4);
        Observer.Expect('caller_before', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode0', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('caller_after0', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode1', 'id=2 name=M f={Id: 99} n=0 key=Name asc=Yes grp=0 pos=Field1=0(2) | name=M');
        Observer.Expect('caller_after1', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode2', 'copy {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)} copyFilters {f= n=5}');
        Observer.Expect('caller_after2', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode3', 'f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)');
        Observer.Expect('caller_after3', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode4', 'hop {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2) ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)}}');
        Observer.Expect('caller_after4', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTrigger_Filters1_ModesB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 5, 9);
        Observer.Expect('caller_before', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode5', 'after var {id=2 name=N4 f={Id: 1} n=1 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after5', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode6', 'next=1 id=3 name=N3 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(3) first {id=1 name=N5 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(1)}');
        Observer.Expect('caller_after6', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode7', 'copied-in {id=0 name= f={Id: 3..4} n=2 key=Id asc=Yes grp=0 pos=Field1=0(0)}');
        Observer.Expect('caller_after7', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode8', 'ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)} last pos=Field1=0(5)');
        Observer.Expect('caller_after8', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode9', 'modified {id=2 name=Z9 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after9', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('db_name', 'Z9');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTrigger_Filters2_ModesA()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 0, 4);
        Observer.Expect('caller_before', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode0', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('caller_after0', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode1', 'id=2 name=M f={Id: 99} n=0 key=Name asc=Yes grp=0 pos=Field1=0(2) | name=M');
        Observer.Expect('caller_after1', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode2', 'copy {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)} copyFilters {f= n=5}');
        Observer.Expect('caller_after2', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode3', 'f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)');
        Observer.Expect('caller_after3', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode4', 'hop {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2) ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)}}');
        Observer.Expect('caller_after4', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTrigger_Filters2_ModesB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 2, 5, 9);
        Observer.Expect('caller_before', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode5', 'after var {id=2 name=N4 f={Id: 1} n=1 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after5', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode6', 'next=1 id=3 name=N3 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(3) first {id=1 name=N5 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(1)}');
        Observer.Expect('caller_after6', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode7', 'copied-in {id=0 name= f={Id: 3..4} n=2 key=Id asc=Yes grp=0 pos=Field1=0(0)}');
        Observer.Expect('caller_after7', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode8', 'ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)} last pos=Field1=0(5)');
        Observer.Expect('caller_after8', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode9', 'modified {id=2 name=Z9 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after9', 'id=2 name=N4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('db_name', 'Z9');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTrigger_Filters3_ModesA()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 3, 0, 4);
        Observer.Expect('caller_before', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode0', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('caller_after0', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode1', 'id=2 name=M f={Id: 99} n=0 key=Name asc=Yes grp=0 pos=Field1=0(2) | name=M');
        Observer.Expect('caller_after1', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode2', 'copy {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)} copyFilters {f= n=5}');
        Observer.Expect('caller_after2', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode3', 'f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)');
        Observer.Expect('caller_after3', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode4', 'hop {id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2) ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)}}');
        Observer.Expect('caller_after4', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTrigger_Filters3_ModesB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 3, 5, 9);
        Observer.Expect('caller_before', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode5', 'after var {id=2 name=N4 f={Id: 1} n=1 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after5', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode6', 'next=1 id=3 name=N3 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(3) first {id=1 name=N5 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(1)}');
        Observer.Expect('caller_after6', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode7', 'copied-in {id=0 name= f={Id: 3..4} n=2 key=Id asc=Yes grp=0 pos=Field1=0(0)}');
        Observer.Expect('caller_after7', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode8', 'ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)} last pos=Field1=0(5)');
        Observer.Expect('caller_after8', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode9', 'modified {id=2 name=Z9 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after9', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('db_name', 'Z9');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTrigger_TableProcedure_Filters1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 1, 10, 12);
        Observer.Expect('caller_before', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode10', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('caller_after10', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode11', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('caller_after11', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode12', 'id=2 name=M f={Id: 99} n=0 key=Id asc=Yes grp=0 pos=Field1=0(2) | name=M');
        Observer.Expect('caller_after12', 'id=2 name=N4 f={Id: 1..4} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTrigger_TableProcedure_Filters3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run(Observer, 3, 10, 12);
        Observer.Expect('caller_before', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode10', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('caller_after10', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode11', 'id=2 name=N4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('caller_after11', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('validate_mode12', 'id=2 name=M f={Id: 99} n=0 key=Id asc=Yes grp=0 pos=Field1=0(2) | name=M');
        Observer.Expect('caller_after12', 'id=2 name=N4 f={Id: 1..4, Name: <>N1, Status: Open..Posted} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Verify();
    end;

    local procedure ModifyRun(var Observer: Codeunit "Probe Observer"; FromMode: Integer; ToMode: Integer)
    var
        Row: Record "BVN Row";
        Callee: Codeunit "BVN Callee";
        Mode: Integer;
    begin
        Seed();
        Filters(Row, 2);
        Row.FindFirst();
        Row.Next();
        for Mode := FromMode to ToMode do begin
            Row.Mode := Mode;
            Row.Name := CopyStr('X' + Format(Mode), 1, MaxStrLen(Row.Name));
            Row.Trace2 := '';
            Row.Modify(true);
            Observer.Observe('modify_mode' + Format(Mode), Row.Trace2);
            Observer.Observe('caller_after' + Format(Mode), Callee.Describe(Row));
        end;
    end;

    [Test]
    procedure OwnTrigger_OnModify_Filters2_ModesA()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ModifyRun(Observer, 1, 4);
        Observer.Expect('modify_mode1', 'id=2 name=M f={Id: 99} n=0 key=Name asc=Yes grp=0 pos=Field1=0(2) | name=M');
        Observer.Expect('caller_after1', 'id=2 name=X1 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('modify_mode2', 'copy {id=2 name=X2 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2)} copyFilters {f= n=5}');
        Observer.Expect('caller_after2', 'id=2 name=X2 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('modify_mode3', 'f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)');
        Observer.Expect('caller_after3', 'id=2 name=X3 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('modify_mode4', 'hop {id=2 name=X4 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(2) ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)}}');
        Observer.Expect('caller_after4', 'id=2 name=X4 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Verify();
    end;

    [Test]
    procedure OwnTrigger_OnModify_Filters2_ModesB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ModifyRun(Observer, 5, 8);
        Observer.Expect('modify_mode5', 'after var {id=2 name=X5 f={Id: 1} n=1 key=Id asc=Yes grp=0 pos=Field1=0(2)}');
        Observer.Expect('caller_after5', 'id=2 name=X5 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('modify_mode6', 'next=1 id=3 name=N3 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(3) first {id=1 name=N5 f={} n=5 key=Id asc=Yes grp=0 pos=Field1=0(1)}');
        Observer.Expect('caller_after6', 'id=2 name=X6 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('modify_mode7', 'copied-in {id=0 name= f={Id: 3..4} n=2 key=Id asc=Yes grp=0 pos=Field1=0(0)}');
        Observer.Expect('caller_after7', 'id=2 name=X7 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Expect('modify_mode8', 'ref {f={} n=5 key=Id asc=Yes pos=Field1=0(2) posNames=Id=CONST(2)} last pos=Field1=0(5)');
        Observer.Expect('caller_after8', 'id=2 name=X8 f={Id: 1..4, Name: <>N1} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2)');
        Observer.Verify();
    end;
}

codeunit 96175 "BVN Job Shape"
{
    TableNo = "BVN Row";

    trigger OnRun()
    begin
        Process(Rec, Log);
    end;

    var
        Log: Text;

    procedure Process(var Row: Record "BVN Row"; var Result: Text)
    begin
        if Row.FindSet() then
            repeat
                Result += '[' + Entry(Row, false) + ']';
            until Row.Next() = 0;
    end;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;

    // The row by value, then by value again to a second procedure, then through a RecordRef.
    procedure Entry(Row: Record "BVN Row"; WithCopy: Boolean): Text
    var
        Callee: Codeunit "BVN Callee";
    begin
        exit(Callee.Describe(Row) + ' => ' + Schedule(Row));
    end;

    local procedure Schedule(Row: Record "BVN Row"): Text
    var
        Ref: RecordRef;
        Dup: Record "BVN Row";
    begin
        Ref.GetTable(Row);
        Dup.Copy(Row);
        exit('ref ' + Ref.GetPosition(false) + ' | ' + Ref.GetPosition(true) + ' copy f={' + Dup.GetFilters() + '} key=' + Dup.CurrentKey());
    end;
}

codeunit 96176 "BVN Job Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "BVN Row";
        Index: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for Index := 1 to 4 do begin
            Row.Init();
            Row.Id := Index;
            Row.Name := CopyStr('N' + Format(6 - Index), 1, MaxStrLen(Row.Name));
            Row.Status := Index mod 2;
            Row.Amount := Index * 10;
            Row.Region := CopyStr('R' + Format(Index mod 2), 1, MaxStrLen(Row.Region));
            Row.Insert();
        end;
        Commit();
    end;

    [Test]
    procedure JobShape_DeclaredKey_ReadIsolation_Run()
    var
        Row: Record "BVN Row";
        Job: Codeunit "BVN Job Shape";
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Row.SetCurrentKey(Name);
        Row.ReadIsolation(IsolationLevel::ReadCommitted);
        Row.SetFilter(Name, '>=%1&<=%2', 'N2', 'N4');
        Job.Run(Row);
        Observer.Observe('log', Job.GetLog());
        Observer.Observe('caller_f', Row.GetFilters());
        Observer.Observe('caller_key', Row.CurrentKey());
        Observer.Expect('log', '[id=4 name=N2 f={} n=4 key=Id asc=Yes grp=0 pos=Field1=0(4) => ref Field1=0(4) | Id=CONST(4) copy f={} key=Id][id=3 name=N3 f={} n=4 key=Id asc=Yes grp=0 pos=Field1=0(3) => ref Field1=0(3) | Id=CONST(3) copy f={} key=Id][id=2 name=N4 f={} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2) => ref Field1=0(2) | Id=CONST(2) copy f={} key=Id]');
        Observer.Expect('caller_f', 'Name: >=N2&<=N4');
        Observer.Expect('caller_key', 'Name');
        Observer.Verify();
    end;

    [Test]
    procedure JobShape_RowVersionKey_ReadIsolation_Run()
    var
        Row: Record "BVN Row";
        Job: Codeunit "BVN Job Shape";
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Row.SetCurrentKey(SystemRowVersion);
        Row.ReadIsolation(IsolationLevel::ReadCommitted);
        Row.SetFilter(SystemRowVersion, '>%1&<=%2', 0, 9223372036854775807L);
        Job.Run(Row);
        Observer.Observe('log', Job.GetLog());
        Observer.Observe('caller_f', Row.GetFilters());
        Observer.Observe('caller_key', Row.CurrentKey());
        Observer.Expect('log', '[id=1 name=N5 f={} n=4 key=Id asc=Yes grp=0 pos=Field1=0(1) => ref Field1=0(1) | Id=CONST(1) copy f={} key=Id][id=2 name=N4 f={} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2) => ref Field1=0(2) | Id=CONST(2) copy f={} key=Id][id=3 name=N3 f={} n=4 key=Id asc=Yes grp=0 pos=Field1=0(3) => ref Field1=0(3) | Id=CONST(3) copy f={} key=Id][id=4 name=N2 f={} n=4 key=Id asc=Yes grp=0 pos=Field1=0(4) => ref Field1=0(4) | Id=CONST(4) copy f={} key=Id]');
        Observer.Expect('caller_f', 'timestamp: >0&<=9223372036854775807');
        Observer.Expect('caller_key', 'timestamp');
        Observer.Verify();
    end;

    [Test]
    procedure JobShape_RowVersionKey_NoReadIsolation_Run()
    var
        Row: Record "BVN Row";
        Job: Codeunit "BVN Job Shape";
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Row.SetCurrentKey(SystemRowVersion);
        Row.SetFilter(SystemRowVersion, '>%1&<=%2', 0, 9223372036854775807L);
        Job.Run(Row);
        Observer.Observe('log', Job.GetLog());
        Observer.Observe('caller_f', Row.GetFilters());
        Observer.Observe('caller_key', Row.CurrentKey());
        Observer.Expect('log', '[id=1 name=N5 f={} n=4 key=Id asc=Yes grp=0 pos=Field1=0(1) => ref Field1=0(1) | Id=CONST(1) copy f={} key=Id][id=2 name=N4 f={} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2) => ref Field1=0(2) | Id=CONST(2) copy f={} key=Id][id=3 name=N3 f={} n=4 key=Id asc=Yes grp=0 pos=Field1=0(3) => ref Field1=0(3) | Id=CONST(3) copy f={} key=Id][id=4 name=N2 f={} n=4 key=Id asc=Yes grp=0 pos=Field1=0(4) => ref Field1=0(4) | Id=CONST(4) copy f={} key=Id]');
        Observer.Expect('caller_f', 'timestamp: >0&<=9223372036854775807');
        Observer.Expect('caller_key', 'timestamp');
        Observer.Verify();
    end;

    [Test]
    procedure JobShape_RowVersionKey_ProcedureCall()
    var
        Row: Record "BVN Row";
        Job: Codeunit "BVN Job Shape";
        Observer: Codeunit "Probe Observer";
        Result: Text;
    begin
        // The same loop reached through a procedure with a var record instead of Codeunit.Run.
        Seed();
        Row.SetCurrentKey(SystemRowVersion);
        Row.ReadIsolation(IsolationLevel::ReadCommitted);
        Row.SetFilter(SystemRowVersion, '>%1&<=%2', 0, 9223372036854775807L);
        Job.Process(Row, Result);
        Observer.Observe('log', Result);
        Observer.Expect('log', '[id=1 name=N5 f={} n=4 key=Id asc=Yes grp=0 pos=Field1=0(1) => ref Field1=0(1) | Id=CONST(1) copy f={} key=Id][id=2 name=N4 f={} n=4 key=Id asc=Yes grp=0 pos=Field1=0(2) => ref Field1=0(2) | Id=CONST(2) copy f={} key=Id][id=3 name=N3 f={} n=4 key=Id asc=Yes grp=0 pos=Field1=0(3) => ref Field1=0(3) | Id=CONST(3) copy f={} key=Id][id=4 name=N2 f={} n=4 key=Id asc=Yes grp=0 pos=Field1=0(4) => ref Field1=0(4) | Id=CONST(4) copy f={} key=Id]');
        Observer.Verify();
    end;
}
