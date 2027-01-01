// A page is closed by an action that deletes the row it shows. Measured on BC 28.5: when the page was given a record
// (SetRecord, Page.Run, Page.RunModal), the row with the given key is still stored in the table, and the deleted row
// has another key, the page closes on the stored given row. The view does not matter, and neither does what the test
// did on the page before the Invoke. Otherwise the page closes as it does without a given record.
//
// Check(How, Before, Action, Expected): How = how the page got its record; Before = what the TestPage did before the
// Invoke; Action = 'a' deletes in OnAction, 'r' in a RunObject codeunit. The log: o = row shown at the start,
// Ec = the row OnClosePageEvent got, a = the answer of RunModal, g = GetRecord or the caller's record.
codeunit 97007 "GVR_Given Row Close"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        T: Codeunit "GVR_Trace";
        Kind: Text;
        Pre: Text;
        Act: Text;
        Target: Integer;

    // Page variable with SetRecord, then RunModal. Rows 1 to 5, the given row is 3.
    [Test]
    [HandlerFunctions('H_Db')]
    procedure SetRecordThenRunModal()
    begin
        Check('Var', 'none', 'a', 'o 3;Ec 4:7c4;a OK;g 4:7c4;');
        Check('Var', 'none', 'r', 'o 3;Ec 3:7c4;a OK;g 3:7c4;');
        Check('Var', 'sv', 'r', 'o 3;Ec 3:8c4;a OK;g 3:8c4;');
        Check('Var', 'ae', 'a', 'o 3;Ec 4:7c4;a OK;g 4:7c4;');
        Check('Var', 'g1', 'a', 'o 3;Ec 3:7c4;a OK;g 3:7c4;');
        Check('Var', 'svg1', 'r', 'o 3;Ec 3:8c4;a OK;g 3:8c4;');
    end;

    [Test]
    [HandlerFunctions('H_Db')]
    procedure StaticRunModalWithRecordAsValue()
    begin
        Check('Static', 'sv', 'a', 'o 3;Ec 4:7c4;a LookupCancel;g 4:7c4;');
        Check('Static', 'ae', 'r', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        Check('Static', 'g1g3', 'a', 'o 3;Ec 4:7c4;a LookupCancel;g 4:7c4;');
        Check('Static', 'next', 'r', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        Check('Static', 'g1sv', 'r', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        Check('Static', 'svg1', 'a', 'o 3;Ec 3:8c4;a LookupCancel;g 3:8c4;');
    end;

    [Test]
    [HandlerFunctions('H_Db')]
    procedure StaticRunModalWithRecordAsStatement()
    begin
        Check('Stmt', 'none', 'a', 'o 3;Ec 4:7c4;g 3:7c4;');
        Check('Stmt', 'rd', 'r', 'o 3;Ec 3:7c4;g 3:7c4;');
        Check('Stmt', 'ed', 'r', 'o 3;Ec 3:7c4;g 3:7c4;');
        Check('Stmt', 'prev2', 'a', 'o 3;Ec 3:7c4;g 3:7c4;');
        Check('Stmt', 'first', 'r', 'o 3;Ec 3:7c4;g 3:7c4;');
        Check('Stmt', 'g1rd', 'r', 'o 3;Ec 3:7c4;g 3:7c4;');
    end;

    [Test]
    procedure TrappedRunWithRecord()
    begin
        Check('Trap', 'ed', 'a', 'o 3;Ec 4:7c4;g 0:0c4;');
        Check('Trap', 'g1', 'r', 'o 3;Ec 3:7c4;g 0:0c4;');
        Check('Trap', 'g1', 'a', 'o 3;Ec 3:7c4;g 0:0c4;');
        Check('Trap', 'last', 'r', 'o 3;Ec 3:7c4;g 0:0c4;');
        Check('Trap', 'g1ae', 'a', 'o 3;Ec 3:7c4;g 0:0c4;');
        Check('Trap', 'g1ae', 'r', 'o 3;Ec 3:7c4;g 0:0c4;');
    end;

    [Test]
    procedure TrappedRunOfPageVariableWithSetRecord()
    begin
        Check('TrapVar', 'cap', 'a', 'o 3;Ec 4:7c4;g 0:0c4;');
        Check('TrapVar', 'next', 'a', 'o 3;Ec 3:7c4;g 0:0c4;');
        Check('TrapVar', 'rec1', 'r', 'o 3;Ec 3:7c4;g 0:0c4;');
        Check('TrapVar', 'g1sv', 'a', 'o 3;Ec 3:7c4;g 0:0c4;');
        Check('TrapVar', 'prev2', 'r', 'o 3;Ec 3:7c4;g 0:0c4;');
        Check('TrapVar', 'ff1', 'a', 'o 3;Ec 3:7c4;g 0:0c4;');
    end;

    [Test]
    [HandlerFunctions('H_Db')]
    procedure LookupWithoutRecord()
    begin
        Check('Look', 'none', 'r', 'o 1;Ec 1:7c4;a LookupCancel;g 1:7c4;');
        Check('Look', 'g1', 'a', 'o 1;Ec 2:7c4;a LookupCancel;g 2:7c4;');
        Check('Look', 'sv', 'a', 'o 1;Ec 2:7c4;a LookupCancel;g 2:7c4;');
        Check('Look', 'g1ed', 'r', 'o 1;Ec 1:7c4;a LookupCancel;g 1:7c4;');
        Check('Look', 'cap', 'r', 'o 1;Ec 1:7c4;a LookupCancel;g 1:7c4;');
        Check('Look', 'first', 'a', 'o 1;Ec 2:7c4;a LookupCancel;g 2:7c4;');
    end;

    [Test]
    [HandlerFunctions('H_Db')]
    procedure LookupWithSetRecord()
    begin
        Check('LookRec', 'rd', 'a', 'o 3;Ec 4:7c4;a LookupCancel;g 4:7c4;');
        Check('LookRec', 'last', 'a', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        Check('LookRec', 'ff1', 'r', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        Check('LookRec', 'g1rd', 'a', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        Check('LookRec', 'g1g3', 'r', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        Check('LookRec', 'rec1', 'a', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        Check('LookRec', 'g1ed', 'a', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
    end;

    [Test]
    [HandlerFunctions('H_Move')]
    procedure OnOpenPageMovesRec()
    begin
        Check('MvVar', 'none', 'a', 'o 3;Ec 4:7c4;a OK;g 4:7c4;');
        Check('MvVar', 'g1', 'r', 'o 3;Ec 3:7c4;a OK;g 3:7c4;');
        Check('MvStatic', 'none', 'r', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        Check('MvStatic', 'g1', 'a', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        Check('MvLook', 'none', 'a', 'o 3;Ec 4:7c4;a LookupCancel;g 4:7c4;');
        Check('MvLook', 'g1', 'r', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
    end;

    // The given record is temporary; its key 3 is stored in the table, its key 9 is not.
    [Test]
    [HandlerFunctions('H_Db')]
    procedure TemporaryGivenRecord()
    begin
        Check('Tmp3Var', 'none', 'a', 'o 3;Ec 4:7c4;a OK;g 4:7c4;');
        Check('Tmp3Var', 'g1', 'r', 'o 3;Ec 3:7c4;a OK;g 3:7c4;');
        Check('Tmp9Var', 'sv', 'r', 'o 5;Ec 5:8c4;a OK;g 5:8c4;');
        Check('Tmp9Var', 'g1', 'a', 'o 5;Ec 2:7c4;a OK;g 2:7c4;');
        Check('Tmp3Static', 'none', 'a', 'o 3;Ec 3:70c0;a LookupCancel;g 3:70c0;');
        Check('Tmp3Static', 'ae', 'r', 'o 3;Ec 3:70c0;a LookupCancel;g 3:70c0;');
        Check('Tmp9Static', 'rd', 'a', 'o 9;Ec 9:70c0;a LookupCancel;g 9:70c0;');
        Check('Tmp9Static', 'none', 'r', 'o 9;Ec 9:70c0;a LookupCancel;g 9:70c0;');
    end;

    // The page's source is temporary; the given record is stored (SrcDb) or temporary.
    [Test]
    [HandlerFunctions('H_Temp')]
    procedure TemporarySourcePage()
    begin
        Check('SrcDb', 'none', 'a', 'o 3;Ec 3:7c4;a OK;g 3:7c5;');
        Check('SrcDb', 'g1', 'r', 'o 3;Ec 3:7c4;a OK;g 3:7c5;');
        Check('SrcTmp3', 'none', 'r', 'o 3;Ec 3:7c4;a OK;g 3:7c5;');
        Check('SrcTmp3', 'g1', 'a', 'o 3;Ec 3:7c4;a OK;g 3:7c5;');
        Check('SrcTmp9', 'none', 'a', 'o 1;Ec 1:7c4;a OK;g 1:7c5;');
        Check('SrcTmp9', 'g1', 'r', 'o 1;Ec 1:7c4;a OK;g 1:7c5;');
    end;

    // The test deletes the given row after GoToKey, or no row has the given key.
    [Test]
    [HandlerFunctions('H_Db')]
    procedure GivenRowNotStored()
    begin
        Check('Gone', 'g1', 'a', 'o 3;Ec 2:7c3;a OK;g 2:7c3;');
        Check('Gone', 'g1', 'r', 'o 3;Ec 1:7c3;a OK;g 1:7c3;');
        Check('GoneStatic', 'g1', 'a', 'o 3;Ec 2:7c3;a LookupCancel;g 2:7c3;');
        Check('GoneStatic', 'g1', 'r', 'o 3;Ec 1:7c3;a LookupCancel;g 1:7c3;');
        Check('New9', 'none', 'a', 'o 5;Ec 4:7c4;a OK;g 4:7c4;');
        Check('New9', 'g1', 'r', 'o 5;Ec 1:7c4;a OK;g 1:7c4;');
    end;

    // SetTableView without (ViewOut) and with (ViewIn) the given row; a given record that has a filter.
    [Test]
    [HandlerFunctions('H_Db,H_Narrow')]
    procedure FiltersAndViewDoNotCount()
    begin
        Check('ViewOut', 'none', 'a', 'o 2;Ec 3:7c1;a OK;g 3:7c4;');
        Check('ViewOut', 'none', 'r', 'o 2;Ec 3:7c1;a OK;g 3:7c4;');
        Check('ViewOut', 'g1', 'a', 'o 2;Ec 3:7c1;a OK;g 3:7c4;');
        Check('ViewOut', 'g1', 'r', 'o 2;Ec 3:7c1;a OK;g 3:7c4;');
        Check('ViewIn', 'none', 'a', 'o 3;Ec 4:7c3;a OK;g 4:7c4;');
        Check('ViewIn', 'g1', 'r', 'o 3;Ec 3:7c3;a OK;g 3:7c4;');
        Check('RecFilter', 'none', 'a', 'o 3;Ec 4:7c4;a OK;g 4:7c4;');
        Check('RecFilter', 'g1', 'a', 'o 3;Ec 3:7c4;a OK;g 3:7c4;');
        Check('RecFilterStatic', 'none', 'r', 'o 3;Ec 3:7c3;a LookupCancel;g 3:7c3;');
        Check('RecFilterStatic', 'g1', 'r', 'o 3;Ec 3:7c3;a LookupCancel;g 3:7c3;');
        Check('Narrow', 'none', 'a', 'o 3;Ec 2:7c2;a OK;g 2:7c4;');
        Check('Narrow', 'g1', 'a', 'o 3;Ec 3:7c1;a OK;g 3:7c4;');
    end;

    // A Document page, a page without subscriber, a page with a linked ListPart.
    [Test]
    [HandlerFunctions('H_Doc,H_Quiet,H_Part')]
    procedure OtherPageKinds()
    begin
        Check('Doc', 'g1', 'a', 'o 3;Ec 3:7c4;a OK;g 3:7c4;');
        Check('Doc', 'g1', 'r', 'o 3;Ec 3:7c4;a OK;g 3:7c4;');
        Check('DocStatic', 'g1', 'a', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        Check('DocStatic', 'none', 'r', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        Check('Quiet', 'none', 'a', 'o 3;a OK;g 4:7c4;');
        Check('Quiet', 'g1', 'a', 'o 3;a OK;g 3:7c4;');
        Check('QuietStatic', 'none', 'a', 'o 3;a LookupCancel;g 4:7c4;');
        Check('QuietStatic', 'g1', 'r', 'o 3;a LookupCancel;g 3:7c4;');
        Check('Part', 'g1', 'a', 'o 3;Ec 3:7c4;a OK;g 3:7c4;');
        Check('Part', 'none', 'r', 'o 3;Ec 3:7c4;a OK;g 3:7c4;');
        Check('PartStatic', 'g1', 'r', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        Check('PartStatic', 'g1', 'a', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
    end;

    // Read(Page, Action, OnOpenPage move, rows, given row, GoToKey or 0, Expected). The page reads rows in triggers,
    // its answer is OK, and the given row can be the row beside the deleted one. D has subscribers, N has none.
    [Test]
    [HandlerFunctions('H_Read')]
    procedure CardThatReadsRowsWithSubscribers()
    begin
        Read('D', 'a', '', 2, 1, 2, 'o 1:7c2;q 1:7c1;Eq 1:7c1;x 1:7c1;Ec 1:7c1;a OK;n 1:7c1;g 1:7c1;db 1/1;');
        Read('D', 'a', '', 3, 3, 2, 'o 3:7c3;q 3:7c2;Eq 3:7c2;x 3:7c2;Ec 3:7c2;a OK;n 3:7c2;g 3:7c2;db 2/4;');
        Read('D', 'r', '', 2, 2, 1, 'o 2:7c2;q 2:7c1;Eq 2:7c1;x 2:7c1;Ec 2:7c1;a OK;n 2:7c1;g 2:7c1;db 1/2;');
        Read('D', 'a', 'last', 3, 1, 2, 'o 1:7c3;q 1:7c2;Eq 1:7c2;x 1:7c2;Ec 1:7c2;a OK;n 1:7c2;g 1:7c2;db 2/4;');
        Read('D', 'a', 'first', 3, 3, 0, 'o 3:7c3;q 2:7c2;Eq 2:7c2;x 2:7c2;Ec 2:7c2;a OK;n 2:7c2;g 2:7c2;db 2/3;');
        Read('D', 'r', 'last', 3, 1, 0, 'o 1:7c3;q 1:7c2;Eq 1:7c2;x 1:7c2;Ec 1:7c2;a OK;n 1:7c2;g 1:7c2;db 2/5;');
    end;

    [Test]
    [HandlerFunctions('H_ReadQuiet')]
    procedure CardThatReadsRowsWithoutSubscribers()
    begin
        Read('N', 'a', '', 3, 2, 1, 'o 2:7c3;q 2:7c2;x 2:7c2;a OK;n 2:7c2;g 2:7c2;db 2/5;');
        Read('N', 'a', 'last', 3, 1, 1, 'o 1:7c3;q 2:7c2;x 2:7c2;a OK;n 2:7c2;g 2:7c2;db 2/5;');
        Read('N', 'a', 'last', 3, 2, 0, 'o 2:7c3;q 3:7c2;x 3:7c2;a OK;n 3:7c2;g 3:7c2;db 2/4;');
        Read('N', 'r', '', 3, 1, 2, 'o 1:7c3;q 1:7c2;x 1:7c2;a OK;n 1:7c2;g 1:7c2;db 2/4;');
        Read('N', 'r', 'last', 2, 1, 1, 'o 1:7c2;q 1:7c1;x 1:7c1;a OK;n 1:7c1;g 1:7c1;db 1/2;');
        Read('N', 'r', 'first', 3, 2, 0, 'o 2:7c3;q 2:7c2;x 2:7c2;a OK;n 2:7c2;g 2:7c2;db 2/4;');
    end;

    // A card with a linked CardPart.
    [Test]
    [HandlerFunctions('H_CPart')]
    procedure CardWithCardPart()
    begin
        CheckMore('CPart', 'none', 'a', 'o 3;Ec 4:7c4;a OK;g 4:7c4;');
        CheckMore('CPart', 'none', 'r', 'o 3;Ec 3:7c4;a OK;g 3:7c4;');
        CheckMore('CPart', 'g1', 'a', 'o 3;Ec 3:7c4;a OK;g 3:7c4;');
        CheckMore('CPart', 'g1', 'r', 'o 3;Ec 3:7c4;a OK;g 3:7c4;');
        CheckMore('CPartStatic', 'none', 'a', 'o 3;Ec 4:7c4;a LookupCancel;g 4:7c4;');
        CheckMore('CPartStatic', 'none', 'r', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        CheckMore('CPartStatic', 'g1', 'a', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        CheckMore('CPartStatic', 'g1', 'r', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
    end;

    // Rows 1 to 3, the given row is 1. The test goes to row 2 and then moves to row 3 or reads the page.
    [Test]
    [HandlerFunctions('H_Keep')]
    procedure MoveOrReadAfterGoToKey()
    begin
        CheckMore('Keep', 'next', 'a', 'o 1;Ec 1:7c2;a OK;g 1:7c2;');
        CheckMore('Keep', 'next', 'r', 'o 1;Ec 1:7c2;a OK;g 1:7c2;');
        CheckMore('Keep', 'read', 'a', 'o 1;Ec 1:7c2;a OK;g 1:7c2;');
        CheckMore('Keep', 'read', 'r', 'o 1;Ec 1:7c2;a OK;g 1:7c2;');
        CheckMore('KeepStatic', 'next', 'a', 'o 1;Ec 1:7c2;a LookupCancel;g 1:7c2;');
        CheckMore('KeepStatic', 'next', 'r', 'o 1;Ec 1:7c2;a LookupCancel;g 1:7c2;');
        CheckMore('KeepStatic', 'read', 'a', 'o 1;Ec 1:7c2;a LookupCancel;g 1:7c2;');
    end;

    // A card that asks in its own OnQueryClosePage and has no event subscriber; 'Look' = LookupMode(true),
    // 'Rec' = SetRecord. The log: q = what the trigger got, x = OnClosePage.
    [Test]
    procedure AsksWithoutSubscriberTrappedRun()
    begin
        CheckMore('AskTrap', 'none', 'a', 'o 1;q OK 2:7c4;x 2:7c4;g 0:0c4;');
        CheckMore('AskTrap', 'none', 'r', 'o 1;q OK 1:7c4;x 1:7c4;g 0:0c4;');
        CheckMore('AskTrapLook', 'none', 'a', 'o 1;q LookupCancel 2:7c4;x 2:7c4;g 0:0c4;');
        CheckMore('AskTrapLook', 'none', 'r', 'o 1;q LookupCancel 1:7c4;x 1:7c4;g 0:0c4;');
        CheckMore('AskTrapRec', 'none', 'a', 'o 3;q OK 4:7c4;x 4:7c4;g 0:0c4;');
        CheckMore('AskTrapRec', 'none', 'r', 'o 3;q OK 3:7c4;x 3:7c4;g 0:0c4;');
        CheckMore('AskTrapRec', 'g1', 'a', 'o 3;q OK 3:7c4;x 3:7c4;g 0:0c4;');
        CheckMore('AskTrapLookRec', 'none', 'a', 'o 3;q LookupCancel 4:7c4;x 4:7c4;g 0:0c4;');
        CheckMore('AskTrapLookRec', 'none', 'r', 'o 3;q LookupCancel 3:7c4;x 3:7c4;g 0:0c4;');
        CheckMore('AskTrapLookRec', 'g1', 'a', 'o 3;q LookupCancel 3:7c4;x 3:7c4;g 0:0c4;');
    end;

    [Test]
    [HandlerFunctions('H_Asks')]
    procedure AsksWithoutSubscriberRunModal()
    begin
        CheckMore('Ask', 'none', 'a', 'o 1;q OK 2:7c4;x 2:7c4;a OK;g 2:7c4;');
        CheckMore('Ask', 'none', 'r', 'o 1;q OK 1:7c4;x 1:7c4;a OK;g 1:7c4;');
        CheckMore('AskLook', 'none', 'a', 'o 1;q LookupCancel 2:7c4;x 2:7c4;a LookupCancel;g 2:7c4;');
        CheckMore('AskLook', 'none', 'r', 'o 1;q LookupCancel 1:7c4;x 1:7c4;a LookupCancel;g 1:7c4;');
        CheckMore('AskRec', 'none', 'a', 'o 3;q OK 4:7c4;x 4:7c4;a OK;g 4:7c4;');
        CheckMore('AskRec', 'g1', 'r', 'o 3;q OK 3:7c4;x 3:7c4;a OK;g 3:7c4;');
        CheckMore('AskLookRec', 'none', 'a', 'o 3;q LookupCancel 4:7c4;x 4:7c4;a LookupCancel;g 4:7c4;');
        CheckMore('AskLookRec', 'g1', 'r', 'o 3;q LookupCancel 3:7c4;x 3:7c4;a LookupCancel;g 3:7c4;');
    end;

    // Page.Run with a record ('Hnd') and SetRecord with Run() ('HndVar'), each answered by a PageHandler.
    [Test]
    [HandlerFunctions('H_Page')]
    procedure RunAnsweredByPageHandler()
    begin
        CheckMore('Hnd', 'none', 'a', 'o 3;Ec 4:7c4;g 3:7c4;');
        CheckMore('Hnd', 'none', 'r', 'o 3;Ec 3:7c4;g 3:7c4;');
        CheckMore('Hnd', 'g1', 'a', 'o 3;Ec 3:7c4;g 3:7c4;');
        CheckMore('Hnd', 'g1', 'r', 'o 3;Ec 3:7c4;g 3:7c4;');
        CheckMore('Hnd', 'next', 'a', 'o 3;Ec 3:7c4;g 3:7c4;');
        CheckMore('HndVar', 'none', 'a', 'o 3;Ec 4:7c4;g 0:0c4;');
        CheckMore('HndVar', 'none', 'r', 'o 3;Ec 3:7c4;g 0:0c4;');
        CheckMore('HndVar', 'g1', 'a', 'o 3;Ec 3:7c4;g 0:0c4;');
        CheckMore('HndVar', 'g1', 'r', 'o 3;Ec 3:7c4;g 0:0c4;');
        CheckMore('HndVar', 'next', 'a', 'o 3;Ec 3:7c4;g 0:0c4;');
        CheckMore('HndLook', 'none', 'a', 'o 3;Ec 4:7c4;g 0:0c4;');
        CheckMore('HndLook', 'g1', 'a', 'o 3;Ec 3:7c4;g 0:0c4;');
    end;

    [Test]
    [HandlerFunctions('H_Page')]
    procedure RunAnsweredByPageHandlerGivenRowDeleted()
    begin
        CheckMore('GoneHnd', 'g1', 'a', 'o 3;Ec 2:7c3;g 3:7c3;');
        CheckMore('GoneHnd', 'g1', 'r', 'o 3;Ec 1:7c3;g 3:7c3;');
        CheckMore('GoneHndVar', 'g1', 'a', 'o 3;Ec 2:7c3;g 0:0c3;');
        CheckMore('GoneHndVar', 'g1', 'r', 'o 3;Ec 1:7c3;g 0:0c3;');
    end;

    [Test]
    [HandlerFunctions('H_PageRead')]
    procedure RunAnsweredByPageHandlerCardThatReadsRows()
    begin
        ReadRun('D', 'a', 3, 3, 1, 'o 3:7c3;q 3:7c2;Eq 3:7c2;x 3:7c2;Ec 3:7c2;g 3:7c2;db 2/5;');
        ReadRun('D', 'r', 3, 3, 1, 'o 3:7c3;q 3:7c2;Eq 3:7c2;x 3:7c2;Ec 3:7c2;g 3:7c2;db 2/5;');
        ReadRun('D', 'a', 3, 1, 2, 'o 1:7c3;q 1:7c2;Eq 1:7c2;x 1:7c2;Ec 1:7c2;g 1:7c2;db 2/4;');
        ReadRun('D', 'a', 3, 2, 0, 'o 2:7c3;q 3:7c2;Eq 3:7c2;x 3:7c2;Ec 3:7c2;g 2:7c2;db 2/4;');
    end;

    [Test]
    [HandlerFunctions('H_PageReadQuiet')]
    procedure RunAnsweredByPageHandlerCardThatReadsRowsWithoutSubscribers()
    begin
        ReadRun('N', 'a', 3, 3, 1, 'o 3:7c3;q 3:7c2;x 3:7c2;g 3:7c2;db 2/5;');
        ReadRun('N', 'r', 3, 3, 1, 'o 3:7c3;q 3:7c2;x 3:7c2;g 3:7c2;db 2/5;');
        ReadRun('N', 'a', 3, 2, 0, 'o 2:7c3;q 3:7c2;x 3:7c2;g 2:7c2;db 2/4;');
    end;

    // The given row is blank in every field and stored.
    [Test]
    [HandlerFunctions('H_Db')]
    procedure BlankGivenRowStored()
    begin
        CheckMore('Blank', 'none', 'a', 'o 0;Ec 1:7c5;a LookupCancel;g 1:7c5;');
        CheckMore('Blank', 'none', 'r', 'o 0;Ec 0:0c5;a LookupCancel;g 0:0c5;');
        CheckMore('Blank', 'g3', 'a', 'o 0;Ec 0:0c5;a LookupCancel;g 0:0c5;');
        CheckMore('Blank', 'g3', 'r', 'o 0;Ec 0:0c5;a LookupCancel;g 0:0c5;');
        CheckMore('BlankVar', 'none', 'a', 'o 0;Ec 1:7c5;a OK;g 1:7c5;');
        CheckMore('BlankVar', 'none', 'r', 'o 0;Ec 0:0c5;a OK;g 0:0c5;');
        CheckMore('BlankVar', 'g3', 'a', 'o 0;Ec 0:0c5;a OK;g 0:0c5;');
        CheckMore('BlankVar', 'g3', 'r', 'o 0;Ec 0:0c5;a OK;g 0:0c5;');
    end;

    // The given record is blank in every field and no such row is stored.
    [Test]
    [HandlerFunctions('H_Db')]
    procedure BlankGivenRowNotStored()
    begin
        CheckMore('NoBlank', 'none', 'a', 'o 1;Ec 2:7c4;a LookupCancel;g 2:7c4;');
        CheckMore('NoBlank', 'none', 'r', 'o 1;Ec 1:7c4;a LookupCancel;g 1:7c4;');
        CheckMore('NoBlank', 'g3', 'a', 'o 1;Ec 4:7c4;a LookupCancel;g 4:7c4;');
        CheckMore('NoBlank', 'g3', 'r', 'o 1;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        CheckMore('NoBlankVar', 'none', 'a', 'o 1;Ec 2:7c4;a OK;g 2:7c4;');
        CheckMore('NoBlankVar', 'none', 'r', 'o 1;Ec 1:7c4;a OK;g 1:7c4;');
        CheckMore('NoBlankVar', 'g3', 'a', 'o 1;Ec 4:7c4;a OK;g 4:7c4;');
        CheckMore('NoBlankVar', 'g3', 'r', 'o 1;Ec 3:7c4;a OK;g 3:7c4;');
    end;

    [Test]
    procedure BlankGivenRowTrappedRun()
    begin
        CheckMore('BlankTrap', 'g3', 'a', 'o 0;Ec 0:0c5;g 0:0c5;');
        CheckMore('BlankTrap', 'g3', 'r', 'o 0;Ec 0:0c5;g 0:0c5;');
        CheckMore('NoBlankTrap', 'g3', 'a', 'o 1;Ec 4:7c4;g 0:0c4;');
    end;

    // Cards with a part. Rows 1 to 5; the caller's record goes in as Page.RunModal(Id, Row), value used. The card
    // closes on row 4 when the given row itself is deleted, and on the given row when the test went to row 1 first.
    [Test]
    [HandlerFunctions('H_Part')]
    procedure CardWithListPart()
    begin
        CheckPart('List', 3, 'none', 'a', 'o 3;Ec 4:7c4;a LookupCancel;g 4:7c4;');
        CheckPart('List', 3, 'none', 'r', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        CheckPart('List', 3, 'g1', 'a', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        CheckPart('List', 3, 'g1', 'r', 'o 3;Ec 3:7c4;a LookupCancel;g 3:7c4;');
        CheckPart('List', 5, 'none', 'a', 'o 5;Ec 4:7c4;a LookupCancel;g 4:7c4;');
        CheckPart('List', 5, 'g1', 'a', 'o 5;Ec 5:7c4;a LookupCancel;g 5:7c4;');
    end;

    [Test]
    [HandlerFunctions('H_QuietPart')]
    procedure CardWithListPartWithoutSubscribers()
    begin
        CheckPart('QuietList', 3, 'none', 'a', 'o 3;a LookupCancel;g 4:7c4;');
        CheckPart('QuietList', 3, 'none', 'r', 'o 3;a LookupCancel;g 3:7c4;');
        CheckPart('QuietList', 3, 'g1', 'a', 'o 3;a LookupCancel;g 3:7c4;');
        CheckPart('QuietList', 3, 'g1', 'r', 'o 3;a LookupCancel;g 3:7c4;');
        CheckPart('QuietList', 5, 'none', 'a', 'o 5;a LookupCancel;g 4:7c4;');
        CheckPart('QuietList', 5, 'g1', 'a', 'o 5;a LookupCancel;g 5:7c4;');
    end;

    [Test]
    [HandlerFunctions('H_CPart')]
    procedure CardWithCardPartLastRow()
    begin
        CheckPart('Card', 5, 'none', 'a', 'o 5;Ec 4:7c4;a LookupCancel;g 4:7c4;');
        CheckPart('Card', 5, 'g1', 'a', 'o 5;Ec 5:7c4;a LookupCancel;g 5:7c4;');
    end;

    [Test]
    [HandlerFunctions('H_QuietCardPart')]
    procedure CardWithCardPartWithoutSubscribers()
    begin
        CheckPart('QuietCard', 3, 'none', 'a', 'o 3;a LookupCancel;g 4:7c4;');
        CheckPart('QuietCard', 3, 'none', 'r', 'o 3;a LookupCancel;g 3:7c4;');
        CheckPart('QuietCard', 3, 'g1', 'a', 'o 3;a LookupCancel;g 3:7c4;');
        CheckPart('QuietCard', 3, 'g1', 'r', 'o 3;a LookupCancel;g 3:7c4;');
        CheckPart('QuietCard', 5, 'none', 'a', 'o 5;a LookupCancel;g 4:7c4;');
        CheckPart('QuietCard', 5, 'g1', 'a', 'o 5;a LookupCancel;g 5:7c4;');
    end;

    // A Page variable with SetRecord over a temporary source: the card keeps the deleted row, or the given one.
    [Test]
    [HandlerFunctions('H_TempPart')]
    procedure TemporaryCardWithListPart()
    begin
        CheckPart('TempList', 3, 'none', 'a', 'o 3;a OK;g 3:7c5;');
        CheckPart('TempList', 3, 'none', 'r', 'o 3;a OK;g 3:7c5;');
        CheckPart('TempList', 3, 'g1', 'a', 'o 3;a OK;g 3:7c5;');
        CheckPart('TempList', 3, 'g1', 'r', 'o 3;a OK;g 3:7c5;');
        CheckPart('TempList', 5, 'none', 'a', 'o 5;a OK;g 5:7c5;');
        CheckPart('TempList', 5, 'g1', 'a', 'o 5;a OK;g 5:7c5;');
    end;

    local procedure CheckPart(How: Text; Given: Integer; NewPre: Text; NewAct: Text; Expected: Text)
    var
        Row: Record "GVR_Row";
        Got: Record "GVR_Row";
        TempCard: Page "GVR_Temp Part";
    begin
        Pre := NewPre;
        Act := NewAct;
        T.Start(5);
        Row.Get(Given);
        case How of
            'List':
                T.Add('a ' + Format(Page.RunModal(Page::"GVR_With Part", Row)));
            'QuietList':
                T.Add('a ' + Format(Page.RunModal(Page::"GVR_Quiet Part", Row)));
            'Card':
                T.Add('a ' + Format(Page.RunModal(Page::"GVR_With Card Part", Row)));
            'QuietCard':
                T.Add('a ' + Format(Page.RunModal(Page::"GVR_Quiet Card Part", Row)));
            'TempList':
                begin
                    TempCard.SetRecord(Row);
                    T.Add('a ' + Format(TempCard.RunModal()));
                    TempCard.GetRecord(Got);
                end;
        end;
        if How = 'TempList' then
            T.Add('g ' + T.State(Got))
        else
            T.Add('g ' + T.State(Row));
        Assert.AreEqual(Expected, T.Take(), How + ' ' + Format(Given) + ' ' + NewPre + ' ' + NewAct);
    end;

    [ModalPageHandler]
    procedure H_QuietPart(var P: TestPage "GVR_Quiet Part")
    begin
        T.Add('o ' + P.IdCtl.Value);
        if Pre = 'g1' then
            P.GoToKey(1);
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [ModalPageHandler]
    procedure H_QuietCardPart(var P: TestPage "GVR_Quiet Card Part")
    begin
        T.Add('o ' + P.IdCtl.Value);
        if Pre = 'g1' then
            P.GoToKey(1);
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [ModalPageHandler]
    procedure H_TempPart(var P: TestPage "GVR_Temp Part")
    begin
        T.Add('o ' + P.IdCtl.Value);
        if Pre = 'g1' then
            P.GoToKey(1);
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    local procedure CheckMore(How: Text; NewPre: Text; NewAct: Text; Expected: Text)
    var
        Row: Record "GVR_Row";
        Got: Record "GVR_Row";
        Card: Page "GVR_Db";
        CardPartPage: Page "GVR_With Card Part";
        AskPage: Page "GVR_Asks";
        Trapped: TestPage "GVR_Db";
        Asked: TestPage "GVR_Asks";
        Rows: Integer;
    begin
        Kind := How;
        Pre := NewPre;
        Act := NewAct;
        Rows := 5;
        if How.StartsWith('Keep') then
            Rows := 3;
        T.Start(Rows);
        if How.Contains('Blank') then begin
            if not How.StartsWith('No') then
                Row.Insert();
        end else
            if How.StartsWith('Keep') then
                Row.Get(1)
            else
                Row.Get(3);
        case How of
            'CPart':
                begin
                    CardPartPage.SetRecord(Row);
                    T.Add('a ' + Format(CardPartPage.RunModal()));
                    CardPartPage.GetRecord(Got);
                end;
            'CPartStatic':
                T.Add('a ' + Format(Page.RunModal(Page::"GVR_With Card Part", Row)));
            'Keep', 'BlankVar', 'NoBlankVar':
                begin
                    Card.SetRecord(Row);
                    T.Add('a ' + Format(Card.RunModal()));
                    Card.GetRecord(Got);
                end;
            'KeepStatic', 'Blank', 'NoBlank':
                T.Add('a ' + Format(Page.RunModal(Page::"GVR_Db", Row)));
            'AskTrap', 'AskTrapLook', 'AskTrapRec', 'AskTrapLookRec':
                begin
                    if How.Contains('Look') then
                        AskPage.LookupMode(true);
                    if How.EndsWith('Rec') then
                        AskPage.SetRecord(Row);
                    Asked.Trap();
                    AskPage.Run();
                    DoAsk(Asked);
                end;
            'Ask', 'AskLook', 'AskRec', 'AskLookRec':
                begin
                    if How.Contains('Look') then
                        AskPage.LookupMode(true);
                    if How.EndsWith('Rec') then
                        AskPage.SetRecord(Row);
                    T.Add('a ' + Format(AskPage.RunModal()));
                    AskPage.GetRecord(Got);
                end;
            'Hnd', 'GoneHnd':
                Page.Run(Page::"GVR_Db", Row);
            'HndVar', 'GoneHndVar', 'HndLook':
                begin
                    if How = 'HndLook' then
                        Card.LookupMode(true);
                    Card.SetRecord(Row);
                    Card.Run();
                    Card.GetRecord(Got);
                end;
            'BlankTrap', 'NoBlankTrap':
                begin
                    Trapped.Trap();
                    Page.Run(Page::"GVR_Db", Row);
                    DoDb(Trapped);
                end;
        end;
        case How of
            'CPartStatic', 'KeepStatic', 'Blank', 'NoBlank', 'Hnd', 'GoneHnd', 'BlankTrap', 'NoBlankTrap':
                T.Add('g ' + T.State(Row));
            else
                T.Add('g ' + T.State(Got));
        end;
        Assert.AreEqual(Expected, T.Take(), How + ' ' + NewPre + ' ' + NewAct);
    end;

    // A card that reads rows, run with Page.Run and answered by a PageHandler.
    local procedure ReadRun(PageKind: Text; NewAct: Text; Rows: Integer; Given: Integer; GoTo: Integer; Expected: Text)
    var
        Row: Record "GVR_Row";
    begin
        Act := NewAct;
        Target := GoTo;
        T.Start(Rows);
        Row.Get(Given);
        if PageKind = 'D' then
            Page.Run(Page::"GVR_Read", Row)
        else
            Page.Run(Page::"GVR_Read Quiet", Row);
        T.Add('g ' + T.State(Row));
        T.Add('db ' + T.Stored());
        Assert.AreEqual(Expected, T.Take(), StrSubstNo('%1 %2 %3.%4.%5', PageKind, NewAct, Rows, Given, GoTo));
    end;

    local procedure DoAsk(var P: TestPage "GVR_Asks")
    begin
        T.Add('o ' + P.IdCtl.Value);
        if Pre = 'g1' then
            P.GoToKey(1);
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [ModalPageHandler]
    procedure H_CPart(var P: TestPage "GVR_With Card Part")
    begin
        T.Add('o ' + P.IdCtl.Value);
        if Pre = 'g1' then
            P.GoToKey(1);
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Keep(var P: TestPage "GVR_Db")
    var
        Shown: Text;
    begin
        T.Add('o ' + P.IdCtl.Value);
        P.GoToKey(2);
        if Pre = 'next' then
            P.Next();
        if Pre = 'read' then
            Shown := P.IdCtl.Value;
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Asks(var P: TestPage "GVR_Asks")
    begin
        DoAsk(P);
    end;

    [PageHandler]
    procedure H_Page(var P: TestPage "GVR_Db")
    begin
        DoDb(P);
    end;

    [PageHandler]
    procedure H_PageRead(var P: TestPage "GVR_Read")
    begin
        if Target <> 0 then
            P.GoToKey(Target);
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [PageHandler]
    procedure H_PageReadQuiet(var P: TestPage "GVR_Read Quiet")
    begin
        if Target <> 0 then
            P.GoToKey(Target);
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    local procedure Check(How: Text; NewPre: Text; NewAct: Text; Expected: Text)
    var
        Row: Record "GVR_Row";
        TempRow: Record "GVR_Row" temporary;
        View: Record "GVR_Row";
        Got: Record "GVR_Row";
        Card: Page "GVR_Db";
        Mover: Page "GVR_Move";
        Src: Page "GVR_Temp";
        DocPage: Page "GVR_Doc";
        QuietPage: Page "GVR_Quiet";
        PartPage: Page "GVR_With Part";
        NarrowPage: Page "GVR_Narrow";
        Trapped: TestPage "GVR_Db";
    begin
        Kind := How;
        Pre := NewPre;
        Act := NewAct;
        T.Start(5);
        Row.Get(3);
        TempRow.Id := 3;
        if How.Contains('mp9') then
            TempRow.Id := 9;
        TempRow.Num := 70;
        TempRow.Insert();
        case How of
            'New9':
                Row.Id := 9;
            'RecFilter', 'RecFilterStatic':
                Row.SetRange(Id, 1, 4);
            'ViewOut':
                View.SetRange(Id, 1, 2);
            'ViewIn':
                View.SetRange(Id, 1, 4);
        end;
        case How of
            'Static', 'GoneStatic', 'RecFilterStatic':
                T.Add('a ' + Format(Page.RunModal(Page::"GVR_Db", Row)));
            'Stmt':
                Page.RunModal(Page::"GVR_Db", Row);
            'MvStatic':
                T.Add('a ' + Format(Page.RunModal(Page::"GVR_Move", Row)));
            'DocStatic':
                T.Add('a ' + Format(Page.RunModal(Page::"GVR_Doc", Row)));
            'QuietStatic':
                T.Add('a ' + Format(Page.RunModal(Page::"GVR_Quiet", Row)));
            'PartStatic':
                T.Add('a ' + Format(Page.RunModal(Page::"GVR_With Part", Row)));
            'Tmp3Static', 'Tmp9Static':
                T.Add('a ' + Format(Page.RunModal(Page::"GVR_Db", TempRow)));
            'Trap':
                begin
                    Trapped.Trap();
                    Page.Run(Page::"GVR_Db", Row);
                    DoDb(Trapped);
                end;
            'TrapVar':
                begin
                    Trapped.Trap();
                    Card.SetRecord(Row);
                    Card.Run();
                    DoDb(Trapped);
                end;
            'MvVar', 'MvLook':
                begin
                    if How = 'MvLook' then
                        Mover.LookupMode(true);
                    Mover.SetRecord(Row);
                    T.Add('a ' + Format(Mover.RunModal()));
                    Mover.GetRecord(Got);
                end;
            'SrcDb', 'SrcTmp3', 'SrcTmp9':
                begin
                    if How = 'SrcDb' then
                        Src.SetRecord(Row)
                    else
                        Src.SetRecord(TempRow);
                    T.Add('a ' + Format(Src.RunModal()));
                    Src.GetRecord(Got);
                end;
            'Doc':
                begin
                    DocPage.SetRecord(Row);
                    T.Add('a ' + Format(DocPage.RunModal()));
                    DocPage.GetRecord(Got);
                end;
            'Quiet':
                begin
                    QuietPage.SetRecord(Row);
                    T.Add('a ' + Format(QuietPage.RunModal()));
                    QuietPage.GetRecord(Got);
                end;
            'Part':
                begin
                    PartPage.SetRecord(Row);
                    T.Add('a ' + Format(PartPage.RunModal()));
                    PartPage.GetRecord(Got);
                end;
            'Narrow':
                begin
                    NarrowPage.SetRecord(Row);
                    T.Add('a ' + Format(NarrowPage.RunModal()));
                    NarrowPage.GetRecord(Got);
                end;
            else begin
                if How.StartsWith('Look') then
                    Card.LookupMode(true);
                if How in ['ViewOut', 'ViewIn'] then
                    Card.SetTableView(View);
                if How in ['Tmp3Var', 'Tmp9Var'] then
                    Card.SetRecord(TempRow)
                else
                    if How <> 'Look' then
                        Card.SetRecord(Row);
                T.Add('a ' + Format(Card.RunModal()));
                Card.GetRecord(Got);
            end;
        end;
        case How of
            'Static', 'Stmt', 'MvStatic', 'GoneStatic', 'RecFilterStatic', 'DocStatic', 'QuietStatic', 'PartStatic':
                T.Add('g ' + T.State(Row));
            'Tmp3Static', 'Tmp9Static':
                T.Add('g ' + T.State(TempRow));
            else
                T.Add('g ' + T.State(Got));
        end;
        Assert.AreEqual(Expected, T.Take(), How + ' ' + NewPre + ' ' + NewAct);
    end;

    local procedure Read(PageKind: Text; NewAct: Text; OpenMove: Text; Rows: Integer; Given: Integer; GoTo: Integer; Expected: Text)
    var
        Row: Record "GVR_Row";
        Got: Record "GVR_Row";
        WithSubs: Page "GVR_Read";
        NoSubs: Page "GVR_Read Quiet";
    begin
        Act := NewAct;
        Target := GoTo;
        T.Start(Rows);
        T.MoveOnOpen(OpenMove);
        Row.Get(Given);
        if PageKind = 'D' then begin
            WithSubs.SetRecord(Row);
            T.Add('a ' + Format(WithSubs.RunModal()));
            T.Add('n ' + WithSubs.Now());
            WithSubs.GetRecord(Got);
        end else begin
            NoSubs.SetRecord(Row);
            T.Add('a ' + Format(NoSubs.RunModal()));
            T.Add('n ' + NoSubs.Now());
            NoSubs.GetRecord(Got);
        end;
        T.Add('g ' + T.State(Got));
        T.Add('db ' + T.Stored());
        Assert.AreEqual(Expected, T.Take(), StrSubstNo('%1 %2 %3 %4.%5.%6', PageKind, NewAct, OpenMove, Rows, Given, GoTo));
    end;

    local procedure DoDb(var P: TestPage "GVR_Db")
    var
        Row: Record "GVR_Row";
        Shown: Text;
    begin
        T.Add('o ' + P.IdCtl.Value);
        case Pre of
            'sv':
                P.NumCtl.SetValue(8);
            'ae':
                P.NumCtl.AssertEquals(P.NumCtl.Value);
            'rd':
                Shown := P.NumCtl.Value;
            'ed':
                if P.Editable() and P.NumCtl.Editable() then;
            'cap':
                Shown := P.Caption() + P.NumCtl.Caption();
            'g1':
                P.GoToKey(1);
            'svg1':
                begin
                    P.NumCtl.SetValue(8);
                    P.GoToKey(1);
                end;
            'g1g3':
                begin
                    P.GoToKey(1);
                    P.GoToKey(3);
                end;
            'next':
                P.Next();
            'g3':
                P.GoToKey(3);
            'prev2':
                begin
                    P.Previous();
                    P.Previous();
                end;
            'first':
                P.First();
            'last':
                P.Last();
            'rec1':
                begin
                    Row.Id := 1;
                    P.GoToRecord(Row);
                end;
            'ff1':
                P.FindFirstField(P.IdCtl, 1);
            'g1ae':
                begin
                    P.GoToKey(1);
                    P.NumCtl.AssertEquals(7);
                end;
            'g1sv':
                begin
                    P.GoToKey(1);
                    P.NumCtl.SetValue(8);
                end;
            'g1rd':
                begin
                    P.GoToKey(1);
                    Shown := P.NumCtl.Value;
                end;
            'g1ed':
                begin
                    P.GoToKey(1);
                    if P.NumCtl.Editable() then;
                end;
        end;
        if Kind.StartsWith('Gone') then begin
            Row.Get(3);
            Row.Delete();
        end;
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Db(var P: TestPage "GVR_Db")
    begin
        DoDb(P);
    end;

    [ModalPageHandler]
    procedure H_Move(var P: TestPage "GVR_Move")
    begin
        T.Add('o ' + P.IdCtl.Value);
        if Pre = 'g1' then
            P.GoToKey(1);
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Temp(var P: TestPage "GVR_Temp")
    begin
        T.Add('o ' + P.IdCtl.Value);
        if Pre = 'g1' then
            P.GoToKey(1);
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Doc(var P: TestPage "GVR_Doc")
    begin
        T.Add('o ' + P.IdCtl.Value);
        if Pre = 'g1' then
            P.GoToKey(1);
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Quiet(var P: TestPage "GVR_Quiet")
    begin
        T.Add('o ' + P.IdCtl.Value);
        if Pre = 'g1' then
            P.GoToKey(1);
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Part(var P: TestPage "GVR_With Part")
    begin
        T.Add('o ' + P.IdCtl.Value);
        if Pre = 'g1' then
            P.GoToKey(1);
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Narrow(var P: TestPage "GVR_Narrow")
    begin
        T.Add('o ' + P.IdCtl.Value);
        if Pre = 'g1' then
            P.GoToKey(1);
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [ModalPageHandler]
    procedure H_Read(var P: TestPage "GVR_Read")
    begin
        if Target <> 0 then
            P.GoToKey(Target);
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;

    [ModalPageHandler]
    procedure H_ReadQuiet(var P: TestPage "GVR_Read Quiet")
    begin
        if Target <> 0 then
            P.GoToKey(Target);
        if Act = 'a' then
            P.DelA.Invoke()
        else
            P.DelR.Invoke();
    end;
}
