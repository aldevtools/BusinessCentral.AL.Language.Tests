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
codeunit 54247 "BRW T W_E5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BRW Log";
        Observer: Codeunit "Probe Observer";

    [TryFunction]
    local procedure TryOpen(var P: TestPage "BRW W_E5"; Kind: Text)
    begin
        case Kind of
            'Edit': P.OpenEdit();
            'View': P.OpenView();
            'New': P.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TryFirst(var P: TestPage "BRW W_E5"; var R: Boolean)
    begin
        R := P.First();
    end;

    [TryFunction]
    local procedure TryNext(var P: TestPage "BRW W_E5"; var R: Boolean)
    begin
        R := P.Next();
    end;

    [TryFunction]
    local procedure TryLast(var P: TestPage "BRW W_E5"; var R: Boolean)
    begin
        R := P.Last();
    end;

    [TryFunction]
    local procedure TryNewRow(var P: TestPage "BRW W_E5")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryId(var P: TestPage "BRW W_E5"; var R: Text)
    begin
        R := P.Id.Value();
    end;

    [TryFunction]
    local procedure TryName(var P: TestPage "BRW W_E5"; var R: Text)
    begin
        R := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryEd(var P: TestPage "BRW W_E5"; var R: Boolean)
    begin
        R := P.Id.Editable();
    end;

    [TryFunction]
    local procedure TrySet(var P: TestPage "BRW W_E5")
    begin
        P.Id.SetValue(77);
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "BRW W_E5")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Page.Run(Page::"BRW W_E5");
    end;

    [TryFunction]
    local procedure TryRunModal()
    begin
        Page.RunModal(Page::"BRW W_E5");
    end;

    local procedure OpenPlain(Kind: Text)
    var
        P: TestPage "BRW W_E5";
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
        Log.Fact('ae.text', Clean(GetLastErrorText()));
        Log.Fact('ae.code', GetLastErrorCode());
    end;

    local procedure Rep(Name: Text; Ok: Boolean; Val: Text)
    begin
        if Ok then
            Log.Fact(Name, Val)
        else
            Log.Fact(Name, 'ERR:' + Clean(GetLastErrorText()));
    end;

    local procedure Reads(var P: TestPage "BRW W_E5"; Tag: Text)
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

    local procedure Clean(T: Text): Text
    begin
        exit(T.Replace(Format(Page::"BRW W_E5"), '<pageid>'));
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
        P: TestPage "BRW W_E5";
        B: Boolean;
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
        Log.Fact('pre.close.last', Clean(GetLastErrorText()));
        Log.Step('<close>');
        Rep('close', TryClose(P), 'ok');
        Log.Fact('end.last', Clean(GetLastErrorText()));
        Log.Fact('end.code', GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure ModH(var P: TestPage "BRW W_E5")
    var
        B: Boolean;
    begin
        Log.Step('<handler>');
        Rep('first', TryFirst(P, B), Format(B));
        Reads(P, 'r1.');
    end;

    [PageHandler]
    procedure RunH(var P: TestPage "BRW W_E5")
    var
        B: Boolean;
    begin
        Log.Step('<handler>');
        Rep('first', TryFirst(P, B), Format(B));
        Reads(P, 'r1.');
        P.Close();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenEdit_EmptyView_First_NewOnceAtOpen()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(): OnNewRecord runs once while the page opens; the open succeeds.
    begin
        Initialize(0, true, 0);
        OpenAndRead('Edit', 'none');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<close>;QClose;Close;');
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
    procedure Worksheet_EditableExprNoAgcr_OpenEdit_EmptyView_ErrorText_First_NewOnceAtOpen_ErrorHeld()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then First(): OnNewRecord runs once while the page opens; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1);
        OpenAndRead('Edit', 'none');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<close>;QClose;Close;');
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
    procedure Worksheet_EditableExprNoAgcr_OpenView_EmptyView_First_NewOnceAtOpen()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenView over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(): OnNewRecord runs once while the page opens; the open succeeds.
    begin
        Initialize(0, true, 0);
        OpenAndRead('View', 'none');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<close>;QClose;Close;');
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
    procedure Worksheet_EditableExprNoAgcr_AssertErrorOpenEdit_EmptyView_NewOnceAtOpen_AssertErrorCatchesNothing()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs: OnNewRecord runs once while the page opens; asserterror catches nothing.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 0);
        Ok := TryAe('AeEdit');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;New;<opened>;QClose;Close;<closed>;');
        Observer.Expect('ae', 'ERR:An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenEdit_EmptyView_ErrorEmptyText_First_NewOnceAtOpen_ErrorHeld()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error('), then First(): OnNewRecord runs once while the page opens; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 2);
        OpenAndRead('Edit', 'none');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<close>;QClose;Close;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', '');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('pre.close.last', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenView_EmptyView_ErrorText_First_NewOnceAtOpen_ErrorHeld()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenView over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then First(): OnNewRecord runs once while the page opens; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1);
        OpenAndRead('View', 'none');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<close>;QClose;Close;');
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
    procedure Worksheet_EditableExprNoAgcr_AssertErrorOpenEdit_EmptyView_ErrorText_NewOnceAtOpen_AssertErrorCatchesNothing()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text: OnNewRecord runs once while the page opens; asserterror catches nothing.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 1);
        Ok := TryAe('AeEdit');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;New;<opened>;QClose;Close;<closed>;');
        Observer.Expect('ae', 'ERR:An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_AssertErrorOpenEdit_EmptyView_ErrorEmptyText_NewOnceAtOpen_AssertErrorCatchesNothing()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error('): OnNewRecord runs once while the page opens; asserterror catches nothing.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 2);
        Ok := TryAe('AeEdit');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;New;<opened>;QClose;Close;<closed>;');
        Observer.Expect('ae', 'ERR:An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_AssertErrorOpenView_EmptyView_NewOnceAtOpen_AssertErrorCatchesNothing()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenView inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs: OnNewRecord runs once while the page opens; asserterror catches nothing.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 0);
        Ok := TryAe('AeView');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', 'Init;Open;New;<opened>;QClose;Close;<closed>;');
        Observer.Expect('ae', 'ERR:An error was expected inside an ASSERTERROR statement.');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_AssertErrorOpenNew_EmptyView_NewNeverAtOpen_AssertErrorCatches()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenNew inside asserterror over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs: OnNewRecord does not run while the page opens; asserterror catches an error (error text: The view mode 'Create' is not supported by the page ID '54246'.).
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 0);
        Ok := TryAe('AeNew');
        if Ok then
            Log.Fact('ae', 'caught')
        else
            Log.Fact('ae', 'ERR:' + Clean(GetLastErrorText()));
        Dump();
        Observer.Expect('trail', '');
        Observer.Expect('ae.text', 'The view mode ''Create'' is not supported by the page ID ''<pageid>''.');
        Observer.Expect('ae.code', 'NotSupportedPageViewMode');
        Observer.Expect('ae', 'caught');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenNew_EmptyView_First_NewNeverAtOpen_OpenFails()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenNew over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(): OnNewRecord does not run while the page opens; the open fails with NotSupportedPageViewMode.
    begin
        Initialize(0, true, 0);
        OpenAndRead('New', 'none');
        Dump();
        Observer.Expect('trail', '');
        Observer.Expect('open', 'ERR:The view mode ''Create'' is not supported by the page ID ''<pageid>''.');
        Observer.Expect('open.code', 'NotSupportedPageViewMode');
        Observer.Expect('open.last', 'The view mode ''Create'' is not supported by the page ID ''<pageid>''.');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenEdit_RowsOutsideView_First_NewOnceAtOpen()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over a table whose rows (Id 1, 2) all lie outside the view filter 100..200, where OnNewRecord only logs, then First(): OnNewRecord runs once while the page opens; the open succeeds.
    begin
        Initialize(2, true, 0);
        OpenAndRead('Edit', 'none');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<close>;QClose;Close;');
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
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenEdit_RowsNoFilter_First_NewNeverAtOpen()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over a table with rows 1 and 2 and no view filter, where OnNewRecord only logs, then First(): OnNewRecord does not run while the page opens; the open succeeds.
    begin
        Initialize(2, false, 0);
        OpenAndRead('Edit', 'none');
        Dump();
        Observer.Expect('trail', 'Init;Open;AGR;AGR;AGR;|;<close>;QClose;Close;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('first', 'Yes');
        Observer.Expect('r1.id', '1');
        Observer.Expect('r1.name', 'one');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('pre.close.last', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenEdit_EmptyTableNoFilter_First_NewOnceAtOpen()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over an empty table with no view filter, where OnNewRecord only logs, then First(): OnNewRecord runs once while the page opens; the open succeeds.
    begin
        Initialize(0, false, 0);
        OpenAndRead('Edit', 'none');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<close>;QClose;Close;');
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
    procedure Worksheet_EditableExprNoAgcr_OpenEdit_RowInView_First_NewNeverAtOpen()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over a table with one row inside the view (Id 150) and rows 1 and 2 outside it, where OnNewRecord only logs, then First(): OnNewRecord does not run while the page opens; the open succeeds.
    begin
        Initialize(1, true, 0);
        OpenAndRead('Edit', 'none');
        Dump();
        Observer.Expect('trail', 'Init;Open;AGR;|;<close>;QClose;Close;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('first', 'Yes');
        Observer.Expect('r1.id', '150');
        Observer.Expect('r1.name', 'inview');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('pre.close.last', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '3');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenEdit_RowsOutsideView_ErrorText_First_NewOnceAtOpen_ErrorHeld()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over a table whose rows (Id 1, 2) all lie outside the view filter 100..200, where OnNewRecord calls Error with a text, then First(): OnNewRecord runs once while the page opens; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(2, true, 1);
        OpenAndRead('Edit', 'none');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<close>;QClose;Close;');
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
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenView_RowsOutsideView_First_NewOnceAtOpen()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenView over a table whose rows (Id 1, 2) all lie outside the view filter 100..200, where OnNewRecord only logs, then First(): OnNewRecord runs once while the page opens; the open succeeds.
    begin
        Initialize(2, true, 0);
        OpenAndRead('View', 'none');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<close>;QClose;Close;');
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
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenEdit_EmptyView_FirstNew_NewOnceAtOpenPlus1()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(), New(): OnNewRecord runs once while the page opens and 1 more time during the calls; the open succeeds.
    begin
        Initialize(0, true, 0);
        OpenAndRead('Edit', 'new');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<new>;New;<close>;QClose;Close;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('new', 'ok');
        Observer.Expect('n1.id', '0');
        Observer.Expect('n1.name', '');
        Observer.Expect('n1.edId', 'No');
        Observer.Expect('pre.close.last', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenEdit_EmptyView_FirstSetId_NewOnceAtOpen()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(), SetValue on the Id control: OnNewRecord runs once while the page opens; the open succeeds.
    begin
        Initialize(0, true, 0);
        OpenAndRead('Edit', 'set');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<set>;<close>;QClose;Close;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('set', 'ERR:The row does not exist on the TestPage.');
        Observer.Expect('s1.id', '');
        Observer.Expect('s1.name', '');
        Observer.Expect('s1.edId', 'No');
        Observer.Expect('pre.close.last', 'The row does not exist on the TestPage.');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'The row does not exist on the TestPage.');
        Observer.Expect('end.code', 'TestRowNotFound');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenEdit_EmptyView_FirstNext_NewOnceAtOpen()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(), Next(): OnNewRecord runs once while the page opens; the open succeeds.
    begin
        Initialize(0, true, 0);
        OpenAndRead('Edit', 'next');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<next>;<close>;QClose;Close;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('next', 'No');
        Observer.Expect('x1.id', '');
        Observer.Expect('x1.name', '');
        Observer.Expect('x1.edId', 'No');
        Observer.Expect('pre.close.last', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenEdit_EmptyView_FirstLast_NewOnceAtOpen()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(), Last(): OnNewRecord runs once while the page opens; the open succeeds.
    begin
        Initialize(0, true, 0);
        OpenAndRead('Edit', 'last');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<last>;<close>;QClose;Close;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('last', 'No');
        Observer.Expect('l1.id', '');
        Observer.Expect('l1.name', '');
        Observer.Expect('l1.edId', 'No');
        Observer.Expect('pre.close.last', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenEdit_EmptyView_ErrorText_FirstNew_NewOnceAtOpen_ErrorHeld()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then First(), New(): OnNewRecord runs once while the page opens; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1);
        OpenAndRead('Edit', 'new');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<new>;<close>;QClose;Close;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRW new raised');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('new', 'ERR:New method failed because Insert is not allowed. Page = BRW W_E5, Id = <pageid>.');
        Observer.Expect('n1.id', '');
        Observer.Expect('n1.name', '');
        Observer.Expect('n1.edId', 'No');
        Observer.Expect('pre.close.last', 'New method failed because Insert is not allowed. Page = BRW W_E5, Id = <pageid>.');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'New method failed because Insert is not allowed. Page = BRW W_E5, Id = <pageid>.');
        Observer.Expect('end.code', 'DB:ClientInsertDenied');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenEdit_EmptyView_ErrorText_FirstSetId_NewOnceAtOpen_ErrorHeld()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then First(), SetValue on the Id control: OnNewRecord runs once while the page opens; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1);
        OpenAndRead('Edit', 'set');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<set>;<close>;QClose;Close;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRW new raised');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('set', 'ERR:The row does not exist on the TestPage.');
        Observer.Expect('s1.id', '');
        Observer.Expect('s1.name', '');
        Observer.Expect('s1.edId', 'No');
        Observer.Expect('pre.close.last', 'The row does not exist on the TestPage.');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'The row does not exist on the TestPage.');
        Observer.Expect('end.code', 'TestRowNotFound');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenEdit_EmptyView_FirstNewSetIdNext_NewOnceAtOpenPlus1()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(), New(), SetValue on the Id control, Next(): OnNewRecord runs once while the page opens and 1 more time during the calls; the open succeeds.
    begin
        Initialize(0, true, 0);
        OpenAndRead('Edit', 'seq');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<seqnew>;New;<seqset>;<seqnext>;<close>;Ins;QClose;Close;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('new', 'ok');
        Observer.Expect('n1.id', '0');
        Observer.Expect('n1.name', '');
        Observer.Expect('n1.edId', 'No');
        Observer.Expect('set', 'ok');
        Observer.Expect('s1.id', '77');
        Observer.Expect('s1.name', '');
        Observer.Expect('s1.edId', 'No');
        Observer.Expect('next', 'No');
        Observer.Expect('x1.id', '77');
        Observer.Expect('x1.name', '');
        Observer.Expect('x1.edId', 'No');
        Observer.Expect('pre.close.last', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_EditableExprNoAgcr_OpenEdit_EmptyView_ErrorText_FirstNewSetIdNext_NewOnceAtOpen_ErrorHeld()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then First(), New(), SetValue on the Id control, Next(): OnNewRecord runs once while the page opens; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1);
        OpenAndRead('Edit', 'seq');
        Dump();
        Observer.Expect('trail', 'Init;Open;New;|;<seqnew>;<seqset>;<seqnext>;<close>;QClose;Close;');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRW new raised');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('new', 'ERR:New method failed because Insert is not allowed. Page = BRW W_E5, Id = <pageid>.');
        Observer.Expect('n1.id', '');
        Observer.Expect('n1.name', '');
        Observer.Expect('n1.edId', 'No');
        Observer.Expect('set', 'ERR:The row does not exist on the TestPage.');
        Observer.Expect('s1.id', '');
        Observer.Expect('s1.name', '');
        Observer.Expect('s1.edId', 'No');
        Observer.Expect('next', 'No');
        Observer.Expect('x1.id', '');
        Observer.Expect('x1.name', '');
        Observer.Expect('x1.edId', 'No');
        Observer.Expect('pre.close.last', 'The row does not exist on the TestPage.');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'The row does not exist on the TestPage.');
        Observer.Expect('end.code', 'TestRowNotFound');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunH')]
    procedure Worksheet_EditableExprNoAgcr_PageRun_EmptyView_First_NewOnceAtOpen()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with Page.Run with a page handler over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(): OnNewRecord runs once while the page opens; the call succeeds.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 0);
        ClearLastError();
        Ok := TryRun();
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Expect('trail', 'Init;Open;New;<handler>;QClose;Close;');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('run', 'ok');
        Observer.Expect('run.last', '');
        Observer.Expect('run.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunH')]
    procedure Worksheet_EditableExprNoAgcr_PageRun_EmptyView_ErrorText_First_NewOnceAtOpen_ErrorHeld()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with Page.Run with a page handler over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then First(): OnNewRecord runs once while the page opens; the call succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 1);
        ClearLastError();
        Ok := TryRun();
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Expect('trail', 'Init;Open;New;<handler>;QClose;Close;');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('run', 'ok');
        Observer.Expect('run.last', 'BRW new raised');
        Observer.Expect('run.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModH')]
    procedure Worksheet_EditableExprNoAgcr_PageRunModal_EmptyView_First_NewOnceAtOpen()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with Page.RunModal with a modal handler over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then First(): OnNewRecord runs once while the page opens; the call succeeds.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 0);
        ClearLastError();
        Ok := TryRunModal();
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Expect('trail', 'Init;Open;New;<handler>;QClose;Close;');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('run', 'ok');
        Observer.Expect('run.last', '');
        Observer.Expect('run.code', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModH')]
    procedure Worksheet_EditableExprNoAgcr_PageRunModal_EmptyView_ErrorText_First_NewOnceAtOpen_ErrorHeld()
    // CLAIM: A Worksheet page whose repeater (Card: group) Editable expression is false after OnOpenPage, without OnAfterGetCurrRecord, opened with Page.RunModal with a modal handler over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then First(): OnNewRecord runs once while the page opens; the call succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 1);
        ClearLastError();
        Ok := TryRunModal();
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Expect('trail', 'Init;Open;New;<handler>;QClose;Close;');
        Observer.Expect('first', 'No');
        Observer.Expect('r1.id', '');
        Observer.Expect('r1.name', '');
        Observer.Expect('r1.edId', 'No');
        Observer.Expect('run', 'ok');
        Observer.Expect('run.last', 'BRW new raised');
        Observer.Expect('run.code', 'Dialog:TargetInvocation');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;
}
