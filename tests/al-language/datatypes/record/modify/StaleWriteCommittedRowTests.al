// The cells and their relation to the older stale write tests are in StaleWriteCommittedRowObjects.al.
// Every test empties the tables, inserts its rows and commits, so no test depends on the one before it.
codeunit 94124 "LT SW Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cells: Codeunit "LT SW Cells";

    [Test]
    procedure Source_Get_RaisesRecordChanged()
    begin
        // CLAIM: B read the row by Get: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Source('get');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Source_FindFirst_RaisesRecordChanged()
    begin
        // CLAIM: B read the row by FindFirst: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Source('findfirst');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Source_FindLast_RaisesRecordChanged()
    begin
        // CLAIM: B read the row by FindLast under a key filter: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Source('findlast');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Source_FindMinus_RaisesRecordChanged()
    begin
        // CLAIM: B read the row by Find('-'): the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Source('findminus');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Source_FindEquals_RaisesRecordChanged()
    begin
        // CLAIM: B read the row by Find('='): the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Source('findeq');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Source_FindSet_RaisesRecordChanged()
    begin
        // CLAIM: B read the row by FindSet: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Source('findset');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Source_FindSetForUpdate_Written()
    begin
        // CLAIM: B read the row by FindSet(true): the stale write is accepted, n=11 is then stored in row A.
        Cells.Seed();
        asserterror Cells.Source('findsetupd');
        Assert.ExpectedError('DONE n=11');
    end;

    [Test]
    procedure Source_FindFirstFiltered_RaisesRecordChanged()
    begin
        // CLAIM: B read the row by FindFirst under a filter on N: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Source('findfiltered');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Source_GetBySystemId_RaisesRecordChanged()
    begin
        // CLAIM: B read the row by GetBySystemId: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Source('systemid');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Source_RecordRefGet_RaisesRecordChanged()
    begin
        // CLAIM: B is a RecordRef that read the row by Get and writes the row itself: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Source('refget');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Source_RecordRefFindFirst_RaisesRecordChanged()
    begin
        // CLAIM: B is a RecordRef that read the row by FindFirst and writes the row itself: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Source('reffindfirst');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Source_NeverRead_Written()
    begin
        // CLAIM: B only has the primary key set and never read the row: the stale write is accepted, n=10 is then stored in row A.
        Cells.Seed();
        asserterror Cells.Source('neverread');
        Assert.ExpectedError('DONE n=10');
    end;

    [Test]
    procedure Next_Forward_WriteAfterNext_RaisesRecordChanged()
    begin
        // CLAIM: B reached row A by Next, then A wrote: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.NextSource(false, true);
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Next_Forward_WriteBeforeNext_Written()
    begin
        // CLAIM: A wrote after B's FindSet and before B's Next reached row A: the stale write is accepted, n=12 is then stored in row A.
        Cells.Seed();
        asserterror Cells.NextSource(true, true);
        Assert.ExpectedError('DONE n=12');
    end;

    [Test]
    procedure Next_Backward_WriteAfterNext_RaisesRecordChanged()
    begin
        // CLAIM: B reached row A by Next(-1), then A wrote: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.NextSource(false, false);
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Next_Backward_WriteBeforeNext_Written()
    begin
        // CLAIM: A wrote after B's Find('+') and before B's Next(-1) reached row A: the stale write is accepted, n=12 is then stored in row A.
        Cells.Seed();
        asserterror Cells.NextSource(true, false);
        Assert.ExpectedError('DONE n=12');
    end;

    [Test]
    procedure Moved_Assignment_RaisesRecordChanged()
    begin
        // CLAIM: B's buffer is assigned to C, C writes: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Transfer('assign');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Moved_Copy_RaisesRecordChanged()
    begin
        // CLAIM: B's buffer is moved to C by Copy, C writes: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Transfer('copy');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Moved_TransferFields_RaisesRecordChanged()
    begin
        // CLAIM: B's buffer is moved to C by TransferFields, C writes: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Transfer('transferfields');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Moved_ThroughTemporary_RaisesRecordChanged()
    begin
        // CLAIM: B's buffer goes through a temporary record to C, C writes: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Transfer('temp');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Moved_ByValueParameter_RaisesRecordChanged()
    begin
        // CLAIM: B is passed by value, the parameter writes: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Transfer('byvalue');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Moved_ByVarParameter_RaisesRecordChanged()
    begin
        // CLAIM: B is passed by var, the parameter writes: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Transfer('byvar');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Moved_GetTable_RaisesRecordChanged()
    begin
        // CLAIM: a RecordRef takes B's buffer by GetTable and writes: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Transfer('gettable');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Moved_SetTable_RaisesRecordChanged()
    begin
        // CLAIM: B's buffer goes through a RecordRef to C by SetTable, C writes: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Transfer('settable');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Moved_RecordRefDuplicate_RaisesRecordChanged()
    begin
        // CLAIM: a Duplicate of the RecordRef that took B's buffer writes: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Transfer('duplicate');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Write_ModifyTrue_RaisesRecordChanged()
    begin
        // CLAIM: B writes by Modify(true): the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Boundary('modifytrue');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Write_ValidateModify_RaisesRecordChanged()
    begin
        // CLAIM: B writes by Validate and Modify: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Boundary('validatemodify');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Write_ModifyWithoutChange_RaisesRecordChanged()
    begin
        // CLAIM: B calls Modify with no field changed: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Boundary('modifynochange');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Write_Delete_RaisesRecordChanged()
    begin
        // CLAIM: B writes by Delete: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Boundary('delete');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Write_DeleteTrue_RaisesRecordChanged()
    begin
        // CLAIM: B writes by Delete(true): the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Boundary('deletetrue');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Write_Rename_RaisesRecordChanged()
    begin
        // CLAIM: B writes by Rename: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Boundary('rename');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Write_RecordRefModify_RaisesRecordChanged()
    begin
        // CLAIM: B writes by RecordRef.Modify: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Boundary('refmodify');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Write_RecordRefDelete_RaisesRecordChanged()
    begin
        // CLAIM: B writes by RecordRef.Delete: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Boundary('refdelete');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Write_RecordRefRename_RaisesRecordChanged()
    begin
        // CLAIM: B writes by RecordRef.Rename: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Boundary('refrename');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure OtherWrite_ModifyTrue_RaisesRecordChanged()
    begin
        // CLAIM: A writes by Modify(true): the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.OtherWrite('modifytrue');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure OtherWrite_SameValue_Written()
    begin
        // CLAIM: A calls Modify with no value changed: the stale write is accepted, n=11 is then stored in row A.
        Cells.Seed();
        asserterror Cells.OtherWrite('samevalue');
        Assert.ExpectedError('DONE n=11');
    end;

    [Test]
    procedure OtherWrite_RecordRef_RaisesRecordChanged()
    begin
        // CLAIM: A writes by RecordRef.Modify: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.OtherWrite('ref');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure OtherWrite_ModifyAll_RaisesRecordChanged()
    begin
        // CLAIM: A writes by ModifyAll: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.OtherWrite('modifyall');
        Assert.ExpectedErrorCode('DB:RecordChanged');
    end;

    [Test]
    procedure OtherWrite_DeleteAndInsert_RaisesRecordChanged()
    begin
        // CLAIM: A deletes the row and inserts it again: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.OtherWrite('deleteinsert');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure OtherWrite_Delete_RaisesRecordNotFound()
    begin
        // CLAIM: A deletes the row: the write raises DB:RecordNotFound.
        Cells.Seed();
        asserterror Cells.OtherWrite('delete');
        Assert.ExpectedErrorCode('DB:RecordNotFound');
        Assert.ExpectedError('The LT SW Row does not exist. Identification fields and values: PK=''A''');
    end;

    [Test]
    procedure OtherWrite_Rename_RaisesRecordNotFound()
    begin
        // CLAIM: A renames the row away: the write raises DB:RecordNotFound.
        Cells.Seed();
        asserterror Cells.OtherWrite('rename');
        Assert.ExpectedErrorCode('DB:RecordNotFound');
        Assert.ExpectedError('The LT SW Row does not exist. Identification fields and values: PK=''A''');
    end;

    [Test]
    procedure OtherWrite_RenameAndBack_RaisesRecordChanged()
    begin
        // CLAIM: A renames the row away and back: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.OtherWrite('renameback');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure OtherWrite_CodeunitRun_RaisesRecordChanged()
    begin
        // CLAIM: A writes inside Codeunit.Run: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.OtherWrite('codeunit');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure OtherWrite_OtherRow_Written()
    begin
        // CLAIM: A writes another row: the stale write is accepted, n=11 is then stored in row A.
        Cells.Seed();
        asserterror Cells.OtherWrite('otherrow');
        Assert.ExpectedError('DONE n=11');
    end;

    [Test]
    procedure OtherWrite_None_Written()
    begin
        // CLAIM: A does not write: the stale write is accepted, n=11 is then stored in row A.
        Cells.Seed();
        asserterror Cells.OtherWrite('none');
        Assert.ExpectedError('DONE n=11');
    end;

    [Test]
    procedure State_LockTableBeforeReads_Written()
    begin
        // CLAIM: another variable calls LockTable before the reads: the stale write is accepted, n=11 is then stored in row A.
        Cells.Seed();
        asserterror Cells.State('lockbefore');
        Assert.ExpectedError('DONE n=11');
    end;

    [Test]
    procedure State_LockTableOnBBeforeReads_Written()
    begin
        // CLAIM: B calls LockTable before its read: the stale write is accepted, n=11 is then stored in row A.
        Cells.Seed();
        asserterror Cells.State('locksameb');
        Assert.ExpectedError('DONE n=11');
    end;

    [Test]
    procedure State_LockTableAfterReads_RaisesRecordChanged()
    begin
        // CLAIM: LockTable comes after B's read: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.State('lockafterreads');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure State_CommitAfterReads_RaisesRecordChanged()
    begin
        // CLAIM: Commit comes after B's read and before A's write: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.State('commitafterreads');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure State_CommitAfterOtherWrite_RaisesRecordChanged()
    begin
        // CLAIM: Commit comes after A's write: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.State('commitafterwrite');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure State_OtherRowModifiedBeforeReads_Written()
    begin
        // CLAIM: the transaction modified another row of the table before the reads: the stale write is accepted, n=11 is then stored in row A.
        Cells.Seed();
        asserterror Cells.State('otherrowmodified');
        Assert.ExpectedError('DONE n=11');
    end;

    [Test]
    procedure State_OtherRowInsertedBeforeReads_Written()
    begin
        // CLAIM: the transaction inserted another row of the table before the reads: the stale write is accepted, n=11 is then stored in row A.
        Cells.Seed();
        asserterror Cells.State('otherrowinserted');
        Assert.ExpectedError('DONE n=11');
    end;

    [Test]
    procedure State_OtherRowDeletedBeforeReads_Written()
    begin
        // CLAIM: the transaction deleted another row of the table before the reads: the stale write is accepted, n=11 is then stored in row A.
        Cells.Seed();
        asserterror Cells.State('otherrowdeleted');
        Assert.ExpectedError('DONE n=11');
    end;

    [Test]
    procedure State_OtherTableWrittenBeforeReads_RaisesRecordChanged()
    begin
        // CLAIM: the transaction wrote only another table before the reads: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.State('othertable');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure State_SameRowWrittenBeforeReads_Written()
    begin
        // CLAIM: the transaction modified row A before the reads: the stale write is accepted, n=12 is then stored in row A.
        Cells.Seed();
        asserterror Cells.State('samerowwritten');
        Assert.ExpectedError('DONE n=12');
    end;

    [Test]
    procedure State_RowInsertedBeforeReads_Written()
    begin
        // CLAIM: the open transaction inserted row A before the reads: the stale write is accepted, n=11 is then stored in row A.
        Cells.Seed();
        asserterror Cells.State('insertedintx');
        Assert.ExpectedError('DONE n=11');
    end;

    [Test]
    procedure State_OtherVariableFindSetForUpdate_RaisesRecordChanged()
    begin
        // CLAIM: another variable ran FindSet(true) before B's read: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.State('findsetupdother');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure State_ReadUncommitted_RaisesRecordChanged()
    begin
        // CLAIM: B reads under ReadIsolation ReadUncommitted: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.State('isouncommitted');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure State_ReadCommitted_Written()
    begin
        // CLAIM: B reads under ReadIsolation ReadCommitted: the stale write is accepted, n=11 is then stored in row A.
        Cells.Seed();
        asserterror Cells.State('isocommitted');
        Assert.ExpectedError('DONE n=11');
    end;

    [Test]
    procedure State_RepeatableRead_Written()
    begin
        // CLAIM: B reads under ReadIsolation RepeatableRead: the stale write is accepted, n=11 is then stored in row A.
        Cells.Seed();
        asserterror Cells.State('isorepeatable');
        Assert.ExpectedError('DONE n=11');
    end;

    [Test]
    procedure State_UpdLock_Written()
    begin
        // CLAIM: B reads under ReadIsolation UpdLock: the stale write is accepted, n=11 is then stored in row A.
        Cells.Seed();
        asserterror Cells.State('isoupdlock');
        Assert.ExpectedError('DONE n=11');
    end;

    [Test]
    procedure State_OtherVariableUpdLockGet_RaisesRecordChanged()
    begin
        // CLAIM: another variable read row A under UpdLock before B's read: the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.State('isoupdlockother');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Hook_TableTrigger_Modify_RaisesRecordChanged()
    begin
        // CLAIM: the table has an OnModify trigger, B writes by Modify(false): the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Hooked('trigger');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Trig record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Hook_TableTrigger_ModifyTrue_RaisesRecordChanged()
    begin
        // CLAIM: the table has an OnModify trigger, B writes by Modify(true): the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Hooked('triggertrue');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Trig record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Hook_Subscriber_Modify_RaisesRecordChanged()
    begin
        // CLAIM: the table has an OnBeforeModifyEvent subscriber, B writes by Modify(false): the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Hooked('subscriber');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Sub record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    [Test]
    procedure Hook_Subscriber_ModifyTrue_RaisesRecordChanged()
    begin
        // CLAIM: the table has an OnBeforeModifyEvent subscriber, B writes by Modify(true): the write raises DB:RecordChanged.
        Cells.Seed();
        asserterror Cells.Hooked('subscribertrue');
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SW Sub record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;
}
