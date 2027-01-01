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
codeunit 54322 "BRX T D_Find"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BRX Log";
        Observer: Codeunit "Probe Observer";

    [TryFunction]
    local procedure TryOpen(var P: TestPage "BRX D_Find"; Kind: Text)
    begin
        case Kind of
            'Edit': P.OpenEdit();
            'View': P.OpenView();
            'New': P.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TryFirst(var P: TestPage "BRX D_Find"; var R: Boolean)
    begin
        R := P.First();
    end;

    [TryFunction]
    local procedure TryNext(var P: TestPage "BRX D_Find"; var R: Boolean)
    begin
        R := P.Next();
    end;

    [TryFunction]
    local procedure TryPrev(var P: TestPage "BRX D_Find"; var R: Boolean)
    begin
        R := P.Previous();
    end;

    [TryFunction]
    local procedure TryLast(var P: TestPage "BRX D_Find"; var R: Boolean)
    begin
        R := P.Last();
    end;

    [TryFunction]
    local procedure TryNewRow(var P: TestPage "BRX D_Find")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryId(var P: TestPage "BRX D_Find"; var R: Text)
    begin
        R := P.Id.Value();
    end;

    [TryFunction]
    local procedure TryName(var P: TestPage "BRX D_Find"; var R: Text)
    begin
        R := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryEd(var P: TestPage "BRX D_Find"; var R: Boolean)
    begin
        R := P.Id.Editable();
    end;

    [TryFunction]
    local procedure TryPVal(var P: TestPage "BRX D_Find"; var R: Text)
    begin
        R := P.PV.Value();
    end;

    [TryFunction]
    local procedure TrySet(var P: TestPage "BRX D_Find")
    begin
        P.Id.SetValue(77);
    end;

    [TryFunction]
    local procedure TryPSet(var P: TestPage "BRX D_Find")
    begin
        P.PV.SetValue('pv');
    end;

    [TryFunction]
    local procedure TryFilt(var P: TestPage "BRX D_Find")
    begin
        P.Filter.SetFilter(Id, '100..200');
    end;

    [TryFunction]
    local procedure TryDel(var P: TestPage "BRX D_Find")
    begin
        P.Del.Invoke();
    end;

    [TryFunction]
    local procedure TryGoto(var P: TestPage "BRX D_Find")
    var
        R: Record "BRW Row";
    begin
        R.Get(1);
        P.GoToRecord(R);
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "BRX D_Find")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Page.Run(Page::"BRX D_Find");
    end;

    [TryFunction]
    local procedure TryRunModal()
    begin
        Page.RunModal(Page::"BRX D_Find");
    end;

    local procedure OpenPlain(Kind: Text)
    var
        P: TestPage "BRX D_Find";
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
                asserterror Page.Run(Page::"BRX D_Find");
            'AeRunModal':
                asserterror Page.RunModal(Page::"BRX D_Find");
            else
                asserterror OpenPlain(Kind);
        end;
        Log.Fact('ae.text', Clean(GetLastErrorText()));
        Log.Fact('ae.code', GetLastErrorCode());
    end;

    local procedure Clean(T: Text): Text
    begin
        exit(T.Replace(Format(Page::"BRX D_Find"), '<pageid>'));
    end;

    local procedure Rep(Name: Text; Ok: Boolean; Val: Text)
    begin
        if Ok then
            Log.Fact(Name, Val)
        else
            Log.Fact(Name, 'ERR:' + Clean(GetLastErrorText()));
    end;

    local procedure Reads(var P: TestPage "BRX D_Find"; Tag: Text; WithEd: Boolean)
    var
        B: Boolean;
        T: Text;
    begin
        Rep(Tag + 'id', TryId(P, T), T);
        Rep(Tag + 'name', TryName(P, T), T);
        if WithEd then
            Rep(Tag + 'edId', TryEd(P, B), Format(B));
    end;

    local procedure Exec(var P: TestPage "BRX D_Find"; Op: Text; Idx: Integer)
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

    local procedure RunOps(var P: TestPage "BRX D_Find")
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
        P: TestPage "BRX D_Find";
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
    procedure ModH(var P: TestPage "BRX D_Find")
    begin
        Log.Step('<handler>');
        Reads(P, 'h.', true);
        RunOps(P);
    end;

    [PageHandler]
    procedure RunH(var P: TestPage "BRX D_Find")
    begin
        Log.Step('<handler>');
        Reads(P, 'h.', true);
        RunOps(P);
    end;

    [Test]
    procedure Document_OnFindRecord_OpenEdit_EmptyView_First3x_NewOnceAtOpenPlus3()
    // CLAIM: A Document page with an OnFindRecord trigger, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First() (3 times): OnNewRecord runs once while the page opens and 3 more times during the calls; OnAfterGetCurrRecord runs once at open and 3 times during the calls; the open succeeds.
    begin
        Initialize(0, true, 0, false, 'F,F,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;Find;New(0|);AGCR(0|);|;<F>;Find;New(0|);AGCR(0|);<F>;Find;New(0|);AGCR(0|);<F>;Find;New(0|);AGCR(0|);<close>;QClose(0|);Close(0|);');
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
    procedure Document_OnFindRecord_OpenEdit_EmptyView_ErrorText_FirstNextClose_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Document page with an OnFindRecord trigger, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then First(), Next(), Close(): OnNewRecord runs once while the page opens and 1 more time during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1, false, 'F,NEXT,CLOSE');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;Find;New(0|);|;<F>;Find;New(0|);<NEXT>;<CLOSE>;QClose(0|);Close(0|);');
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
        Observer.Expect('3CLOSE', 'ok');
        Observer.Expect('end.last', 'BRX new raised');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OnFindRecord_AssertErrorOpenEdit_EmptyView_TestField_NewOnceAtOpen_AssertErrorCatches()
    // CLAIM: A Document page with an OnFindRecord trigger, opened with TestPage.OpenEdit inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls TestField on the empty Id: OnNewRecord runs once while the page opens; asserterror catches an error (error text: Page BRX D_Find has to close.).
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
        Observer.Expect('trail', 'Init;Open;Find;New(0|);');
        Observer.Expect('ae.text', 'Page BRX D_Find has to close.');
        Observer.Expect('ae.code', 'FormAbort:TestField');
        Observer.Expect('ae', 'caught');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Document_OnFindRecord_OpenEdit_EmptyView_ErrorInfoMessage_First_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Document page with an OnFindRecord trigger, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord raises an ErrorInfo with a message, then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 4, false, 'F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;Find;New(0|);|;<F>;Find;New(0|);<close>;QClose(0|);Close(0|);');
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
    [HandlerFunctions('ModH')]
    procedure Document_OnFindRecord_PageRunModal_EmptyView_ErrorText_First_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Document page with an OnFindRecord trigger, opened with Page.RunModal with a modal handler over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; the call succeeds and GetLastErrorCode is Dialog:TargetInvocation.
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
        Observer.Expect('trail', 'Init;Open;Find;Find;New(0|);<handler>;<F>;Find;New(0|);QClose(0|);Close(0|);');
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
}
