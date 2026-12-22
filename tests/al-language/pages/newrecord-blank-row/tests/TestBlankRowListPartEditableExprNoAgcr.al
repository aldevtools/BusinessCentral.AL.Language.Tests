// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects: this folder (tables, log, pages, test codeunits)
// local object: the pages and the SingleInstance log of the blank-row probe; each test codeunit opens one page shape
// Probe: al-runner issue 6924; written against BC on the corpus CI matrix (27.5, 28.5, 29.0); every literal asserted below is what that tier produced.
// Existing cases compared (corpus standing rule 4): pages/opennew-findrecord/OpenNewFindRecord.al (OpenNew over an empty table without a view filter, OnFindRecord trace),
//   pages/triggers/FilterChangeNewLine.al (SetValue after a filter on a TestPage) and pages/actions/ActionFilterEmptyView.al (the cursor after an action leaves no row) assert other facts.
//   The cells here assert which of OnNewRecord and OnAfterGetCurrRecord run, how often and in what order, when a page opens over a view that holds no row, and none of them repeats an existing case.
// Facts: a TestPage (or Page.Run / Page.RunModal with a handler) opens a page whose OnOpenPage filters the table to an empty view, and whose
//   OnNewRecord logs or raises. Axes: page type, the repeater property Editable, the page's own Editable (property, CurrPage.Editable), open mode,
//   error shape, rows outside the view, AfterGetCurrRecord, system parts, CurrPage.Update, a subscriber that empties the view, calls after the open.
codeunit 54265 "BRW T P_E5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BRW Log";
        Observer: Codeunit "Probe Observer";

    [TryFunction]
    local procedure TryOpen(var P: TestPage "BRW H P_E5"; Kind: Text)
    begin
        case Kind of
            'Edit': P.OpenEdit();
            'View': P.OpenView();
            'New': P.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TryFirst(var P: TestPage "BRW H P_E5"; var R: Boolean)
    begin
        R := P.Sub.First();
    end;

    [TryFunction]
    local procedure TryNext(var P: TestPage "BRW H P_E5"; var R: Boolean)
    begin
        R := P.Sub.Next();
    end;

    [TryFunction]
    local procedure TryLast(var P: TestPage "BRW H P_E5"; var R: Boolean)
    begin
        R := P.Sub.Last();
    end;

    [TryFunction]
    local procedure TryNewRow(var P: TestPage "BRW H P_E5")
    begin
        P.Sub.New();
    end;

    [TryFunction]
    local procedure TryId(var P: TestPage "BRW H P_E5"; var R: Text)
    begin
        R := P.Sub.Id.Value();
    end;

    [TryFunction]
    local procedure TryName(var P: TestPage "BRW H P_E5"; var R: Text)
    begin
        R := P.Sub.Name.Value();
    end;

    [TryFunction]
    local procedure TryEd(var P: TestPage "BRW H P_E5"; var R: Boolean)
    begin
        R := P.Sub.Id.Editable();
    end;

    [TryFunction]
    local procedure TrySet(var P: TestPage "BRW H P_E5")
    begin
        P.Sub.Id.SetValue(77);
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "BRW H P_E5")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Page.Run(Page::"BRW H P_E5");
    end;

    [TryFunction]
    local procedure TryRunModal()
    begin
        Page.RunModal(Page::"BRW H P_E5");
    end;

    local procedure OpenPlain(Kind: Text)
    var
        P: TestPage "BRW H P_E5";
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
        asserterror OpenPlain(Kind);
        Log.Fact('ae.text', GetLastErrorText());
        Log.Fact('ae.code', GetLastErrorCode());
    end;

    local procedure Rep(Name: Text; Ok: Boolean; Val: Text)
    begin
        if Ok then
            Log.Fact(Name, Val)
        else
            Log.Fact(Name, 'ERR:' + GetLastErrorText());
    end;

    local procedure Reads(var P: TestPage "BRW H P_E5"; Tag: Text)
    var
        B: Boolean;
        T: Text;
    begin
        Rep(Tag + 'id', TryId(P, T), T);
        Rep(Tag + 'name', TryName(P, T), T);
        Rep(Tag + 'edId', TryEd(P, B), Format(B));
    end;

    local procedure Initialize(Seed: Integer; Hide: Boolean; Raise: Integer)
    var
        R: Record "BRW Row";
        H: Record "BRW Head";
    begin
        R.DeleteAll();
        H.DeleteAll();
        H.Code := 'H1';
        H.Insert();
        if Seed > 0 then begin
            R.Id := 1;
            R.Name := 'one';
            R.Insert();
            R.Id := 2;
            R.Name := 'two';
            R.Insert();
        end;
        if Seed = 1 then begin
            R.Id := 150;
            R.Name := 'inview';
            R.Insert();
        end;
        ClearLastError();
        Log.Start(Hide, Raise);
    end;

    local procedure Dump()
    var
        R: Record "BRW Row";
    begin
        Log.Fact('rows', Format(R.Count()));
        Log.Dump(Observer);
    end;

    local procedure OpenAndRead(Kind: Text; Post: Text)
    var
        P: TestPage "BRW H P_E5";
        B: Boolean;
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryOpen(P, Kind);
        if Ok then
            Log.Fact('open', 'ok')
        else
            Log.Fact('open', 'ERR:' + GetLastErrorText());
        Log.Fact('open.code', GetLastErrorCode());
        Log.Fact('open.last', GetLastErrorText());
        if not Ok then
            exit;
        Log.Step('|');
        Rep('first', TryFirst(P, B), Format(B));
        Reads(P, 'r1.');
        case Post of
            'new':
                begin
                    Log.Step('<new>');
                    Rep('new', TryNewRow(P), 'ok');
                    Reads(P, 'n1.');
                end;
            'set':
                begin
                    Log.Step('<set>');
                    Rep('set', TrySet(P), 'ok');
                    Reads(P, 's1.');
                end;
            'next':
                begin
                    Log.Step('<next>');
                    Rep('next', TryNext(P, B), Format(B));
                    Reads(P, 'x1.');
                end;
            'seq':
                begin
                    Log.Step('<seqnew>');
                    Rep('new', TryNewRow(P), 'ok');
                    Reads(P, 'n1.');
                    Log.Step('<seqset>');
                    Rep('set', TrySet(P), 'ok');
                    Reads(P, 's1.');
                    Log.Step('<seqnext>');
                    Rep('next', TryNext(P, B), Format(B));
                    Reads(P, 'x1.');
                end;
            'last':
                begin
                    Log.Step('<last>');
                    Rep('last', TryLast(P, B), Format(B));
                    Reads(P, 'l1.');
                end;
        end;
        Log.Fact('pre.close.last', GetLastErrorText());
        Log.Step('<close>');
        Rep('close', TryClose(P), 'ok');
        Log.Fact('end.last', GetLastErrorText());
        Log.Fact('end.code', GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure ModH(var P: TestPage "BRW H P_E5")
    var
        B: Boolean;
    begin
        Log.Step('<handler>');
        Rep('first', TryFirst(P, B), Format(B));
        Reads(P, 'r1.');
    end;

    [PageHandler]
    procedure RunH(var P: TestPage "BRW H P_E5")
    var
        B: Boolean;
    begin
        Log.Step('<handler>');
        Rep('first', TryFirst(P, B), Format(B));
        Reads(P, 'r1.');
        P.Close();
    end;

    [Test]
    procedure ListPart_EditableExprNoAgcr_OpenEdit_EmptyView_First_NewTwiceAtOpen()
    // CLAIM: A ListPart page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(): OnNewRecord runs twice while the page opens; the open succeeds.
    begin
        Initialize(0, true, 0);
        OpenAndRead('Edit', 'none');
        Dump();
        Observer.Expect('trail', 'Init;H.Open;Open;H.AGR;New;New;|;<close>;QClose;Close;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('pre.close.last', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_EditableExprNoAgcr_OpenEdit_EmptyView_ErrorText_First_NewTwiceAtOpen_ErrorHeld()
    // CLAIM: A ListPart page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then First(): OnNewRecord runs twice while the page opens; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1);
        OpenAndRead('Edit', 'none');
        Dump();
        Observer.Expect('trail', 'Init;H.Open;Open;H.AGR;New;New;|;<close>;QClose;Close;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRW new raised');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('pre.close.last', 'BRW new raised');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'BRW new raised');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_EditableExprNoAgcr_OpenView_EmptyView_First_NewOnceAtOpen()
    // CLAIM: A ListPart page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenView over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(): OnNewRecord runs once while the page opens; the open succeeds.
    begin
        Initialize(0, true, 0);
        OpenAndRead('View', 'none');
        Dump();
        Observer.Expect('trail', 'Init;H.Open;Open;H.AGR;New;|;<close>;QClose;Close;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('pre.close.last', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_EditableExprNoAgcr_AssertErrorOpenEdit_EmptyView_NewTwiceAtOpen_AssertErrorCatchesNothing()
    // CLAIM: A ListPart page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs: OnNewRecord runs twice while the page opens; asserterror catches nothing.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 0);
        Ok := TryAe('AeEdit');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + GetLastErrorText());
        Dump();
        Observer.Expect('trail', 'Init;H.Open;Open;H.AGR;New;New;<opened>;QClose;Close;<closed>;');
        Observer.Expect('ae', 'ERR:An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_EditableExprNoAgcr_AssertErrorOpenEdit_EmptyView_TestField_NewOnceAtOpen_AssertErrorCatches()
    // CLAIM: A ListPart page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls TestField on the empty Id: OnNewRecord runs once while the page opens; asserterror catches an error (error text: Page BRW H P_E5 - H1 has to close.).
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 3);
        Ok := TryAe('AeEdit');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + GetLastErrorText());
        Dump();
        Observer.Expect('trail', 'Init;H.Open;Open;H.AGR;New;');
        Observer.Expect('ae.text', 'Page BRW H P_E5 - H1 has to close.');
        Observer.Expect('ae.code', 'FormAbort:TestField');
        Observer.Expect('ae', 'caught');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_EditableExprNoAgcr_AssertErrorOpenView_EmptyView_TestField_NewOnceAtOpen_AssertErrorCatches()
    // CLAIM: A ListPart page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenView inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls TestField on the empty Id: OnNewRecord runs once while the page opens; asserterror catches an error (error text: Page BRW H P_E5 - H1 has to close.).
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 3);
        Ok := TryAe('AeView');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + GetLastErrorText());
        Dump();
        Observer.Expect('trail', 'Init;H.Open;Open;H.AGR;New;');
        Observer.Expect('ae.text', 'Page BRW H P_E5 - H1 has to close.');
        Observer.Expect('ae.code', 'FormAbort:TestField');
        Observer.Expect('ae', 'caught');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_EditableExprNoAgcr_AssertErrorOpenNew_EmptyView_NewTwiceAtOpen_AssertErrorCatchesNothing()
    // CLAIM: A ListPart page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenNew inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs: OnNewRecord runs twice while the page opens; asserterror catches nothing.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 0);
        Ok := TryAe('AeNew');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + GetLastErrorText());
        Dump();
        Observer.Expect('trail', 'Init;H.Open;Open;New;New;<opened>;QClose;Close;<closed>;');
        Observer.Expect('ae', 'ERR:An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPart_EditableExprNoAgcr_OpenNew_EmptyView_First_NewTwiceAtOpen()
    // CLAIM: A ListPart page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenNew over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(): OnNewRecord runs twice while the page opens; the open succeeds.
    begin
        Initialize(0, true, 0);
        OpenAndRead('New', 'none');
        Dump();
        Observer.Expect('trail', 'Init;H.Open;Open;New;New;|;<close>;QClose;Close;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('pre.close.last', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;
}
