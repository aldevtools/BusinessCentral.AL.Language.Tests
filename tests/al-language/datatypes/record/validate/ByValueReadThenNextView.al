// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-passing-parameters
// Scope: in-scope (Cloud)
// Fixtures used: Assert (codeunit 60021); own table 84990 "RTN Row", codeunits 84991..84994 (RTN Support, RTN Reads, RTN Views, RTN Routes)
// local object: the table's triggers and its own procedure that takes a record of the same table by value are what is under test.
// Area: what a by-value Record parameter holds after the caller read a row AND moved with Next, with and without a step count.
//   A record is read, moved with Next, and then handed by value from a trigger or a procedure of its own table to another procedure
//   of that table. Neighbors: ByValueRecordViewOwnTrigger.al and ByValueHandOnTableProcedure.al hand on after FindFirst and Next();
//   they do not read what Next returns, and they have no Next with a count, no Find('=') and no Get followed by Next.
// Each test compares one line: what Next returned, what the by-value copy shows (row, filters, count, key, order, filter group) and
//   what the caller's variable shows afterwards (row, filters, key). Rows: Id 1..5, Name N5..N1. The filtered sets leave Id 1..4
//   unless the test says otherwise.
//   - RTN Reads: one filter, primary key. FindFirst, FindLast, Find('-'), Find('='), FindSet and Get, each with Next(),
//     Next(1), Next(-1) and Next(2), and Find('=') without Next; then Validate, whose trigger hands Rec on.
//   - RTN Views: no, two, three and four filters; a secondary key; a failed FindFirst; Next(2) with one row left; Next after
//     Copy of a read record and of a record that was not read; then Validate.
//   - RTN Routes: the hand-off from OnModify and from a global procedure of the table.
// Result, alike in all 40 tests: the by-value copy has no filters, Count of the whole table, the primary key ascending, filter
//   group 0 and the caller's row after the move; the caller keeps its filters and its key.
// Not measured: a temporary record, marks, another filter group than 0, a descending key.
// Measured on local BC 28.5 and 29.0, all 40 passed. 27.5 was not measured locally: the pull request CI measures it.
// BC versions: 28.5, 29.0
table 84990 "RTN Row"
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
            begin
                Trace := CopyStr(Describe(Rec), 1, MaxStrLen(Trace));
            end;
        }
        field(5; Trace; Text[250]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
    }

    trigger OnModify()
    begin
        Trace := CopyStr(Describe(Rec), 1, MaxStrLen(Trace));
    end;

    procedure CallOwn()
    begin
        Trace := CopyStr(Describe(Rec), 1, MaxStrLen(Trace));
    end;

    procedure Describe(R: Record "RTN Row"): Text
    begin
        exit('id=' + Format(R.Id) + ' f={' + R.GetFilters() + '} n=' + Format(R.Count()) + ' key=' + R.CurrentKey() +
            ' asc=' + Format(R.Ascending()) + ' grp=' + Format(R.FilterGroup()));
    end;
}

codeunit 84991 "RTN Support"
{
    procedure Seed()
    var
        Row: Record "RTN Row";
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
            Row.Insert();
        end;
    end;

    procedure Check(Moved: Integer; var Row: Record "RTN Row"; ExpectedMoved: Integer; ExpectedId: Integer; ExpectedCaller: Text)
    var
        Assert: Codeunit Assert;
        Actual: Text;
        Expected: Text;
    begin
        Actual := 'next=' + Format(Moved) + ' copy{' + Row.Trace + '} caller{id=' + Format(Row.Id) + ' f={' + Row.GetFilters() + '} key=' + Row.CurrentKey() + '}';
        Expected := 'next=' + Format(ExpectedMoved) + ' copy{id=' + Format(ExpectedId) + ' f={} n=5 key=Id asc=Yes grp=0} caller{id=' + Format(ExpectedId) + ' ' + ExpectedCaller + '}';
        Assert.AreEqual(Expected, Actual, 'Next result, by-value copy and caller');
    end;
}

