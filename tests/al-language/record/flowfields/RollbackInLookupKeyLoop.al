// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); tables FFM Ops Detail and FFM Ops Header (64501, 64502) of FfmOperations.al
// Area: a loop in the order of a lookup and of a -lookup FlowField of a Decimal, when a rollback inside the loop takes back a write to the
//   table of the loop that was made before FindSet: modified, inserted and deleted row, with and without a write to the looked up table
//   (taken back too, or made after the rollback), with a second write to the table of the loop, each without and with CalcFields before Next.
//   Not covered: a rollback by a failing Codeunit.Run (its return value cannot be used while a write is pending).
// Nearby: FfmOperations.al (loops over the same tables that change the looked up rows)

codeunit 93008 "REC FlowKey Rollback Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure FlowFieldSort_RollbackInLoop_OwnRowModified_NothingWrittenInTheLoop()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when a row of the same table is modified before FindSet, nothing is written after it, and an asserterror takes the write back, without and with CalcFields of the FlowField before the next Next.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterRollback(false, 'modify', 'none', false));
        Observer.Observe('lookup.CalcFields', RowsAfterRollback(false, 'modify', 'none', true));
        Observer.Observe('neglookup.Plain', RowsAfterRollback(true, 'modify', 'none', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterRollback(true, 'modify', 'none', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', '@OwnRowModified_NothingWrittenInTheLoop.lookup.Plain@');
        Observer.Expect('lookup.CalcFields', '@OwnRowModified_NothingWrittenInTheLoop.lookup.CalcFields@');
        Observer.Expect('neglookup.Plain', '@OwnRowModified_NothingWrittenInTheLoop.neglookup.Plain@');
        Observer.Expect('neglookup.CalcFields', '@OwnRowModified_NothingWrittenInTheLoop.neglookup.CalcFields@');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_RollbackInLoop_OwnRowModified_LookedUpRowWritten()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when a row of the same table is modified before FindSet, the current row (H2) moves after it, and an asserterror takes both writes back, without and with CalcFields of the FlowField before the next Next.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterRollback(false, 'modify', 'before', false));
        Observer.Observe('lookup.CalcFields', RowsAfterRollback(false, 'modify', 'before', true));
        Observer.Observe('neglookup.Plain', RowsAfterRollback(true, 'modify', 'before', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterRollback(true, 'modify', 'before', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', '@OwnRowModified_LookedUpRowWritten.lookup.Plain@');
        Observer.Expect('lookup.CalcFields', '@OwnRowModified_LookedUpRowWritten.lookup.CalcFields@');
        Observer.Expect('neglookup.Plain', '@OwnRowModified_LookedUpRowWritten.neglookup.Plain@');
        Observer.Expect('neglookup.CalcFields', '@OwnRowModified_LookedUpRowWritten.neglookup.CalcFields@');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_RollbackInLoop_OwnRowModified_LookedUpRowWrittenAfterTheRollback()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when a row of the same table is modified before FindSet, an asserterror takes the write back, and the current row (H2) moves after that, without and with CalcFields of the FlowField before the next Next.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterRollback(false, 'modify', 'after', false));
        Observer.Observe('lookup.CalcFields', RowsAfterRollback(false, 'modify', 'after', true));
        Observer.Observe('neglookup.Plain', RowsAfterRollback(true, 'modify', 'after', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterRollback(true, 'modify', 'after', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', '@OwnRowModified_LookedUpRowWrittenAfterTheRollback.lookup.Plain@');
        Observer.Expect('lookup.CalcFields', '@OwnRowModified_LookedUpRowWrittenAfterTheRollback.lookup.CalcFields@');
        Observer.Expect('neglookup.Plain', '@OwnRowModified_LookedUpRowWrittenAfterTheRollback.neglookup.Plain@');
        Observer.Expect('neglookup.CalcFields', '@OwnRowModified_LookedUpRowWrittenAfterTheRollback.neglookup.CalcFields@');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_RollbackInLoop_OwnRowInserted_LookedUpRowWritten()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when a row of the same table (H6) is inserted before FindSet, the current row (H2) moves after it, and an asserterror takes both writes back, without and with CalcFields of the FlowField before the next Next.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterRollback(false, 'insert', 'before', false));
        Observer.Observe('lookup.CalcFields', RowsAfterRollback(false, 'insert', 'before', true));
        Observer.Observe('neglookup.Plain', RowsAfterRollback(true, 'insert', 'before', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterRollback(true, 'insert', 'before', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', '@OwnRowInserted_LookedUpRowWritten.lookup.Plain@');
        Observer.Expect('lookup.CalcFields', '@OwnRowInserted_LookedUpRowWritten.lookup.CalcFields@');
        Observer.Expect('neglookup.Plain', '@OwnRowInserted_LookedUpRowWritten.neglookup.Plain@');
        Observer.Expect('neglookup.CalcFields', '@OwnRowInserted_LookedUpRowWritten.neglookup.CalcFields@');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_RollbackInLoop_OwnRowDeleted_LookedUpRowWritten()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when a row of the same table (H4) is deleted before FindSet, the current row (H2) moves after it, and an asserterror takes both writes back, without and with CalcFields of the FlowField before the next Next.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterRollback(false, 'delete', 'before', false));
        Observer.Observe('lookup.CalcFields', RowsAfterRollback(false, 'delete', 'before', true));
        Observer.Observe('neglookup.Plain', RowsAfterRollback(true, 'delete', 'before', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterRollback(true, 'delete', 'before', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', '@OwnRowDeleted_LookedUpRowWritten.lookup.Plain@');
        Observer.Expect('lookup.CalcFields', '@OwnRowDeleted_LookedUpRowWritten.lookup.CalcFields@');
        Observer.Expect('neglookup.Plain', '@OwnRowDeleted_LookedUpRowWritten.neglookup.Plain@');
        Observer.Expect('neglookup.CalcFields', '@OwnRowDeleted_LookedUpRowWritten.neglookup.CalcFields@');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFieldSort_RollbackInLoop_OwnRowModifiedAgain_InTheLoop()
    // CLAIM: in the order of a lookup and of a -lookup FlowField, the rows Next reads after FindSet and Next when a row of the same table is modified before FindSet and once more after it, and an asserterror takes both writes back, without and with CalcFields of the FlowField before the next Next.
    // DOCS: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
    begin
        Initialize();
        Observer.Observe('lookup.Plain', RowsAfterRollback(false, 'modify', 'own', false));
        Observer.Observe('lookup.CalcFields', RowsAfterRollback(false, 'modify', 'own', true));
        Observer.Observe('neglookup.Plain', RowsAfterRollback(true, 'modify', 'own', false));
        Observer.Observe('neglookup.CalcFields', RowsAfterRollback(true, 'modify', 'own', true));
        DeleteCommittedRows();
        Observer.Expect('lookup.Plain', '@OwnRowModifiedAgain_InTheLoop.lookup.Plain@');
        Observer.Expect('lookup.CalcFields', '@OwnRowModifiedAgain_InTheLoop.lookup.CalcFields@');
        Observer.Expect('neglookup.Plain', '@OwnRowModifiedAgain_InTheLoop.neglookup.Plain@');
        Observer.Expect('neglookup.CalcFields', '@OwnRowModifiedAgain_InTheLoop.neglookup.CalcFields@');
        Observer.Verify();
    end;

    local procedure RowsAfterRollback(Negated: Boolean; Before: Text; Inside: Text; Calc: Boolean): Text
    // The key values of H1..H5 are -50, -40, -30, -20 and -10.
    var
        G: Record "FFM Ops Header";
        H: Record "FFM Ops Header";
        Rows: Integer;
        Result: Text;
    begin
        LoopRows(Negated);
        Commit();
        case Before of
            'modify':
                ModifyRow('H5', 4);
            'insert':
                AddHeader('H6');
            'delete':
                begin
                    G.Get('H4');
                    G.Delete();
                end;
        end;
        if Negated then
            H.SetCurrentKey(NLkDecF)
        else
            H.SetCurrentKey(LkDecF);
        H.FindSet();
        H.Next();
        Result := H.Code + ':';
        case Inside of
            'before':
                SetKeyValue(Negated, 2, -15);
            'own':
                ModifyRow('H5', 3);
        end;
        asserterror Error('taken back');
        if Inside = 'after' then
            SetKeyValue(Negated, 2, -15);
        if Calc then
            if Negated then
                H.CalcFields(NLkDecF)
            else
                H.CalcFields(LkDecF);
        while (Rows < 9) and (H.Next() <> 0) do begin
            Rows += 1;
            Result += H.Code + ',';
        end;
        exit(Result);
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

    local procedure LoopRows(Negated: Boolean)
    var
        D: Record "FFM Ops Detail";
        H: Record "FFM Ops Header";
        I: Integer;
    begin
        D.DeleteAll();
        H.DeleteAll();
        for I := 1 to 5 do begin
            D.Init();
            D."Entry No." := I;
            D.Owner := 'H' + Format(I);
            D.Amt := KeyAmount(Negated, 10 * I - 60);
            D.Insert();
            AddHeader('H' + Format(I));
        end;
    end;

    local procedure AddHeader(HeaderCode: Code[10])
    var
        H: Record "FFM Ops Header";
    begin
        H.Init();
        H.Code := HeaderCode;
        H.Rank := 1;
        H.Insert();
    end;

    local procedure ModifyRow(HeaderCode: Code[10]; RankValue: Integer)
    var
        H: Record "FFM Ops Header";
    begin
        H.Get(HeaderCode);
        H.Rank := RankValue;
        H.Modify();
    end;

    local procedure SetKeyValue(Negated: Boolean; EntryNo: Integer; KeyValue: Decimal)
    var
        D: Record "FFM Ops Detail";
    begin
        D.Get(EntryNo);
        D.Amt := KeyAmount(Negated, KeyValue);
        D.Modify();
    end;

    local procedure KeyAmount(Negated: Boolean; KeyValue: Decimal): Decimal
    begin
        if Negated then
            exit(-KeyValue);
        exit(KeyValue);
    end;
}
