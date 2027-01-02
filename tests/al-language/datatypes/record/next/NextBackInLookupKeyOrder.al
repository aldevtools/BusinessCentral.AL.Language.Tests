// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables FFM Ops Detail and FFM Ops Header (64501, 64502) of ../data-type/FfmOperations.al
// Area: Next that turns its direction in the order of a lookup and of a -lookup FlowField of a Decimal, when the looked up rows change inside
//   the loop. Crossed: how the loop starts (FindSet, Find('-'), Find('+'), FindFirst, FindLast), the rows that move (the current one, one read
//   before, one not read yet), steps of more than one, the end of the table, CalcFields and SetAutoCalcFields, LockTable, the calls that end the set
//   of rows and those that keep it, a value assigned to the FlowField, a second variable, a filter on the FlowField, other sort orders,
//   a rollback, SetAutoCalcFields of two variables, MarkedOnly, a row read by a RecordRef, a copy by value.
//   A program of short words drives each loop (Step below): n-1 is Next(-1), p3:45 writes the value that puts H3 where 45 belongs (H1 has 50, H2 40,
//   H3 30, H4 20, H5 10, read in this order). The result lists what each Next answered and the row after it.
//   Not covered: Find('='), Find('>') and Get inside the loop, a page or a report as the reader.
// Nearby: ../data-type/FfmOperations.al (loops in one direction over the same tables)

