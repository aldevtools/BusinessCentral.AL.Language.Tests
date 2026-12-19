// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects: this folder (tables, log, pages, test codeunits)
// local object: pages, tables and the SingleInstance log of the blank-row shapes probe; each test codeunit opens one page shape
// Probe: al-runner issue 6924, pull request 10950 review findings; every literal asserted below is what BC produced on 27.5, 28.5 and 29.0.
// Existing cases compared (corpus standing rule 4): pages/newrecord-blank-row (open pull request) pins the empty-view open of the plain page types,
//   the held OnNewRecord error and the calls on the blank row. The cells here add what that folder does not hold: the calls after a row appears,
//   page variable and Rec field controls after the held error, InsertAllowed = false with the repeater Editable true and false, pages with a part,
//   a handed record whose filter excludes the blank row, OpenNew over a table with rows, TestField after a filter, a Card with Editable = false,
//   and the number of OnFindRecord reads under Page.Run and RunModal.
// Facts: a TestPage (or Page.Run / Page.RunModal with a handler) opens a page; the trail records which page triggers run and in what order,
//   and each call after the open records its result or error text.
// singleinstance-shared-on-purpose: the page triggers and the test share one log; every test resets it with Start() first and no test reads what another left
codeunit 55711 "BRY T C0"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BRY Log";
        Observer: Codeunit "Probe Observer";

    [TryFunction]
    local procedure TryOpen(var P: TestPage "BRY C0"; Kind: Text)
    begin
        case Kind of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                P.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TryRun(Handed: Integer)
    var
        R: Record "BRY Row";
    begin
        case Handed of
            0:
                Page.Run(Page::"BRY C0");
            1:
                begin
                    R.SetRange(Id, 100, 200);
                    Page.Run(Page::"BRY C0", R);
                end;
            2:
                begin
                    R.SetRange(Id, 0);
                    Page.Run(Page::"BRY C0", R);
                end;
        end;
    end;

    [TryFunction]
    local procedure TryRunModal(Handed: Integer)
    var
        R: Record "BRY Row";
    begin
        case Handed of
            0:
                Page.RunModal(Page::"BRY C0");
            1:
                begin
                    R.SetRange(Id, 100, 200);
                    Page.RunModal(Page::"BRY C0", R);
                end;
            2:
                begin
                    R.SetRange(Id, 0);
                    Page.RunModal(Page::"BRY C0", R);
                end;
        end;
    end;

    [TryFunction]
    local procedure TryFirst(var P: TestPage "BRY C0"; var R: Boolean)
    begin
        R := P.First();
    end;

    [TryFunction]
    local procedure TryNewRow(var P: TestPage "BRY C0")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryId(var P: TestPage "BRY C0"; var R: Text)
    begin
        R := P.Id.Value();
    end;

    [TryFunction]
    local procedure TryName(var P: TestPage "BRY C0"; var R: Text)
    begin
        R := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryEdId(var P: TestPage "BRY C0"; var R: Boolean)
    begin
        R := P.Id.Editable();
    end;

    [TryFunction]
    local procedure TryEdName(var P: TestPage "BRY C0"; var R: Boolean)
    begin
        R := P.Name.Editable();
    end;

    [TryFunction]
    local procedure TryEdPv(var P: TestPage "BRY C0"; var R: Boolean)
    begin
        R := P.PV.Editable();
    end;

    [TryFunction]
    local procedure TryPVal(var P: TestPage "BRY C0"; var R: Text)
    begin
        R := P.PV.Value();
    end;

    [TryFunction]
    local procedure TrySetId(var P: TestPage "BRY C0")
    begin
        P.Id.SetValue(77);
    end;

    [TryFunction]
    local procedure TrySetName(var P: TestPage "BRY C0")
    begin
        P.Name.SetValue('chg');
    end;

    [TryFunction]
    local procedure TryPSet(var P: TestPage "BRY C0")
    begin
        P.PV.SetValue('pv');
    end;

    [TryFunction]
    local procedure TryFilt(var P: TestPage "BRY C0")
    begin
        P.Filter.SetFilter(Id, '100..200');
    end;

    [TryFunction]
    local procedure TryDel(var P: TestPage "BRY C0")
    begin
        P.Del.Invoke();
    end;

    [TryFunction]
    local procedure TryGoto(var P: TestPage "BRY C0")
    begin
        P.GoToKey(150);
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "BRY C0")
    begin
        P.Close();
    end;

    local procedure Clean(T: Text): Text
    begin
        exit(T.Replace(Format(Page::"BRY C0"), '<pageid>'));
    end;

    local procedure Rep(Name: Text; Ok: Boolean; Val: Text)
    begin
        if Ok then
            Log.Fact(Name, Val)
        else
            Log.Fact(Name, 'ERR:' + Clean(GetLastErrorText()));
    end;

    local procedure Reads(var P: TestPage "BRY C0"; Tag: Text; WithEd: Boolean)
    var
        B: Boolean;
        T: Text;
    begin
        Rep(Tag + 'id', TryId(P, T), T);
        Rep(Tag + 'name', TryName(P, T), T);
        if WithEd then
            Rep(Tag + 'edId', TryEdId(P, B), Format(B));
    end;

    local procedure Exec(var P: TestPage "BRY C0"; Op: Text; Idx: Integer)
    var
        R: Record "BRY Row";
        B: Boolean;
        T: Text;
        Tag: Text;
    begin
        Tag := Format(Idx) + Op;
        Log.Step('<' + Op + '>');
        case Op of
            'F':
                Rep(Tag, TryFirst(P, B), Format(B));
            'NEW':
                Rep(Tag, TryNewRow(P), 'ok');
            'SETID':
                Rep(Tag, TrySetId(P), 'ok');
            'SETNAME':
                Rep(Tag, TrySetName(P), 'ok');
            'PSET':
                Rep(Tag, TryPSet(P), 'ok');
            'PVAL':
                Rep(Tag, TryPVal(P, T), T);
            'PED':
                Rep(Tag, TryEdPv(P, B), Format(B));
            'EDID':
                Rep(Tag, TryEdId(P, B), Format(B));
            'EDNAME':
                Rep(Tag, TryEdName(P, B), Format(B));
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
        end;
        Reads(P, Tag + '.', false);
    end;

    local procedure RunOps(var P: TestPage "BRY C0")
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

    local procedure Initialize(Seed: Integer; Hide: Boolean; Raise: Integer; Ops: Text)
    var
        R: Record "BRY Row";
        I: Integer;
    begin
        R.DeleteAll();
        for I := 1 to Seed do begin
            R.Id := I;
            R.Name := 'row' + Format(I);
            R.Insert();
        end;
        ClearLastError();
        Log.Start(Hide, Raise, Ops);
    end;

    local procedure Dump()
    var
        R: Record "BRY Row";
    begin
        Log.Fact('rows', Format(R.Count()));
        Log.Dump(Observer);
    end;

    local procedure OpenAndRun(Kind: Text)
    var
        P: TestPage "BRY C0";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryOpen(P, Kind);
        if Ok then
            Log.Fact('open', 'ok')
        else
            Log.Fact('open', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('open.code', GetLastErrorCode());
        if not Ok then
            exit;
        Log.Step('|');
        Reads(P, 'o.', true);
        RunOps(P);
        Log.Step('<close>');
        Rep('close', TryClose(P), 'ok');
        Log.Fact('end.last', Clean(GetLastErrorText()));
        Log.Fact('end.code', GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure ModH(var P: TestPage "BRY C0")
    begin
        Log.Step('<handler>');
        Reads(P, 'h.', true);
        RunOps(P);
    end;

    [PageHandler]
    procedure RunH(var P: TestPage "BRY C0")
    begin
        Log.Step('<handler>');
        Reads(P, 'h.', true);
        RunOps(P);
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_ErrorText_InsertRowFirst()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then a row with Id 150 is inserted, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 1, 'INS,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_ErrorText_InsertRowFirstEditableId()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then a row with Id 150 is inserted, then First(), then Editable of the Id control: this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 1, 'INS,F,EDID');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_ErrorText_InsertRowFirstSetName()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then a row with Id 150 is inserted, then First(), then SetValue on the Name control: this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 1, 'INS,F,SETNAME');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_ErrorText_InsertRowFirstSetVarReadVar()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then a row with Id 150 is inserted, then First(), then SetValue on the page-variable control, then Value of the page-variable control: this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 1, 'INS,F,PSET,PVAL');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_ErrorText_InsertRowFirstNew()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then a row with Id 150 is inserted, then First(), then New(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 1, 'INS,F,NEW');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_ErrorText_InsertRowFirstGoToKey()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then a row with Id 150 is inserted, then First(), then GoToKey(150): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 1, 'INS,F,GOTO');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_ErrorText_InsertRowFirstDeleteAction()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then a row with Id 150 is inserted, then First(), then the Del action: this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 1, 'INS,F,DEL');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_ErrorText_InsertRowFilter()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then a row with Id 150 is inserted, then a test filter Id 100..200: this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 1, 'INS,FILT');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_ErrorText_InsertRowFilterSetName()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then a row with Id 150 is inserted, then a test filter Id 100..200, then SetValue on the Name control: this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 1, 'INS,FILT,SETNAME');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_Quiet_InsertRowFirst()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord only logs, then a row with Id 150 is inserted, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 0, 'INS,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_Quiet_InsertRowFirstSetName()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord only logs, then a row with Id 150 is inserted, then First(), then SetValue on the Name control: this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 0, 'INS,F,SETNAME');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_Quiet_InsertRowFirstNew()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord only logs, then a row with Id 150 is inserted, then First(), then New(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 0, 'INS,F,NEW');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_Quiet_InsertRowFirstGoToKey()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord only logs, then a row with Id 150 is inserted, then First(), then GoToKey(150): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 0, 'INS,F,GOTO');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_Quiet_InsertRowFirstDeleteAction()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord only logs, then a row with Id 150 is inserted, then First(), then the Del action: this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 0, 'INS,F,DEL');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_Quiet_InsertRowFilterSetName()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord only logs, then a row with Id 150 is inserted, then a test filter Id 100..200, then SetValue on the Name control: this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 0, 'INS,FILT,SETNAME');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_ErrorText_ReadVarEditableVarEditableIdEditableNameSetVarReadVarEditableVar()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then Value of the page-variable control, then Editable of the page-variable control, then Editable of the Id control, then Editable of the Name control, then SetValue on the page-variable control, then Value of the page-variable control, then Editable of the page-variable control: this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 1, 'PVAL,PED,EDID,EDNAME,PSET,PVAL,PED');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_ErrorText_SetName()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then SetValue on the Name control: this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 1, 'SETNAME');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_EmptyView_ErrorText_SetId()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then SetValue on the Id control: this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(0, true, 1, 'SETID');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModH')]
    procedure C0_PageRunModal_TwoRowsOutsideView_HandedFilterExcludesBlank_Quiet_First()
    // CLAIM: A Card page (C0), opened with Page.RunModal with a modal handler over a table with two rows, with a handed record whose filter excludes the blank row, where OnNewRecord only logs, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    var
        Ok: Boolean;
    begin
        Initialize(2, false, 0, 'F');
        ClearLastError();
        Ok := TryRunModal(1);
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModH')]
    procedure C0_PageRunModal_TwoRowsOutsideView_HandedFilterExcludesBlank_ErrorText_First()
    // CLAIM: A Card page (C0), opened with Page.RunModal with a modal handler over a table with two rows, with a handed record whose filter excludes the blank row, where OnNewRecord calls Error with a text, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    var
        Ok: Boolean;
    begin
        Initialize(2, false, 1, 'F');
        ClearLastError();
        Ok := TryRunModal(1);
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('RunH')]
    procedure C0_PageRun_TwoRowsOutsideView_HandedFilterExcludesBlank_Quiet_First()
    // CLAIM: A Card page (C0), opened with Page.Run with a page handler over a table with two rows, with a handed record whose filter excludes the blank row, where OnNewRecord only logs, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    var
        Ok: Boolean;
    begin
        Initialize(2, false, 0, 'F');
        ClearLastError();
        Ok := TryRun(1);
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('RunH')]
    procedure C0_PageRun_TwoRowsOutsideView_HandedFilterExcludesBlank_ErrorText_First()
    // CLAIM: A Card page (C0), opened with Page.Run with a page handler over a table with two rows, with a handed record whose filter excludes the blank row, where OnNewRecord calls Error with a text, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    var
        Ok: Boolean;
    begin
        Initialize(2, false, 1, 'F');
        ClearLastError();
        Ok := TryRun(1);
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModH')]
    procedure C0_PageRunModal_TwoRowsOutsideView_HandedFilterIncludesBlank_Quiet_First()
    // CLAIM: A Card page (C0), opened with Page.RunModal with a modal handler over a table with two rows, with a handed record whose filter includes the blank row, where OnNewRecord only logs, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    var
        Ok: Boolean;
    begin
        Initialize(2, false, 0, 'F');
        ClearLastError();
        Ok := TryRunModal(2);
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModH')]
    procedure C0_PageRunModal_TwoRowsOutsideView_HandedFilterIncludesBlank_ErrorText_First()
    // CLAIM: A Card page (C0), opened with Page.RunModal with a modal handler over a table with two rows, with a handed record whose filter includes the blank row, where OnNewRecord calls Error with a text, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    var
        Ok: Boolean;
    begin
        Initialize(2, false, 1, 'F');
        ClearLastError();
        Ok := TryRunModal(2);
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenNew_OneRow_Quiet_First()
    // CLAIM: A Card page (C0), opened with TestPage.OpenNew over a table with one row, where OnNewRecord only logs, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(1, false, 0, 'F');
        OpenAndRun('New');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenNew_OneRow_ErrorText_First()
    // CLAIM: A Card page (C0), opened with TestPage.OpenNew over a table with one row, where OnNewRecord calls Error with a text, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(1, false, 1, 'F');
        OpenAndRun('New');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenNew_OneRow_TestField_First()
    // CLAIM: A Card page (C0), opened with TestPage.OpenNew over a table with one row, where OnNewRecord calls TestField on the Id field, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(1, false, 3, 'F');
        OpenAndRun('New');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenNew_FourRows_Quiet_First()
    // CLAIM: A Card page (C0), opened with TestPage.OpenNew over a table with four rows, where OnNewRecord only logs, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(4, false, 0, 'F');
        OpenAndRun('New');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenNew_FourRows_ErrorText_First()
    // CLAIM: A Card page (C0), opened with TestPage.OpenNew over a table with four rows, where OnNewRecord calls Error with a text, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(4, false, 1, 'F');
        OpenAndRun('New');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenNew_FourRows_TestField_First()
    // CLAIM: A Card page (C0), opened with TestPage.OpenNew over a table with four rows, where OnNewRecord calls TestField on the Id field, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(4, false, 3, 'F');
        OpenAndRun('New');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_TwoRowsOutsideView_ErrorText_FilterFirst()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over a table with two rows, where OnNewRecord calls Error with a text, then a test filter Id 100..200, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(2, false, 1, 'FILT,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure C0_OpenEdit_TwoRowsOutsideView_TestField_FilterFirst()
    // CLAIM: A Card page (C0), opened with TestPage.OpenEdit over a table with two rows, where OnNewRecord calls TestField on the Id field, then a test filter Id 100..200, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(2, false, 3, 'FILT,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;
}
