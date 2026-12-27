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
codeunit 54364 "BRX T C_Ins"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BRX Log";
        Observer: Codeunit "Probe Observer";

    [TryFunction]
    local procedure TryOpen(var P: TestPage "BRX C_Ins"; Kind: Text)
    begin
        case Kind of
            'Edit': P.OpenEdit();
            'View': P.OpenView();
            'New': P.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TryFirst(var P: TestPage "BRX C_Ins"; var R: Boolean)
    begin
        R := P.First();
    end;

    [TryFunction]
    local procedure TryNext(var P: TestPage "BRX C_Ins"; var R: Boolean)
    begin
        R := P.Next();
    end;

    [TryFunction]
    local procedure TryPrev(var P: TestPage "BRX C_Ins"; var R: Boolean)
    begin
        R := P.Previous();
    end;

    [TryFunction]
    local procedure TryLast(var P: TestPage "BRX C_Ins"; var R: Boolean)
    begin
        R := P.Last();
    end;

    [TryFunction]
    local procedure TryNewRow(var P: TestPage "BRX C_Ins")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryId(var P: TestPage "BRX C_Ins"; var R: Text)
    begin
        R := P.Id.Value();
    end;

    [TryFunction]
    local procedure TryName(var P: TestPage "BRX C_Ins"; var R: Text)
    begin
        R := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryEd(var P: TestPage "BRX C_Ins"; var R: Boolean)
    begin
        R := P.Id.Editable();
    end;

    [TryFunction]
    local procedure TryPVal(var P: TestPage "BRX C_Ins"; var R: Text)
    begin
        R := P.PV.Value();
    end;

    [TryFunction]
    local procedure TrySet(var P: TestPage "BRX C_Ins")
    begin
        P.Id.SetValue(77);
    end;

    [TryFunction]
    local procedure TryPSet(var P: TestPage "BRX C_Ins")
    begin
        P.PV.SetValue('pv');
    end;

    [TryFunction]
    local procedure TryFilt(var P: TestPage "BRX C_Ins")
    begin
        P.Filter.SetFilter(Id, '100..200');
    end;

    [TryFunction]
    local procedure TryDel(var P: TestPage "BRX C_Ins")
    begin
        P.Del.Invoke();
    end;

    [TryFunction]
    local procedure TryGoto(var P: TestPage "BRX C_Ins")
    var
        R: Record "BRW Row";
    begin
        R.Get(1);
        P.GoToRecord(R);
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "BRX C_Ins")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Page.Run(Page::"BRX C_Ins");
    end;

    [TryFunction]
    local procedure TryRunModal()
    begin
        Page.RunModal(Page::"BRX C_Ins");
    end;

    local procedure OpenPlain(Kind: Text)
    var
        P: TestPage "BRX C_Ins";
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
                asserterror Page.Run(Page::"BRX C_Ins");
            'AeRunModal':
                asserterror Page.RunModal(Page::"BRX C_Ins");
            else
                asserterror OpenPlain(Kind);
        end;
        Log.Fact('ae.text', Clean(GetLastErrorText()));
        Log.Fact('ae.code', GetLastErrorCode());
    end;

    local procedure Clean(T: Text): Text
    begin
        exit(T.Replace(Format(Page::"BRX C_Ins"), '<pageid>'));
    end;

    local procedure Rep(Name: Text; Ok: Boolean; Val: Text)
    begin
        if Ok then
            Log.Fact(Name, Val)
        else
            Log.Fact(Name, 'ERR:' + Clean(GetLastErrorText()));
    end;

    local procedure Reads(var P: TestPage "BRX C_Ins"; Tag: Text; WithEd: Boolean)
    var
        B: Boolean;
        T: Text;
    begin
        Rep(Tag + 'id', TryId(P, T), T);
        Rep(Tag + 'name', TryName(P, T), T);
        if WithEd then
            Rep(Tag + 'edId', TryEd(P, B), Format(B));
    end;

    local procedure Exec(var P: TestPage "BRX C_Ins"; Op: Text; Idx: Integer)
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

    local procedure RunOps(var P: TestPage "BRX C_Ins")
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
        P: TestPage "BRX C_Ins";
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
        Log.SideFact('open');
        RunOps(P);
        if not Log.IsClosed() then begin
            Log.Step('<close>');
            Rep('close', TryClose(P), 'ok');
        end;
        Log.Fact('end.last', Clean(GetLastErrorText()));
        Log.Fact('end.code', GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure ModH(var P: TestPage "BRX C_Ins")
    begin
        Log.Step('<handler>');
        Reads(P, 'h.', true);
        Log.SideFact('open');
        RunOps(P);
    end;

    [PageHandler]
    procedure RunH(var P: TestPage "BRX C_Ins")
    begin
        Log.Step('<handler>');
        Reads(P, 'h.', true);
        Log.SideFact('open');
        RunOps(P);
    end;

    [Test]
    procedure Card_SecondTable_OpenEdit_EmptyView_InsertThenError_First2x_NewOnceAtOpenPlus2_ErrorHeld()
    // CLAIM: A Card page whose Editable expression is false after OnOpenPage and that has a second table the OnNewRecord write goes to, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord inserts a row into a second table, then calls Error, then First() (2 times): OnNewRecord runs once while the page opens and 2 more times during the calls; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 7, false, 'F,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<F>;New(0|);<F>;New(0|);<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX new raised');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('side.open', '1');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('2F', 'No');
        Observer.Expect('2F.id', '');
        Observer.Expect('2F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'BRX new raised');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Expect('side.end', '3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModH')]
    procedure Card_SecondTable_PageRunModal_EmptyView_InsertThenError_First_NewOnceAtOpenPlus1_ErrorHeld()
    // CLAIM: A Card page whose Editable expression is false after OnOpenPage and that has a second table the OnNewRecord write goes to, opened with Page.RunModal with a modal handler over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord inserts a row into a second table, then calls Error, then First(): OnNewRecord runs once while the page opens and 1 more time during the calls; the call succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 7, false, 'F');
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
        Observer.Expect('side.open', '1');
        Observer.Expect('1F', 'No');
        Observer.Expect('1F.id', '');
        Observer.Expect('1F.name', '');
        Observer.Expect('run', 'ok');
        Observer.Expect('run.last', 'BRX new raised');
        Observer.Expect('run.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Expect('side.end', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Card_SecondTable_AssertErrorOpenEdit_EmptyView_InsertThenError_NewOnceAtOpen_AssertErrorCatchesNothing()
    // CLAIM: A Card page whose Editable expression is false after OnOpenPage and that has a second table the OnNewRecord write goes to, opened with TestPage.OpenEdit inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord inserts a row into a second table, then calls Error: OnNewRecord runs once while the page opens; asserterror catches nothing.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 7, false, '');
        Ok := TryAe('AeEdit');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);<opened>;QClose(0|);Close(0|);<closed>;');
        Observer.Expect('ae', 'ERR:An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('rows', '0');
        Observer.Expect('side.end', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModH')]
    procedure Card_SecondTable_AssertErrorRunModal_EmptyView_InsertThenError_NewOnceAtOpen_AssertErrorCatchesNothing()
    // CLAIM: A Card page whose Editable expression is false after OnOpenPage and that has a second table the OnNewRecord write goes to, opened with Page.RunModal inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord inserts a row into a second table, then calls Error: OnNewRecord runs once while the page opens; asserterror catches nothing.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 7, false, '');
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
        Observer.Expect('side.open', '1');
        Observer.Expect('ae', 'ERR:An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('rows', '0');
        Observer.Expect('side.end', '1');
        Observer.Verify();
    end;
}
