// What the code of an error in OnNewRecord, or of a table relation that misses, does to the open of a list that lands on its
// blank record (a filtered view without rows, InsertAllowed=false).
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Log: 'N' OnNewRecord ran; 'h[code|text]' the last error the handler sees on the open page (a trapped page: 'o[code]');
// ' q=' the key value of Rec in OnQueryClosePage; '!code:text' the error that ended the open.
codeunit 87789 "BKN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BKN Log";
        Assert: Codeunit Assert;
        Line: Record "BKN Line";

    local procedure OpenWithEachKind(Route: Integer; From: Integer; UpTo: Integer)
    var
        Kind: Integer;
    begin
        for Kind := From to UpTo do begin
            Log.Reset();
            Line.Reset();
            Line.DeleteAll();
            Commit();
            Clear(Line);
            Line.SetRange("Doc No.", 'D');
            Log.SetKind(Kind);
            ClearLastError();
            asserterror Open(Route);
            LogTheEnd();
            Assert.AreEqual(Expected(Route, Kind), Log.Get(), 'What the open did for error kind ' + Format(Kind));
        end;
    end;

    // Routes: 1 RunModal, 2 Page.Run, 3 TestPage trap.
    local procedure Open(Route: Integer)
    var
        P: TestPage "BKN Codes";
    begin
        case Route of
            1:
                Page.RunModal(Page::"BKN Codes", Line);
            2:
                Page.Run(Page::"BKN Codes", Line);
            3:
                begin
                    P.Trap();
                    Page.Run(Page::"BKN Codes", Line);
                    Log.Add(' o[' + GetLastErrorCode() + ']');
                    P.Close();
                end;
        end;
        Error('END');
    end;

    local procedure LogTheEnd()
    begin
        if GetLastErrorText() <> 'END' then
            Log.Add(' !' + GetLastErrorCode() + ':' + CopyStr(GetLastErrorText(), 1, 160));
    end;

    local procedure LogLastError()
    begin
        Log.Add(' h[' + GetLastErrorCode() + '|' + CopyStr(GetLastErrorText(), 1, 40) + ']');
    end;

    local procedure Expected(Route: Integer; Kind: Integer): Text
    begin
        case Kind of
            0:
                exit(Held(Route, '', ''));
            1, 6:
                exit(Held(Route, 'DB:TableIsEmpty', 'The BKN Mark table is empty.'));
            2, 3, 4, 5:
                exit(Held(Route, 'DB:RecordNotFound', 'The BKN Mark does not exist. Identificat'));
            7:
                exit(Held(Route, 'Dialog:TargetInvocation', 'INFO'));
            8:
                exit(Held(Route, 'Dialog:TargetInvocation', ''));
            9:
                exit(Held(Route, 'Dialog:TargetInvocation', 'INNER'));
            10:
                exit(Held(Route, 'DB:PrimRecordNotFound', 'The field K of table BKN Plain contains '));
            11:
                exit(Held(Route, 'DB:NothingInsideFilter', 'The field K of table BKN Where contains '));
            12:
                exit(Held(Route, 'DB:NotIntervalFilter', 'The filter expression "1|3" applied to t'));
            13:
                exit(Held(Route, 'DB:NoFilter', 'Specify a filter for the N field in the '));
            14:
                exit(PageEnds(Route, 'TestField', 'Other must have a value in BKN Line: Doc No.=D. It cannot be zero or empty.'));
            15:
                exit(PageEnds(Route, 'TestField', 'Other must be equal to ''Z''  in BKN Line: Doc No.=D. Current value is ''''.'));
            16:
                exit(PageEnds(Route, 'AL', 'Attempted to divide by zero.'));
            17:
                exit(PageEnds(Route, 'AL', 'Arithmetic operation resulted in an overflow.'));
            34, 35:
                exit(PageEnds(Route, 'AL', ''));
            32:
                exit('N !DB:RecordExists:The record in table BKN Mark already exists. Identification fields and values: N=''1''');
            33:
                exit('N !DB:BadSearchMethod:There is an invalid character in the Find expression ''x''.\\In Find expressions, you can use =, >, and < in combinations, where each sign can only appear once, o');
            else
                exit('N !' + Wrapped(Kind));
        end;
    end;

    // The open succeeds, the error is the last error and the key value stays on the record.
    local procedure Held(Route: Integer; ErrorCode: Text; ErrorText: Text): Text
    begin
        if Route = 3 then
            exit('N o[' + ErrorCode + '] q=D');
        exit('N h[' + ErrorCode + '|' + ErrorText + '] q=D');
    end;

    // Only RunModal keeps the text of the error.
    local procedure PageEnds(Route: Integer; ErrorClass: Text; ErrorText: Text): Text
    begin
        if Route = 1 then
            exit('N !ClientPageAbort:FormAbort:' + ErrorText);
        exit('N !FormAbort:' + ErrorClass + ':Page BKN Codes has to close.');
    end;

    local procedure Wrapped(Kind: Integer): Text
    begin
        case Kind of
            18:
                exit('Evaluate:TargetInvocation:The value "x" can''t be evaluated into type Integer.');
            19:
                exit('IndexOutOfBounds:TargetInvocation:Index out of bounds.');
            20:
                exit('StringLengthExceeded:TargetInvocation:The length of the string is 10, but it must be less than or equal to 5 characters. Value: ABCDEFGHIJ');
            21:
                exit('KeyNotFound:TargetInvocation:The given key was not present in the dictionary.');
            22:
                exit('ArgumentOutOfRange:TargetInvocation:An invalid argument was passed to a ''List'' data type method.');
            23:
                exit('InvalidJsonData:TargetInvocation:The data does not represent a valid JSON token.');
            24:
                exit('OutsidePermittedRange:TargetInvocation:The value of COPYSTR parameter 2 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2048.');
            25:
                exit('OutsidePermittedRange:TargetInvocation:The value of DMY2Date parameter 1 is outside of the permitted range. The current value is: 31. The permitted range is: from 1 to 29.');
            26:
                exit('Filter:TargetInvocation:The filter "abc" is not valid for the N field on the BKN Mark table. The value "abc" can''t be evaluated into type Integer.');
            27:
                exit('MissingUIHandler:TargetInvocation:Unhandled UI: Confirm Sure?');
            28:
                exit('MissingUIHandler:TargetInvocation:Unhandled UI: ModalPage 87795');
            29:
                exit('MissingUIHandler:TargetInvocation:Unhandled UI: Message Hello');
            30:
                exit('RecordNotOpened:TargetInvocation:The record is not open.');
            31:
                exit('FieldNotFound:TargetInvocation:The supplied field number ''99'' cannot be found in the ''BKN Mark'' table.');
        end;
    end;

    [ModalPageHandler]
    procedure CodesModalHandler(var P: TestPage "BKN Codes")
    begin
        LogLastError();
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure CodesRunHandler(var P: TestPage "BKN Codes")
    begin
        LogLastError();
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('CodesModalHandler')]
    procedure ErrorCodesUnderRunModal()
    begin
        // [GIVEN] A list page whose OnNewRecord raises one error kind, over a view filtered to the key value D without a row
        // [WHEN]  The page opens with Page.RunModal, once for each kind
        // [THEN]  The code of the error decides: held, the page ends with the error's text, or the open raises the error
        OpenWithEachKind(1, 0, 33);
    end;

    [Test]
    [HandlerFunctions('CodesRunHandler')]
    procedure ErrorCodesUnderPageRun()
    begin
        // [GIVEN] The same page and view
        // [WHEN]  The page opens with Page.Run, once for each kind
        // [THEN]  As under RunModal, but a page that ends names itself and not the error
        OpenWithEachKind(2, 0, 35);
    end;

    [Test]
    procedure ErrorCodesOnATrappedPage()
    begin
        // [GIVEN] The same page and view
        // [WHEN]  The page opens with Page.Run into a trapped TestPage, once for each kind
        // [THEN]  As under Page.Run
        OpenWithEachKind(3, 0, 35);
    end;

    [Test]
    [HandlerFunctions('CodesModalHandler')]
    procedure MissingObjectUnderRunModal()
    var
        Kind: Integer;
        ObjectName: Text;
    begin
        // [GIVEN] The same page and view, OnNewRecord runs a codeunit (34) or opens a table (35) that does not exist
        // [WHEN]  The page opens with Page.RunModal
        // [THEN]  The open ends with a text that is not the text of the error itself
        // Without an error the page opens: its handler runs.
        Line.SetRange("Doc No.", 'D');
        Log.SetKind(0);
        Page.RunModal(Page::"BKN Codes", Line);
        for Kind := 34 to 35 do begin
            Clear(Line);
            Line.SetRange("Doc No.", 'D');
            Log.SetKind(Kind);
            ClearLastError();
            asserterror Open(1);
            ObjectName := 'Table 1999999';
            if Kind = 34 then
                ObjectName := 'CodeUnit 1999999';
            Assert.AreEqual('ClientPageAbort:FormAbort', GetLastErrorCode(), 'The code for ' + ObjectName);
            Assert.AreEqual(1, StrPos(GetLastErrorText(), '\      The metadata object ' + ObjectName + ' was not found.\'), 'The text: ' + GetLastErrorText());
        end;
    end;

    // --- The page name in the text of a page that ends ---

    local procedure RunPage(PageNo: Integer)
    begin
        Page.Run(PageNo, Line);
    end;

    local procedure ExpectPageEnds(PageNo: Integer; PageName: Text)
    var
        Kind: Integer;
    begin
        // Without an error the page opens: its handler runs.
        Log.Reset();
        Log.SetKind(0);
        Line.SetRange("Doc No.", 'D');
        Page.Run(PageNo, Line);
        Assert.AreEqual('N h[|]', Log.Get(), 'The open without an error');
        for Kind := 14 to 16 do
            if Kind <> 15 then begin
                Clear(Line);
                Line.SetRange("Doc No.", 'D');
                Log.SetKind(Kind);
                ClearLastError();
                asserterror RunPage(PageNo);
                Assert.AreEqual('Page ' + PageName + ' has to close.', GetLastErrorText(), 'The text of the page that ends');
                // The open as the asserterror statement itself: the error keeps its own text and code.
                Clear(Line);
                Line.SetRange("Doc No.", 'D');
                ClearLastError();
                asserterror Page.Run(PageNo, Line);
                if Kind = 14 then begin
                    Assert.AreEqual('TestField:TargetInvocation', GetLastErrorCode(), 'The code of the TestField error');
                    Assert.AreEqual(1, StrPos(GetLastErrorText(), 'Other must have a value in BKN Line: Doc No.=D'), 'The text: ' + GetLastErrorText());
                end else begin
                    Assert.AreEqual('AL:TargetInvocation', GetLastErrorCode(), 'The code of the division by zero');
                    Assert.AreEqual('Attempted to divide by zero.', GetLastErrorText(), 'The text of the division by zero');
                end;
            end;
        ClearLastError();
    end;

    [PageHandler]
    procedure CaptionHandler(var P: TestPage "BKN Cap")
    begin
        LogLastError();
    end;

    [PageHandler]
    procedure CaptionEnuHandler(var P: TestPage "BKN Cap ENU")
    begin
        LogLastError();
    end;

    [PageHandler]
    procedure CaptionTwoHandler(var P: TestPage "BKN Cap Two")
    begin
        LogLastError();
    end;

    [PageHandler]
    procedure CaptionDeuHandler(var P: TestPage "BKN Cap DEU")
    begin
        LogLastError();
    end;

    [Test]
    [HandlerFunctions('CaptionHandler,CaptionEnuHandler,CaptionTwoHandler,CaptionDeuHandler')]
    procedure CaptionMLNamesThePageThatHasToClose()
    begin
        // [GIVEN] List pages whose OnNewRecord raises a TestField error (14) or divides by zero (16)
        // [WHEN]  Each opens with Page.Run over the empty filtered view
        // [THEN]  Opened in a called procedure, the text names the Caption, or the ENU text of CaptionML, or the object name when
        //         CaptionML has no ENU text; opened as the asserterror statement itself, the error keeps its own text
        ExpectPageEnds(Page::"BKN Cap", 'Shown Caption');
        ExpectPageEnds(Page::"BKN Cap ENU", 'English Caption');
        ExpectPageEnds(Page::"BKN Cap Two", 'English Title');
        ExpectPageEnds(Page::"BKN Cap DEU", 'BKN Cap DEU');
    end;

    // --- Table relations of the filtered key field ---

    local procedure PrepareRelations()
    var
        Head: Record "BKN Head";
        Plain: Record "BKN Plain";
        WhereRec: Record "BKN Where";
        AliasRec: Record "BKN Alias";
        Arm: Record "BKN Arm";
    begin
        Head.DeleteAll();
        Plain.DeleteAll();
        WhereRec.DeleteAll();
        AliasRec.DeleteAll();
        Arm.DeleteAll();
        Head."No." := 'HERE';
        Head.Kind := 'A';
        Head.Alias := 'HERE';
        Head.Insert();
        Commit();
        Log.Reset();
        ClearLastError();
    end;

    // Shapes: 0 the whole key, 1 a where() outside the key, 2 a related field outside every key, 3 an if() arm with one key
    // condition, 4 as 0 on a page whose only trigger is OnQueryClosePage.
    local procedure OpenRelation(Shape: Integer; Modal: Boolean; KeyValue: Code[20])
    var
        Plain: Record "BKN Plain";
        WhereRec: Record "BKN Where";
        AliasRec: Record "BKN Alias";
        Arm: Record "BKN Arm";
        V: Variant;
        PageNo: Integer;
    begin
        PrepareRelations();
        case Shape of
            0, 4:
                begin
                    Plain.SetRange(K, KeyValue);
                    V := Plain;
                end;
            1:
                begin
                    WhereRec.SetRange(K, KeyValue);
                    V := WhereRec;
                end;
            2:
                begin
                    AliasRec.SetRange(K, KeyValue);
                    V := AliasRec;
                end;
            3:
                begin
                    Arm.SetRange(K, KeyValue);
                    V := Arm;
                end;
        end;
        PageNo := Page::"BKN Plain List" + Shape;
        if Modal then
            Page.RunModal(PageNo, V)
        else
            Page.Run(PageNo, V);
    end;

    local procedure MissedRelation(Shape: Integer): Text
    begin
        case Shape of
            0, 4:
                exit(' h[DB:PrimRecordNotFound|The field K of table BKN Plain contains ] q=NOPE');
            1:
                exit(' h[DB:NothingInsideFilter|The field K of table BKN Where contains ] q=NOPE');
            2:
                exit(' h[DB:NothingInsideFilter|The field K of table BKN Alias contains ] q=NOPE');
            3:
                exit(' h[DB:NothingInsideFilter|The field K of table BKN Arm contains a ] q=NOPE');
        end;
    end;

    [ModalPageHandler]
    procedure PlainModalHandler(var P: TestPage "BKN Plain List")
    begin
        LogLastError();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure WhereModalHandler(var P: TestPage "BKN Where List")
    begin
        LogLastError();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure AliasModalHandler(var P: TestPage "BKN Alias List")
    begin
        LogLastError();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ArmModalHandler(var P: TestPage "BKN Arm List")
    begin
        LogLastError();
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure CloseModalHandler(var P: TestPage "BKN Plain Close")
    begin
        LogLastError();
        Assert.AreEqual('', P.K.Value(), 'The control shows no value');
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure PlainRunHandler(var P: TestPage "BKN Plain List")
    begin
        LogLastError();
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure WhereRunHandler(var P: TestPage "BKN Where List")
    begin
        LogLastError();
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure AliasRunHandler(var P: TestPage "BKN Alias List")
    begin
        LogLastError();
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure ArmRunHandler(var P: TestPage "BKN Arm List")
    begin
        LogLastError();
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure CloseRunHandler(var P: TestPage "BKN Plain Close")
    begin
        LogLastError();
        P.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('PlainModalHandler,WhereModalHandler,AliasModalHandler,ArmModalHandler,CloseModalHandler')]
    procedure RelationMissIsHeld()
    var
        Shape: Integer;
    begin
        // [GIVEN] List pages over an empty view filtered to a key value without a related row, one page for each relation shape
        // [WHEN]  Each opens with Page.RunModal
        // [THEN]  The open succeeds, the relation error is the last error, OnNewRecord does not run, the value stays on the record
        for Shape := 0 to 4 do begin
            OpenRelation(Shape, true, 'NOPE');
            Assert.AreEqual(MissedRelation(Shape), Log.Get(), 'Relation shape ' + Format(Shape));
        end;
    end;

    [Test]
    [HandlerFunctions('PlainRunHandler,WhereRunHandler,AliasRunHandler,ArmRunHandler,CloseRunHandler')]
    procedure RelationMissIsHeldUnderPageRun()
    var
        Shape: Integer;
    begin
        // [GIVEN] The same pages and views
        // [WHEN]  Each opens with Page.Run
        // [THEN]  As under RunModal
        for Shape := 0 to 4 do begin
            OpenRelation(Shape, false, 'NOPE');
            Assert.AreEqual(MissedRelation(Shape), Log.Get(), 'Relation shape ' + Format(Shape));
        end;
    end;

    [Test]
    procedure RelationMissIsHeldOnATrappedPage()
    var
        Plain: Record "BKN Plain";
        P: TestPage "BKN Plain Close";
    begin
        // [GIVEN] The page whose only trigger is OnQueryClosePage, and the view without a related row
        // [WHEN]  It opens with Page.Run into a trapped TestPage
        // [THEN]  The error is held, the control is blank, OnQueryClosePage sees the value
        PrepareRelations();
        Plain.SetRange(K, 'NOPE');
        P.Trap();
        Page.Run(Page::"BKN Plain Close", Plain);
        LogLastError();
        Assert.AreEqual('', P.K.Value(), 'The control shows no value');
        P.Close();
        Assert.AreEqual(MissedRelation(4), Log.Get(), 'The trapped page');
    end;

    [Test]
    [HandlerFunctions('PlainModalHandler,WhereModalHandler,AliasModalHandler')]
    procedure RelationWithItsRowRunsNewRecord()
    var
        Shape: Integer;
    begin
        // [GIVEN] The same views filtered to a key value with its related row
        // [WHEN]  Each page opens with Page.RunModal
        // [THEN]  No error, OnNewRecord runs, the value is on the record
        for Shape := 0 to 2 do begin
            OpenRelation(Shape, true, 'HERE');
            Assert.AreEqual('N h[|] q=HERE', Log.Get(), 'Relation shape ' + Format(Shape));
        end;
    end;

    [Test]
    procedure ValidateOfTheIfArmHasCodeNothingInsideFilter()
    var
        Arm: Record "BKN Arm";
    begin
        // [GIVEN] A field whose relation has an if() arm with one key condition that leaves a key field unnamed
        // [WHEN]  Record.Validate gives it a value without a related row
        // [THEN]  The error code is DB:NothingInsideFilter
        PrepareRelations();
        asserterror Arm.Validate(K, 'NOPE');
        Assert.AreEqual('The field K of table BKN Arm contains a value (NOPE) that cannot be found in the related table (BKN Detail).', GetLastErrorText(), 'The text');
        Assert.AreEqual('DB:NothingInsideFilter', GetLastErrorCode(), 'The code');
    end;
}