codeunit 93093 "REC Next Back Lookup Key"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure NextBackInLookupKey_NothingChanges_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) after Next and the other way round, when no row changes: FindSet, Find with a minus, Find with a plus, FindFirst and FindLast open the loop.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('FindSet', Walk(false, 'set n1 n1 n-1 n-1 n-1 n1 n1 n1 n1 n1 n-1'));
        Observer.Observe('FindMinus', Walk(false, 'minus n1 n-1 n-1 n1'));
        Observer.Observe('FindPlus', Walk(false, 'plus n-1 n-1 n1 n1 n1 n-1'));
        Observer.Observe('FindFirst', Walk(false, 'first n-1 n1 n1 n-1 n-1 n1'));
        Observer.Observe('FindLast', Walk(false, 'last n1 n-1 n-1 n1 n1 n-1'));
        DeleteCommittedRows();
        Observer.Expect('FindSet', '1H2 1H3 -1H2 -1H1 0H1 1H2 1H3 1H4 1H5 0H5 -1H4');
        Observer.Expect('FindMinus', '1H2 -1H1 0H1 1H2');
        Observer.Expect('FindPlus', '-1H4 -1H3 1H4 1H5 0H5 -1H4');
        Observer.Expect('FindFirst', '0H1 1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('FindLast', '0H5 -1H4 -1H3 1H4 1H5 -1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_NothingChanges_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) after Next and the other way round, when no row changes: FindSet, Find with a minus, Find with a plus, FindFirst and FindLast open the loop.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('FindSet', Walk(true, 'set n1 n1 n-1 n-1 n-1 n1 n1 n1 n1 n1 n-1'));
        DeleteCommittedRows();
        Observer.Expect('FindSet', '1H2 1H3 -1H2 -1H1 0H1 1H2 1H3 1H4 1H5 0H5 -1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_NothingChanges_NegatedLookup_OtherStarts()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) after Next and the other way round, when no row changes: FindSet, Find with a minus, Find with a plus, FindFirst and FindLast open the loop.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('FindMinus', Walk(true, 'minus n1 n-1 n-1 n1'));
        Observer.Observe('FindPlus', Walk(true, 'plus n-1 n-1 n1 n1 n1 n-1'));
        Observer.Observe('FindFirst', Walk(true, 'first n-1 n1 n1 n-1 n-1 n1'));
        Observer.Observe('FindLast', Walk(true, 'last n1 n-1 n-1 n1 n1 n-1'));
        DeleteCommittedRows();
        Observer.Expect('FindMinus', '1H2 -1H1 0H1 1H2');
        Observer.Expect('FindPlus', '-1H4 -1H3 1H4 1H5 0H5 -1H4');
        Observer.Expect('FindFirst', '0H1 1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('FindLast', '0H5 -1H4 -1H3 1H4 1H5 -1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_ReadRowsMove_ReadsThemAgainInTheOldOrder_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) after FindSet, Next and Next reads the rows the loop has read, in the order it read them, although the current row (H3) now belongs before H2 and H2 now belongs at the end, without and with CalcFields; Next(1) then reads them again before it reads on.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Back', Walk(false, 'set n1 n1 p3:45 p2:5 n-1 n-1 n-1'));
        Observer.Observe('BackAndOn', Walk(false, 'set n1 n1 p3:45 p2:5 n-1 n-1 n1 n1 n1 n1 n1 n1'));
        Observer.Observe('BackAndOn.CalcFields', Walk(false, 'set n1 n1 p3:45 p2:5 calc n-1 calc n-1 calc n1 calc n1 calc n1 calc n1'));
        Observer.Observe('OnAndBack', Walk(false, 'set n1 n1 p3:45 p2:5 n1 n-1 n-1 n-1'));
        DeleteCommittedRows();
        Observer.Expect('Back', '1H2 1H3 -1H2 -1H1 0H1');
        Observer.Expect('BackAndOn', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4 1H5 1H2 0H2');
        Observer.Expect('BackAndOn.CalcFields', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4 1H5');
        Observer.Expect('OnAndBack', '1H2 1H3 1H4 -1H3 -1H2 -1H1');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_ReadRowsMove_ReadsThemAgainInTheOldOrder_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) after FindSet, Next and Next reads the rows the loop has read, in the order it read them, although the current row (H3) now belongs before H2 and H2 now belongs at the end, without and with CalcFields; Next(1) then reads them again before it reads on.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Back', Walk(true, 'set n1 n1 p3:45 p2:5 n-1 n-1 n-1'));
        Observer.Observe('BackAndOn', Walk(true, 'set n1 n1 p3:45 p2:5 n-1 n-1 n1 n1 n1 n1 n1 n1'));
        Observer.Observe('BackAndOn.CalcFields', Walk(true, 'set n1 n1 p3:45 p2:5 calc n-1 calc n-1 calc n1 calc n1 calc n1 calc n1'));
        Observer.Observe('OnAndBack', Walk(true, 'set n1 n1 p3:45 p2:5 n1 n-1 n-1 n-1'));
        DeleteCommittedRows();
        Observer.Expect('Back', '1H2 1H3 -1H2 -1H1 0H1');
        Observer.Expect('BackAndOn', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4 1H5 1H2 0H2');
        Observer.Expect('BackAndOn.CalcFields', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4 1H5');
        Observer.Expect('OnAndBack', '1H2 1H3 1H4 -1H3 -1H2 -1H1');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_ReadRowsGetNoValue_ReadsThemAgain_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) after FindSet, Next and Next when the looked up rows of the rows read before are deleted, so their FlowField is 0 now.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Previous', Walk(false, 'set n1 n1 d2 n-1 n-1 n1 n1 n1'));
        Observer.Observe('All', Walk(false, 'set n1 n1 d1 d2 d3 n-1 n-1 n-1 n1 n1 n1'));
        DeleteCommittedRows();
        Observer.Expect('Previous', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4');
        Observer.Expect('All', '1H2 1H3 -1H2 -1H1 0H1 1H2 1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_ReadRowsGetNoValue_ReadsThemAgain_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) after FindSet, Next and Next when the looked up rows of the rows read before are deleted, so their FlowField is 0 now.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Previous', Walk(true, 'set n1 n1 d2 n-1 n-1 n1 n1 n1'));
        Observer.Observe('All', Walk(true, 'set n1 n1 d1 d2 d3 n-1 n-1 n-1 n1 n1 n1'));
        DeleteCommittedRows();
        Observer.Expect('Previous', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4');
        Observer.Expect('All', '1H2 1H3 -1H2 -1H1 0H1 1H2 1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_OtherRowMoves_BackwardLeavesItOut_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) after FindSet, Next and Next when a row the loop has not read yet (H5) moves between H1 and H2, and again after H3 was read from behind.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Back', Walk(false, 'set n1 n1 p5:45 n-1 n-1 n-1 n1 n1 n1 n1'));
        Observer.Observe('FromTheEnd', Walk(false, 'plus n-1 n-1 p1:25 n1 n1 n1 n-1 n-1 n-1 n-1'));
        DeleteCommittedRows();
        Observer.Expect('Back', '1H2 1H3 -1H2 -1H1 0H1 1H2 1H3 1H4 0H4');
        Observer.Expect('FromTheEnd', '-1H4 -1H3 1H4 1H5 0H5 -1H4 -1H3 -1H2 0H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_OtherRowMoves_BackwardLeavesItOut_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) after FindSet, Next and Next when a row the loop has not read yet (H5) moves between H1 and H2, and again after H3 was read from behind.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Back', Walk(true, 'set n1 n1 p5:45 n-1 n-1 n-1 n1 n1 n1 n1'));
        DeleteCommittedRows();
        Observer.Expect('Back', '1H2 1H3 -1H2 -1H1 0H1 1H2 1H3 1H4 0H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_OtherRowMoves_BackwardLeavesItOut_NegatedLookup_OtherStarts()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) after FindSet, Next and Next when a row the loop has not read yet (H5) moves between H1 and H2, and again after H3 was read from behind.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('FromTheEnd', Walk(true, 'plus n-1 n-1 p1:25 n1 n1 n1 n-1 n-1 n-1 n-1'));
        DeleteCommittedRows();
        Observer.Expect('FromTheEnd', '-1H4 -1H3 1H4 1H5 0H5 -1H4 -1H3 -1H2 0H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_BeforeTheFirstRowOfASet_ReadsNothing_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) on the first row of FindSet and of Find with a minus, and Next(1) on the first row of Find with a plus, when another row (H2) now belongs on that side.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('FindSet', Walk(false, 'set p2:70 n-1 n1 n-1'));
        Observer.Observe('FindSet.Later', Walk(false, 'set n1 p3:70 n-1 n-1 n1'));
        Observer.Observe('FindMinus', Walk(false, 'minus p2:70 n-1 n1'));
        Observer.Observe('FindPlus', Walk(false, 'plus p2:5 n1 n-1 n1 n1'));
        DeleteCommittedRows();
        Observer.Expect('FindSet', '0H1 1H3 -1H1');
        Observer.Expect('FindSet.Later', '1H2 -1H1 0H1 1H2');
        Observer.Expect('FindMinus', '0H1 1H3');
        Observer.Expect('FindPlus', '0H5 -1H4 1H5 0H5');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_BeforeTheFirstRowOfASet_ReadsNothing_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) on the first row of FindSet and of Find with a minus, and Next(1) on the first row of Find with a plus, when another row (H2) now belongs on that side.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('FindSet', Walk(true, 'set p2:70 n-1 n1 n-1'));
        Observer.Observe('FindSet.Later', Walk(true, 'set n1 p3:70 n-1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('FindSet', '0H1 1H3 -1H1');
        Observer.Expect('FindSet.Later', '1H2 -1H1 0H1 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_BeforeTheFirstRowOfASet_ReadsNothing_NegatedLookup_OtherStarts()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) on the first row of FindSet and of Find with a minus, and Next(1) on the first row of Find with a plus, when another row (H2) now belongs on that side.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('FindMinus', Walk(true, 'minus p2:70 n-1 n1'));
        Observer.Observe('FindPlus', Walk(true, 'plus p2:5 n1 n-1 n1 n1'));
        DeleteCommittedRows();
        Observer.Expect('FindMinus', '0H1 1H3');
        Observer.Expect('FindPlus', '0H5 -1H4 1H5 0H5');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_AfterFindFirstAndFindLast_ReadsNothing_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) after FindFirst and Next(1) after FindLast when another row (H2) now belongs on that side, twice, after CalcFields, and after a Next in the other direction.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('FindFirst', Walk(false, 'first p2:70 n-1 n-1'));
        Observer.Observe('FindFirst.CalcFields', Walk(false, 'first p2:70 p1:35 calc n-1'));
        Observer.Observe('FindLast', Walk(false, 'last p2:5 n1 n1'));
        Observer.Observe('FindLast.CalcFields', Walk(false, 'last p2:5 p5:35 calc n1'));
        DeleteCommittedRows();
        Observer.Expect('FindFirst', '0H1 0H1');
        Observer.Expect('FindFirst.CalcFields', '0H1');
        Observer.Expect('FindLast', '0H5 0H5');
        Observer.Expect('FindLast.CalcFields', '0H5');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_AfterFindFirstAndFindLast_ReadsNothing_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) after FindFirst and Next(1) after FindLast when another row (H2) now belongs on that side, twice, after CalcFields, and after a Next in the other direction.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('FindFirst', Walk(true, 'first p2:70 n-1 n-1'));
        Observer.Observe('FindFirst.CalcFields', Walk(true, 'first p2:70 p1:35 calc n-1'));
        Observer.Observe('FindLast', Walk(true, 'last p2:5 n1 n1'));
        Observer.Observe('FindLast.CalcFields', Walk(true, 'last p2:5 p5:35 calc n1'));
        DeleteCommittedRows();
        Observer.Expect('FindFirst', '0H1 0H1');
        Observer.Expect('FindFirst.CalcFields', '0H1');
        Observer.Expect('FindLast', '0H5 0H5');
        Observer.Expect('FindLast.CalcFields', '0H5');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_FirstNextAfterFindFirst_OpensASet_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next back to the row that FindFirst or FindLast read, and further, when that row moved: BC reads on from the other side of the place the first Next began at.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Still', Walk(false, 'first n1 n-1 n-1 n1'));
        Observer.Observe('MovedOn', Walk(false, 'first n1 p1:25 n-1 n1 n1'));
        Observer.Observe('MovedOn.OtherInFront', Walk(false, 'first n1 p1:25 p4:70 n-1 n-1 n1'));
        Observer.Observe('OtherInFront', Walk(false, 'first n1 n1 p4:70 n-1 n-1 n-1'));
        Observer.Observe('FindLast.MovedOn', Walk(false, 'last n-1 p5:35 n1 n1'));
        Observer.Observe('FindLast.OtherBehind', Walk(false, 'last n-1 p2:5 n1 n1 n-1'));
        DeleteCommittedRows();
        Observer.Expect('Still', '1H2 -1H1 0H1 1H2');
        Observer.Expect('MovedOn', '1H2 0H2 1H3 1H1');
        Observer.Expect('MovedOn.OtherInFront', '1H2 -1H4 0H4 1H2');
        Observer.Expect('OtherInFront', '1H2 1H3 -1H2 -1H1 -1H4');
        Observer.Expect('FindLast.MovedOn', '-1H4 0H4 0H4');
        Observer.Expect('FindLast.OtherBehind', '-1H4 1H5 1H2 -1H5');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_FirstNextAfterFindFirst_OpensASet_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next back to the row that FindFirst or FindLast read, and further, when that row moved: BC reads on from the other side of the place the first Next began at.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Still', Walk(true, 'first n1 n-1 n-1 n1'));
        Observer.Observe('MovedOn', Walk(true, 'first n1 p1:25 n-1 n1 n1'));
        Observer.Observe('MovedOn.OtherInFront', Walk(true, 'first n1 p1:25 p4:70 n-1 n-1 n1'));
        Observer.Observe('OtherInFront', Walk(true, 'first n1 n1 p4:70 n-1 n-1 n-1'));
        Observer.Observe('FindLast.MovedOn', Walk(true, 'last n-1 p5:35 n1 n1'));
        Observer.Observe('FindLast.OtherBehind', Walk(true, 'last n-1 p2:5 n1 n1 n-1'));
        DeleteCommittedRows();
        Observer.Expect('Still', '1H2 -1H1 0H1 1H2');
        Observer.Expect('MovedOn', '1H2 0H2 1H3 1H1');
        Observer.Expect('MovedOn.OtherInFront', '1H2 -1H4 0H4 1H2');
        Observer.Expect('OtherInFront', '1H2 1H3 -1H2 -1H1 -1H4');
        Observer.Expect('FindLast.MovedOn', '-1H4 0H4 0H4');
        Observer.Expect('FindLast.OtherBehind', '-1H4 1H5 1H2 -1H5');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndOfTheLoop_StaysTheEnd_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(1) after the loop has reached the end, when a row (H2) moves behind the last row after that; and when it moves there before.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('After', Walk(false, 'set n1 n1 n1 n1 n1 p2:5 n1 n1 n-1 n1 n1'));
        Observer.Observe('Before', Walk(false, 'set n1 n1 n1 n1 p2:5 n1 n1 n-1 n-1'));
        Observer.Observe('BackBetween', Walk(false, 'set n5 n-1 p2:5 n1 n1'));
        Observer.Observe('Backward', Walk(false, 'plus n-4 n-1 p2:70 n-1 n1 n-1 n-1'));
        DeleteCommittedRows();
        Observer.Expect('After', '1H2 1H3 1H4 1H5 0H5 0H5 0H5 -1H4 1H5 0H5');
        Observer.Expect('Before', '1H2 1H3 1H4 1H5 1H2 0H2 -1H5 -1H4');
        Observer.Expect('BackBetween', '4H5 -1H4 1H5 0H5');
        Observer.Expect('Backward', '-4H1 0H1 0H1 1H2 -1H1 0H1');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndOfTheLoop_StaysTheEnd_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(1) after the loop has reached the end, when a row (H2) moves behind the last row after that; and when it moves there before.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('After', Walk(true, 'set n1 n1 n1 n1 n1 p2:5 n1 n1 n-1 n1 n1'));
        Observer.Observe('Before', Walk(true, 'set n1 n1 n1 n1 p2:5 n1 n1 n-1 n-1'));
        Observer.Observe('BackBetween', Walk(true, 'set n5 n-1 p2:5 n1 n1'));
        DeleteCommittedRows();
        Observer.Expect('After', '1H2 1H3 1H4 1H5 0H5 0H5 0H5 -1H4 1H5 0H5');
        Observer.Expect('Before', '1H2 1H3 1H4 1H5 1H2 0H2 -1H5 -1H4');
        Observer.Expect('BackBetween', '4H5 -1H4 1H5 0H5');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndOfTheLoop_StaysTheEnd_NegatedLookup_OtherStarts()
    // CLAIM: in the order of a -lookup FlowField: Next(1) after the loop has reached the end, when a row (H2) moves behind the last row after that; and when it moves there before.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Backward', Walk(true, 'plus n-4 n-1 p2:70 n-1 n1 n-1 n-1'));
        DeleteCommittedRows();
        Observer.Expect('Backward', '-4H1 0H1 0H1 1H2 -1H1 0H1');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_MoreThanOneStep_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-2), Next(-3) and Next(2) after rows moved: the steps count the rows the loop has read.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Back', Walk(false, 'set n4 p2:5 p3:45 n-2 n-1 n3'));
        Observer.Observe('BackBeyond', Walk(false, 'set n2 p2:5 n-5 n5'));
        Observer.Observe('SkippedRows', Walk(false, 'set n3 p2:5 p3:45 n-1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('Back', '4H5 -2H3 -1H2 3H5');
        Observer.Expect('BackBeyond', '2H3 -2H1 5H2');
        Observer.Expect('SkippedRows', '3H4 -1H3 -1H2 1H3');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_MoreThanOneStep_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-2), Next(-3) and Next(2) after rows moved: the steps count the rows the loop has read.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Back', Walk(true, 'set n4 p2:5 p3:45 n-2 n-1 n3'));
        Observer.Observe('BackBeyond', Walk(true, 'set n2 p2:5 n-5 n5'));
        Observer.Observe('SkippedRows', Walk(true, 'set n3 p2:5 p3:45 n-1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('Back', '4H5 -2H3 -1H2 3H5');
        Observer.Expect('BackBeyond', '2H3 -2H1 5H2');
        Observer.Expect('SkippedRows', '3H4 -1H3 -1H2 1H3');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_NextZero_ChangesNothing_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(0) between the turns of the direction when the current row and H2 moved.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Zero', Walk(false, 'set n1 n1 p3:45 p2:5 n0 n-1 n0 n-1 n0 n1'));
        DeleteCommittedRows();
        Observer.Expect('Zero', '1H2 1H3 0H3 -1H2 0H2 -1H1 0H1 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_NextZero_ChangesNothing_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(0) between the turns of the direction when the current row and H2 moved.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Zero', Walk(true, 'set n1 n1 p3:45 p2:5 n0 n-1 n0 n-1 n0 n1'));
        DeleteCommittedRows();
        Observer.Expect('Zero', '1H2 1H3 0H3 -1H2 0H2 -1H1 0H1 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_ValueShown_Lookup()
    // CLAIM: in the order of a lookup FlowField: the value of the FlowField, of another FlowField and of a stored field in the row Next(-1) reads again: SetAutoCalcFields calculates nothing, the FlowField, another FlowField, or both; the looked up values changed after the rows were read.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('None', Walk(false, 'set n1 n1 p3:45 p2:5 n-1 v n1 v n1 v'));
        Observer.Observe('Key', Walk(false, 'autokey set n1 n1 v p3:45 p2:5 n-1 v n1 v n1 v'));
        Observer.Observe('Other', Walk(false, 'autosum set n1 n1 v p3:45 p2:5 n-1 v n1 v n1 v'));
        Observer.Observe('Both', Walk(false, 'autoboth set n1 n1 v p3:45 p2:5 n-1 v n1 v n1 v'));
        Observer.Observe('CalcFields', Walk(false, 'set n1 n1 p3:45 p2:5 n-1 v calc v n-1 v'));
        DeleteCommittedRows();
        Observer.Expect('None', '1H2 1H3 -1H2 (-40 0 2) 1H3 (-30 0 3) 1H4 (-20 0 4)');
        Observer.Expect('Key', '1H2 1H3 (-30 0 3) -1H2 (-40 0 2) 1H3 (-30 0 3) 1H4 (-20 0 4)');
        Observer.Expect('Other', '1H2 1H3 (-30 -30 3) -1H2 (-40 -40 2) 1H3 (-30 -30 3) 1H4 (-20 -20 4)');
        Observer.Expect('Both', '1H2 1H3 (-30 -30 3) -1H2 (-40 -40 2) 1H3 (-30 -30 3) 1H4 (-20 -20 4)');
        Observer.Expect('CalcFields', '1H2 1H3 -1H2 (-40 0 2) (-5 0 2) -1H1 (-50 0 1)');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_LockTable_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved and LockTable on the table runs: the first one in the transaction ends the set of rows, a later one does not; what counts as the first.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('First', Walk(false, 'commit set n1 n1 p3:45 p2:5 lockg n-1 n1'));
        Observer.Observe('FirstRecordRef', Walk(false, 'commit set n1 n1 p3:45 p2:5 lockrr n-1 n1'));
        Observer.Observe('Second', Walk(false, 'commit lockg set n1 n1 p3:45 p2:5 lockg n-1 n1'));
        Observer.Observe('SecondRecordRef', Walk(false, 'commit lockrr set n1 n1 p3:45 p2:5 lockg n-1 n1'));
        Observer.Observe('SecondAfterCommit', Walk(false, 'commit lockg set n1 n1 p3:45 p2:5 commit lockg n-1 n1'));
        Observer.Observe('AfterModify', Walk(false, 'commit modify set n1 n1 p3:45 p2:5 lockg n-1 n1'));
        Observer.Observe('AfterUpdLockRead', Walk(false, 'commit updlock set n1 n1 p3:45 p2:5 lockg n-1 n1'));
        Observer.Observe('AfterLockOfTheOtherTable', Walk(false, 'commit lockd set n1 n1 p3:45 p2:5 lockg n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('First', '1H2 1H3 -1H3 1H4');
        Observer.Expect('FirstRecordRef', '1H2 1H3 -1H3 1H4');
        Observer.Expect('Second', '1H2 1H3 -1H2 1H3');
        Observer.Expect('SecondRecordRef', '1H2 1H3 -1H2 1H3');
        Observer.Expect('SecondAfterCommit', '1H2 1H3 -1H3 1H4');
        Observer.Expect('AfterModify', '1H2 1H3 -1H3 1H4');
        Observer.Expect('AfterUpdLockRead', '1H2 1H3 -1H3 1H4');
        Observer.Expect('AfterLockOfTheOtherTable', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_LockTable_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and LockTable on the table runs: the first one in the transaction ends the set of rows, a later one does not; what counts as the first.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('First', Walk(true, 'commit set n1 n1 p3:45 p2:5 lockg n-1 n1'));
        Observer.Observe('FirstRecordRef', Walk(true, 'commit set n1 n1 p3:45 p2:5 lockrr n-1 n1'));
        Observer.Observe('Second', Walk(true, 'commit lockg set n1 n1 p3:45 p2:5 lockg n-1 n1'));
        Observer.Observe('SecondRecordRef', Walk(true, 'commit lockrr set n1 n1 p3:45 p2:5 lockg n-1 n1'));
        Observer.Observe('SecondAfterCommit', Walk(true, 'commit lockg set n1 n1 p3:45 p2:5 commit lockg n-1 n1'));
        Observer.Observe('AfterModify', Walk(true, 'commit modify set n1 n1 p3:45 p2:5 lockg n-1 n1'));
        Observer.Observe('AfterUpdLockRead', Walk(true, 'commit updlock set n1 n1 p3:45 p2:5 lockg n-1 n1'));
        Observer.Observe('AfterLockOfTheOtherTable', Walk(true, 'commit lockd set n1 n1 p3:45 p2:5 lockg n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('First', '1H2 1H3 -1H3 1H4');
        Observer.Expect('FirstRecordRef', '1H2 1H3 -1H3 1H4');
        Observer.Expect('Second', '1H2 1H3 -1H2 1H3');
        Observer.Expect('SecondRecordRef', '1H2 1H3 -1H2 1H3');
        Observer.Expect('SecondAfterCommit', '1H2 1H3 -1H3 1H4');
        Observer.Expect('AfterModify', '1H2 1H3 -1H3 1H4');
        Observer.Expect('AfterUpdLockRead', '1H2 1H3 -1H3 1H4');
        Observer.Expect('AfterLockOfTheOtherTable', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved and one of these calls ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('modify', Walk(false, 'set n1 n1 p3:45 p2:5 modify n-1 n1'));
        Observer.Observe('slv', Walk(false, 'set n1 n1 p3:45 p2:5 slv n-1 n1'));
        Observer.Observe('filter', Walk(false, 'set n1 n1 p3:45 p2:5 filter n-1 n1'));
        Observer.Observe('permfilter', Walk(false, 'set n1 n1 p3:45 p2:5 permfilter n-1 n1'));
        Observer.Observe('keyaway', Walk(false, 'set n1 n1 p3:45 p2:5 keyaway n-1 n1'));
        Observer.Observe('descback', Walk(false, 'set n1 n1 p3:45 p2:5 descback n-1 n1'));
        Observer.Observe('reset', Walk(false, 'set n1 n1 p3:45 p2:5 reset n-1 n1'));
        Observer.Observe('keyrank', Walk(false, 'set n1 n1 p3:45 p2:5 keyrank n-1 n1'));
        Observer.Observe('autosum', Walk(false, 'set n1 n1 p3:45 p2:5 autosum n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('modify', '1H2 1H3 -1H3 1H4');
        Observer.Expect('slv', '1H2 1H3 -1H3 1H4');
        Observer.Expect('filter', '1H2 1H3 -1H3 1H4');
        Observer.Expect('permfilter', '1H2 1H3 -1H3 1H4');
        Observer.Expect('keyaway', '1H2 1H3 -1H3 1H4');
        Observer.Expect('descback', '1H2 1H3 -1H3 1H4');
        Observer.Expect('reset', '1H2 1H3 -1H3 1H4');
        Observer.Expect('keyrank', '1H2 1H3 -1H3 1H4');
        Observer.Expect('autosum', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and one of these calls ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('modify', Walk(true, 'set n1 n1 p3:45 p2:5 modify n-1 n1'));
        Observer.Observe('slv', Walk(true, 'set n1 n1 p3:45 p2:5 slv n-1 n1'));
        Observer.Observe('filter', Walk(true, 'set n1 n1 p3:45 p2:5 filter n-1 n1'));
        Observer.Observe('permfilter', Walk(true, 'set n1 n1 p3:45 p2:5 permfilter n-1 n1'));
        Observer.Observe('keyaway', Walk(true, 'set n1 n1 p3:45 p2:5 keyaway n-1 n1'));
        Observer.Observe('descback', Walk(true, 'set n1 n1 p3:45 p2:5 descback n-1 n1'));
        Observer.Observe('reset', Walk(true, 'set n1 n1 p3:45 p2:5 reset n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('modify', '1H2 1H3 -1H3 1H4');
        Observer.Expect('slv', '1H2 1H3 -1H3 1H4');
        Observer.Expect('filter', '1H2 1H3 -1H3 1H4');
        Observer.Expect('permfilter', '1H2 1H3 -1H3 1H4');
        Observer.Expect('keyaway', '1H2 1H3 -1H3 1H4');
        Observer.Expect('descback', '1H2 1H3 -1H3 1H4');
        Observer.Expect('reset', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_NegatedLookup_OtherStarts()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and one of these calls ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('keyrank', Walk(true, 'set n1 n1 p3:45 p2:5 keyrank n-1 n1'));
        Observer.Observe('autosum', Walk(true, 'set n1 n1 p3:45 p2:5 autosum n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('keyrank', '1H2 1H3 -1H3 1H4');
        Observer.Expect('autosum', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_CalcFields_Lookup()
    // CLAIM: in the order of a lookup FlowField: the same calls, then CalcFields before Next(-1).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('modify', Walk(false, 'set n1 n1 p3:45 p2:5 modify calc n-1 n1'));
        Observer.Observe('slv', Walk(false, 'set n1 n1 p3:45 p2:5 slv calc n-1 n1'));
        Observer.Observe('filter', Walk(false, 'set n1 n1 p3:45 p2:5 filter calc n-1 n1'));
        Observer.Observe('permfilter', Walk(false, 'set n1 n1 p3:45 p2:5 permfilter calc n-1 n1'));
        Observer.Observe('keyaway', Walk(false, 'set n1 n1 p3:45 p2:5 keyaway calc n-1 n1'));
        Observer.Observe('descback', Walk(false, 'set n1 n1 p3:45 p2:5 descback calc n-1 n1'));
        Observer.Observe('reset', Walk(false, 'set n1 n1 p3:45 p2:5 reset calc n-1 n1'));
        Observer.Observe('keyrank', Walk(false, 'set n1 n1 p3:45 p2:5 keyrank calc n-1 n1'));
        Observer.Observe('autosum', Walk(false, 'set n1 n1 p3:45 p2:5 autosum calc n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('modify', '1H2 1H3 -1H1 1H3');
        Observer.Expect('slv', '1H2 1H3 -1H1 1H3');
        Observer.Expect('filter', '1H2 1H3 -1H1 1H3');
        Observer.Expect('permfilter', '1H2 1H3 -1H1 1H3');
        Observer.Expect('keyaway', '1H2 1H3 -1H1 1H3');
        Observer.Expect('descback', '1H2 1H3 -1H1 1H3');
        Observer.Expect('reset', '1H2 1H3 -1H1 1H3');
        Observer.Expect('keyrank', '1H2 1H3 -1H1 1H3');
        Observer.Expect('autosum', '1H2 1H3 -1H1 1H3');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_CalcFields_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: the same calls, then CalcFields before Next(-1).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('modify', Walk(true, 'set n1 n1 p3:45 p2:5 modify calc n-1 n1'));
        Observer.Observe('slv', Walk(true, 'set n1 n1 p3:45 p2:5 slv calc n-1 n1'));
        Observer.Observe('filter', Walk(true, 'set n1 n1 p3:45 p2:5 filter calc n-1 n1'));
        Observer.Observe('permfilter', Walk(true, 'set n1 n1 p3:45 p2:5 permfilter calc n-1 n1'));
        Observer.Observe('keyaway', Walk(true, 'set n1 n1 p3:45 p2:5 keyaway calc n-1 n1'));
        Observer.Observe('descback', Walk(true, 'set n1 n1 p3:45 p2:5 descback calc n-1 n1'));
        Observer.Observe('reset', Walk(true, 'set n1 n1 p3:45 p2:5 reset calc n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('modify', '1H2 1H3 -1H2 0H2');
        Observer.Expect('slv', '1H2 1H3 -1H2 0H2');
        Observer.Expect('filter', '1H2 1H3 -1H2 0H2');
        Observer.Expect('permfilter', '1H2 1H3 -1H2 0H2');
        Observer.Expect('keyaway', '1H2 1H3 -1H2 0H2');
        Observer.Expect('descback', '1H2 1H3 -1H2 0H2');
        Observer.Expect('reset', '1H2 1H3 -1H2 0H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_CalcFields_NegatedLookup_OtherStarts()
    // CLAIM: in the order of a -lookup FlowField: the same calls, then CalcFields before Next(-1).
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('keyrank', Walk(true, 'set n1 n1 p3:45 p2:5 keyrank calc n-1 n1'));
        Observer.Observe('autosum', Walk(true, 'set n1 n1 p3:45 p2:5 autosum calc n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('keyrank', '1H2 1H3 -1H2 0H2');
        Observer.Expect('autosum', '1H2 1H3 -1H2 0H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_FindFirst_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) after FindFirst when H2 moved before H1 and one of the calls ran that end a set of rows: Next reads H2.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('modify', Walk(false, 'first p2:70 modify n-1 n1'));
        Observer.Observe('slv', Walk(false, 'first p2:70 slv n-1 n1'));
        Observer.Observe('filter', Walk(false, 'first p2:70 filter n-1 n1'));
        Observer.Observe('permfilter', Walk(false, 'first p2:70 permfilter n-1 n1'));
        Observer.Observe('keyaway', Walk(false, 'first p2:70 keyaway n-1 n1'));
        Observer.Observe('descback', Walk(false, 'first p2:70 descback n-1 n1'));
        Observer.Observe('reset', Walk(false, 'first p2:70 reset n-1 n1'));
        Observer.Observe('keyrank', Walk(false, 'first p2:70 keyrank n-1 n1'));
        Observer.Observe('autosum', Walk(false, 'first p2:70 autosum n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('modify', '-1H2 1H1');
        Observer.Expect('slv', '-1H2 1H1');
        Observer.Expect('filter', '-1H2 1H1');
        Observer.Expect('permfilter', '-1H2 1H1');
        Observer.Expect('keyaway', '-1H2 1H1');
        Observer.Expect('descback', '-1H2 1H1');
        Observer.Expect('reset', '-1H2 1H1');
        Observer.Expect('keyrank', '-1H2 1H1');
        Observer.Expect('autosum', '-1H2 1H1');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_FindFirst_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) after FindFirst when H2 moved before H1 and one of the calls ran that end a set of rows: Next reads H2.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('modify', Walk(true, 'first p2:70 modify n-1 n1'));
        Observer.Observe('slv', Walk(true, 'first p2:70 slv n-1 n1'));
        Observer.Observe('filter', Walk(true, 'first p2:70 filter n-1 n1'));
        Observer.Observe('permfilter', Walk(true, 'first p2:70 permfilter n-1 n1'));
        Observer.Observe('keyaway', Walk(true, 'first p2:70 keyaway n-1 n1'));
        Observer.Observe('descback', Walk(true, 'first p2:70 descback n-1 n1'));
        Observer.Observe('reset', Walk(true, 'first p2:70 reset n-1 n1'));
        Observer.Observe('keyrank', Walk(true, 'first p2:70 keyrank n-1 n1'));
        Observer.Observe('autosum', Walk(true, 'first p2:70 autosum n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('modify', '-1H2 1H1');
        Observer.Expect('slv', '-1H2 1H1');
        Observer.Expect('filter', '-1H2 1H1');
        Observer.Expect('permfilter', '-1H2 1H1');
        Observer.Expect('keyaway', '-1H2 1H1');
        Observer.Expect('descback', '-1H2 1H1');
        Observer.Expect('reset', '-1H2 1H1');
        Observer.Expect('keyrank', '-1H2 1H1');
        Observer.Expect('autosum', '-1H2 1H1');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_KeepsTheSetOfRows_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved and one of these calls ran before: the loop reads the rows again as it read them.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('range', Walk(false, 'set n1 n1 p3:45 p2:5 range n-1 n-1 n1'));
        Observer.Observe('samekey', Walk(false, 'set n1 n1 p3:45 p2:5 samekey n-1 n-1 n1'));
        Observer.Observe('asc', Walk(false, 'set n1 n1 p3:45 p2:5 asc n-1 n-1 n1'));
        Observer.Observe('init', Walk(false, 'set n1 n1 p3:45 p2:5 init n-1 n-1 n1'));
        Observer.Observe('rank', Walk(false, 'set n1 n1 p3:45 p2:5 rank n-1 n-1 n1'));
        Observer.Observe('validate', Walk(false, 'set n1 n1 p3:45 p2:5 validate n-1 n-1 n1'));
        Observer.Observe('count', Walk(false, 'set n1 n1 p3:45 p2:5 count n-1 n-1 n1'));
        Observer.Observe('isempty', Walk(false, 'set n1 n1 p3:45 p2:5 isempty n-1 n-1 n1'));
        Observer.Observe('calcsum', Walk(false, 'set n1 n1 p3:45 p2:5 calcsum n-1 n-1 n1'));
        Observer.Observe('next0', Walk(false, 'set n1 n1 p3:45 p2:5 n0 n-1 n-1 n1'));
        Observer.Observe('commit', Walk(false, 'set n1 n1 p3:45 p2:5 commit n-1 n-1 n1'));
        Observer.Observe('rollback', Walk(false, 'set n1 n1 p3:45 p2:5 rollback n-1 n-1 n1'));
        Observer.Observe('gettable', Walk(false, 'set n1 n1 p3:45 p2:5 gettable n-1 n-1 n1'));
        Observer.Observe('lockd', Walk(false, 'set n1 n1 p3:45 p2:5 lockd n-1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('range', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('samekey', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('asc', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('init', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('rank', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('validate', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('count', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('isempty', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('calcsum', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('next0', '1H2 1H3 0H3 -1H2 -1H1 1H2');
        Observer.Expect('commit', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('rollback', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('gettable', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('lockd', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_KeepsTheSetOfRows_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and one of these calls ran before: the loop reads the rows again as it read them.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('range', Walk(true, 'set n1 n1 p3:45 p2:5 range n-1 n-1 n1'));
        Observer.Observe('samekey', Walk(true, 'set n1 n1 p3:45 p2:5 samekey n-1 n-1 n1'));
        Observer.Observe('asc', Walk(true, 'set n1 n1 p3:45 p2:5 asc n-1 n-1 n1'));
        Observer.Observe('init', Walk(true, 'set n1 n1 p3:45 p2:5 init n-1 n-1 n1'));
        Observer.Observe('rank', Walk(true, 'set n1 n1 p3:45 p2:5 rank n-1 n-1 n1'));
        Observer.Observe('validate', Walk(true, 'set n1 n1 p3:45 p2:5 validate n-1 n-1 n1'));
        Observer.Observe('count', Walk(true, 'set n1 n1 p3:45 p2:5 count n-1 n-1 n1'));
        Observer.Observe('isempty', Walk(true, 'set n1 n1 p3:45 p2:5 isempty n-1 n-1 n1'));
        Observer.Observe('calcsum', Walk(true, 'set n1 n1 p3:45 p2:5 calcsum n-1 n-1 n1'));
        Observer.Observe('next0', Walk(true, 'set n1 n1 p3:45 p2:5 n0 n-1 n-1 n1'));
        Observer.Observe('commit', Walk(true, 'set n1 n1 p3:45 p2:5 commit n-1 n-1 n1'));
        Observer.Observe('rollback', Walk(true, 'set n1 n1 p3:45 p2:5 rollback n-1 n-1 n1'));
        Observer.Observe('gettable', Walk(true, 'set n1 n1 p3:45 p2:5 gettable n-1 n-1 n1'));
        Observer.Observe('lockd', Walk(true, 'set n1 n1 p3:45 p2:5 lockd n-1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('range', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('samekey', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('asc', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('init', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('rank', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('validate', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('count', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('isempty', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('calcsum', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('next0', '1H2 1H3 0H3 -1H2 -1H1 1H2');
        Observer.Expect('commit', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('rollback', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('gettable', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('lockd', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_KeepsTheSetOfRows_FindFirst_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) after FindFirst when H2 moved before H1 and one of these calls ran: still no row.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('range', Walk(false, 'first p2:70 range n-1'));
        Observer.Observe('samekey', Walk(false, 'first p2:70 samekey n-1'));
        Observer.Observe('asc', Walk(false, 'first p2:70 asc n-1'));
        Observer.Observe('init', Walk(false, 'first p2:70 init n-1'));
        Observer.Observe('rank', Walk(false, 'first p2:70 rank n-1'));
        Observer.Observe('validate', Walk(false, 'first p2:70 validate n-1'));
        Observer.Observe('count', Walk(false, 'first p2:70 count n-1'));
        Observer.Observe('isempty', Walk(false, 'first p2:70 isempty n-1'));
        Observer.Observe('calcsum', Walk(false, 'first p2:70 calcsum n-1'));
        Observer.Observe('next0', Walk(false, 'first p2:70 n0 n-1'));
        Observer.Observe('commit', Walk(false, 'first p2:70 commit n-1'));
        Observer.Observe('rollback', Walk(false, 'first p2:70 rollback n-1'));
        Observer.Observe('gettable', Walk(false, 'first p2:70 gettable n-1'));
        Observer.Observe('lockd', Walk(false, 'first p2:70 lockd n-1'));
        DeleteCommittedRows();
        Observer.Expect('range', '0H1');
        Observer.Expect('samekey', '0H1');
        Observer.Expect('asc', '0H1');
        Observer.Expect('init', '0H1');
        Observer.Expect('rank', '0H1');
        Observer.Expect('validate', '0H1');
        Observer.Expect('count', '0H1');
        Observer.Expect('isempty', '0H1');
        Observer.Expect('calcsum', '0H1');
        Observer.Expect('next0', '0H1 0H1');
        Observer.Expect('commit', '0H1');
        Observer.Expect('rollback', '0H1');
        Observer.Expect('gettable', '0H1');
        Observer.Expect('lockd', '0H1');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_KeepsTheSetOfRows_FindFirst_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) after FindFirst when H2 moved before H1 and one of these calls ran: still no row.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('range', Walk(true, 'first p2:70 range n-1'));
        Observer.Observe('samekey', Walk(true, 'first p2:70 samekey n-1'));
        Observer.Observe('asc', Walk(true, 'first p2:70 asc n-1'));
        Observer.Observe('init', Walk(true, 'first p2:70 init n-1'));
        Observer.Observe('rank', Walk(true, 'first p2:70 rank n-1'));
        Observer.Observe('validate', Walk(true, 'first p2:70 validate n-1'));
        Observer.Observe('count', Walk(true, 'first p2:70 count n-1'));
        Observer.Observe('isempty', Walk(true, 'first p2:70 isempty n-1'));
        Observer.Observe('calcsum', Walk(true, 'first p2:70 calcsum n-1'));
        Observer.Observe('next0', Walk(true, 'first p2:70 n0 n-1'));
        Observer.Observe('commit', Walk(true, 'first p2:70 commit n-1'));
        Observer.Observe('rollback', Walk(true, 'first p2:70 rollback n-1'));
        Observer.Observe('gettable', Walk(true, 'first p2:70 gettable n-1'));
        Observer.Observe('lockd', Walk(true, 'first p2:70 lockd n-1'));
        DeleteCommittedRows();
        Observer.Expect('range', '0H1');
        Observer.Expect('samekey', '0H1');
        Observer.Expect('asc', '0H1');
        Observer.Expect('init', '0H1');
        Observer.Expect('rank', '0H1');
        Observer.Expect('validate', '0H1');
        Observer.Expect('count', '0H1');
        Observer.Expect('isempty', '0H1');
        Observer.Expect('calcsum', '0H1');
        Observer.Expect('next0', '0H1 0H1');
        Observer.Expect('commit', '0H1');
        Observer.Expect('rollback', '0H1');
        Observer.Expect('gettable', '0H1');
        Observer.Expect('lockd', '0H1');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_Lock_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved and LockTable of the same variable ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lock', Walk(false, 'set n1 n1 p3:45 p2:5 lock n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('lock', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_Lock_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and LockTable of the same variable ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lock', Walk(true, 'set n1 n1 p3:45 p2:5 lock n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('lock', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_Filtergroup_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved and a filter in another group ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('filtergroup', Walk(false, 'set n1 n1 p3:45 p2:5 filtergroup n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('filtergroup', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_Filtergroup_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and a filter in another group ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('filtergroup', Walk(true, 'set n1 n1 p3:45 p2:5 filtergroup n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('filtergroup', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_View_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved and SetView with its own view ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('view', Walk(false, 'set n1 n1 p3:45 p2:5 view n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('view', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_View_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and SetView with its own view ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('view', Walk(true, 'set n1 n1 p3:45 p2:5 view n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('view', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_Copyfilters_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved and CopyFilters from a variable without filters ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('copyfilters', Walk(false, 'set n1 n1 p3:45 p2:5 copyfilters n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('copyfilters', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_Copyfilters_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and CopyFilters from a variable without filters ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('copyfilters', Walk(true, 'set n1 n1 p3:45 p2:5 copyfilters n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('copyfilters', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_Position_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved and SetPosition with its own position ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('position', Walk(false, 'set n1 n1 p3:45 p2:5 position n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('position', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_Position_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and SetPosition with its own position ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('position', Walk(true, 'set n1 n1 p3:45 p2:5 position n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('position', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_Isolation_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved and a ReadIsolation ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('isolation', Walk(false, 'set n1 n1 p3:45 p2:5 isolation n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('isolation', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_Isolation_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and a ReadIsolation ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('isolation', Walk(true, 'set n1 n1 p3:45 p2:5 isolation n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('isolation', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_Transfer_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved and TransferFields ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('transfer', Walk(false, 'set n1 n1 p3:45 p2:5 transfer n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('transfer', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_EndsTheSetOfRows_Transfer_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and TransferFields ran before: the loop goes on from the value the variable holds.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('transfer', Walk(true, 'set n1 n1 p3:45 p2:5 transfer n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('transfer', '1H2 1H3 -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_KeepsTheSetOfRows_Loadfields_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved and SetLoadFields ran before: the loop reads the rows again as it read them.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('loadfields', Walk(false, 'set n1 n1 p3:45 p2:5 loadfields n-1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('loadfields', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_KeepsTheSetOfRows_Loadfields_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and SetLoadFields ran before: the loop reads the rows again as it read them.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('loadfields', Walk(true, 'set n1 n1 p3:45 p2:5 loadfields n-1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('loadfields', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_KeepsTheSetOfRows_Mark_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved and Mark ran before: the loop reads the rows again as it read them.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('mark', Walk(false, 'set n1 n1 p3:45 p2:5 mark n-1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('mark', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_KeepsTheSetOfRows_Mark_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and Mark ran before: the loop reads the rows again as it read them.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('mark', Walk(true, 'set n1 n1 p3:45 p2:5 mark n-1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('mark', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_KeepsTheSetOfRows_Calcsums_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved and CalcSums ran before: the loop reads the rows again as it read them.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('calcsums', Walk(false, 'set n1 n1 p3:45 p2:5 calcsums n-1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('calcsums', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_KeepsTheSetOfRows_Calcsums_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and CalcSums ran before: the loop reads the rows again as it read them.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('calcsums', Walk(true, 'set n1 n1 p3:45 p2:5 calcsums n-1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('calcsums', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_KeepsTheSetOfRows_Company_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved and ChangeCompany to the same company ran before: the loop reads the rows again as it read them.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('company', Walk(false, 'set n1 n1 p3:45 p2:5 company n-1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('company', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_KeepsTheSetOfRows_Company_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and ChangeCompany to the same company ran before: the loop reads the rows again as it read them.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('company', Walk(true, 'set n1 n1 p3:45 p2:5 company n-1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('company', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_ValueAssigned_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) after a value was assigned to the FlowField, alone, and with CalcFields after it; and after Init, which puts 0 there, alone and with LockTable after it.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Assigned', Walk(false, 'set n1 n1 p2:5 assign n-1 n1'));
        Observer.Observe('Assigned.CalcFields', Walk(false, 'set n1 n1 p3:45 p2:5 assign calc n-1 n1'));
        Observer.Observe('Init', Walk(false, 'set n1 n1 p2:5 init n-1 n-1 n1'));
        Observer.Observe('Init.LockTable', Walk(false, 'set n1 n1 p2:5 init lockg n-1 n1'));
        Observer.Observe('FindFirst.Assigned', Walk(false, 'first p2:70 assign n-1 n1'));
        Observer.Observe('FindFirst.Init', Walk(false, 'first p2:70 init n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('Assigned', '1H2 1H3 -1H3 1H4');
        Observer.Expect('Assigned.CalcFields', '1H2 1H3 -1H1 1H3');
        Observer.Expect('Init', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('Init.LockTable', '1H2 1H3 -1H2 0H2');
        Observer.Expect('FindFirst.Assigned', '-1H3 1H4');
        Observer.Expect('FindFirst.Init', '0H1 0H1');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_ValueAssigned_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) after a value was assigned to the FlowField, alone, and with CalcFields after it; and after Init, which puts 0 there, alone and with LockTable after it.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Assigned', Walk(true, 'set n1 n1 p2:5 assign n-1 n1'));
        Observer.Observe('Assigned.CalcFields', Walk(true, 'set n1 n1 p3:45 p2:5 assign calc n-1 n1'));
        Observer.Observe('Init', Walk(true, 'set n1 n1 p2:5 init n-1 n-1 n1'));
        Observer.Observe('Init.LockTable', Walk(true, 'set n1 n1 p2:5 init lockg n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('Assigned', '1H2 1H3 -1H3 1H4');
        Observer.Expect('Assigned.CalcFields', '1H2 1H3 -1H2 0H2');
        Observer.Expect('Init', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('Init.LockTable', '1H2 1H3 -1H2 0H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_ValueAssigned_NegatedLookup_OtherStarts()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) after a value was assigned to the FlowField, alone, and with CalcFields after it; and after Init, which puts 0 there, alone and with LockTable after it.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('FindFirst.Assigned', Walk(true, 'first p2:70 assign n-1 n1'));
        Observer.Observe('FindFirst.Init', Walk(true, 'first p2:70 init n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('FindFirst.Assigned', '-1H3 1H4');
        Observer.Expect('FindFirst.Init', '0H1 0H1');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_SecondVariable_TakesItsOwnSet_Lookup()
    // CLAIM: in the order of a lookup FlowField: Record.Copy, an assignment to a variable under the same key, RecordRef.GetTable and SetTable, and an assignment there and back: both variables go on alone through the rows that were read.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('copy', Walk(false, 'set n1 n1 p3:45 p2:5 copy gn-1 gn-1 n-1 gn1 n1 gn1 n1'));
        Observer.Observe('let', Walk(false, 'set n1 n1 p3:45 p2:5 let gn-1 gn-1 n-1 gn1 n1 gn1 n1'));
        Observer.Observe('settable', Walk(false, 'set n1 n1 p3:45 p2:5 settable gn-1 gn-1 n-1 gn1 n1 gn1 n1'));
        Observer.Observe('copyback', Walk(false, 'set n1 n1 p3:45 p2:5 copyback n-1 n-1 n1'));
        Observer.Observe('letback', Walk(false, 'set n1 n1 p3:45 p2:5 letback n-1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('copy', '1H2 1H3 -1H2g -1H1g -1H2 1H2g 1H3 1H3g 1H4');
        Observer.Expect('let', '1H2 1H3 -1H2g -1H1g -1H2 1H2g 1H3 1H3g 1H4');
        Observer.Expect('settable', '1H2 1H3 -1H2g -1H1g -1H2 1H2g 1H3 1H3g 1H4');
        Observer.Expect('copyback', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('letback', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_SecondVariable_TakesItsOwnSet_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Record.Copy, an assignment to a variable under the same key, RecordRef.GetTable and SetTable, and an assignment there and back: both variables go on alone through the rows that were read.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('copy', Walk(true, 'set n1 n1 p3:45 p2:5 copy gn-1 gn-1 n-1 gn1 n1 gn1 n1'));
        Observer.Observe('let', Walk(true, 'set n1 n1 p3:45 p2:5 let gn-1 gn-1 n-1 gn1 n1 gn1 n1'));
        Observer.Observe('copyback', Walk(true, 'set n1 n1 p3:45 p2:5 copyback n-1 n-1 n1'));
        Observer.Observe('letback', Walk(true, 'set n1 n1 p3:45 p2:5 letback n-1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('copy', '1H2 1H3 -1H2g -1H1g -1H2 1H2g 1H3 1H3g 1H4');
        Observer.Expect('let', '1H2 1H3 -1H2g -1H1g -1H2 1H2g 1H3 1H3g 1H4');
        Observer.Expect('copyback', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('letback', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_SecondVariable_TakesItsOwnSet_NegatedLookup_OtherStarts()
    // CLAIM: in the order of a -lookup FlowField: Record.Copy, an assignment to a variable under the same key, RecordRef.GetTable and SetTable, and an assignment there and back: both variables go on alone through the rows that were read.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('settable', Walk(true, 'set n1 n1 p3:45 p2:5 settable gn-1 gn-1 n-1 gn1 n1 gn1 n1'));
        DeleteCommittedRows();
        Observer.Expect('settable', '1H2 1H3 -1H2g -1H1g -1H2 1H2g 1H3 1H3g 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_SecondVariable_OtherFilter_Lookup()
    // CLAIM: in the order of a lookup FlowField: an assignment to a variable that has a filter of its own, and a filter set on either variable after Record.Copy.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Assigned', Walk(false, 'set n1 n1 p3:45 p2:5 letfilter gn-1 gn1 n-1 n1'));
        Observer.Observe('CopyThenFilter', Walk(false, 'set n1 n1 p3:45 p2:5 copy gfilter gn-1 gn1 n-1 n1'));
        Observer.Observe('CopyThenFilterOfTheFirst', Walk(false, 'set n1 n1 p3:45 p2:5 copy filter gn-1 gn1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('Assigned', '1H2 1H3 -1H3g 1H4g -1H2 1H3');
        Observer.Expect('CopyThenFilter', '1H2 1H3 -1H3g 1H4g -1H2 1H3');
        Observer.Expect('CopyThenFilterOfTheFirst', '1H2 1H3 -1H2g 1H3g -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_SecondVariable_OtherFilter_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: an assignment to a variable that has a filter of its own, and a filter set on either variable after Record.Copy.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('CopyThenFilter', Walk(true, 'set n1 n1 p3:45 p2:5 copy gfilter gn-1 gn1 n-1 n1'));
        Observer.Observe('CopyThenFilterOfTheFirst', Walk(true, 'set n1 n1 p3:45 p2:5 copy filter gn-1 gn1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('CopyThenFilter', '1H2 1H3 -1H3g 1H4g -1H2 1H3');
        Observer.Expect('CopyThenFilterOfTheFirst', '1H2 1H3 -1H2g 1H3g -1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_SecondVariable_OtherFilter_NegatedLookup_OtherStarts()
    // CLAIM: in the order of a -lookup FlowField: an assignment to a variable that has a filter of its own, and a filter set on either variable after Record.Copy.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Assigned', Walk(true, 'set n1 n1 p3:45 p2:5 letfilter gn-1 gn1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('Assigned', '1H2 1H3 -1H3g 1H4g -1H2 1H3');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_RolledBack_ReadsTheRowsAsRead_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) after a rollback that took back what the rows were read with: an inserted row, a stored field, a looked up value, a deleted detail row; the rows stay as they were read, also those that no longer exist.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('InsertedRow', Walk(false, 'insert set n1 n1 error n-1 n-1 n1 n1 n1 n1'));
        Observer.Observe('InsertedRow.Current', Walk(false, 'insert set n1 error n-1 n1 n1'));
        Observer.Observe('LookedUpRow', Walk(false, 'p1:25 p2:5 set n1 n1 error n-1 n-1 n1 n1 n1 n1'));
        Observer.Observe('DeletedLookedUpRow', Walk(false, 'd2 set n1 n1 error n-1 n-1 n1 n1 n1'));
        Observer.Observe('InTheLoop', Walk(false, 'set n1 n1 p3:45 p2:5 error n-1 n-1 n1 n1 n1'));
        Observer.Observe('StoredField', Walk(false, 'rank99 set n1 error n-1 v n1 v'));
        Observer.Observe('OtherFlowField', Walk(false, 'x1 autosum set n1 error n-1 v n1 v'));
        Observer.Observe('SecondVariable', Walk(false, 'insert set n1 n1 error copy gn-1 gn-1 gn1 n-1'));
        DeleteCommittedRows();
        Observer.Expect('InsertedRow', '1HM 1H2 -1HM -1H1 1HM 1H2 1H3 1H4');
        Observer.Expect('InsertedRow.Current', '1HM -1H1 1HM 1H2');
        Observer.Expect('LookedUpRow', '1H1 1H4 -1H1 -1H3 1H1 1H4 1H5 0H5');
        Observer.Expect('DeletedLookedUpRow', '1H3 1H4 -1H3 -1H1 1H3 1H4 1H5');
        Observer.Expect('InTheLoop', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4');
        Observer.Expect('StoredField', '1H2 -1H1 (-50 0 99) 1H2 (-40 0 2)');
        Observer.Expect('OtherFlowField', '1H2 -1H1 (-50 -57 1) 1H2 (-40 -40 2)');
        Observer.Expect('SecondVariable', '1HM 1H2 -1HMg -1H1g 1HMg -1HM');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_RolledBack_ReadsTheRowsAsRead_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) after a rollback that took back what the rows were read with: an inserted row, a stored field, a looked up value, a deleted detail row; the rows stay as they were read, also those that no longer exist.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('InsertedRow', Walk(true, 'insert set n1 n1 error n-1 n-1 n1 n1 n1 n1'));
        Observer.Observe('InsertedRow.Current', Walk(true, 'insert set n1 error n-1 n1 n1'));
        Observer.Observe('LookedUpRow', Walk(true, 'p1:25 p2:5 set n1 n1 error n-1 n-1 n1 n1 n1 n1'));
        Observer.Observe('DeletedLookedUpRow', Walk(true, 'd2 set n1 n1 error n-1 n-1 n1 n1 n1'));
        Observer.Observe('InTheLoop', Walk(true, 'set n1 n1 p3:45 p2:5 error n-1 n-1 n1 n1 n1'));
        Observer.Observe('SecondVariable', Walk(true, 'insert set n1 n1 error copy gn-1 gn-1 gn1 n-1'));
        DeleteCommittedRows();
        Observer.Expect('InsertedRow', '1HM 1H2 -1HM -1H1 1HM 1H2 1H3 1H4');
        Observer.Expect('InsertedRow.Current', '1HM -1H1 1HM 1H2');
        Observer.Expect('LookedUpRow', '1H1 1H4 -1H1 -1H3 1H1 1H4 1H5 0H5');
        Observer.Expect('DeletedLookedUpRow', '1H3 1H4 -1H3 -1H1 1H3 1H4 1H5');
        Observer.Expect('InTheLoop', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4');
        Observer.Expect('SecondVariable', '1HM 1H2 -1HMg -1H1g 1HMg -1HM');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_ValueShown_LookupUnchanged_Lookup()
    // CLAIM: in the order of a lookup FlowField: the value of another FlowField that SetAutoCalcFields calculates in the row Next(-1) reads again, when that value changed and the one of the key did not.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Other', Walk(false, 'autosum set n1 n1 x1 x2 x3 n-1 v n-1 v n1 v n1 v n1 v'));
        DeleteCommittedRows();
        Observer.Expect('Other', '1H2 1H3 -1H2 (-40 -40 2) -1H1 (-50 -50 1) 1H2 (-40 -40 2) 1H3 (-30 -30 3) 1H4 (-20 -20 4)');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_SecondVariable_AutoCalcFields_Assigned_Lookup()
    // CLAIM: in the order of a lookup FlowField: SetAutoCalcFields of the first variable, of the second one, of both, and of other fields in each: an assignment takes the set of rows along with the fields that the first variable calculates, whatever the second one lists.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('None', Walk(false, 'gkey set n1 n1 p3:45 p2:5 let gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        Observer.Observe('First', Walk(false, 'autosum gkey set n1 n1 p3:45 p2:5 let gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        Observer.Observe('None.Second', Walk(false, 'gkey gautosum set n1 n1 p3:45 p2:5 let gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        Observer.Observe('Both', Walk(false, 'autosum gkey gautosum set n1 n1 p3:45 p2:5 let gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        Observer.Observe('Different', Walk(false, 'autosum gkey gautokey set n1 n1 p3:45 p2:5 let gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        DeleteCommittedRows();
        Observer.Expect('None', '1H2 1H3 -1H2g (-40 0 2)g -1H1g (-50 0 1)g 1H2g (-40 0 2)g 1H3g (-30 0 3)g 1H4g (-20 0 4)g -1H2 (-40 0 2)');
        Observer.Expect('First', '1H2 1H3 -1H2g (-40 -40 2)g -1H1g (-50 -50 1)g 1H2g (-40 -40 2)g 1H3g (-30 -30 3)g 1H4g (-20 -20 4)g -1H2 (-40 -40 2)');
        Observer.Expect('None.Second', '1H2 1H3 -1H2g (-40 0 2)g -1H1g (-50 0 1)g 1H2g (-40 0 2)g 1H3g (-30 0 3)g 1H4g (-20 0 4)g -1H2 (-40 0 2)');
        Observer.Expect('Both', '1H2 1H3 -1H2g (-40 -40 2)g -1H1g (-50 -50 1)g 1H2g (-40 -40 2)g 1H3g (-30 -30 3)g 1H4g (-20 -20 4)g -1H2 (-40 -40 2)');
        Observer.Expect('Different', '1H2 1H3 -1H2g (-40 -40 2)g -1H1g (-50 -50 1)g 1H2g (-40 -40 2)g 1H3g (-30 -30 3)g 1H4g (-20 -20 4)g -1H2 (-40 -40 2)');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_SecondVariable_AutoCalcFields_Copy_Lookup()
    // CLAIM: in the order of a lookup FlowField: SetAutoCalcFields of the first variable, of the second one, of both, and of other fields in each: Record.Copy takes the set of rows along only when both variables list the same fields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('None', Walk(false, 'gkey set n1 n1 p3:45 p2:5 copy gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        Observer.Observe('First', Walk(false, 'autosum gkey set n1 n1 p3:45 p2:5 copy gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        Observer.Observe('None.Second', Walk(false, 'gkey gautosum set n1 n1 p3:45 p2:5 copy gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        Observer.Observe('Both', Walk(false, 'autosum gkey gautosum set n1 n1 p3:45 p2:5 copy gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        Observer.Observe('Different', Walk(false, 'autosum gkey gautokey set n1 n1 p3:45 p2:5 copy gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        DeleteCommittedRows();
        Observer.Expect('None', '1H2 1H3 -1H2g (-40 0 2)g -1H1g (-50 0 1)g 1H2g (-40 0 2)g 1H3g (-30 0 3)g 1H4g (-20 0 4)g -1H2 (-40 0 2)');
        Observer.Expect('First', '1H2 1H3 -1H3g (-45 -45 3)g -1H1g (-50 -50 1)g 1H3g (-45 -45 3)g 1H4g (-20 -20 4)g 1H5g (-10 -10 5)g -1H2 (-40 -40 2)');
        Observer.Expect('None.Second', '1H2 1H3 -1H3g (-45 0 3)g -1H1g (-50 0 1)g 1H3g (-45 0 3)g 1H4g (-20 0 4)g 1H5g (-10 0 5)g -1H2 (-40 0 2)');
        Observer.Expect('Both', '1H2 1H3 -1H2g (-40 -40 2)g -1H1g (-50 -50 1)g 1H2g (-40 -40 2)g 1H3g (-30 -30 3)g 1H4g (-20 -20 4)g -1H2 (-40 -40 2)');
        Observer.Expect('Different', '1H2 1H3 -1H3g (-45 -45 3)g -1H1g (-50 -50 1)g 1H3g (-45 -45 3)g 1H4g (-20 -20 4)g 1H5g (-10 -10 5)g -1H2 (-40 -40 2)');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_SecondVariable_AutoCalcFields_SetTable_Lookup()
    // CLAIM: in the order of a lookup FlowField: SetAutoCalcFields of the first variable, of the second one, of both, and of other fields in each: RecordRef.SetTable takes the set of rows along only when neither variable lists a field.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('None', Walk(false, 'gkey set n1 n1 p3:45 p2:5 settable gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        Observer.Observe('First', Walk(false, 'autosum gkey set n1 n1 p3:45 p2:5 settable gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        Observer.Observe('None.Second', Walk(false, 'gkey gautosum set n1 n1 p3:45 p2:5 settable gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        Observer.Observe('Both', Walk(false, 'autosum gkey gautosum set n1 n1 p3:45 p2:5 settable gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        Observer.Observe('Different', Walk(false, 'autosum gkey gautokey set n1 n1 p3:45 p2:5 settable gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        DeleteCommittedRows();
        Observer.Expect('None', '1H2 1H3 -1H2g (-40 0 2)g -1H1g (-50 0 1)g 1H2g (-40 0 2)g 1H3g (-30 0 3)g 1H4g (-20 0 4)g -1H2 (-40 0 2)');
        Observer.Expect('First', '1H2 1H3 -1H3g (-45 -45 3)g -1H1g (-50 -50 1)g 1H3g (-45 -45 3)g 1H4g (-20 -20 4)g 1H5g (-10 -10 5)g -1H2 (-40 -40 2)');
        Observer.Expect('None.Second', '1H2 1H3 -1H3g (-45 0 3)g -1H1g (-50 0 1)g 1H3g (-45 0 3)g 1H4g (-20 0 4)g 1H5g (-10 0 5)g -1H2 (-40 0 2)');
        Observer.Expect('Both', '1H2 1H3 -1H3g (-45 -45 3)g -1H1g (-50 -50 1)g 1H3g (-45 -45 3)g 1H4g (-20 -20 4)g 1H5g (-10 -10 5)g -1H2 (-40 -40 2)');
        Observer.Expect('Different', '1H2 1H3 -1H3g (-45 -45 3)g -1H1g (-50 -50 1)g 1H3g (-45 -45 3)g 1H4g (-20 -20 4)g 1H5g (-10 -10 5)g -1H2 (-40 -40 2)');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_SecondVariable_AutoCalcFields_Variant_Lookup()
    // CLAIM: in the order of a lookup FlowField: SetAutoCalcFields of the first variable, of the second one, of both, and of other fields in each: an assignment to a Variant and from it takes the set of rows along only when the first variable lists no field.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('None', Walk(false, 'gkey set n1 n1 p3:45 p2:5 variant gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        Observer.Observe('First', Walk(false, 'autosum gkey set n1 n1 p3:45 p2:5 variant gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        Observer.Observe('None.Second', Walk(false, 'gkey gautosum set n1 n1 p3:45 p2:5 variant gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        Observer.Observe('Both', Walk(false, 'autosum gkey gautosum set n1 n1 p3:45 p2:5 variant gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        Observer.Observe('Different', Walk(false, 'autosum gkey gautokey set n1 n1 p3:45 p2:5 variant gn-1 gv gn-1 gv gn1 gv gn1 gv gn1 gv n-1 v'));
        DeleteCommittedRows();
        Observer.Expect('None', '1H2 1H3 -1H2g (-40 0 2)g -1H1g (-50 0 1)g 1H2g (-40 0 2)g 1H3g (-30 0 3)g 1H4g (-20 0 4)g -1H2 (-40 0 2)');
        Observer.Expect('First', '1H2 1H3 -1H3g (-45 0 3)g -1H1g (-50 0 1)g 1H3g (-45 0 3)g 1H4g (-20 0 4)g 1H5g (-10 0 5)g -1H2 (-40 -40 2)');
        Observer.Expect('None.Second', '1H2 1H3 -1H2g (-40 0 2)g -1H1g (-50 0 1)g 1H2g (-40 0 2)g 1H3g (-30 0 3)g 1H4g (-20 0 4)g -1H2 (-40 0 2)');
        Observer.Expect('Both', '1H2 1H3 -1H3g (-45 -45 3)g -1H1g (-50 -50 1)g 1H3g (-45 -45 3)g 1H4g (-20 -20 4)g 1H5g (-10 -10 5)g -1H2 (-40 -40 2)');
        Observer.Expect('Different', '1H2 1H3 -1H3g (-45 0 3)g -1H1g (-50 0 1)g 1H3g (-45 0 3)g 1H4g (-20 0 4)g 1H5g (-10 0 5)g -1H2 (-40 -40 2)');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_SecondVariable_AutoCalcFields_AfterTheSet_Lookup()
    // CLAIM: in the order of a lookup FlowField: a variable that took the set of rows along with an assignment calculates its own fields again once its set has ended.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Filter', Walk(false, 'autosum gkey gautokey set n1 n1 let p3:45 p2:5 gfilter gn-1 gv gn1 gv'));
        Observer.Observe('Filter.Other', Walk(false, 'autokey gkey gautosum set n1 n1 let p3:45 p2:5 gfilter gn-1 gv gn1 gv'));
        DeleteCommittedRows();
        Observer.Expect('Filter', '1H2 1H3 -1H3g (-45 0 3)g 1H4g (-20 0 4)g');
        Observer.Expect('Filter.Other', '1H2 1H3 -1H3g (-45 -45 3)g 1H4g (-20 -20 4)g');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_ThroughAVariant_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved after the variable went through a Variant and back: the set of rows stays open only without SetAutoCalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Plain', Walk(false, 'set n1 n1 p3:45 p2:5 variantback n-1 n-1 n1'));
        Observer.Observe('AutoCalcFields', Walk(false, 'autosum set n1 n1 p3:45 p2:5 variantback n-1 v n-1 v n1 v'));
        DeleteCommittedRows();
        Observer.Expect('Plain', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('AutoCalcFields', '1H2 1H3 -1H3 (-45 -45 3) -1H1 (-50 -50 1) 1H3 (-45 -45 3)');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_ThroughAVariant_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved after the variable went through a Variant and back: the set of rows stays open only without SetAutoCalcFields.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Plain', Walk(true, 'set n1 n1 p3:45 p2:5 variantback n-1 n-1 n1'));
        DeleteCommittedRows();
        Observer.Expect('Plain', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_FilterOnTheFlowField_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) with a filter on the FlowField of the key that a row read before no longer meets.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('NoLongerInside', Walk(false, 'valfilter set n1 n1 p2:5 n-1 n-1 n1 n1 n1 n1'));
        Observer.Observe('CurrentRowToo', Walk(false, 'valfilter set n1 n1 p2:5 p3:5 n-1 n1 n1 n1'));
        DeleteCommittedRows();
        Observer.Expect('NoLongerInside', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4 0H4');
        Observer.Expect('CurrentRowToo', '1H2 1H3 -1H2 1H3 1H4 0H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_FilterOnTheFlowField_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) with a filter on the FlowField of the key that a row read before no longer meets.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('NoLongerInside', Walk(true, 'valfilter set n1 n1 p2:5 n-1 n-1 n1 n1 n1 n1'));
        Observer.Observe('CurrentRowToo', Walk(true, 'valfilter set n1 n1 p2:5 p3:5 n-1 n1 n1 n1'));
        DeleteCommittedRows();
        Observer.Expect('NoLongerInside', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4 0H4');
        Observer.Expect('CurrentRowToo', '1H2 1H3 -1H2 1H3 1H4 0H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_OtherSortOrders_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved, in descending order, with a second field in the key, and with both.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Descending', Walk(false, 'desc set n1 n1 p3:25 p4:55 n-1 n-1 n1 n1 n1'));
        Observer.Observe('SecondField', Walk(false, 'key2 set n1 n1 p3:45 p2:5 n-1 n-1 n1 n1 n1'));
        Observer.Observe('SecondField.Descending', Walk(false, 'key2 desc set n1 n1 p3:25 p4:55 n-1 n-1 n1 n1 n1'));
        DeleteCommittedRows();
        Observer.Expect('Descending', '1H4 1H3 -1H4 -1H5 1H4 1H3 1H2');
        Observer.Expect('SecondField', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4');
        Observer.Expect('SecondField.Descending', '1H4 1H3 -1H4 -1H5 1H4 1H3 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_OtherSortOrders_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved, in descending order, with a second field in the key, and with both.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Descending', Walk(true, 'desc set n1 n1 p3:25 p4:55 n-1 n-1 n1 n1 n1'));
        Observer.Observe('SecondField', Walk(true, 'key2 set n1 n1 p3:45 p2:5 n-1 n-1 n1 n1 n1'));
        Observer.Observe('SecondField.Descending', Walk(true, 'key2 desc set n1 n1 p3:25 p4:55 n-1 n-1 n1 n1 n1'));
        DeleteCommittedRows();
        Observer.Expect('Descending', '1H4 1H3 -1H4 -1H5 1H4 1H3 1H2');
        Observer.Expect('SecondField', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4');
        Observer.Expect('SecondField.Descending', '1H4 1H3 -1H4 -1H5 1H4 1H3 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_OtherReaders_Lookup()
    // CLAIM: in the order of a lookup FlowField: a RecordRef that took the record with GetTable, and a by-value parameter, after rows moved: both go through the rows that were read, also the parameter that started where the primary key has another order.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('RecordRef', Walk(false, 'set n1 n1 p3:45 p2:5 rrwalk'));
        Observer.Observe('ByValue', Walk(false, 'p3:45 set n1 n1 p3:15 byvalue'));
        DeleteCommittedRows();
        Observer.Expect('RecordRef', '1H2 1H3 -1H2 -1H1 1H2 1H3');
        Observer.Expect('ByValue', '1H3 1H2 -1H3 -1H1 1H3 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_OtherReaders_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: a RecordRef that took the record with GetTable, and a by-value parameter, after rows moved: both go through the rows that were read, also the parameter that started where the primary key has another order.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('RecordRef', Walk(true, 'set n1 n1 p3:45 p2:5 rrwalk'));
        Observer.Observe('ByValue', Walk(true, 'p3:45 set n1 n1 p3:15 byvalue'));
        DeleteCommittedRows();
        Observer.Expect('RecordRef', '1H2 1H3 -1H2 -1H1 1H2 1H3');
        Observer.Expect('ByValue', '1H3 1H2 -1H3 -1H1 1H3 1H2');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_SecondVariable_RowReadByARecordRef_Lookup()
    // CLAIM: in the order of a lookup FlowField: a RecordRef reads on with Next, and RecordRef.SetTable hands the row to a variable under the same key: the variable goes on through the rows the RecordRef has read.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('SetTable', Walk(false, 'gkey set n1 rrnext p3:45 p2:5 gn-1 gn-1 gn1 gn1 gn1'));
        Observer.Observe('SetTable.FirstVariable', Walk(false, 'set n1 rrnextback p3:45 p2:5 n-1 n-1 n1 n1 n1'));
        DeleteCommittedRows();
        Observer.Expect('SetTable', '1H2 -1H2g -1H1g 1H2g 1H3g 1H4g');
        Observer.Expect('SetTable.FirstVariable', '1H2 -1H2 -1H1 1H2 1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_SecondVariable_RowReadByARecordRef_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: a RecordRef reads on with Next, and RecordRef.SetTable hands the row to a variable under the same key: the variable goes on through the rows the RecordRef has read.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('SetTable', Walk(true, 'gkey set n1 rrnext p3:45 p2:5 gn-1 gn-1 gn1 gn1 gn1'));
        Observer.Observe('SetTable.FirstVariable', Walk(true, 'set n1 rrnextback p3:45 p2:5 n-1 n-1 n1 n1 n1'));
        DeleteCommittedRows();
        Observer.Expect('SetTable', '1H2 -1H2g -1H1g 1H2g 1H3g 1H4g');
        Observer.Expect('SetTable.FirstVariable', '1H2 -1H2 -1H1 1H2 1H3 1H4');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_ArrayElementByValue_Lookup()
    // CLAIM: in the order of a lookup FlowField: an array of records is passed by value and the called procedure goes on with an element, after the current row and H2 moved: it goes through the rows that were read.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Element', Walk(false, 'set n1 n1 p3:45 p2:5 arraybyvalue'));
        DeleteCommittedRows();
        Observer.Expect('Element', '1H2 1H3 -1H2 -1H1 1H2 1H3');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_ArrayElementByValue_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: an array of records is passed by value and the called procedure goes on with an element, after the current row and H2 moved: it goes through the rows that were read.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Element', Walk(true, 'set n1 n1 p3:45 p2:5 arraybyvalue'));
        DeleteCommittedRows();
        Observer.Expect('Element', '1H2 1H3 -1H2 -1H1 1H2 1H3');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_MarkedOnly_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved and MarkedOnly is set: on the variable of the loop, on the first variable, or on the second one, where the row goes over with an assignment, Copy or RecordRef.SetTable.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Own', Walk(false, 'marked set n1 p3:45 p2:5 n-1 n-1 n1 n1 n1'));
        Observer.Observe('First.Assigned', Walk(false, 'marked gkey set n1 let p3:45 p2:5 gn-1 gn-1 gn1 gn1 gn1'));
        Observer.Observe('First.Copy', Walk(false, 'marked gkey set n1 copy p3:45 p2:5 gn-1 gn-1 gn1 gn1 gn1'));
        Observer.Observe('First.SetTable', Walk(false, 'marked gkey set n1 settable p3:45 p2:5 gn-1 gn-1 gn1 gn1 gn1'));
        Observer.Observe('Second.Assigned', Walk(false, 'gmarked gkey set n1 n1 let p3:45 p2:5 gn-1 gn-1 gn1 gn1 gn1'));
        Observer.Observe('Second.Copy', Walk(false, 'gmarked gkey set n1 n1 copy p3:45 p2:5 gn-1 gn-1 gn1 gn1 gn1'));
        Observer.Observe('Second.SetTable', Walk(false, 'gmarked gkey set n1 n1 settable p3:45 p2:5 gn-1 gn-1 gn1 gn1 gn1'));
        DeleteCommittedRows();
        Observer.Expect('Own', '1H2 -1H1 0H1 1H2 1H2 0H2');
        Observer.Expect('First.Assigned', '1H2 -1H1g 0H1g 1H2g 1H2g 0H2g');
        Observer.Expect('First.Copy', '1H2 -1H1g 0H1g 1H2g 1H2g 0H2g');
        Observer.Expect('First.SetTable', '1H2 -1H1g 0H1g 1H2g 1H2g 0H2g');
        Observer.Expect('Second.Assigned', '1H2 1H3 -1H2g -1H1g 1H2g 1H3g 1H4g');
        Observer.Expect('Second.Copy', '1H2 1H3 -1H2g -1H1g 1H2g 1H3g 1H4g');
        Observer.Expect('Second.SetTable', '1H2 1H3 -1H2g -1H1g 1H2g 1H3g 1H4g');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_MarkedOnly_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and MarkedOnly is set: on the variable of the loop, on the first variable, or on the second one, where the row goes over with an assignment, Copy or RecordRef.SetTable.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Own', Walk(true, 'marked set n1 p3:45 p2:5 n-1 n-1 n1 n1 n1'));
        Observer.Observe('First.Assigned', Walk(true, 'marked gkey set n1 let p3:45 p2:5 gn-1 gn-1 gn1 gn1 gn1'));
        Observer.Observe('First.Copy', Walk(true, 'marked gkey set n1 copy p3:45 p2:5 gn-1 gn-1 gn1 gn1 gn1'));
        Observer.Observe('Second.Assigned', Walk(true, 'gmarked gkey set n1 n1 let p3:45 p2:5 gn-1 gn-1 gn1 gn1 gn1'));
        Observer.Observe('Second.Copy', Walk(true, 'gmarked gkey set n1 n1 copy p3:45 p2:5 gn-1 gn-1 gn1 gn1 gn1'));
        DeleteCommittedRows();
        Observer.Expect('Own', '1H2 -1H1 0H1 1H2 1H2 0H2');
        Observer.Expect('First.Assigned', '1H2 -1H1g 0H1g 1H2g 1H2g 0H2g');
        Observer.Expect('First.Copy', '1H2 -1H1g 0H1g 1H2g 1H2g 0H2g');
        Observer.Expect('Second.Assigned', '1H2 1H3 -1H2g -1H1g 1H2g 1H3g 1H4g');
        Observer.Expect('Second.Copy', '1H2 1H3 -1H2g -1H1g 1H2g 1H3g 1H4g');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_MarkedOnly_NegatedLookup_OtherStarts()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and MarkedOnly is set: on the variable of the loop, on the first variable, or on the second one, where the row goes over with an assignment, Copy or RecordRef.SetTable.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('First.SetTable', Walk(true, 'marked gkey set n1 settable p3:45 p2:5 gn-1 gn-1 gn1 gn1 gn1'));
        Observer.Observe('Second.SetTable', Walk(true, 'gmarked gkey set n1 n1 settable p3:45 p2:5 gn-1 gn-1 gn1 gn1 gn1'));
        DeleteCommittedRows();
        Observer.Expect('First.SetTable', '1H2 -1H1g 0H1g 1H2g 1H2g 0H2g');
        Observer.Expect('Second.SetTable', '1H2 1H3 -1H2g -1H1g 1H2g 1H3g 1H4g');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_OwnCompanyByName_Lookup()
    // CLAIM: in the order of a lookup FlowField: Next(-1) when the current row and H2 moved and ChangeCompany named the own company before the key was set: in the variable itself and in a by-value parameter.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Variable', Walk(false, 'companykey set n1 n1 p3:45 p2:5 n-1 n-1 n1'));
        Observer.Observe('ByValue', Walk(false, 'companykey set n1 n1 p3:45 p2:5 byvalue'));
        DeleteCommittedRows();
        Observer.Expect('Variable', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('ByValue', '1H2 1H3 -1H2 -1H1 1H2 1H3');
        Observer.Verify();
    end;

    [Test]
    procedure NextBackInLookupKey_OwnCompanyByName_NegatedLookup()
    // CLAIM: in the order of a -lookup FlowField: Next(-1) when the current row and H2 moved and ChangeCompany named the own company before the key was set: in the variable itself and in a by-value parameter.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('Variable', Walk(true, 'companykey set n1 n1 p3:45 p2:5 n-1 n-1 n1'));
        Observer.Observe('ByValue', Walk(true, 'companykey set n1 n1 p3:45 p2:5 byvalue'));
        DeleteCommittedRows();
        Observer.Expect('Variable', '1H2 1H3 -1H2 -1H1 1H2');
        Observer.Expect('ByValue', '1H2 1H3 -1H2 -1H1 1H2 1H3');
        Observer.Verify();
    end;

    local procedure Walk(Negated: Boolean; Program: Text): Text
    // Runs the words of Program on a fresh set of five rows and lists what every Next answered, with the row after it.
    var
        H: Record "FFM Ops Header";
        G: Record "FFM Ops Header";
        Word: Text;
        Result: Text;
    begin
        InsertRows(Negated);
        SetKey(H, Negated);
        foreach Word in Program.Split(' ') do
            Step(H, G, Negated, Word, Result);
        exit(Result.TrimEnd());
    end;

    local procedure Step(var H: Record "FFM Ops Header"; var G: Record "FFM Ops Header"; Negated: Boolean; Word: Text; var Result: Text)
    begin
        case true of
            Word.StartsWith('n') and (Word <> 'none'):
                Move(H, Word.Substring(2), '', Result);
            Word = 'gv':
                Result += StrSubstNo('(%1 %2 %3)g ', G.LkDecF, G.SumF, G.Rank);
            Word.StartsWith('gn'):
                Move(G, Word.Substring(3), 'g', Result);
            Word.StartsWith('p') and Word.Contains(':'):
                MoveRow(Negated, Word);
            Word.StartsWith('d') and (StrLen(Word) = 2):
                DeleteLookedUpRow(Word);
            Word.StartsWith('x') and (StrLen(Word) = 2):
                AddLookedUpRow(Negated, Word);
            not (Start(H, Word) or ReadOnlyCall(H, G, Negated, Word) or OrderOrFilter(H, G, Negated, Word)
              or Transaction(H, G, Word) or SecondVariable(H, G, Negated, Word)):
                Other(H, Negated, Word, Result);
        end;
    end;

    local procedure Move(var H: Record "FFM Ops Header"; Steps: Text; Tag: Text; var Result: Text)
    var
        N: Integer;
    begin
        Evaluate(N, Steps);
        N := H.Next(N);
        Result += Format(N) + H.Code + Tag + ' ';
    end;

    local procedure MoveRow(Negated: Boolean; Word: Text)
    // p3:45 gives H3 the value that belongs where 45 is: -45 for the lookup, 45 for the -lookup, so both read the rows in the same order.
    var
        D: Record "FFM Ops Detail";
        Amount: Decimal;
        EntryNo: Integer;
    begin
        Evaluate(EntryNo, Word.Substring(2, 1));
        Evaluate(Amount, Word.Substring(4));
        D.Get(EntryNo);
        D.Amt := Signed(Negated, Amount);
        D.Modify();
    end;

    local procedure DeleteLookedUpRow(Word: Text)
    var
        D: Record "FFM Ops Detail";
        EntryNo: Integer;
    begin
        Evaluate(EntryNo, Word.Substring(2));
        D.Get(EntryNo);
        D.Delete();
    end;

    local procedure AddLookedUpRow(Negated: Boolean; Word: Text)
    // x2 gives H2 a second row behind its first one: the sum changes, the lookup does not.
    var
        D: Record "FFM Ops Detail";
        OwnerNo: Integer;
    begin
        Evaluate(OwnerNo, Word.Substring(2));
        D.Init();
        D."Entry No." := 20 + OwnerNo;
        D.Owner := 'H' + Format(OwnerNo);
        D.Amt := Signed(Negated, 7);
        D.Insert();
    end;

    local procedure InsertRowBetween(Negated: Boolean)
    // HM belongs between H1 and H2.
    var
        D: Record "FFM Ops Detail";
        H: Record "FFM Ops Header";
    begin
        H.Init();
        H.Code := 'HM';
        H.Rank := 50;
        H.Insert();
        D.Init();
        D."Entry No." := 11;
        D.Owner := H.Code;
        D.Amt := Signed(Negated, 45);
        D.Insert();
    end;

    local procedure Start(var H: Record "FFM Ops Header"; Word: Text): Boolean
    begin
        case Word of
            'set':
                H.FindSet();
            'minus':
                H.Find('-');
            'plus':
                H.Find('+');
            'first':
                H.FindFirst();
            'last':
                H.FindLast();
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure ReadOnlyCall(var H: Record "FFM Ops Header"; var G: Record "FFM Ops Header"; Negated: Boolean; Word: Text): Boolean
    var
        RecRef: RecordRef;
        Number: Integer;
    begin
        case Word of
            'calc':
                if Negated then
                    H.CalcFields(NLkDecF)
                else
                    H.CalcFields(LkDecF);
            'calcsum':
                H.CalcFields(SumF);
            'calcsums':
                H.CalcSums(Rank);
            'count':
                Number := H.Count();
            'isempty':
                if H.IsEmpty() then
                    Number := 0;
            'mark':
                H.Mark(true);
            'gettable':
                RecRef.GetTable(H);
            'init':
                H.Init();
            'rank':
                H.Rank := 7;
            'validate':
                H.Validate(Rank, 7);
            'company':
                H.ChangeCompany(CompanyName());
            'assign':
                if Negated then
                    H.NLkDecF := -25
                else
                    H.LkDecF := -25;
            'position':
                H.SetPosition(H.GetPosition());
            'transfer':
                begin
                    G := H;
                    H.TransferFields(G);
                end;
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure OrderOrFilter(var H: Record "FFM Ops Header"; var G: Record "FFM Ops Header"; Negated: Boolean; Word: Text): Boolean
    begin
        case Word of
            'samekey':
                SetKey(H, Negated);
            'keyaway':
                begin
                    H.SetCurrentKey(Rank);
                    SetKey(H, Negated);
                end;
            'key2', 'keyrank':
                if Negated then
                    H.SetCurrentKey(NLkDecF, Rank)
                else
                    H.SetCurrentKey(LkDecF, Rank);
            'asc':
                H.Ascending(true);
            'desc':
                H.Ascending(false);
            'descback':
                begin
                    H.Ascending(false);
                    H.Ascending(true);
                end;
            'reset':
                begin
                    H.Reset();
                    SetKey(H, Negated);
                end;
            'companykey':
                begin
                    H.Reset();
                    H.ChangeCompany(CompanyName());
                    SetKey(H, Negated);
                end;
            'marked':
                begin
                    MarkRows(H, 'H1,H2,H3');
                    SetKey(H, Negated);
                end;
            'gmarked':
                MarkRows(G, 'H1');
            'range':
                H.SetRange(Rank);
            'filter':
                H.SetFilter(Rank, '<>77');
            'filtergroup':
                begin
                    H.FilterGroup(2);
                    H.SetFilter(Rank, '<>77');
                    H.FilterGroup(0);
                end;
            'permfilter':
                H.SetPermissionFilter();
            'view':
                H.SetView(H.GetView());
            'copyfilters':
                H.CopyFilters(G);
            'valfilter':
                if Negated then
                    H.SetFilter(NLkDecF, '<=-20')
                else
                    H.SetFilter(LkDecF, '<=-20');
            'autokey':
                H.SetAutoCalcFields(LkDecF);
            'autosum':
                H.SetAutoCalcFields(SumF);
            'autoboth':
                H.SetAutoCalcFields(SumF, LkDecF);
            'loadfields':
                H.SetLoadFields(Rank);
            'isolation':
                H.ReadIsolation := IsolationLevel::ReadCommitted;
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure Transaction(var H: Record "FFM Ops Header"; var G: Record "FFM Ops Header"; Word: Text): Boolean
    var
        D: Record "FFM Ops Detail";
        Other: Record "FFM Ops Header";
        RecRef: RecordRef;
    begin
        case Word of
            'lock':
                H.LockTable();
            'lockg':
                G.LockTable();
            'lockd':
                D.LockTable();
            'lockrr':
                begin
                    RecRef.Open(Database::"FFM Ops Header");
                    RecRef.LockTable();
                end;
            'updlock':
                begin
                    Other.ReadIsolation := IsolationLevel::UpdLock;
                    Other.Get('H5');
                end;
            'modify':
                begin
                    Other.Get('H5');
                    Other.Rank := 3;
                    Other.Modify();
                end;
            'rank99':
                begin
                    Other.Get('H1');
                    Other.Rank := 99;
                    Other.Modify();
                end;
            'error':
                asserterror Error('rolled back');
            'slv':
                SelectLatestVersion();
            'commit':
                Commit();
            'rollback':
                begin
                    Commit();
                    asserterror Error('rolled back');
                end;
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure SecondVariable(var H: Record "FFM Ops Header"; var G: Record "FFM Ops Header"; Negated: Boolean; Word: Text): Boolean
    var
        RecRef: RecordRef;
        Boxed: Variant;
    begin
        case Word of
            'copy':
                G.Copy(H);
            'let':
                begin
                    SetKey(G, Negated);
                    G := H;
                end;
            'settable':
                begin
                    RecRef.GetTable(H);
                    RecRef.SetTable(G);
                end;
            'copyback':
                begin
                    G.Copy(H);
                    H.Copy(G);
                end;
            'letback':
                begin
                    G := H;
                    H := G;
                end;
            'letfilter':
                begin
                    SetKey(G, Negated);
                    G.SetFilter(Rank, '<>77');
                    G := H;
                end;
            'variant':
                begin
                    Boxed := H;
                    G := Boxed;
                end;
            'rrnext':
                begin
                    RecRef.GetTable(H);
                    RecRef.Next();
                    RecRef.SetTable(G);
                end;
            'rrnextback':
                begin
                    RecRef.GetTable(H);
                    RecRef.Next();
                    RecRef.SetTable(H);
                end;
            'variantback':
                begin
                    Boxed := H;
                    H := Boxed;
                end;
            'gkey':
                SetKey(G, Negated);
            'gautokey':
                G.SetAutoCalcFields(LkDecF);
            'gautosum':
                G.SetAutoCalcFields(SumF);
            'gfilter':
                G.SetFilter(Rank, '<>77');
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure Other(var H: Record "FFM Ops Header"; Negated: Boolean; Word: Text; var Result: Text)
    var
        Rows: array[2] of Record "FFM Ops Header";
    begin
        case Word of
            'v':
                Result += StrSubstNo('(%1 %2 %3) ', H.LkDecF, H.SumF, H.Rank);
            'insert':
                InsertRowBetween(Negated);
            'rrwalk':
                Result += WalkRecordRef(H);
            'byvalue':
                Result += WalkByValue(H, Negated);
            'arraybyvalue':
                begin
                    SetKey(Rows[1], Negated);
                    Rows[1] := H;
                    Result += WalkArrayByValue(Rows, Negated);
                end;
            '':
                ;
            else
                Error('The program holds the unknown word %1.', Word);
        end;
    end;

    local procedure WalkRecordRef(var H: Record "FFM Ops Header") Result: Text
    var
        G: Record "FFM Ops Header";
        RecRef: RecordRef;
        Answer: Integer;
        N: Integer;
    begin
        RecRef.GetTable(H);
        for N := 1 to 4 do begin
            if N <= 2 then
                Answer := RecRef.Next(-1)
            else
                Answer := RecRef.Next();
            RecRef.SetTable(G);
            Result += Format(Answer) + G.Code + ' ';
        end;
    end;

    local procedure WalkByValue(H: Record "FFM Ops Header"; Negated: Boolean) Result: Text
    var
        G: Record "FFM Ops Header";
    begin
        Step(H, G, Negated, 'n-1', Result);
        Step(H, G, Negated, 'n-1', Result);
        Step(H, G, Negated, 'n1', Result);
        Step(H, G, Negated, 'n1', Result);
    end;

    local procedure WalkArrayByValue(Rows: array[2] of Record "FFM Ops Header"; Negated: Boolean) Result: Text
    var
        G: Record "FFM Ops Header";
    begin
        Step(Rows[1], G, Negated, 'n-1', Result);
        Step(Rows[1], G, Negated, 'n-1', Result);
        Step(Rows[1], G, Negated, 'n1', Result);
        Step(Rows[1], G, Negated, 'n1', Result);
    end;

    local procedure MarkRows(var H: Record "FFM Ops Header"; Codes: Text)
    var
        OneCode: Text;
    begin
        H.Reset();
        foreach OneCode in Codes.Split(',') do begin
            H.Get(OneCode);
            H.Mark(true);
        end;
        H.MarkedOnly(true);
    end;

    local procedure SetKey(var H: Record "FFM Ops Header"; Negated: Boolean)
    begin
        if Negated then
            H.SetCurrentKey(NLkDecF)
        else
            H.SetCurrentKey(LkDecF);
    end;

    local procedure Signed(Negated: Boolean; Amount: Decimal): Decimal
    begin
        if Negated then
            exit(Amount);
        exit(-Amount);
    end;

    local procedure InsertRows(Negated: Boolean)
    // The rows H1 to H5. The order of the FlowField is the order of the codes: the lookup gives -50 to -10, the -lookup the same from 50 to 10.
    var
        D: Record "FFM Ops Detail";
        H: Record "FFM Ops Header";
        I: Integer;
    begin
        DeleteCommittedRows();
        for I := 1 to 5 do begin
            H.Init();
            H.Code := 'H' + Format(I);
            H.Rank := I;
            H.Insert();
            D.Init();
            D."Entry No." := I;
            D.Owner := H.Code;
            D.Amt := Signed(Negated, 60 - 10 * I);
            D.Insert();
        end;
        Commit();
    end;

    local procedure Initialize()
    begin
        DeleteCommittedRows();
    end;

    local procedure DeleteCommittedRows()
    var
        D: Record "FFM Ops Detail";
        H: Record "FFM Ops Header";
    begin
        D.DeleteAll();
        H.DeleteAll();
        Commit();
    end;
}