// One filter, the primary key: each read with each form of Next, then Validate.
codeunit 84992 "RTN Reads"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Support: Codeunit "RTN Support";
        OneFilterTok: Label 'f={Id: 1..4} key=Id', Locked = true;

    local procedure Start(var Row: Record "RTN Row")
    begin
        Support.Seed();
        Row.SetRange(Id, 1, 4);
    end;

    local procedure Finish(var Row: Record "RTN Row"; Moved: Integer; ExpectedMoved: Integer; ExpectedId: Integer)
    begin
        Row.Validate(Amount, 100);
        Support.Check(Moved, Row, ExpectedMoved, ExpectedId, OneFilterTok);
    end;

    [Test]
    procedure FindFirst_Next()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] FindFirst, then Next(), then the field trigger hands Rec on by value.
        Start(Row);
        Row.FindFirst();
        Finish(Row, Row.Next(), 1, 2);
    end;

    [Test]
    procedure FindFirst_NextOne()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] FindFirst, then Next(1), then the field trigger hands Rec on by value.
        Start(Row);
        Row.FindFirst();
        Finish(Row, Row.Next(1), 1, 2);
    end;

    [Test]
    procedure FindFirst_NextMinusOne()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] FindFirst, then Next(-1), then the field trigger hands Rec on by value.
        Start(Row);
        Row.FindFirst();
        Finish(Row, Row.Next(-1), 0, 1);
    end;

    [Test]
    procedure FindFirst_NextTwo()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] FindFirst, then Next(2), then the field trigger hands Rec on by value.
        Start(Row);
        Row.FindFirst();
        Finish(Row, Row.Next(2), 2, 3);
    end;

    [Test]
    procedure FindLast_Next()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] FindLast, then Next(), then the field trigger hands Rec on by value.
        Start(Row);
        Row.FindLast();
        Finish(Row, Row.Next(), 0, 4);
    end;

    [Test]
    procedure FindLast_NextOne()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] FindLast, then Next(1), then the field trigger hands Rec on by value.
        Start(Row);
        Row.FindLast();
        Finish(Row, Row.Next(1), 0, 4);
    end;

    [Test]
    procedure FindLast_NextMinusOne()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] FindLast, then Next(-1), then the field trigger hands Rec on by value.
        Start(Row);
        Row.FindLast();
        Finish(Row, Row.Next(-1), -1, 3);
    end;

    [Test]
    procedure FindLast_NextTwo()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] FindLast, then Next(2), then the field trigger hands Rec on by value.
        Start(Row);
        Row.FindLast();
        Finish(Row, Row.Next(2), 0, 4);
    end;

    [Test]
    procedure FindMinus_Next()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] Find('-'), then Next(), then the field trigger hands Rec on by value.
        Start(Row);
        Row.Find('-');
        Finish(Row, Row.Next(), 1, 2);
    end;

    [Test]
    procedure FindMinus_NextOne()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] Find('-'), then Next(1), then the field trigger hands Rec on by value.
        Start(Row);
        Row.Find('-');
        Finish(Row, Row.Next(1), 1, 2);
    end;

    [Test]
    procedure FindMinus_NextMinusOne()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] Find('-'), then Next(-1), then the field trigger hands Rec on by value.
        Start(Row);
        Row.Find('-');
        Finish(Row, Row.Next(-1), 0, 1);
    end;

    [Test]
    procedure FindMinus_NextTwo()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] Find('-'), then Next(2), then the field trigger hands Rec on by value.
        Start(Row);
        Row.Find('-');
        Finish(Row, Row.Next(2), 2, 3);
    end;

    [Test]
    procedure FindEqual_NoNext()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] Find('=') and no Next, then the field trigger hands Rec on by value.
        Start(Row);
        Row.Id := 2;
        Row.Find('=');
        Finish(Row, 0, 0, 2);
    end;

    [Test]
    procedure FindEqual_Next()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] Find('='), then Next(), then the field trigger hands Rec on by value.
        Start(Row);
        Row.Id := 2;
        Row.Find('=');
        Finish(Row, Row.Next(), 1, 3);
    end;

    [Test]
    procedure FindEqual_NextOne()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] Find('='), then Next(1), then the field trigger hands Rec on by value.
        Start(Row);
        Row.Id := 2;
        Row.Find('=');
        Finish(Row, Row.Next(1), 1, 3);
    end;

    [Test]
    procedure FindEqual_NextMinusOne()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] Find('='), then Next(-1), then the field trigger hands Rec on by value.
        Start(Row);
        Row.Id := 2;
        Row.Find('=');
        Finish(Row, Row.Next(-1), -1, 1);
    end;

    [Test]
    procedure FindEqual_NextTwo()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] Find('='), then Next(2), then the field trigger hands Rec on by value.
        Start(Row);
        Row.Id := 2;
        Row.Find('=');
        Finish(Row, Row.Next(2), 2, 4);
    end;

    [Test]
    procedure FindSet_Next()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] FindSet, then Next(), then the field trigger hands Rec on by value.
        Start(Row);
        Row.FindSet();
        Finish(Row, Row.Next(), 1, 2);
    end;

    [Test]
    procedure FindSet_NextOne()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] FindSet, then Next(1), then the field trigger hands Rec on by value.
        Start(Row);
        Row.FindSet();
        Finish(Row, Row.Next(1), 1, 2);
    end;

    [Test]
    procedure FindSet_NextMinusOne()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] FindSet, then Next(-1), then the field trigger hands Rec on by value.
        Start(Row);
        Row.FindSet();
        Finish(Row, Row.Next(-1), 0, 1);
    end;

    [Test]
    procedure FindSet_NextTwo()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] FindSet, then Next(2), then the field trigger hands Rec on by value.
        Start(Row);
        Row.FindSet();
        Finish(Row, Row.Next(2), 2, 3);
    end;

    [Test]
    procedure Get_Next()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] Get, then Next(), then the field trigger hands Rec on by value.
        Start(Row);
        Row.Get(2);
        Finish(Row, Row.Next(), 1, 3);
    end;

    [Test]
    procedure Get_NextOne()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] Get, then Next(1), then the field trigger hands Rec on by value.
        Start(Row);
        Row.Get(2);
        Finish(Row, Row.Next(1), 1, 3);
    end;

    [Test]
    procedure Get_NextMinusOne()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] Get, then Next(-1), then the field trigger hands Rec on by value.
        Start(Row);
        Row.Get(2);
        Finish(Row, Row.Next(-1), -1, 1);
    end;

    [Test]
    procedure Get_NextTwo()
    var
        Row: Record "RTN Row";
    begin
        // [SCENARIO] Get, then Next(2), then the field trigger hands Rec on by value.
        Start(Row);
        Row.Get(2);
        Finish(Row, Row.Next(2), 2, 4);
    end;
}

