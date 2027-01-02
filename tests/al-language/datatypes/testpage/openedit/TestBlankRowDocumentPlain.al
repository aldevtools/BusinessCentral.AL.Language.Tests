// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects: this folder (tables of Data.al, log, pages, test codeunits)
// local object: the pages and the SingleInstance log of the blank-row matrix (second part); each test codeunit opens one page shape
// Probe: al-runner issue 6924; written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Existing cases compared (corpus standing rule 4): pages/opennew-findrecord/OpenNewFindRecord.al (OpenNew over an empty table without a view filter, OnFindRecord trace),
//   pages/triggers/FilterChangeNewLine.al (SetValue after a filter on a TestPage) and pages/actions/ActionFilterEmptyView.al (the cursor after an action leaves no row) assert other facts.
//   The cells here assert which of OnNewRecord and OnAfterGetCurrRecord run, how often and in what order, when a page opens over a view that holds no row, and none of them repeats an existing case.
// Facts: a TestPage (or Page.Run / Page.RunModal with a handler) opens a page whose OnOpenPage filters the table to an empty view, and whose
//   OnNewRecord logs or raises. Axes: page type (Card, Document, List, Worksheet, ListPlus), open route, page and repeater Editable, InsertAllowed,
//   SourceTableTemporary, OnFindRecord, error shape (Error text, empty, TestField, ErrorInfo), and the calls after the landing (First, Next, Previous,
//   Last, New, GoToRecord, filter, insert and delete of the last row, Value and SetValue on a row control and on a page variable, Close).
codeunit 54315 "BRX T D_0"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BRX Log";
        Observer: Codeunit "Probe Observer";

    [TryFunction]
    local procedure TryOpen(var P: TestPage "BRX D_0"; Kind: Text)
    begin
        case Kind of
            'Edit': P.OpenEdit();
            'View': P.OpenView();
            'New': P.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TryFirst(var P: TestPage "BRX D_0"; var R: Boolean)
    begin
        R := P.First();
    end;

    [TryFunction]
    local procedure TryNext(var P: TestPage "BRX D_0"; var R: Boolean)
    begin
        R := P.Next();
    end;

    [TryFunction]
    local procedure TryPrev(var P: TestPage "BRX D_0"; var R: Boolean)
    begin
        R := P.Previous();
    end;

    [TryFunction]
    local procedure TryLast(var P: TestPage "BRX D_0"; var R: Boolean)
    begin
        R := P.Last();
    end;

    [TryFunction]
    local procedure TryNewRow(var P: TestPage "BRX D_0")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryId(var P: TestPage "BRX D_0"; var R: Text)
    begin
        R := P.Id.Value();
    end;

    [TryFunction]
    local procedure TryName(var P: TestPage "BRX D_0"; var R: Text)
    begin
        R := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryEd(var P: TestPage "BRX D_0"; var R: Boolean)
    begin
        R := P.Id.Editable();
    end;

    [TryFunction]
    local procedure TryPVal(var P: TestPage "BRX D_0"; var R: Text)
    begin
        R := P.PV.Value();
    end;

    [TryFunction]
    local procedure TrySet(var P: TestPage "BRX D_0")
    begin
        P.Id.SetValue(77);
    end;

    [TryFunction]
    local procedure TryPSet(var P: TestPage "BRX D_0")
    begin
        P.PV.SetValue('pv');
    end;

    [TryFunction]
    local procedure TryFilt(var P: TestPage "BRX D_0")
    begin
        P.Filter.SetFilter(Id, '100..200');
    end;

    [TryFunction]
    local procedure TryDel(var P: TestPage "BRX D_0")
    begin
        P.Del.Invoke();
    end;

    [TryFunction]
    local procedure TryGoto(var P: TestPage "BRX D_0")
    var
        R: Record "BRW Row";
    begin
        R.Get(1);
        P.GoToRecord(R);
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "BRX D_0")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Page.Run(Page::"BRX D_0");
    end;

    [TryFunction]
    local procedure TryRunModal()
    begin
        Page.RunModal(Page::"BRX D_0");
    end;

    local procedure OpenPlain(Kind: Text)
    var
        P: TestPage "BRX D_0";
    begin
        case Kind of
            'AeEdit': P.OpenEdit();
            'AeView': P.OpenView();
            'AeNew': P.OpenNew();
        end;
        Log.Step('<opened>');
        P.Close();
        Log.Step('<closed>');
    end;

    [TryFunction]
    local procedure TryAe(Kind: Text)
    begin
        case Kind of
            'AeRun':
                asserterror Page.Run(Page::"BRX D_0");
            'AeRunModal':
                asserterror Page.RunModal(Page::"BRX D_0");
            else
                asserterror OpenPlain(Kind);
        end;
        Log.Fact('ae.text', Clean(GetLastErrorText()));
        Log.Fact('ae.code', GetLastErrorCode());
    end;

    local procedure Clean(T: Text): Text
    begin
        exit(T.Replace(Format(Page::"BRX D_0"), '<pageid>'));
    end;

    local procedure Rep(Name: Text; Ok: Boolean; Val: Text)
    begin
        if Ok then
            Log.Fact(Name, Val)
        else
            Log.Fact(Name, 'ERR:' + Clean(GetLastErrorText()));
    end;

    local procedure Reads(var P: TestPage "BRX D_0"; Tag: Text; WithEd: Boolean)
    var
        B: Boolean;
        T: Text;
    begin
        Rep(Tag + 'id', TryId(P, T), T);
        Rep(Tag + 'name', TryName(P, T), T);
        if WithEd then
            Rep(Tag + 'edId', TryEd(P, B), Format(B));
    end;

    local procedure Exec(var P: TestPage "BRX D_0"; Op: Text; Idx: Integer)
    var
        R: Record "BRW Row";
        B: Boolean;
        T: Text;
        Tag: Text;
    begin
        Tag := Format(Idx) + Op;
        Log.Step('<' + Op + '>');
        case Op of
            'F':
                Rep(Tag, TryFirst(P, B), Format(B));
            'NEXT':
                Rep(Tag, TryNext(P, B), Format(B));
            'PREV':
                Rep(Tag, TryPrev(P, B), Format(B));
            'LAST':
                Rep(Tag, TryLast(P, B), Format(B));
            'NEW':
                Rep(Tag, TryNewRow(P), 'ok');
            'SET':
                Rep(Tag, TrySet(P), 'ok');
            'PSET':
                Rep(Tag, TryPSet(P), 'ok');
            'PVAL':
                Rep(Tag, TryPVal(P, T), T);
            'FILT':
                Rep(Tag, TryFilt(P), 'ok');
            'DEL':
                Rep(Tag, TryDel(P), 'ok');
            'GOTO':
                Rep(Tag, TryGoto(P), 'ok');
            'INS':
                begin
                    R.Id := 150;
                    R.Name := 'ins';
                    R.Insert();
                    Log.Fact(Tag, 'ok');
                end;
            'CLOSE':
                begin
                    Rep(Tag, TryClose(P), 'ok');
                    Log.SetClosed();
                end;
        end;
        if not Log.IsClosed() then
            Reads(P, Tag + '.', false);
    end;

    local procedure RunOps(var P: TestPage "BRX D_0")
    var
        Ops: List of [Text];
        Op: Text;
        I: Integer;
    begin
        if Log.OpsText() = '' then
            exit;
        Ops := Log.OpsText().Split(',');
        foreach Op in Ops do begin
            I += 1;
            Exec(P, Op, I);
        end;
    end;

    local procedure Initialize(Seed: Integer; Hide: Boolean; Raise: Integer; Assign: Boolean; Ops: Text)
    var
        R: Record "BRW Row";
    begin
        R.DeleteAll();
        if Seed in [1, 2] then begin
            R.Id := 1;
            R.Name := 'one';
            R.Insert();
            R.Id := 2;
            R.Name := 'two';
            R.Insert();
        end;
        if Seed = 3 then begin
            R.Id := 1;
            R.Name := 'one';
            R.Insert();
        end;
        if Seed = 1 then begin
            R.Id := 150;
            R.Name := 'inview';
            R.Insert();
        end;
        ClearLastError();
        Log.Start(Hide, Raise, Assign, Ops);
    end;

    local procedure Dump()
    var
        R: Record "BRW Row";
    begin
        Log.Fact('rows', Format(R.Count()));
        Log.Dump(Observer);
    end;

    local procedure OpenAndRun(Kind: Text)
    var
        P: TestPage "BRX D_0";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryOpen(P, Kind);
        if Ok then
            Log.Fact('open', 'ok')
        else
            Log.Fact('open', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('open.code', GetLastErrorCode());
        Log.Fact('open.last', Clean(GetLastErrorText()));
        if not Ok then
            exit;
        Log.Step('|');
        Reads(P, 'o.', true);
        RunOps(P);
        if not Log.IsClosed() then begin
            Log.Step('<close>');
            Rep('close', TryClose(P), 'ok');
        end;
        Log.Fact('end.last', Clean(GetLastErrorText()));
        Log.Fact('end.code', GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure ModH(var P: TestPage "BRX D_0")
    begin
        Log.Step('<handler>');
        Reads(P, 'h.', true);
        RunOps(P);
    end;

    [PageHandler]
    procedure RunH(var P: TestPage "BRX D_0")
    begin
        Log.Step('<handler>');
        Reads(P, 'h.', true);
        RunOps(P);
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_First3x_NewOnceAtOpenPlus3()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First() (3 times): OnNewRecord runs once while the page opens and 3 more times during the calls; OnAfterGetCurrRecord runs once at open and 3 times during the calls; the open succeeds.
    begin
        Initialize(0, true, 0, false, 'F,F,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);AGCR(0|);|;<F>;New(0|);AGCR(0|);<F>;New(0|);AGCR(0|);<F>;New(0|);AGCR(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('2F', 'No');
        Observer.Expect('2F.id', '');
        Observer.Expect('2F.name', '');
        Observer.Expect('3F', 'No');
        Observer.Expect('3F.id', '');
        Observer.Expect('3F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_ErrorText_First3x_NewOnceAtOpenPlus3_ErrorHeld()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then First() (3 times): OnNewRecord runs once while the page opens and 3 more times during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1, false, 'F,F,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<F>;New(0|);<F>;New(0|);<F>;New(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX new raised');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('2F', 'No');
        Observer.Expect('2F.id', '');
        Observer.Expect('2F.name', '');
        Observer.Expect('3F', 'No');
        Observer.Expect('3F.id', '');
        Observer.Expect('3F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'BRX new raised');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenView_EmptyView_First3x_NewNeverAtOpen()
    // CLAIM: A Document page, opened with TestPage.OpenView over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First() (3 times): OnNewRecord does not run while the page opens; the open succeeds.
    begin
        Initialize(0, true, 0, false, 'F,F,F');
        OpenAndRun('View');
        Dump();
        Observer.Expect('trail', 'Init;Open;|;<F>;<F>;<F>;<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('2F', 'No');
        Observer.Expect('2F.id', '');
        Observer.Expect('2F.name', '');
        Observer.Expect('3F', 'No');
        Observer.Expect('3F.id', '');
        Observer.Expect('3F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenView_EmptyView_ErrorText_First3x_NewNeverAtOpen()
    // CLAIM: A Document page, opened with TestPage.OpenView over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then First() (3 times): OnNewRecord does not run while the page opens; the open succeeds.
    begin
        Initialize(0, true, 1, false, 'F,F,F');
        OpenAndRun('View');
        Dump();
        Observer.Expect('trail', 'Init;Open;|;<F>;<F>;<F>;<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('2F', 'No');
        Observer.Expect('2F.id', '');
        Observer.Expect('2F.name', '');
        Observer.Expect('3F', 'No');
        Observer.Expect('3F.id', '');
        Observer.Expect('3F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenNew_EmptyView_NewOnceAtOpen()
    // CLAIM: A Document page, opened with TestPage.OpenNew over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs: OnNewRecord runs once while the page opens; OnAfterGetCurrRecord runs once at open and zero times during the calls; the open succeeds.
    begin
        Initialize(0, true, 0, false, '');
        OpenAndRun('New');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);AGCR(0|);|;<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '0');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'Yes');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_AssertErrorOpenNew_EmptyView_ErrorText_NewOnceAtOpen_AssertErrorCatches()
    // CLAIM: A Document page, opened with TestPage.OpenNew inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text: OnNewRecord runs once while the page opens; asserterror catches an error (error text: Page New - BRX D_0 has to close.).
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 1, false, '');
        Ok := TryAe('AeNew');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);');
        Observer.Expect('ae.text', 'Page New - BRX D_0 has to close.');
        Observer.Expect('ae.code', 'FormAbort:Dialog');
        Observer.Expect('ae', 'caught');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_AssertErrorOpenNew_EmptyView_TestField_NewOnceAtOpen_AssertErrorCatches()
    // CLAIM: A Document page, opened with TestPage.OpenNew inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls TestField on the empty Id: OnNewRecord runs once while the page opens; asserterror catches an error (error text: Page New - BRX D_0 has to close.).
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 3, false, '');
        Ok := TryAe('AeNew');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);');
        Observer.Expect('ae.text', 'Page New - BRX D_0 has to close.');
        Observer.Expect('ae.code', 'FormAbort:TestField');
        Observer.Expect('ae', 'caught');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_AssertErrorOpenNew_EmptyView_ErrorEmptyText_NewOnceAtOpen_AssertErrorCatches()
    // CLAIM: A Document page, opened with TestPage.OpenNew inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error('): OnNewRecord runs once while the page opens; asserterror catches an error (error text: Page New - BRX D_0 has to close.).
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 2, false, '');
        Ok := TryAe('AeNew');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);');
        Observer.Expect('ae.text', 'Page New - BRX D_0 has to close.');
        Observer.Expect('ae.code', 'FormAbort:Dialog');
        Observer.Expect('ae', 'caught');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_AssertErrorOpenEdit_EmptyView_TestField_NewOnceAtOpen_AssertErrorCatches()
    // CLAIM: A Document page, opened with TestPage.OpenEdit inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls TestField on the empty Id: OnNewRecord runs once while the page opens; asserterror catches an error (error text: Page BRX D_0 has to close.).
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 3, false, '');
        Ok := TryAe('AeEdit');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);');
        Observer.Expect('ae.text', 'Page BRX D_0 has to close.');
        Observer.Expect('ae.code', 'FormAbort:TestField');
        Observer.Expect('ae', 'caught');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_AssertErrorOpenEdit_EmptyView_ErrorInfoMessage_NewOnceAtOpen_AssertErrorCatchesNothing()
    // CLAIM: A Document page, opened with TestPage.OpenEdit inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord raises an ErrorInfo with a message: OnNewRecord runs once while the page opens; asserterror catches nothing.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 4, false, '');
        Ok := TryAe('AeEdit');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);<opened>;QClose(0|);Close(0|);<closed>;');
        Observer.Expect('ae', 'ERR:An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_ErrorInfoMessage_First_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord raises an ErrorInfo with a message, then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 4, false, 'F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<F>;New(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX info raised');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'BRX info raised');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_AssertErrorOpenEdit_EmptyView_ErrorInfoNoMessage_NewOnceAtOpen_AssertErrorCatchesNothing()
    // CLAIM: A Document page, opened with TestPage.OpenEdit inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord raises an ErrorInfo without a message: OnNewRecord runs once while the page opens; asserterror catches nothing.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 5, false, '');
        Ok := TryAe('AeEdit');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);<opened>;QClose(0|);Close(0|);<closed>;');
        Observer.Expect('ae', 'ERR:An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_ErrorInfoNoMessage_First_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord raises an ErrorInfo without a message, then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 5, false, 'F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<F>;New(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_AssertErrorOpenEdit_EmptyView_ErrorInfoCollectible_NewOnceAtOpen_AssertErrorCatchesNothing()
    // CLAIM: A Document page, opened with TestPage.OpenEdit inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord raises a collectible ErrorInfo: OnNewRecord runs once while the page opens; asserterror catches nothing.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 6, false, '');
        Ok := TryAe('AeEdit');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);<opened>;QClose(0|);Close(0|);<closed>;');
        Observer.Expect('ae', 'ERR:An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_ErrorInfoCollectible_First_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord raises a collectible ErrorInfo, then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 6, false, 'F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<F>;New(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX info collectible');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'BRX info collectible');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_ErrorEmptyText_First_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error('), then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 2, false, 'F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<F>;New(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_AssertErrorOpenView_EmptyView_TestField_NewNeverAtOpen_AssertErrorCatchesNothing()
    // CLAIM: A Document page, opened with TestPage.OpenView inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls TestField on the empty Id: OnNewRecord does not run while the page opens; asserterror catches nothing.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 3, false, '');
        Ok := TryAe('AeView');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;<opened>;QClose(0|);Close(0|);<closed>;');
        Observer.Expect('ae', 'ERR:An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_AssertErrorOpenView_EmptyView_ErrorInfoMessage_NewNeverAtOpen_AssertErrorCatchesNothing()
    // CLAIM: A Document page, opened with TestPage.OpenView inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord raises an ErrorInfo with a message: OnNewRecord does not run while the page opens; asserterror catches nothing.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 4, false, '');
        Ok := TryAe('AeView');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;<opened>;QClose(0|);Close(0|);<closed>;');
        Observer.Expect('ae', 'ERR:An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunH')]
    procedure Document_PageRun_EmptyView_First_NewOnceAtOpenPlus1()
    // CLAIM: A Document page, opened with Page.Run with a page handler over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; OnAfterGetCurrRecord runs once at open and once during the calls; the call succeeds.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 0, false, 'F');
        ClearLastError();
        Ok := TryRun();
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);AGCR(0|);<handler>;<F>;New(0|);AGCR(0|);QClose(0|);Close(0|);');
        Observer.Expect('h.id', '');
        Observer.Expect('h.name', '');
        Observer.Expect('h.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('run', 'ok');
        Observer.Expect('run.last', '');
        Observer.Expect('run.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunH')]
    procedure Document_PageRun_EmptyView_ErrorText_First_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Document page, opened with Page.Run with a page handler over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; the call succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 1, false, 'F');
        ClearLastError();
        Ok := TryRun();
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);<handler>;<F>;New(0|);QClose(0|);Close(0|);');
        Observer.Expect('h.id', '');
        Observer.Expect('h.name', '');
        Observer.Expect('h.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('run', 'ok');
        Observer.Expect('run.last', 'BRX new raised');
        Observer.Expect('run.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModH')]
    procedure Document_PageRunModal_EmptyView_First_NewOnceAtOpenPlus1()
    // CLAIM: A Document page, opened with Page.RunModal with a modal handler over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; OnAfterGetCurrRecord runs once at open and once during the calls; the call succeeds.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 0, false, 'F');
        ClearLastError();
        Ok := TryRunModal();
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);AGCR(0|);<handler>;<F>;New(0|);AGCR(0|);QClose(0|);Close(0|);');
        Observer.Expect('h.id', '');
        Observer.Expect('h.name', '');
        Observer.Expect('h.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('run', 'ok');
        Observer.Expect('run.last', '');
        Observer.Expect('run.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModH')]
    procedure Document_PageRunModal_EmptyView_ErrorText_First_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Document page, opened with Page.RunModal with a modal handler over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; the call succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 1, false, 'F');
        ClearLastError();
        Ok := TryRunModal();
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);<handler>;<F>;New(0|);QClose(0|);Close(0|);');
        Observer.Expect('h.id', '');
        Observer.Expect('h.name', '');
        Observer.Expect('h.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('run', 'ok');
        Observer.Expect('run.last', 'BRX new raised');
        Observer.Expect('run.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModH')]
    procedure Document_AssertErrorRunModal_EmptyView_TestField_NewOnceAtOpen_AssertErrorCatches()
    // CLAIM: A Document page, opened with Page.RunModal inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls TestField on the empty Id: OnNewRecord runs once while the page opens; asserterror catches an error (error text: Id must have a value in BRW Row: Id=0. It cannot be zero or empty.).
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 3, false, '');
        Ok := TryAe('AeRunModal');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);');
        Observer.Expect('ae.text', 'Id must have a value in BRW Row: Id=0. It cannot be zero or empty.');
        Observer.Expect('ae.code', 'ClientPageAbort:FormAbort');
        Observer.Expect('ae', 'caught');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModH')]
    procedure Document_AssertErrorRunModal_EmptyView_ErrorInfoMessage_NewOnceAtOpen_AssertErrorCatchesNothing()
    // CLAIM: A Document page, opened with Page.RunModal inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord raises an ErrorInfo with a message: OnNewRecord runs once while the page opens; asserterror catches nothing.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 4, false, '');
        Ok := TryAe('AeRunModal');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);<handler>;QClose(0|);Close(0|);');
        Observer.Expect('h.id', '');
        Observer.Expect('h.name', '');
        Observer.Expect('h.edId', 'No');
        Observer.Expect('ae', 'ERR:An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModH')]
    procedure Document_PageRunModal_EmptyView_ErrorInfoCollectible_First_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Document page, opened with Page.RunModal with a modal handler over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord raises a collectible ErrorInfo, then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; the call succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 6, false, 'F');
        ClearLastError();
        Ok := TryRunModal();
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);<handler>;<F>;New(0|);QClose(0|);Close(0|);');
        Observer.Expect('h.id', '');
        Observer.Expect('h.name', '');
        Observer.Expect('h.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('run', 'ok');
        Observer.Expect('run.last', 'BRX info collectible');
        Observer.Expect('run.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_RowsNoFilter_FilterFirst_NewNeverAtOpenPlus2()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over a table with rows 1 and 2 and no view filter, where OnNewRecord only logs, then a TestPage filter Id 100..200, First(): OnNewRecord does not run while the page opens and 2 more times during the calls; OnAfterGetCurrRecord runs once at open and twice during the calls; the open succeeds.
    begin
        Initialize(2, false, 0, false, 'FILT,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;AGR(1|one);AGCR(1|one);|;<FILT>;New(0|);AGCR(0|);<F>;New(0|);AGCR(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '1');
        Observer.Expect('o.name', 'one');
        Observer.Expect('o.edId', 'Yes');
        Observer.Expect('1FILT', 'ok');
        Observer.Expect('1FILT.id', '');
        Observer.Expect('1FILT.name', '');
        Observer.Expect('2F', 'No');
        Observer.Expect('2F.id', '');
        Observer.Expect('2F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_OneRowNoFilter_DeleteRowFirst_NewNeverAtOpen()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over a table with one row (Id 1) and no view filter, where OnNewRecord only logs, then the Del action on the last row, First(): OnNewRecord does not run while the page opens; OnAfterGetCurrRecord runs once at open and zero times during the calls; the open succeeds.
    begin
        Initialize(3, false, 0, false, 'DEL,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;AGR(1|one);AGCR(1|one);|;<DEL>;AGR(1|one);QClose(0|);Close(0|);<F>;<close>;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '1');
        Observer.Expect('o.name', 'one');
        Observer.Expect('o.edId', 'Yes');
        Observer.Expect('1DEL', 'ok');
        Observer.Expect('1DEL.id', 'ERR:The TestPage is not open.');
        Observer.Expect('1DEL.name', 'ERR:The TestPage is not open.');
        Observer.Expect('2F', 'ERR:The TestPage is not open.');
        Observer.Expect('2F.id', 'ERR:The TestPage is not open.');
        Observer.Expect('2F.name', 'ERR:The TestPage is not open.');
        Observer.Expect('close', 'ERR:The TestPage is not open.');
        Observer.Expect('end.last', 'The TestPage is not open.');
        Observer.Expect('end.code', 'TestPageNotOpened');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_RowsNoFilter_ErrorText_FilterFirst_NewNeverAtOpenPlus2()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over a table with rows 1 and 2 and no view filter, where OnNewRecord calls Error with a text, then a TestPage filter Id 100..200, First(): OnNewRecord does not run while the page opens and 2 more times during the calls; OnAfterGetCurrRecord runs once at open and zero times during the calls; the open succeeds.
    begin
        Initialize(2, false, 1, false, 'FILT,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;AGR(1|one);AGCR(1|one);|;<FILT>;New(0|);<F>;New(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '1');
        Observer.Expect('o.name', 'one');
        Observer.Expect('o.edId', 'Yes');
        Observer.Expect('1FILT', 'ok');
        Observer.Expect('1FILT.id', '');
        Observer.Expect('1FILT.name', '');
        Observer.Expect('2F', 'No');
        Observer.Expect('2F.id', '');
        Observer.Expect('2F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'BRX new raised');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_OneRowNoFilter_ErrorText_DeleteRowFirst_NewNeverAtOpen()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over a table with one row (Id 1) and no view filter, where OnNewRecord calls Error with a text, then the Del action on the last row, First(): OnNewRecord does not run while the page opens; OnAfterGetCurrRecord runs once at open and zero times during the calls; the open succeeds.
    begin
        Initialize(3, false, 1, false, 'DEL,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;AGR(1|one);AGCR(1|one);|;<DEL>;AGR(1|one);QClose(0|);Close(0|);<F>;<close>;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '1');
        Observer.Expect('o.name', 'one');
        Observer.Expect('o.edId', 'Yes');
        Observer.Expect('1DEL', 'ok');
        Observer.Expect('1DEL.id', 'ERR:The TestPage is not open.');
        Observer.Expect('1DEL.name', 'ERR:The TestPage is not open.');
        Observer.Expect('2F', 'ERR:The TestPage is not open.');
        Observer.Expect('2F.id', 'ERR:The TestPage is not open.');
        Observer.Expect('2F.name', 'ERR:The TestPage is not open.');
        Observer.Expect('close', 'ERR:The TestPage is not open.');
        Observer.Expect('end.last', 'The TestPage is not open.');
        Observer.Expect('end.code', 'TestPageNotOpened');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_RowInView_First_NewNeverAtOpen()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over a table with one row inside the view (Id 150) and rows 1 and 2 outside it, where OnNewRecord only logs, then First(): OnNewRecord does not run while the page opens; OnAfterGetCurrRecord runs once at open and once during the calls; the open succeeds.
    begin
        Initialize(1, true, 0, false, 'F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;AGR(150|inview);AGCR(150|inview);|;<F>;AGR(150|inview);AGCR(150|inview);<close>;QClose(150|inview);Close(150|inview);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '150');
        Observer.Expect('o.name', 'inview');
        Observer.Expect('o.edId', 'Yes');
        Observer.Expect('1F', 'Yes');
        Observer.Expect('1F.id', '150');
        Observer.Expect('1F.name', 'inview');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_RowsOutsideView_First_NewOnceAtOpenPlus1()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over a table whose rows (Id 1, 2) all lie outside the view filter 100..200, where OnNewRecord only logs, then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; OnAfterGetCurrRecord runs once at open and once during the calls; the open succeeds.
    begin
        Initialize(2, true, 0, false, 'F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);AGCR(0|);|;<F>;New(0|);AGCR(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_RowsOutsideView_ErrorText_First_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over a table whose rows (Id 1, 2) all lie outside the view filter 100..200, where OnNewRecord calls Error with a text, then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(2, true, 1, false, 'F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<F>;New(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX new raised');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'BRX new raised');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_RowsNoFilter_First_NewNeverAtOpen()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over a table with rows 1 and 2 and no view filter, where OnNewRecord only logs, then First(): OnNewRecord does not run while the page opens; OnAfterGetCurrRecord runs once at open and once during the calls; the open succeeds.
    begin
        Initialize(2, false, 0, false, 'F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;AGR(1|one);AGCR(1|one);|;<F>;AGR(1|one);AGCR(1|one);<close>;QClose(1|one);Close(1|one);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '1');
        Observer.Expect('o.name', 'one');
        Observer.Expect('o.edId', 'Yes');
        Observer.Expect('1F', 'Yes');
        Observer.Expect('1F.id', '1');
        Observer.Expect('1F.name', 'one');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_FirstNextPreviousLast_NewOnceAtOpenPlus1()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(), Next(), Previous(), Last(): OnNewRecord runs once while the page opens and 1 more time during the calls; OnAfterGetCurrRecord runs once at open and once during the calls; the open succeeds.
    begin
        Initialize(0, true, 0, false, 'F,NEXT,PREV,LAST');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);AGCR(0|);|;<F>;New(0|);AGCR(0|);<NEXT>;<PREV>;<LAST>;<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('2NEXT', 'No');
        Observer.Expect('2NEXT.id', '');
        Observer.Expect('2NEXT.name', '');
        Observer.Expect('3PREV', 'No');
        Observer.Expect('3PREV.id', '');
        Observer.Expect('3PREV.name', '');
        Observer.Expect('4LAST', 'No');
        Observer.Expect('4LAST.id', '');
        Observer.Expect('4LAST.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_ErrorText_FirstNextPreviousLast_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then First(), Next(), Previous(), Last(): OnNewRecord runs once while the page opens and 1 more time during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1, false, 'F,NEXT,PREV,LAST');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<F>;New(0|);<NEXT>;<PREV>;<LAST>;<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX new raised');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('2NEXT', 'No');
        Observer.Expect('2NEXT.id', '');
        Observer.Expect('2NEXT.name', '');
        Observer.Expect('3PREV', 'No');
        Observer.Expect('3PREV.id', '');
        Observer.Expect('3PREV.name', '');
        Observer.Expect('4LAST', 'No');
        Observer.Expect('4LAST.id', '');
        Observer.Expect('4LAST.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'BRX new raised');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_NewSetIdSetVarReadVar_NewOnceAtOpenPlus1()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then New(), SetValue on the Id control, SetValue on the page-variable control, Value of the page-variable control: OnNewRecord runs once while the page opens and 1 more time during the calls; OnAfterGetCurrRecord runs once at open and once during the calls; the open succeeds.
    begin
        Initialize(0, true, 0, false, 'NEW,SET,PSET,PVAL');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);AGCR(0|);|;<NEW>;New(0|);AGCR(0|);<SET>;<PSET>;Ins;<PVAL>;<close>;QClose(77|);Close(77|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1NEW', 'ok');
        Observer.Expect('1NEW.id', '0');
        Observer.Expect('1NEW.name', '');
        Observer.Expect('2SET', 'ok');
        Observer.Expect('2SET.id', '77');
        Observer.Expect('2SET.name', '');
        Observer.Expect('3PSET', 'ERR:Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('3PSET.id', '77');
        Observer.Expect('3PSET.name', '');
        Observer.Expect('4PVAL', 'pv');
        Observer.Expect('4PVAL.id', '77');
        Observer.Expect('4PVAL.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('end.code', 'TestValidation');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_ErrorText_NewSetIdSetVarReadVar_NewOnceAtOpen_ErrorHeld()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then New(), SetValue on the Id control, SetValue on the page-variable control, Value of the page-variable control: OnNewRecord runs once while the page opens; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1, false, 'NEW,SET,PSET,PVAL');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<NEW>;<SET>;<PSET>;<PVAL>;<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX new raised');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1NEW', 'ERR:New method failed because Insert is not allowed. Page = BRX D_0, Id = <pageid>.');
        Observer.Expect('1NEW.id', '');
        Observer.Expect('1NEW.name', '');
        Observer.Expect('2SET', 'ERR:The row does not exist on the TestPage.');
        Observer.Expect('2SET.id', '');
        Observer.Expect('2SET.name', '');
        Observer.Expect('3PSET', 'ok');
        Observer.Expect('3PSET.id', '');
        Observer.Expect('3PSET.name', '');
        Observer.Expect('4PVAL', 'pv');
        Observer.Expect('4PVAL.id', '');
        Observer.Expect('4PVAL.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'The row does not exist on the TestPage.');
        Observer.Expect('end.code', 'TestRowNotFound');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_AssignsNameFirst_First_NewOnceAtOpenPlus1()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord first assigns Rec.Name, then only logs, then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; OnAfterGetCurrRecord runs once at open and once during the calls; the open succeeds.
    begin
        Initialize(0, true, 0, true, 'F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);AGCR(0|assigned);|;<F>;New(0|);AGCR(0|assigned);<close>;QClose(0|assigned);Close(0|assigned);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_ErrorText_AssignsNameFirst_First_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord first assigns Rec.Name, then calls Error with a text, then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1, true, 'F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<F>;New(0|);<close>;QClose(0|assigned);Close(0|assigned);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX new raised');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'BRX new raised');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_ErrorInfoMessage_AssignsNameFirst_First_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord first assigns Rec.Name, then raises an ErrorInfo with a message, then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 4, true, 'F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<F>;New(0|);<close>;QClose(0|assigned);Close(0|assigned);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX info raised');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'BRX info raised');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_AssertErrorOpenEdit_EmptyView_TestField_AssignsNameFirst_NewOnceAtOpen_AssertErrorCatches()
    // CLAIM: A Document page, opened with TestPage.OpenEdit inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord first assigns Rec.Name, then calls TestField on the empty Id: OnNewRecord runs once while the page opens; asserterror catches an error (error text: Page BRX D_0 has to close.).
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 3, true, '');
        Ok := TryAe('AeEdit');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);');
        Observer.Expect('ae.text', 'Page BRX D_0 has to close.');
        Observer.Expect('ae.code', 'FormAbort:TestField');
        Observer.Expect('ae', 'caught');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_InsertRowFirst2x_NewOnceAtOpen()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then an insert of a row (Id 150) from the test, First() (2 times): OnNewRecord runs once while the page opens; OnAfterGetCurrRecord runs once at open and twice during the calls; the open succeeds.
    begin
        Initialize(0, true, 0, false, 'INS,F,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);AGCR(0|);|;<INS>;<F>;AGR(150|ins);AGCR(150|ins);<F>;AGR(150|ins);AGCR(150|ins);<close>;QClose(150|ins);Close(150|ins);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1INS', 'ok');
        Observer.Expect('1INS.id', '');
        Observer.Expect('1INS.name', '');
        Observer.Expect('2F', 'Yes');
        Observer.Expect('2F.id', '150');
        Observer.Expect('2F.name', 'ins');
        Observer.Expect('3F', 'Yes');
        Observer.Expect('3F.id', '150');
        Observer.Expect('3F.name', 'ins');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_ErrorText_InsertRowFirst2x_NewOnceAtOpen_ErrorHeld()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then an insert of a row (Id 150) from the test, First() (2 times): OnNewRecord runs once while the page opens; OnAfterGetCurrRecord runs zero times at open and twice during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1, false, 'INS,F,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<INS>;<F>;AGR(150|ins);AGCR(150|ins);<F>;AGR(150|ins);AGCR(150|ins);<close>;QClose(150|ins);Close(150|ins);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX new raised');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1INS', 'ok');
        Observer.Expect('1INS.id', '');
        Observer.Expect('1INS.name', '');
        Observer.Expect('2F', 'Yes');
        Observer.Expect('2F.id', '150');
        Observer.Expect('2F.name', 'ins');
        Observer.Expect('3F', 'Yes');
        Observer.Expect('3F.id', '150');
        Observer.Expect('3F.name', 'ins');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'BRX new raised');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_ReadVarSetVarReadVarFirst_NewOnceAtOpenPlus1()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then Value of the page-variable control, SetValue on the page-variable control, Value of the page-variable control, First(): OnNewRecord runs once while the page opens and 1 more time during the calls; OnAfterGetCurrRecord runs once at open and once during the calls; the open succeeds.
    begin
        Initialize(0, true, 0, false, 'PVAL,PSET,PVAL,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);AGCR(0|);|;<PVAL>;<PSET>;<PVAL>;<F>;New(0|);AGCR(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1PVAL', '');
        Observer.Expect('1PVAL.id', '');
        Observer.Expect('1PVAL.name', '');
        Observer.Expect('2PSET', 'ok');
        Observer.Expect('2PSET.id', '');
        Observer.Expect('2PSET.name', '');
        Observer.Expect('3PVAL', 'pv');
        Observer.Expect('3PVAL.id', '');
        Observer.Expect('3PVAL.name', '');
        Observer.Expect('4F', 'No');
        Observer.Expect('4F.id', '');
        Observer.Expect('4F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_ErrorText_ReadVarSetVarReadVarFirst_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then Value of the page-variable control, SetValue on the page-variable control, Value of the page-variable control, First(): OnNewRecord runs once while the page opens and 1 more time during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1, false, 'PVAL,PSET,PVAL,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<PVAL>;<PSET>;<PVAL>;<F>;New(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX new raised');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1PVAL', '');
        Observer.Expect('1PVAL.id', '');
        Observer.Expect('1PVAL.name', '');
        Observer.Expect('2PSET', 'ok');
        Observer.Expect('2PSET.id', '');
        Observer.Expect('2PSET.name', '');
        Observer.Expect('3PVAL', 'pv');
        Observer.Expect('3PVAL.id', '');
        Observer.Expect('3PVAL.name', '');
        Observer.Expect('4F', 'No');
        Observer.Expect('4F.id', '');
        Observer.Expect('4F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'BRX new raised');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_FilterFirst2x_NewOnceAtOpenPlus3()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then a TestPage filter Id 100..200, First() (2 times): OnNewRecord runs once while the page opens and 3 more times during the calls; OnAfterGetCurrRecord runs once at open and 3 times during the calls; the open succeeds.
    begin
        Initialize(0, true, 0, false, 'FILT,F,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);AGCR(0|);|;<FILT>;New(0|);AGCR(0|);<F>;New(0|);AGCR(0|);<F>;New(0|);AGCR(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1FILT', 'ok');
        Observer.Expect('1FILT.id', '');
        Observer.Expect('1FILT.name', '');
        Observer.Expect('2F', 'No');
        Observer.Expect('2F.id', '');
        Observer.Expect('2F.name', '');
        Observer.Expect('3F', 'No');
        Observer.Expect('3F.id', '');
        Observer.Expect('3F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_ErrorText_FilterFirst2x_NewOnceAtOpenPlus3_ErrorHeld()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then a TestPage filter Id 100..200, First() (2 times): OnNewRecord runs once while the page opens and 3 more times during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1, false, 'FILT,F,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<FILT>;New(0|);<F>;New(0|);<F>;New(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX new raised');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1FILT', 'ok');
        Observer.Expect('1FILT.id', '');
        Observer.Expect('1FILT.name', '');
        Observer.Expect('2F', 'No');
        Observer.Expect('2F.id', '');
        Observer.Expect('2F.name', '');
        Observer.Expect('3F', 'No');
        Observer.Expect('3F.id', '');
        Observer.Expect('3F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'BRX new raised');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_FirstClose_NewOnceAtOpenPlus1()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(), Close(): OnNewRecord runs once while the page opens and 1 more time during the calls; OnAfterGetCurrRecord runs once at open and once during the calls; the open succeeds.
    begin
        Initialize(0, true, 0, false, 'F,CLOSE');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);AGCR(0|);|;<F>;New(0|);AGCR(0|);<CLOSE>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('2CLOSE', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_EmptyView_ErrorText_FirstClose_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then First(), Close(): OnNewRecord runs once while the page opens and 1 more time during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1, false, 'F,CLOSE');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<F>;New(0|);<CLOSE>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX new raised');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('2CLOSE', 'ok');
        Observer.Expect('end.last', 'BRX new raised');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_RowsOutsideView_GoToFirst_NewOnceAtOpenPlus2()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over a table whose rows (Id 1, 2) all lie outside the view filter 100..200, where OnNewRecord only logs, then GoToRecord(1), First(): OnNewRecord runs once while the page opens and 2 more times during the calls; OnAfterGetCurrRecord runs once at open and twice during the calls; the open succeeds.
    begin
        Initialize(2, true, 0, false, 'GOTO,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);AGCR(0|);|;<GOTO>;New(0|);AGCR(0|);<F>;New(0|);AGCR(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1GOTO', 'ERR:The row does not exist on the TestPage.');
        Observer.Expect('1GOTO.id', '');
        Observer.Expect('1GOTO.name', '');
        Observer.Expect('2F', 'No');
        Observer.Expect('2F.id', '');
        Observer.Expect('2F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'The row does not exist on the TestPage.');
        Observer.Expect('end.code', 'TestRowNotFound');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OpenEdit_RowsOutsideView_ErrorText_GoToFirst_NewOnceAtOpenPlus2_ErrorHeld()
    // CLAIM: A Document page, opened with TestPage.OpenEdit over a table whose rows (Id 1, 2) all lie outside the view filter 100..200, where OnNewRecord calls Error with a text, then GoToRecord(1), First(): OnNewRecord runs once while the page opens and 2 more times during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(2, true, 1, false, 'GOTO,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<GOTO>;New(0|);<F>;New(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX new raised');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1GOTO', 'ERR:The row does not exist on the TestPage.');
        Observer.Expect('1GOTO.id', '');
        Observer.Expect('1GOTO.name', '');
        Observer.Expect('2F', 'No');
        Observer.Expect('2F.id', '');
        Observer.Expect('2F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'BRX new raised');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;
}
