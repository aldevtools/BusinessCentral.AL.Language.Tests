namespace ALLanguage.IsolationProbe;

// Probe P-RC, filter and RecordRef cells RC21 to RC31 (AL Runner issue 9473, follows RcFixture.al cells RC1 to RC20): which call on the
// number-sequence table counts as "reaching a table". RC4 and RC15 of RcFixture.al use SetFilter plus FindFirst on a row that exists
// (Help.ReadRows), RC5 uses RecordRef Open, FindFirst, Close. These cells take that shape apart, one call at a time. Cell codeunits
// Rc21 to Rc31 (79431 to 79441), the reader "LT RC Reader2" (79442, RcReader2.Codeunit.al), helpers "LT RC Help2" (79430, this file) and
// "LT RC Help"/"LT RC Row"/"LT RC Log" of RcFixture.al. Same test shape as RcFixture.al: A (sequence Insert, then the call under test; passes,
// no Commit()), B (a row insert, or the call under test, then Error), C (reads state | rows | next | after in the same codeunit).
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: NumberSequence.Insert, Record.SetFilter / FindFirst, RecordRef.Open / FindFirst / Close, the rollback of a failed test.
// Fixtures used: this file, RcFixture.al.
// Probe: measured on BC 27.5, 28.5 and 29.0 (the same readings on all three), runner 130450 (Test Runner - Isol. Codeunit) through BcContainerHelper's route (page 130455), in both modes
// (with -extensionId, and range only as the nightly does); the readings are the same in both modes. Like RcFixture.al this app runs only in the
// Windows nightly; the B tests fail on purpose.
// What BC does (A: Insert, then the call; B fails; C reads in the same codeunit; "kept" = the sequence exists with cur=1 and the INIT row, B's row gone;
// "gone" = the sequence is missing, INIT row kept):
// - After the Insert, a SetFilter with no read (RC21): gone, a filter alone does not reach the table.
// - After the Insert, SetFilter and FindFirst that finds no row (RC22): kept. FindFirst with no filter (RC23): kept. SetFilter and two FindFirst
//   (RC24): kept. A read that finds nothing reaches the table like one that finds a row (RC4).
// - B after an Insert that reached no table: SetFilter and FindFirst with no row found (RC25): gone. FindFirst with no filter (RC27): gone.
//   SetFilter only (RC26): kept, like B that reaches no table (RC14).
// - RecordRef after the Insert: Open and Close with no read (RC28): gone. Open and FindFirst with no Close (RC29): kept.
// - RecordRef in B after an Insert that reached no table: Open, FindFirst, Close (RC30): gone. Open and Close only (RC31): kept.
// - A later test codeunit finds no sequence and no row of any cell (Reader2, RC21 to RC31).
// Control: as in RcFixture.al, each cell counts its Initialize calls in "LT RC Log" and C fails unless the count is 1; each Reader2 test first
// fails with "RCn did not run" when the cell did not remember its sequence name. "next" and "after" are a control of the same reading.
// Not measured: SetRange (only SetFilter), FindLast, FindSet, Get, Count, IsEmpty; a FieldRef filter on a RecordRef (RecordRef.SetFilter is not
// used); a temporary RecordRef; Page, Query and Report access; runners 61301 and 61300; a hub route. The B cells with a read use the
// same sequence-then-no-table A as RC15, nothing else.

// Helpers of the cells RC21 to RC31 (Rc21 to Rc31.Codeunit.al, 79431 to 79441) and the reader "LT RC Reader2" (79442, RcReader2.Codeunit.al). Same shape as RcFixture.al.
codeunit 79430 "LT RC Help2"
{
    // A filter on the cell's rows, no read.
    procedure SetFilterOnly(Cell: Text)
    var
        Row: Record "LT RC Row";
    begin
        Row.SetFilter("Key", Cell + ':*');
    end;

    // A filter that no row matches, then FindFirst (finds nothing).
    procedure FindNoMatch(Cell: Text)
    var
        Row: Record "LT RC Row";
    begin
        Row.SetFilter("Key", Cell + ':NOSUCHROW');
        if Row.FindFirst() then;
    end;

    // FindFirst without a filter (finds the INIT row of some cell or none).
    procedure FindNoFilter()
    var
        Row: Record "LT RC Row";
    begin
        if Row.FindFirst() then;
    end;

    procedure FindTwice(Cell: Text)
    var
        Row: Record "LT RC Row";
    begin
        Row.SetFilter("Key", Cell + ':*');
        if Row.FindFirst() then;
        if Row.FindFirst() then;
    end;

    // RecordRef Open and Close, no read.
    procedure RefOpenClose()
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(Database::"LT RC Row");
        RecRef.Close();
    end;

    // RecordRef Open and FindFirst, never closed (the variable goes out of scope).
    procedure RefFindNoClose()
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(Database::"LT RC Row");
        if RecRef.FindFirst() then;
    end;
}
