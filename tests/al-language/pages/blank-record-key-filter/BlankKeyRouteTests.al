// The blank record of a list over a filtered view without rows (InsertAllowed=false), by route, page type and relation: what an
// error of its landing does to OpenEdit and to an open that is the asserterror statement itself, the same on a Worksheet and a
// ListPlus, GoToKey of a row stored after the open, and a missed relation that names a part of the related key by const().
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Log: 'D', 'L' OnValidate of a key field, 'N' OnNewRecord, 'C' OnAfterGetCurrRecord, 'G' OnAfterGetRecord, each with
// (Rec<xRec); 'o[code]' the last error after the open; ' q=' Rec in OnQueryClosePage; '!code:text' the error that ended the open.
codeunit 97783 "BKO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BKO Log";
        Assert: Codeunit Assert;
        Item: Record "BKO Item";
        Collected: Text;

    local procedure Start()
    begin
        Item.Reset();
        Item.DeleteAll();
        Commit();
        Clear(Item);
        Log.Reset();
        ClearLastError();
    end;

    local procedure LogTheEnd()
    begin
        if GetLastErrorText() <> 'END' then
            Log.Add(' !' + GetLastErrorCode() + ':' + CopyStr(GetLastErrorText(), 1, 60));
    end;

    local procedure LogOpen()
    begin
        Log.Add(' o[' + GetLastErrorCode() + ']');
    end;

    // Target: 1 List, 2 Worksheet, 3 ListPlus.
    local procedure OpenEditOf(Target: Integer)
    var
        L: TestPage "BKO List";
        S: TestPage "BKO Sheet";
        P: TestPage "BKO Plus";
    begin
        case Target of
            1:
                begin
                    L.OpenEdit();
                    LogOpen();
                    L.Close();
                end;
            2:
                begin
                    S.OpenEdit();
                    LogOpen();
                    S.Close();
                end;
            3:
                begin
                    P.OpenEdit();
                    LogOpen();
                    P.Close();
                end;
        end;
        Error('END');
    end;

    local procedure TrapOf(Target: Integer)
    var
        L: TestPage "BKO List";
        S: TestPage "BKO Sheet";
        P: TestPage "BKO Plus";
    begin
        case Target of
            1:
                begin
                    L.Trap();
                    Page.Run(Page::"BKO List", Item);
                    LogOpen();
                    L.Close();
                end;
            2:
                begin
                    S.Trap();
                    Page.Run(Page::"BKO Sheet", Item);
                    LogOpen();
                    S.Close();
                end;
            3:
                begin
                    P.Trap();
                    Page.Run(Page::"BKO Plus", Item);
                    LogOpen();
                    P.Close();
                end;
        end;
        Error('END');
    end;

    local procedure RunOf(PageNo: Integer; Modal: Boolean)
    begin
        if Modal then
            Page.RunModal(PageNo, Item)
        else
            Page.Run(PageNo, Item);
        Error('END');
    end;

    // The open is in a procedure that the asserterror body calls.
    local procedure OpenEditCalled(Target: Integer; Point: Text; Kind: Integer)
    begin
        Start();
        Log.SetFilterOnOpen();
        Log.FailAt(Point, Kind);
        Log.Add(Format(Kind) + ':');
        asserterror OpenEditOf(Target);
        LogTheEnd();
        Log.Add('; ');
        Collected += Log.Get();
    end;

    // The open is the asserterror statement itself.
    local procedure OpenEditDirect(Target: Integer; Point: Text; Kind: Integer)
    var
        L: TestPage "BKO List";
        S: TestPage "BKO Sheet";
        P: TestPage "BKO Plus";
    begin
        Start();
        Log.SetFilterOnOpen();
        Log.FailAt(Point, Kind);
        Log.Add(Format(Kind) + ':');
        case Target of
            1:
                asserterror L.OpenEdit();
            2:
                asserterror S.OpenEdit();
            3:
                asserterror P.OpenEdit();
        end;
        LogTheEnd();
        Log.Add('; ');
        Collected += Log.Get();
    end;

    local procedure TrapDirect(Target: Integer; Point: Text; Kind: Integer)
    var
        L: TestPage "BKO List";
        S: TestPage "BKO Sheet";
        P: TestPage "BKO Plus";
    begin
        Start();
        Item.SetRange("Doc No.", 'D');
        Log.FailAt(Point, Kind);
        Log.Add(Format(Kind) + ':');
        case Target of
            1:
                begin
                    L.Trap();
                    asserterror Page.Run(Page::"BKO List", Item);
                end;
            2:
                begin
                    S.Trap();
                    asserterror Page.Run(Page::"BKO Sheet", Item);
                end;
            3:
                begin
                    P.Trap();
                    asserterror Page.Run(Page::"BKO Plus", Item);
                end;
        end;
        LogTheEnd();
        Log.Add('; ');
        Collected += Log.Get();
    end;

    // Route: 1 RunModal, 2 Page.Run, 3 trap.
    local procedure RunCalled(Target: Integer; Route: Integer; Point: Text; Kind: Integer)
    begin
        Start();
        Item.SetRange("Doc No.", 'D');
        Log.FailAt(Point, Kind);
        Log.Add(Format(Kind) + ':');
        if Route = 3 then
            asserterror TrapOf(Target)
        else
            asserterror RunOf(Page::"BKO List" + Target - 1, Route = 1);
        LogTheEnd();
        Log.Add('; ');
        Collected += Log.Get();
    end;

    local procedure RunCalledWithEachKind(Target: Integer; Route: Integer; Point: Text)
    begin
        RunCalled(Target, Route, Point, 0);
        RunCalled(Target, Route, Point, 1);
        RunCalled(Target, Route, Point, 2);
        RunCalled(Target, Route, Point, 4);
        RunCalled(Target, Route, Point, 7);
        RunCalled(Target, Route, Point, 8);
        RunCalled(Target, Route, Point, 9);
    end;

    // BC keeps the globals of the codeunit between its tests, so the collected text starts again here.
    local procedure Check(Expected: Text; What: Text)
    var
        Actual: Text;
    begin
        Actual := Collected;
        Collected := '';
        Assert.AreEqual(Expected, Actual, What);
    end;

    [ModalPageHandler]
    procedure SheetModalHandler(var P: TestPage "BKO Sheet")
    begin
        LogOpen();
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure SheetRunHandler(var P: TestPage "BKO Sheet")
    begin
        LogOpen();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PlusModalHandler(var P: TestPage "BKO Plus")
    begin
        LogOpen();
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure PlusRunHandler(var P: TestPage "BKO Plus")
    begin
        LogOpen();
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure ListRunHandler(var P: TestPage "BKO List")
    begin
        LogOpen();
        P.OK().Invoke();
    end;

    [Test]
    procedure OpenEditCalledPageEnds()
    var
        Kind: Integer;
    begin
        for Kind := 2 to 6 do
            OpenEditCalled(1, 'N', Kind);
        Check('2:D(D,0,0<,0,0)N(D,0,0<,0,0) !FormAbort:TestField:Page BKO List has to close.; 3:D(D,0,0<,0,0)N(D,0,0<,0,0) !FormAbort:TestField:Page BKO List has to close.; 4:D(D,0,0<,0,0)N(D,0,0<,0,0) !FormAbort:AL:Page BKO List has to close.; 5:D(D,0,0<,0,0)N(D,0,0<,0,0) !FormAbort:AL:Page BKO List has to close.; 6:D(D,0,0<,0,0)N(D,0,0<,0,0) !FormAbort:AL:Page BKO List has to close.; ','OpenEdit in a called procedure');
    end;

    [Test]
    procedure OpenEditDirectPageEnds()
    var
        Kind: Integer;
    begin
        for Kind := 2 to 6 do
            OpenEditDirect(1, 'N', Kind);
        Check('2:D(D,0,0<,0,0)N(D,0,0<,0,0) !TestField:TargetInvocation:Other must have a value in BKO Item: Doc No.=D, Line No.=0. ; 3:D(D,0,0<,0,0)N(D,0,0<,0,0) !TestField:TargetInvocation:Other must be equal to ''Z''  in BKO Item: Doc No.=D, Line No.; 4:D(D,0,0<,0,0)N(D,0,0<,0,0) !AL:TargetInvocation:Attempted to divide by zero.; 5:D(D,0,0<,0,0)N(D,0,0<,0,0) !AL:TargetInvocation:Arithmetic operation resulted in an overflow.; 6:D(D,0,0<,0,0)N(D,0,0<,0,0) !AL:TargetInvocation:You tried to invoke the CodeUnit object with the ID 1999999 ; ','asserterror P.OpenEdit()');
    end;

    [Test]
    procedure OpenEditCalledOtherCodes()
    begin
        OpenEditCalled(1, 'N', 0);
        OpenEditCalled(1, 'N', 1);
        OpenEditCalled(1, 'N', 7);
        OpenEditCalled(1, 'N', 8);
        OpenEditCalled(1, 'N', 9);
        Check('0:D(D,0,0<,0,0)N(D,0,0<,0,0) o[Dialog:TargetInvocation] q=D,0,0; 1:D(D,0,0<,0,0)N(D,0,0<,0,0) o[DB:RecordNotFound] q=D,0,0; 7:D(D,0,0<,0,0)N(D,0,0<,0,0) !Evaluate:TargetInvocation:The value "x" can''t be evaluated into type Integer.; 8:D(D,0,0<,0,0)N(D,0,0<,0,0) !DB:RecordExists:The record in table BKO Mark already exists. Identification ; 9:D(D,0,0<,0,0)N(D,0,0<,0,0) !NCLCSRTS:TableErrorStr:Other is bad in BKO Item Doc No.=''D'',Line No.=''0''.; ','OpenEdit in a called procedure');
    end;

    [Test]
    procedure OpenEditDirectOtherCodes()
    begin
        OpenEditDirect(1, 'N', 7);
        OpenEditDirect(1, 'N', 8);
        OpenEditDirect(1, 'N', 9);
        Check('7:D(D,0,0<,0,0)N(D,0,0<,0,0) !Evaluate:TargetInvocation:The value "x" can''t be evaluated into type Integer.; 8:D(D,0,0<,0,0)N(D,0,0<,0,0) !DB:RecordExists:The record in table BKO Mark already exists. Identification ; 9:D(D,0,0<,0,0)N(D,0,0<,0,0) !NCLCSRTS:TableErrorStr:Other is bad in BKO Item Doc No.=''D'',Line No.=''0''.; ','asserterror P.OpenEdit()');
    end;

    [Test]
    procedure OpenEditOtherRaisePoints()
    begin
        OpenEditCalled(1, 'D', 2);
        OpenEditCalled(1, 'C', 2);
        OpenEditDirect(1, 'D', 2);
        OpenEditDirect(1, 'C', 2);
        Check('2:D(D,0,0<,0,0) !FormAbort:TestField:Page BKO List has to close.; 2:D(D,0,0<,0,0)N(D,0,0<,0,0)C(D,0,0<D,0,0) !FormAbort:TestField:Page BKO List has to close.; 2:D(D,0,0<,0,0) !TestField:TargetInvocation:Other must have a value in BKO Item: Doc No.=D, Line No.=0. ; 2:D(D,0,0<,0,0)N(D,0,0<,0,0)C(D,0,0<D,0,0) !TestField:TargetInvocation:Other must have a value in BKO Item: Doc No.=D, Line No.=0. ; ', 'OnValidate and OnAfterGetCurrRecord');
    end;

    [Test]
    procedure OpenEditOfWorksheetAndListPlusPageEnds()
    begin
        OpenEditCalled(2, 'N', 2);
        OpenEditCalled(2, 'N', 4);
        OpenEditDirect(2, 'N', 2);
        OpenEditDirect(2, 'N', 4);
        OpenEditCalled(3, 'N', 2);
        OpenEditCalled(3, 'N', 4);
        OpenEditDirect(3, 'N', 2);
        OpenEditDirect(3, 'N', 4);
        Check('2:D(D,0,0<,0,0)N(D,0,0<,0,0) !FormAbort:TestField:Page BKO Sheet has to close.; 4:D(D,0,0<,0,0)N(D,0,0<,0,0) !FormAbort:AL:Page BKO Sheet has to close.; 2:D(D,0,0<,0,0)N(D,0,0<,0,0) !TestField:TargetInvocation:Other must have a value in BKO Item: Doc No.=D, Line No.=0. ; 4:D(D,0,0<,0,0)N(D,0,0<,0,0) !AL:TargetInvocation:Attempted to divide by zero.; 2:D(D,0,0<,0,0)N(D,0,0<,0,0) !FormAbort:TestField:Page BKO Plus has to close.; 4:D(D,0,0<,0,0)N(D,0,0<,0,0) !FormAbort:AL:Page BKO Plus has to close.; 2:D(D,0,0<,0,0)N(D,0,0<,0,0) !TestField:TargetInvocation:Other must have a value in BKO Item: Doc No.=D, Line No.=0. ; 4:D(D,0,0<,0,0)N(D,0,0<,0,0) !AL:TargetInvocation:Attempted to divide by zero.; ', 'Worksheet, then ListPlus');
    end;

    [Test]
    procedure TrappedRunDirectPageEnds()
    begin
        TrapDirect(1, 'N', 2);
        TrapDirect(1, 'N', 4);
        TrapDirect(1, 'N', 6);
        TrapDirect(1, 'N', 7);
        TrapDirect(1, 'N', 8);
        TrapDirect(2, 'N', 2);
        TrapDirect(3, 'N', 2);
        Check('2:D(D,0,0<,0,0)N(D,0,0<,0,0) !TestField:TargetInvocation:Other must have a value in BKO Item: Doc No.=D, Line No.=0. ; 4:D(D,0,0<,0,0)N(D,0,0<,0,0) !AL:TargetInvocation:Attempted to divide by zero.; 6:D(D,0,0<,0,0)N(D,0,0<,0,0) !AL:TargetInvocation:You tried to invoke the CodeUnit object with the ID 1999999 ; 7:D(D,0,0<,0,0)N(D,0,0<,0,0) !Evaluate:TargetInvocation:The value "x" can''t be evaluated into type Integer.; 8:D(D,0,0<,0,0)N(D,0,0<,0,0) !DB:RecordExists:The record in table BKO Mark already exists. Identification ; 2:D(D,0,0<,0,0)N(D,0,0<,0,0) !TestField:TargetInvocation:Other must have a value in BKO Item: Doc No.=D, Line No.=0. ; 2:D(D,0,0<,0,0)N(D,0,0<,0,0) !TestField:TargetInvocation:Other must have a value in BKO Item: Doc No.=D, Line No.=0. ; ', 'asserterror Page.Run() with a trapped page');
    end;

    [Test]
    [HandlerFunctions('ListRunHandler')]
    procedure RunDirectPageEnds()
    var
        Kind: Integer;
    begin
        RunCalled(1, 2, 'N', 0);
        for Kind := 2 to 6 do begin
            Start();
            Item.SetRange("Doc No.", 'D');
            Log.FailAt('N', Kind);
            Log.Add(Format(Kind) + ':');
            asserterror Page.Run(Page::"BKO List", Item);
            LogTheEnd();
            Log.Add('; ');
            Collected += Log.Get();
        end;
        Check('0:D(D,0,0<,0,0)N(D,0,0<,0,0) o[Dialog:TargetInvocation] q=D,0,0; 2:D(D,0,0<,0,0)N(D,0,0<,0,0) !TestField:TargetInvocation:Other must have a value in BKO Item: Doc No.=D, Line No.=0. ; 3:D(D,0,0<,0,0)N(D,0,0<,0,0) !TestField:TargetInvocation:Other must be equal to ''Z''  in BKO Item: Doc No.=D, Line No.; 4:D(D,0,0<,0,0)N(D,0,0<,0,0) !AL:TargetInvocation:Attempted to divide by zero.; 5:D(D,0,0<,0,0)N(D,0,0<,0,0) !AL:TargetInvocation:Arithmetic operation resulted in an overflow.; 6:D(D,0,0<,0,0)N(D,0,0<,0,0) !AL:TargetInvocation:You tried to invoke the CodeUnit object with the ID 1999999 ; ', 'asserterror Page.Run()');
    end;

    [Test]
    [HandlerFunctions('SheetModalHandler')]
    procedure WorksheetTakesTheValues()
    begin
        RunCalled(2, 1, '', 0);
        Start();
        Item.SetRange("Doc No.", 'D');
        Item.SetRange("Line No.", 7);
        asserterror RunOf(Page::"BKO Sheet", true);
        LogTheEnd();
        Collected += Log.Get() + '; ';
        Start();
        Item.SetRange("Line No.", 7);
        asserterror RunOf(Page::"BKO Sheet", true);
        LogTheEnd();
        Collected += Log.Get() + '; ';
        Start();
        Item.SetRange("Doc No.", 'A', 'M');
        asserterror RunOf(Page::"BKO Sheet", true);
        LogTheEnd();
        Collected += Log.Get();
        Check('0:D(D,0,0<,0,0)N(D,0,0<,0,0)C(D,0,0<D,0,0) o[] q=D,0,0; D(D,7,0<,0,0)L(D,7,0<,0,0)N(D,7,0<,0,0)C(D,7,0<D,7,0) o[] q=D,7,0; L(,7,0<,0,0)N(,7,0<,0,0)C(,7,0<,7,0) o[] q=,7,0; N(,0,0<,0,0)C(,0,0<,0,0) o[] q=,0,0', 'One value, two values, an Integer value, a range');
    end;

    [Test]
    procedure WorksheetVariantsTakeTheValues()
    var
        All: TestPage "BKO Sheet All";
        Denied: TestPage "BKO Sheet Denied";
    begin
        Start();
        Item.SetRange("Doc No.", 'D');
        Item.SetRange(Flag, true);
        All.Trap();
        Page.Run(Page::"BKO Sheet All", Item);
        All.Close();
        Collected += Log.Get() + '; ';
        Start();
        Item.SetRange("Doc No.", 'D');
        Item.SetRange(Flag, true);
        Denied.Trap();
        Page.Run(Page::"BKO Sheet Denied", Item);
        Denied.Close();
        Collected += Log.Get();
        Check('D(D,0,1<,0,0)N(D,0,1<,0,0); D(D,0,0<,0,0)N(D,0,0<,0,0)', 'PopulateAllFields, then a repeater that is not editable');
    end;

    [Test]
    [HandlerFunctions('SheetModalHandler')]
    procedure WorksheetErrorsUnderRunModal()
    begin
        RunCalledWithEachKind(2, 1, 'N');
        Check('0:D(D,0,0<,0,0)N(D,0,0<,0,0) o[Dialog:TargetInvocation] q=D,0,0; 1:D(D,0,0<,0,0)N(D,0,0<,0,0) o[DB:RecordNotFound] q=D,0,0; 2:D(D,0,0<,0,0)N(D,0,0<,0,0) !ClientPageAbort:FormAbort:Other must have a value in BKO Item: Doc No.=D, Line No.=0. ; 4:D(D,0,0<,0,0)N(D,0,0<,0,0) !ClientPageAbort:FormAbort:Attempted to divide by zero.; 7:D(D,0,0<,0,0)N(D,0,0<,0,0) !Evaluate:TargetInvocation:The value "x" can''t be evaluated into type Integer.; 8:D(D,0,0<,0,0)N(D,0,0<,0,0) !DB:RecordExists:The record in table BKO Mark already exists. Identification ; 9:D(D,0,0<,0,0)N(D,0,0<,0,0) !NCLCSRTS:TableErrorStr:Other is bad in BKO Item Doc No.=''D'',Line No.=''0''.; ','OnNewRecord');
    end;

    [Test]
    [HandlerFunctions('SheetModalHandler')]
    procedure WorksheetValidationErrorsUnderRunModal()
    begin
        RunCalledWithEachKind(2, 1, 'D');
        Check('0:D(D,0,0<,0,0) o[Dialog:TargetInvocation] q=D,0,0; 1:D(D,0,0<,0,0) o[DB:RecordNotFound] q=D,0,0; 2:D(D,0,0<,0,0) !ClientPageAbort:FormAbort:Other must have a value in BKO Item: Doc No.=D, Line No.=0. ; 4:D(D,0,0<,0,0) !ClientPageAbort:FormAbort:Attempted to divide by zero.; 7:D(D,0,0<,0,0) !Evaluate:TargetInvocation:The value "x" can''t be evaluated into type Integer.; 8:D(D,0,0<,0,0) !DB:RecordExists:The record in table BKO Mark already exists. Identification ; 9:D(D,0,0<,0,0) !NCLCSRTS:TableErrorStr:Other is bad in BKO Item Doc No.=''D'',Line No.=''0''.; ','OnValidate of the key field');
    end;

    [Test]
    [HandlerFunctions('SheetRunHandler')]
    procedure WorksheetErrorsUnderPageRun()
    begin
        RunCalledWithEachKind(2, 2, 'N');
        Check('0:D(D,0,0<,0,0)N(D,0,0<,0,0) o[Dialog:TargetInvocation] q=D,0,0; 1:D(D,0,0<,0,0)N(D,0,0<,0,0) o[DB:RecordNotFound] q=D,0,0; 2:D(D,0,0<,0,0)N(D,0,0<,0,0) !FormAbort:TestField:Page BKO Sheet has to close.; 4:D(D,0,0<,0,0)N(D,0,0<,0,0) !FormAbort:AL:Page BKO Sheet has to close.; 7:D(D,0,0<,0,0)N(D,0,0<,0,0) !Evaluate:TargetInvocation:The value "x" can''t be evaluated into type Integer.; 8:D(D,0,0<,0,0)N(D,0,0<,0,0) !DB:RecordExists:The record in table BKO Mark already exists. Identification ; 9:D(D,0,0<,0,0)N(D,0,0<,0,0) !NCLCSRTS:TableErrorStr:Other is bad in BKO Item Doc No.=''D'',Line No.=''0''.; ','OnNewRecord');
    end;

    [Test]
    procedure WorksheetErrorsOnATrappedPage()
    begin
        RunCalledWithEachKind(2, 3, 'D');
        Check('0:D(D,0,0<,0,0) o[Dialog:TargetInvocation] q=D,0,0; 1:D(D,0,0<,0,0) o[DB:RecordNotFound] q=D,0,0; 2:D(D,0,0<,0,0) !FormAbort:TestField:Page BKO Sheet has to close.; 4:D(D,0,0<,0,0) !FormAbort:AL:Page BKO Sheet has to close.; 7:D(D,0,0<,0,0) !Evaluate:TargetInvocation:The value "x" can''t be evaluated into type Integer.; 8:D(D,0,0<,0,0) !DB:RecordExists:The record in table BKO Mark already exists. Identification ; 9:D(D,0,0<,0,0) !NCLCSRTS:TableErrorStr:Other is bad in BKO Item Doc No.=''D'',Line No.=''0''.; ','OnValidate of the key field');
    end;

    [Test]
    [HandlerFunctions('PlusModalHandler')]
    procedure ListPlusErrorsUnderRunModal()
    begin
        RunCalledWithEachKind(3, 1, 'N');
        Check('0:D(D,0,0<,0,0)N(D,0,0<,0,0) o[Dialog:TargetInvocation] q=D,0,0; 1:D(D,0,0<,0,0)N(D,0,0<,0,0) o[DB:RecordNotFound] q=D,0,0; 2:D(D,0,0<,0,0)N(D,0,0<,0,0) !ClientPageAbort:FormAbort:Other must have a value in BKO Item: Doc No.=D, Line No.=0. ; 4:D(D,0,0<,0,0)N(D,0,0<,0,0) !ClientPageAbort:FormAbort:Attempted to divide by zero.; 7:D(D,0,0<,0,0)N(D,0,0<,0,0) !Evaluate:TargetInvocation:The value "x" can''t be evaluated into type Integer.; 8:D(D,0,0<,0,0)N(D,0,0<,0,0) !DB:RecordExists:The record in table BKO Mark already exists. Identification ; 9:D(D,0,0<,0,0)N(D,0,0<,0,0) !NCLCSRTS:TableErrorStr:Other is bad in BKO Item Doc No.=''D'',Line No.=''0''.; ','OnNewRecord');
    end;

    [Test]
    [HandlerFunctions('PlusRunHandler')]
    procedure ListPlusErrorsUnderPageRun()
    begin
        RunCalledWithEachKind(3, 2, 'D');
        Check('0:D(D,0,0<,0,0) o[Dialog:TargetInvocation] q=D,0,0; 1:D(D,0,0<,0,0) o[DB:RecordNotFound] q=D,0,0; 2:D(D,0,0<,0,0) !FormAbort:TestField:Page BKO Plus has to close.; 4:D(D,0,0<,0,0) !FormAbort:AL:Page BKO Plus has to close.; 7:D(D,0,0<,0,0) !Evaluate:TargetInvocation:The value "x" can''t be evaluated into type Integer.; 8:D(D,0,0<,0,0) !DB:RecordExists:The record in table BKO Mark already exists. Identification ; 9:D(D,0,0<,0,0) !NCLCSRTS:TableErrorStr:Other is bad in BKO Item Doc No.=''D'',Line No.=''0''.; ','OnValidate of the key field');
    end;

    // A row with the key D,1 is stored while the page shows its blank record. Filtering: 0 none, 1 one value on the key.
    local procedure StartKey(Filtering: Integer)
    begin
        Start();
        if Filtering = 1 then
            Item.SetRange("Doc No.", 'D');
    end;

    local procedure Store()
    var
        Row: Record "BKO Item";
    begin
        Row."Doc No." := 'D';
        Row."Line No." := 1;
        Row.Insert();
        Log.Add('|');
    end;

    local procedure Found(Answer: Boolean; Shown: Text)
    begin
        Log.Add(' ' + Format(Answer, 0, 2) + '[' + Shown + ']');
    end;

    local procedure KeyDone()
    begin
        Collected += Log.Get() + '; ';
    end;

    [Test]
    procedure GoToKeyOnNewRecordPage()
    var
        P: TestPage "BKO New";
        Filtering: Integer;
    begin
        for Filtering := 0 to 1 do begin
            StartKey(Filtering);
            P.Trap();
            Page.Run(Page::"BKO New", Item);
            Store();
            Found(P.GoToKey('D', 1), P.Doc.Value());
            Found(P.GoToKey('D', 1), P.Doc.Value());
            P.Close();
            KeyDone();
        end;
        Check('N(,0,0<,0,0)| 0[] 0[]; D(D,0,0<,0,0)N(D,0,0<,0,0)| 0[] 0[]; ', 'OnNewRecord');
    end;

    [Test]
    procedure GoToKeyAfterGetCurrRecordPage()
    var
        P: TestPage "BKO Curr";
        Filtering: Integer;
    begin
        for Filtering := 0 to 1 do begin
            StartKey(Filtering);
            P.Trap();
            Page.Run(Page::"BKO Curr", Item);
            Store();
            Found(P.GoToKey('D', 1), P.Doc.Value());
            Found(P.GoToKey('D', 1), P.Doc.Value());
            P.Close();
            KeyDone();
        end;
        Check('C(,0,0<,0,0)| 0[] 0[]; D(D,0,0<,0,0)C(D,0,0<D,0,0)| 0[] 0[]; ', 'OnAfterGetCurrRecord');
    end;

    [Test]
    procedure GoToKeyAfterGetRecordPage()
    var
        P: TestPage "BKO Get";
        Filtering: Integer;
    begin
        for Filtering := 0 to 1 do begin
            StartKey(Filtering);
            P.Trap();
            Page.Run(Page::"BKO Get", Item);
            Store();
            Found(P.GoToKey('D', 1), P.Doc.Value());
            Found(P.GoToKey('D', 1), P.Doc.Value());
            P.Close();
            KeyDone();
        end;
        Check('| 0[] 0[]; D(D,0,0<,0,0)| 0[] 0[]; ', 'OnAfterGetRecord');
    end;

    [Test]
    procedure GoToKeyFindRecordPage()
    var
        P: TestPage "BKO Find";
        Filtering: Integer;
    begin
        for Filtering := 0 to 1 do begin
            StartKey(Filtering);
            P.Trap();
            Page.Run(Page::"BKO Find", Item);
            Store();
            Found(P.GoToKey('D', 1), P.Doc.Value());
            Found(P.GoToKey('D', 1), P.Doc.Value());
            P.Close();
            KeyDone();
        end;
        Check('| 0[] 0[]; D(D,0,0<,0,0)| 0[] 0[]; ', 'OnFindRecord');
    end;

    [Test]
    procedure GoToKeyExtendedPage()
    var
        P: TestPage "BKO Ext List";
        Filtering: Integer;
    begin
        for Filtering := 0 to 1 do begin
            StartKey(Filtering);
            P.Trap();
            Page.Run(Page::"BKO Ext List", Item);
            Store();
            Found(P.GoToKey('D', 1), P.Doc.Value());
            Found(P.GoToKey('D', 1), P.Doc.Value());
            P.Close();
            KeyDone();
        end;
        Check('N(,0,0<,0,0)C(,0,0<,0,0)| 0[] 0[]; D(D,0,0<,0,0)N(D,0,0<,0,0)C(D,0,0<D,0,0)| 0[] 0[]; ', 'Triggers of a page extension');
    end;

    [Test]
    procedure GoToKeySubscribedPage()
    var
        P: TestPage "BKO Sub List";
        Filtering: Integer;
    begin
        for Filtering := 0 to 1 do begin
            StartKey(Filtering);
            P.Trap();
            Page.Run(Page::"BKO Sub List", Item);
            Store();
            Found(P.GoToKey('D', 1), P.Doc.Value());
            Found(P.GoToKey('D', 1), P.Doc.Value());
            P.Close();
            KeyDone();
        end;
        Check('N(,0,0<,0,0)C(,0,0<,0,0)| 0[] 0[]; D(D,0,0<,0,0)N(D,0,0<,0,0)C(D,0,0<D,0,0)| 0[] 0[]; ', 'Subscribers of the page events');
    end;

    [Test]
    procedure GoToKeyListPlus()
    var
        P: TestPage "BKO Bare Plus";
        T: TestPage "BKO Plus";
        Filtering: Integer;
    begin
        for Filtering := 0 to 1 do begin
            StartKey(Filtering);
            P.Trap();
            Page.Run(Page::"BKO Bare Plus", Item);
            Store();
            Found(P.GoToKey('D', 1), P.Doc.Value());
            Found(P.GoToKey('D', 1), P.Doc.Value());
            P.Close();
            KeyDone();
            StartKey(Filtering);
            T.Trap();
            Page.Run(Page::"BKO Plus", Item);
            Store();
            Found(T.GoToKey('D', 1), T.Doc.Value());
            Found(T.GoToKey('D', 1), T.Doc.Value());
            T.Close();
            KeyDone();
        end;
        Check('| 0[] 0[]; N(,0,0<,0,0)C(,0,0<,0,0)| 0[] 0[] q=,0,0; D(D,0,0<,0,0)| 0[] 0[]; D(D,0,0<,0,0)N(D,0,0<,0,0)C(D,0,0<D,0,0)| 0[] 0[] q=D,0,0; ', 'ListPlus, without and with triggers');
    end;

    [Test]
    procedure GoToKeyWorksheet()
    var
        P: TestPage "BKO Bare Sheet";
        T: TestPage "BKO Sheet";
        Filtering: Integer;
    begin
        for Filtering := 0 to 1 do begin
            StartKey(Filtering);
            P.Trap();
            Page.Run(Page::"BKO Bare Sheet", Item);
            Store();
            Found(P.GoToKey('D', 1), P.Doc.Value());
            Found(P.GoToKey('D', 1), P.Doc.Value());
            P.Close();
            KeyDone();
            StartKey(Filtering);
            T.Trap();
            Page.Run(Page::"BKO Sheet", Item);
            Store();
            Found(T.GoToKey('D', 1), T.Doc.Value());
            Found(T.GoToKey('D', 1), T.Doc.Value());
            T.Close();
            KeyDone();
        end;
        Check('| 0[] 0[]; N(,0,0<,0,0)C(,0,0<,0,0)| 0[] 0[] q=,0,0; D(D,0,0<,0,0)| 0[] 0[]; D(D,0,0<,0,0)N(D,0,0<,0,0)C(D,0,0<D,0,0)| 0[] 0[] q=D,0,0; ', 'Worksheet, without and with triggers');
    end;

    [Test]
    procedure GoToKeyRepeaterNotEditable()
    var
        L: TestPage "BKO List Denied";
        P: TestPage "BKO Plus Denied";
        S: TestPage "BKO Sheet Denied";
        Filtering: Integer;
    begin
        for Filtering := 0 to 1 do begin
            StartKey(Filtering);
            L.Trap();
            Page.Run(Page::"BKO List Denied", Item);
            Store();
            Found(L.GoToKey('D', 1), L.Doc.Value());
            L.Close();
            KeyDone();
            StartKey(Filtering);
            P.Trap();
            Page.Run(Page::"BKO Plus Denied", Item);
            Store();
            Found(P.GoToKey('D', 1), P.Doc.Value());
            P.Close();
            KeyDone();
            StartKey(Filtering);
            S.Trap();
            Page.Run(Page::"BKO Sheet Denied", Item);
            Store();
            Found(S.GoToKey('D', 1), S.Doc.Value());
            S.Close();
            KeyDone();
        end;
        Check('| 0[]; | 0[]; N(,0,0<,0,0)| 0[]; D(D,0,0<,0,0)| 0[]; D(D,0,0<,0,0)| 0[]; D(D,0,0<,0,0)N(D,0,0<,0,0)| 0[]; ', 'List, ListPlus, Worksheet');
    end;

    // The landing ends with an error that is held; Point N OnNewRecord, C OnAfterGetCurrRecord, D OnValidate of the key.
    local procedure KeyAfterHeldError(Filtering: Integer; Point: Text)
    var
        P: TestPage "BKO List";
    begin
        StartKey(Filtering);
        Log.FailAt(Point, 0);
        P.Trap();
        Page.Run(Page::"BKO List", Item);
        LogOpen();
        Log.FailAt('', 0);
        Store();
        Found(P.GoToKey('D', 1), P.Doc.Value());
        P.Close();
        KeyDone();
    end;

    [Test]
    procedure GoToKeyAfterAHeldErrorInNewRecord()
    begin
        KeyAfterHeldError(1, 'N');
        Check('D(D,0,0<,0,0)N(D,0,0<,0,0) o[Dialog:TargetInvocation]| 0[] q=D,0,0; ', 'OnNewRecord, one value');
    end;

    [Test]
    procedure GoToKeyAfterAHeldErrorWithoutFilter()
    begin
        KeyAfterHeldError(0, 'N');
        Check('N(,0,0<,0,0) o[Dialog:TargetInvocation]| 0[] q=,0,0; ', 'OnNewRecord, no filter');
    end;

    [Test]
    procedure GoToKeyAfterAHeldErrorInAfterGetCurrRecord()
    begin
        KeyAfterHeldError(1, 'C');
        Check('D(D,0,0<,0,0)N(D,0,0<,0,0)C(D,0,0<D,0,0) o[Dialog:TargetInvocation]| 0[] q=D,0,0; ', 'OnAfterGetCurrRecord, one value');
    end;

    [Test]
    procedure GoToKeyAfterAHeldErrorInValidate()
    begin
        KeyAfterHeldError(1, 'D');
        Check('D(D,0,0<,0,0) o[Dialog:TargetInvocation]| 0[] q=D,0,0; ', 'OnValidate, one value');
    end;

    [ModalPageHandler]
    procedure NewModalHandler(var P: TestPage "BKO New")
    begin
        Store();
        Found(P.GoToKey('D', 1), P.Doc.Value());
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('NewModalHandler')]
    procedure GoToKeyOtherRoutes()
    var
        P: TestPage "BKO New";
    begin
        StartKey(1);
        Page.RunModal(Page::"BKO New", Item);
        KeyDone();
        StartKey(0);
        P.OpenEdit();
        Store();
        Found(P.GoToKey('D', 1), P.Doc.Value());
        P.Close();
        KeyDone();
        StartKey(0);
        P.OpenView();
        Store();
        Found(P.GoToKey('D', 1), P.Doc.Value());
        P.Close();
        KeyDone();
        Check('D(D,0,0<,0,0)N(D,0,0<,0,0)| 0[]; N(,0,0<,0,0)| 0[]; | 0[]; ', 'RunModal, OpenEdit, OpenView');
    end;

    [Test]
    procedure GoToKeyWithoutReadingItsAnswer()
    var
        P: TestPage "BKO New";
    begin
        StartKey(1);
        P.Trap();
        Page.Run(Page::"BKO New", Item);
        Store();
        asserterror P.GoToKey('D', 1);
        LogTheEnd();
        KeyDone();
        Check('D(D,0,0<,0,0)N(D,0,0<,0,0)| !TestRowNotFound:The row does not exist on the TestPage.; ', 'The answer is not used');
    end;

    local procedure PrepareRelations()
    var
        Three: Record "BKO Three";
        Five: Record "BKO Five";
    begin
        Three.DeleteAll();
        Five.DeleteAll();
        Three.A := 'A';
        Three.B := 'A';
        Three.C := 'X';
        Three.Insert();
        Five.A := 'A';
        Five.B := 'B';
        Five.C := 'C';
        Five.D := 'D';
        Five.E := 'E';
        Five.Insert();
        Start();
    end;

    // Shapes: 1 one const, the last key field unnamed, 2 one const, the middle one unnamed, 3 the related field is the first
    // key field, 4 two consts, 5 three consts.
    local procedure OpenRelation(Shape: Integer; KeyValue: Code[10])
    var
        R1: Record "BKO One Last";
        R2: Record "BKO One Middle";
        R3: Record "BKO One First";
        R4: Record "BKO Two Const";
        R5: Record "BKO Three Const";
        P1: TestPage "BKO One Last";
        P2: TestPage "BKO One Middle";
        P3: TestPage "BKO One First";
        P4: TestPage "BKO Two Const";
        P5: TestPage "BKO Three Const";
    begin
        PrepareRelations();
        case Shape of
            1:
                begin
                    R1.SetRange(K, KeyValue);
                    P1.Trap();
                    Page.Run(Page::"BKO One Last", R1);
                    LogOpen();
                    P1.Close();
                end;
            2:
                begin
                    R2.SetRange(K, KeyValue);
                    P2.Trap();
                    Page.Run(Page::"BKO One Middle", R2);
                    LogOpen();
                    P2.Close();
                end;
            3:
                begin
                    R3.SetRange(K, KeyValue);
                    P3.Trap();
                    Page.Run(Page::"BKO One First", R3);
                    LogOpen();
                    P3.Close();
                end;
            4:
                begin
                    R4.SetRange(K, KeyValue);
                    P4.Trap();
                    Page.Run(Page::"BKO Two Const", R4);
                    LogOpen();
                    P4.Close();
                end;
            5:
                begin
                    R5.SetRange(K, KeyValue);
                    P5.Trap();
                    Page.Run(Page::"BKO Three Const", R5);
                    LogOpen();
                    P5.Close();
                end;
        end;
        Collected += Log.Get() + '; ';
    end;

    local procedure OpenArm(Shape: Integer; KeyValue: Code[10])
    var
        Arms: Record "BKO Arms";
        P: TestPage "BKO Arms";
    begin
        PrepareRelations();
        Arms.SetRange(Shape, Shape);
        Arms.SetRange(K, KeyValue);
        P.Trap();
        Page.Run(Page::"BKO Arms", Arms);
        LogOpen();
        P.Close();
        Collected += Log.Get() + '; ';
    end;

    [Test]
    procedure RelationWithoutConditionMisses()
    var
        Shape: Integer;
    begin
        for Shape := 1 to 5 do
            OpenRelation(Shape, 'NOPE');
        Check(' o[DB:NothingInsideFilter] q=NOPE;  o[DB:NothingInsideFilter] q=NOPE;  o[DB:NothingInsideFilter] q=NOPE;  o[DB:NothingInsideFilter] q=NOPE;  o[DB:NothingInsideFilter] q=NOPE; ', 'Relations without a condition');
    end;

    [Test]
    procedure RelationArmMisses()
    var
        Shape: Integer;
    begin
        for Shape := 1 to 5 do
            OpenArm(Shape, 'NOPE');
        Check(' o[DB:NothingInsideFilter] q=1,NOPE;  o[DB:NothingInsideFilter] q=2,NOPE;  o[DB:NothingInsideFilter] q=3,NOPE;  o[DB:NothingInsideFilter] q=4,NOPE;  o[DB:NothingInsideFilter] q=5,NOPE; ', 'Relation arms with a condition');
    end;

    [Test]
    procedure RelationWithItsRow()
    begin
        OpenRelation(1, 'A');
        OpenRelation(2, 'X');
        OpenRelation(3, 'A');
        OpenRelation(4, 'C');
        OpenRelation(5, 'D');
        OpenArm(4, 'C');
        Check(' o[] q=A;  o[] q=X;  o[] q=A;  o[] q=C;  o[] q=D;  o[] q=4,C; ', 'The related row is there');
    end;
}
