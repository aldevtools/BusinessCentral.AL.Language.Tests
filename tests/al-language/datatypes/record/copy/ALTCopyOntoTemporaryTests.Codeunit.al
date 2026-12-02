// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-copy-method
// Scope: in-scope (Cloud-compatible) -- every member is driven from a [Test] with no client
// Fixtures used: ALT Page Find Record Row (60671); shared Assert (60021)
// BC versions: 27.0+
//
/// <summary>
/// CLAIM: Copy(FromRecord) onto a TEMPORARY record variable copies the source's filters,
/// current key and sort direction, and leaves the temporary table's own rows in place. The
/// temporary variable stays temporary.
///
/// This is the half of Copy nobody writes down, and a page that serves its rows from a
/// temporary buffer depends on all of it: "TempBuf.Copy(Rec)" inside OnFindRecord is what makes
/// a user's filter and the page's sort apply to a rowset the page produced itself. If Copy
/// replaced the buffer's contents with the source table's, the pattern would return table rows;
/// if it dropped the filters, a filtered page would show every row; if it dropped the
/// direction, a descending page would walk upward.
///
/// WHAT IS PINNED HERE, and what each assertion would catch if it broke:
///
///   1. IsTemporary STAYS TRUE. Copy from a non-temporary source does not turn the variable
///      into a view over the real table.
///   2. THE BUFFER KEEPS ITS OWN ROWS, NARROWED BY THE COPIED FILTERS. Four rows are inserted
///      into the buffer and the source carries two filters; Count answers 3 -- the buffer's own
///      rows minus the one the copied filter excludes. Not 4 (filters dropped) and not the
///      table's count (rows replaced).
///   3. THE FILTERS COME ACROSS, per field, so a wrong one is named rather than hidden in a
///      composite string.
///   4. THE CURRENT KEY COMES ACROSS.
///   5. THE SORT DIRECTION COMES ACROSS. Find('-') answers the buffer's DESCENDING first row.
///      The filter excludes 'L0001', so ascending would answer 'L0003' and descending 'L0007':
///      the two directions are distinguishable, which is what makes this assertion worth
///      making.
/// </summary>
codeunit 60680 "ALT Copy Onto Temporary Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Observer: Codeunit "Probe Observer";

    local procedure SeedTableAndBuffer(var TempBuf: Record "ALT Page Find Record Row" temporary)
    var
        Row: Record "ALT Page Find Record Row";
        I: Integer;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to 8 do begin
            Row.Init();
            Row."No." := 'L' + PadStr('', 4 - StrLen(Format(I)), '0') + Format(I);
            if I mod 2 = 1 then
                Row.Description := 'Included'
            else
                Row.Description := 'Excluded';
            Row.Insert();
        end;

        TempBuf.Reset();
        TempBuf.DeleteAll();
        Row.Reset();
        Row.SetRange(Description, 'Included');
        if Row.FindSet() then
            repeat
                TempBuf := Row;
                TempBuf.Insert();
            until Row.Next() = 0;
    end;

    [Test]
    procedure CopyOntoTemporary_CarriesFiltersKeyAndDirection_AndKeepsItsOwnRows()
    var
        Src: Record "ALT Page Find Record Row";
        TempBuf: Record "ALT Page Find Record Row" temporary;
    begin
        // [SCENARIO] A buffer holding four rows of its own is copied over from a filtered,
        // descending source. Every property the temporary-buffer page pattern relies on is
        // asserted on the result.
        SeedTableAndBuffer(TempBuf);

        Src.Reset();
        Src.SetCurrentKey("No.");
        Src.Ascending(false);
        Src.SetRange(Description, 'Included');
        Src.SetFilter("No.", '<>%1', 'L0001');

        TempBuf.Copy(Src);

        Assert.IsTrue(TempBuf.IsTemporary, 'the variable is still temporary after Copy');
        Assert.AreEqual(3, TempBuf.Count, 'the buffer''s own four rows, narrowed by the copied filters');
        Assert.AreEqual('<>L0001', TempBuf.GetFilter("No."), 'the "No." filter Copy carried');
        Assert.AreEqual('Included', TempBuf.GetFilter(Description), 'the Description filter Copy carried');
        Assert.AreEqual('No.', TempBuf.CurrentKey, 'the current key Copy carried');

        Assert.IsTrue(TempBuf.Find('-'), 'Find(''-'') over the copied-onto buffer');
        Assert.AreEqual('L0007', TempBuf."No.",
          'the buffer''s DESCENDING first row -- ascending would answer L0003');
    end;

    [Test]
    procedure CopyOntoTemporary_WithoutTheCopy_TheBufferIsUnfilteredAndAscending()
    var
        TempBuf: Record "ALT Page Find Record Row" temporary;
    begin
        // [SCENARIO] The control arm. The same buffer, never copied over, answers all four of
        // its rows in ascending order -- so every assertion in the test above is a statement
        // about what Copy did, not about how the buffer was filled.
        SeedTableAndBuffer(TempBuf);

        Assert.AreEqual(4, TempBuf.Count, 'the buffer''s own rows, unfiltered');
        Assert.AreEqual('', TempBuf.GetFilter("No."), 'no "No." filter before a Copy');
        Assert.IsTrue(TempBuf.Find('-'), 'Find(''-'') over the untouched buffer');
        Assert.AreEqual('L0001', TempBuf."No.", 'the buffer''s ascending first row');
    end;


    // Corpus issue 668 item 19 (writer BQ): Record.Copy between a temporary and a non-temporary record inside a running FindSet loop of the
    // target (docs: Record.Copy). LT BQ Flt Row (record/lt-bq-odd-leads/BqObjects.al) stored rows 1, 2, 3; temporary rows 7, 8, 9.
    [TryFunction]
    local procedure BqTryNext(var R: Record "LT BQ Flt Row"; var Steps: Integer)
    begin
        Steps := R.Next();
    end;

    local procedure BqNextOutcome(var R: Record "LT BQ Flt Row"): Text
    var
        Steps: Integer;
        Result: Text;
    begin
        if BqTryNext(R, Steps) then
            exit('next=' + Format(Steps) + ' id=' + Format(R.Id) + ' temporary=' + Format(R.IsTemporary()));
        Result := 'error:' + GetLastErrorText() + '|' + GetLastErrorCode();
        ClearLastError();
        exit(Result);
    end;

    [Test]
    procedure Copy_Inside_A_Running_Loop_BQ()
    var
        Stored: Record "LT BQ Flt Row";
        StoredSource: Record "LT BQ Flt Row";
        TempRows: Record "LT BQ Flt Row" temporary;
        BqSeed: Codeunit "LT BQ Seed";
        Observer: Codeunit "Probe Observer";
        i: Integer;
    begin
        BqSeed.FltRows();
        for i := 7 to 9 do begin
            TempRows.Init();
            TempRows.Id := i;
            TempRows.Insert();
        end;
        TempRows.Get(8);
        Stored.FindSet();
        Stored.Copy(TempRows);
        Observer.Observe('storedAfterCopy', 'id=' + Format(Stored.Id) + ' temporary=' + Format(Stored.IsTemporary()));
        Observer.Observe('storedNext', BqNextOutcome(Stored));
        Observer.Observe('storedNextAgain', BqNextOutcome(Stored));

        StoredSource.Get(2);
        TempRows.FindSet();
        TempRows.Copy(StoredSource);
        Observer.Observe('tempAfterCopy', 'id=' + Format(TempRows.Id) + ' temporary=' + Format(TempRows.IsTemporary()));
        Observer.Observe('tempNext', BqNextOutcome(TempRows));
        Observer.Observe('tempNextAgain', BqNextOutcome(TempRows));
        Observer.Expect('storedAfterCopy', 'id=8 temporary=No');
        Observer.Expect('storedNext', 'next=0 id=8 temporary=No');
        Observer.Expect('storedNextAgain', 'next=0 id=8 temporary=No');
        Observer.Expect('tempAfterCopy', 'id=2 temporary=Yes');
        Observer.Expect('tempNext', 'next=1 id=7 temporary=Yes');
        Observer.Expect('tempNextAgain', 'next=1 id=8 temporary=Yes');
        Observer.Verify();
    end;

    local procedure Prep()
    var
        Rec: Record "LT DbT Sys";
        Cp: Record "LT DbT Sys Copy";
    begin
        Rec.DeleteAll(false);
        Cp.DeleteAll(false);
    end;

    local procedure Add(Id: Integer; Name: Text)
    var
        Rec: Record "LT DbT Sys";
    begin
        Rec.Init();
        Rec.Id := Id;
        Rec.Name := CopyStr(Name, 1, 30);
        Rec.Insert(true);
    end;

    [Test]
    procedure Copy_SystemFields()
    var
        A: Record "LT DbT Sys";
        B: Record "LT DbT Sys";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1, 'a');
        A.Get(1);
        B.Copy(A);
        Observer.Observe('systemid', Format(B.SystemId = A.SystemId));
        B := A;
        Observer.Observe('assigned systemid', Format(B.SystemId = A.SystemId));
        Observer.Observe('modified at', Format(B.SystemModifiedAt = A.SystemModifiedAt));
        Observer.Expect('systemid', 'Yes');
        Observer.Expect('assigned systemid', 'Yes');
        Observer.Expect('modified at', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure P146_Copy_TransferFields()
    var
        Observer: Codeunit "Probe Observer";
        R1: Record "LT P146 Base";
        R2: Record "LT P146 Base";
        R3: Record "LT P146 Base";
        R4: Record "LT P146 Base";
    begin
        R1.DeleteAll();
        R1.Code := 'C1';
        R1.Name := 'copy';
        R1.ExtSet('src', 7);
        R2.ExtSet('dst', 8);
        R2.Copy(R1);
        Observer.Observe('copy dst code', R2.Code);
        Observer.Observe('copy dst marker', R2.ExtMarker());
        Observer.Observe('copy dst counter', Format(R2.ExtCounter()));
        Observer.Observe('copy src marker', R1.ExtMarker());
        R3.ExtSet('dst3', 9);
        R3.TransferFields(R1);
        Observer.Observe('transfer dst code', R3.Code);
        Observer.Observe('transfer dst marker', R3.ExtMarker());
        Observer.Observe('transfer dst counter', Format(R3.ExtCounter()));
        R4 := R1;
        Observer.Observe('assign dst marker', R4.ExtMarker());
        Observer.Observe('assign dst counter', Format(R4.ExtCounter()));
        Observer.Expect('copy dst code', 'C1');
        Observer.Expect('copy dst marker', 'dst');
        Observer.Expect('copy dst counter', '8');
        Observer.Expect('copy src marker', 'src');
        Observer.Expect('transfer dst code', 'C1');
        Observer.Expect('transfer dst marker', 'dst3');
        Observer.Expect('transfer dst counter', '9');
        Observer.Expect('assign dst marker', '');
        Observer.Expect('assign dst counter', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Copy_ShareTable_OfARealRecord_Error()
    var
        Tmp: Record "ALT Triggered" temporary;
        Real: Record "ALT Triggered";
    begin
        asserterror Tmp.Copy(Real, true);
        Observer.ObserveError('copy_share_table');
        Observer.Expect('copy_share_table|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy_share_table|code', 'Argument');
        Observer.Verify();
    end;
}