// The number of filters, the key, a read or a Next that finds nothing, and a variable filled from another one.
codeunit 84993 "RTN Views"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Support: Codeunit "RTN Support";

    [Test]
    procedure Filters0_FindFirst_Next()
    var
        Row: Record "RTN Row";
        Moved: Integer;
    begin
        // [SCENARIO] No filter.
        Support.Seed();
        Row.FindFirst();
        Moved := Row.Next();
        Row.Validate(Amount, 100);
        Support.Check(Moved, Row, 1, 2, 'f={} key=Id');
    end;

    [Test]
    procedure Filters2_FindFirst_Next()
    var
        Row: Record "RTN Row";
        Moved: Integer;
    begin
        // [SCENARIO] Two filters.
        Support.Seed();
        Row.SetRange(Id, 1, 4);
        Row.SetFilter(Name, '<>%1', 'N1');
        Row.FindFirst();
        Moved := Row.Next();
        Row.Validate(Amount, 100);
        Support.Check(Moved, Row, 1, 2, 'f={Id: 1..4, Name: <>N1} key=Id');
    end;

    [Test]
    procedure Filters3_FindFirst_Next()
    var
        Row: Record "RTN Row";
        Moved: Integer;
    begin
        // [SCENARIO] Three filters.
        Support.Seed();
        Row.SetRange(Id, 1, 4);
        Row.SetFilter(Name, '<>%1', 'N1');
        Row.SetRange(Status, Row.Status::Open, Row.Status::Posted);
        Row.FindFirst();
        Moved := Row.Next();
        Row.Validate(Amount, 100);
        Support.Check(Moved, Row, 1, 2, 'f={Id: 1..4, Name: <>N1, Status: Open..Posted} key=Id');
    end;

    [Test]
    procedure Filters4_FindFirst_Next()
    var
        Row: Record "RTN Row";
        Moved: Integer;
    begin
        // [SCENARIO] Four filters.
        Support.Seed();
        Row.SetRange(Id, 1, 4);
        Row.SetFilter(Name, '<>%1', 'N1');
        Row.SetRange(Status, Row.Status::Open, Row.Status::Posted);
        Row.SetFilter(Amount, '>%1', 0);
        Row.FindFirst();
        Moved := Row.Next();
        Row.Validate(Amount, 100);
        Support.Check(Moved, Row, 1, 2, 'f={Id: 1..4, Name: <>N1, Status: Open..Posted, Amount: >0} key=Id');
    end;

    [Test]
    procedure SecondaryKey_FindFirst_Next()
    var
        Row: Record "RTN Row";
        Moved: Integer;
    begin
        // [SCENARIO] Secondary key, FindFirst then Next().
        Support.Seed();
        Row.SetCurrentKey(Name);
        Row.SetRange(Id, 1, 4);
        Row.FindFirst();
        Moved := Row.Next();
        Row.Validate(Amount, 100);
        Support.Check(Moved, Row, 1, 3, 'f={Id: 1..4} key=Name');
    end;

    [Test]
    procedure SecondaryKey_FindFirst_NextTwo()
    var
        Row: Record "RTN Row";
        Moved: Integer;
    begin
        // [SCENARIO] Secondary key, FindFirst then Next(2).
        Support.Seed();
        Row.SetCurrentKey(Name);
        Row.SetRange(Id, 1, 4);
        Row.FindFirst();
        Moved := Row.Next(2);
        Row.Validate(Amount, 100);
        Support.Check(Moved, Row, 2, 2, 'f={Id: 1..4} key=Name');
    end;

    [Test]
    procedure SecondaryKey_FindLast_NextMinusOne()
    var
        Row: Record "RTN Row";
        Moved: Integer;
    begin
        // [SCENARIO] Secondary key, FindLast then Next(-1).
        Support.Seed();
        Row.SetCurrentKey(Name);
        Row.SetRange(Id, 1, 4);
        Row.FindLast();
        Moved := Row.Next(-1);
        Row.Validate(Amount, 100);
        Support.Check(Moved, Row, -1, 2, 'f={Id: 1..4} key=Name');
    end;

    [Test]
    procedure FailedFindFirst_Next()
    var
        Row: Record "RTN Row";
        Moved: Integer;
    begin
        // [SCENARIO] FindFirst finds no row, then Next().
        Support.Seed();
        Row.SetRange(Id, 90, 99);
        if Row.FindFirst() then;
        Moved := Row.Next();
        Row.Validate(Amount, 100);
        Support.Check(Moved, Row, 0, 0, 'f={Id: 90..99} key=Id');
    end;

    [Test]
    procedure NextTwo_OneRowLeft()
    var
        Row: Record "RTN Row";
        Moved: Integer;
    begin
        // [SCENARIO] Next(2) when only one more row is in the set.
        Support.Seed();
        Row.SetRange(Id, 1, 2);
        Row.FindFirst();
        Moved := Row.Next(2);
        Row.Validate(Amount, 100);
        Support.Check(Moved, Row, 1, 2, 'f={Id: 1..2} key=Id');
    end;

    [Test]
    procedure CopyOfARead_NextTwo()
    var
        Row: Record "RTN Row";
        Source: Record "RTN Row";
        Moved: Integer;
    begin
        // [SCENARIO] The variable is filled with Copy from a record that was read, then Next(2).
        Support.Seed();
        Source.SetRange(Id, 1, 4);
        Source.FindFirst();
        Row.Copy(Source);
        Moved := Row.Next(2);
        Row.Validate(Amount, 100);
        Support.Check(Moved, Row, 2, 3, 'f={Id: 1..4} key=Id');
    end;

    [Test]
    procedure CopyWithoutARead_Next()
    var
        Row: Record "RTN Row";
        Source: Record "RTN Row";
        Moved: Integer;
    begin
        // [SCENARIO] The variable is filled with Copy from a record that was not read, then Next().
        Support.Seed();
        Source.SetRange(Id, 1, 4);
        Row.Copy(Source);
        Moved := Row.Next();
        Row.Validate(Amount, 100);
        Support.Check(Moved, Row, 1, 1, 'f={Id: 1..4} key=Id');
    end;
}

// The hand-on from OnModify and from a global procedure of the table.
codeunit 84994 "RTN Routes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Support: Codeunit "RTN Support";
        OneFilterTok: Label 'f={Id: 1..4} key=Id', Locked = true;

    [Test]
    procedure OnModify_FindFirst_Next()
    var
        Row: Record "RTN Row";
        Moved: Integer;
    begin
        // [SCENARIO] FindFirst, Next(), Modify(true); OnModify hands Rec on by value.
        Support.Seed();
        Row.SetRange(Id, 1, 4);
        Row.FindFirst();
        Moved := Row.Next();
        Row.Modify(true);
        Support.Check(Moved, Row, 1, 2, OneFilterTok);
    end;

    [Test]
    procedure OnModify_FindFirst_NextTwo()
    var
        Row: Record "RTN Row";
        Moved: Integer;
    begin
        // [SCENARIO] FindFirst, Next(2), Modify(true); OnModify hands Rec on by value.
        Support.Seed();
        Row.SetRange(Id, 1, 4);
        Row.FindFirst();
        Moved := Row.Next(2);
        Row.Modify(true);
        Support.Check(Moved, Row, 2, 3, OneFilterTok);
    end;

    [Test]
    procedure OnModify_Get_Next()
    var
        Row: Record "RTN Row";
        Moved: Integer;
    begin
        // [SCENARIO] Get, Next(), Modify(true); OnModify hands Rec on by value.
        Support.Seed();
        Row.SetRange(Id, 1, 4);
        Row.Get(2);
        Moved := Row.Next();
        Row.Modify(true);
        Support.Check(Moved, Row, 1, 3, OneFilterTok);
    end;

    [Test]
    procedure OwnProcedure_FindFirst_Next()
    var
        Row: Record "RTN Row";
        Moved: Integer;
    begin
        // [SCENARIO] FindFirst, Next(), then a global procedure of the table hands Rec on by value.
        Support.Seed();
        Row.SetRange(Id, 1, 4);
        Row.FindFirst();
        Moved := Row.Next();
        Row.CallOwn();
        Support.Check(Moved, Row, 1, 2, OneFilterTok);
    end;
}
