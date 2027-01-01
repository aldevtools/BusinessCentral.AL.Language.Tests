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
codeunit 54362 "BRX T X_PVR"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BRX Log";
        Observer: Codeunit "Probe Observer";

    [TryFunction]
    local procedure TryOpen(var P: TestPage "BRX X_PVR"; Kind: Text)
    begin
        case Kind of
            'Edit': P.OpenEdit();
            'View': P.OpenView();
            'New': P.OpenNew();
        end;
    end;

    [TryFunction]
    local procedure TryFirst(var P: TestPage "BRX X_PVR"; var R: Boolean)
    begin
        R := P.First();
    end;

    [TryFunction]
    local procedure TryNext(var P: TestPage "BRX X_PVR"; var R: Boolean)
    begin
        R := P.Next();
    end;

    [TryFunction]
    local procedure TryPrev(var P: TestPage "BRX X_PVR"; var R: Boolean)
    begin
        R := P.Previous();
    end;

    [TryFunction]
    local procedure TryLast(var P: TestPage "BRX X_PVR"; var R: Boolean)
    begin
        R := P.Last();
    end;

    [TryFunction]
    local procedure TryNewRow(var P: TestPage "BRX X_PVR")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryId(var P: TestPage "BRX X_PVR"; var R: Text)
    begin
        R := P.Id.Value();
    end;

    [TryFunction]
    local procedure TryName(var P: TestPage "BRX X_PVR"; var R: Text)
    begin
        R := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryEd(var P: TestPage "BRX X_PVR"; var R: Boolean)
    begin
        R := P.Id.Editable();
    end;

    [TryFunction]
    local procedure TryPVal(var P: TestPage "BRX X_PVR"; var R: Text)
    begin
        R := P.PV.Value();
    end;

    [TryFunction]
    local procedure TrySet(var P: TestPage "BRX X_PVR")
    begin
        P.Id.SetValue(77);
    end;

    [TryFunction]
    local procedure TryPSet(var P: TestPage "BRX X_PVR")
    begin
        P.PV.SetValue('pv');
    end;

    [TryFunction]
    local procedure TryFilt(var P: TestPage "BRX X_PVR")
    begin
        P.Filter.SetFilter(Id, '100..200');
    end;

    [TryFunction]
    local procedure TryDel(var P: TestPage "BRX X_PVR")
    begin
        P.Del.Invoke();
    end;

    [TryFunction]
    local procedure TryGoto(var P: TestPage "BRX X_PVR")
    var
        R: Record "BRW Row";
    begin
        R.Get(1);
        P.GoToRecord(R);
    end;

    [TryFunction]
    local procedure TryGSet(var P: TestPage "BRX X_PVR")
    begin
        P.NameG.SetValue('gset');
    end;

    [TryFunction]
    local procedure TryGVal(var P: TestPage "BRX X_PVR"; var R: Text)
    begin
        R := P.NameG.Value();
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "BRX X_PVR")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Page.Run(Page::"BRX X_PVR");
    end;

    [TryFunction]
    local procedure TryRunModal()
    begin
        Page.RunModal(Page::"BRX X_PVR");
    end;

    local procedure OpenPlain(Kind: Text)
    var
        P: TestPage "BRX X_PVR";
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
                asserterror Page.Run(Page::"BRX X_PVR");
            'AeRunModal':
                asserterror Page.RunModal(Page::"BRX X_PVR");
            else
                asserterror OpenPlain(Kind);
        end;
        Log.Fact('ae.text', Clean(GetLastErrorText()));
        Log.Fact('ae.code', GetLastErrorCode());
    end;

    local procedure Clean(T: Text): Text
    begin
        exit(T.Replace(Format(Page::"BRX X_PVR"), '<pageid>'));
    end;

    local procedure Rep(Name: Text; Ok: Boolean; Val: Text)
    begin
        if Ok then
            Log.Fact(Name, Val)
        else
            Log.Fact(Name, 'ERR:' + Clean(GetLastErrorText()));
    end;

    local procedure Reads(var P: TestPage "BRX X_PVR"; Tag: Text; WithEd: Boolean)
    var
        B: Boolean;
        T: Text;
    begin
        Rep(Tag + 'id', TryId(P, T), T);
        Rep(Tag + 'name', TryName(P, T), T);
        if WithEd then
            Rep(Tag + 'edId', TryEd(P, B), Format(B));
    end;

    local procedure Exec(var P: TestPage "BRX X_PVR"; Op: Text; Idx: Integer)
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
            'GSET':
                Rep(Tag, TryGSet(P), 'ok');
            'GVAL':
                Rep(Tag, TryGVal(P, T), T);
            'CLOSE':
                begin
                    Rep(Tag, TryClose(P), 'ok');
                    Log.SetClosed();
                end;
        end;
        if not Log.IsClosed() then
            Reads(P, Tag + '.', false);
    end;

    local procedure RunOps(var P: TestPage "BRX X_PVR")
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
        P: TestPage "BRX X_PVR";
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
    procedure ModH(var P: TestPage "BRX X_PVR")
    begin
        Log.Step('<handler>');
        Reads(P, 'h.', true);
        RunOps(P);
    end;

    [PageHandler]
    procedure RunH(var P: TestPage "BRX X_PVR")
    begin
        Log.Step('<handler>');
        Reads(P, 'h.', true);
        RunOps(P);
    end;

    [Test]
    procedure ListPlus_PageVarInRepeater_OpenEdit_EmptyView_ReadVarSetVarReadVarFirst_NewOnceAtOpen()
    // CLAIM: A ListPlus page whose page-variable control sits inside the repeater (a second Rec field outside), opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then Value of the page-variable control, SetValue on the page-variable control, Value of the page-variable control, First(): OnNewRecord runs once while the page opens; OnAfterGetCurrRecord runs once at open and zero times during the calls; the open succeeds.
    begin
        Initialize(0, true, 0, false, 'PVAL,PSET,PVAL,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);AGCR(0|);|;<PVAL>;<PSET>;<PVAL>;<F>;<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1PVAL', '');
        Observer.Expect('1PVAL.id', '');
        Observer.Expect('1PVAL.name', '');
        Observer.Expect('2PSET', 'ERR:The row does not exist on the TestPage.');
        Observer.Expect('2PSET.id', '');
        Observer.Expect('2PSET.name', '');
        Observer.Expect('3PVAL', '');
        Observer.Expect('3PVAL.id', '');
        Observer.Expect('3PVAL.name', '');
        Observer.Expect('4F', 'No');
        Observer.Expect('4F.id', '');
        Observer.Expect('4F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'The row does not exist on the TestPage.');
        Observer.Expect('end.code', 'TestRowNotFound');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_PageVarInRepeater_OpenEdit_EmptyView_ReadNameSetNameReadNameFirst_NewOnceAtOpen()
    // CLAIM: A ListPlus page whose page-variable control sits inside the repeater (a second Rec field outside), opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then Value of the Name field outside the repeater, SetValue on the Name field outside the repeater, Value of the Name field outside the repeater, First(): OnNewRecord runs once while the page opens; OnAfterGetCurrRecord runs once at open and zero times during the calls; the open succeeds.
    begin
        Initialize(0, true, 0, false, 'GVAL,GSET,GVAL,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);AGCR(0|);|;<GVAL>;<GSET>;<GVAL>;<F>;<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1GVAL', '');
        Observer.Expect('1GVAL.id', '');
        Observer.Expect('1GVAL.name', '');
        Observer.Expect('2GSET', 'ERR:The row does not exist on the TestPage.');
        Observer.Expect('2GSET.id', '');
        Observer.Expect('2GSET.name', '');
        Observer.Expect('3GVAL', '');
        Observer.Expect('3GVAL.id', '');
        Observer.Expect('3GVAL.name', '');
        Observer.Expect('4F', 'No');
        Observer.Expect('4F.id', '');
        Observer.Expect('4F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'The row does not exist on the TestPage.');
        Observer.Expect('end.code', 'TestRowNotFound');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_PageVarInRepeater_OpenEdit_EmptyView_NewSetNameReadName_NewOnceAtOpenPlus1()
    // CLAIM: A ListPlus page whose page-variable control sits inside the repeater (a second Rec field outside), opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord only logs, then New(), SetValue on the Name field outside the repeater, Value of the Name field outside the repeater: OnNewRecord runs once while the page opens and 1 more time during the calls; OnAfterGetCurrRecord runs once at open and once during the calls; the open succeeds.
    begin
        Initialize(0, true, 0, false, 'NEW,GSET,GVAL');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);AGCR(0|);|;<NEW>;New(0|);AGCR(0|);<GSET>;<GVAL>;<close>;Ins;QClose(0|gset);Close(0|gset);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('open.last', '');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1NEW', 'ok');
        Observer.Expect('1NEW.id', '0');
        Observer.Expect('1NEW.name', '');
        Observer.Expect('2GSET', 'ok');
        Observer.Expect('2GSET.id', '0');
        Observer.Expect('2GSET.name', 'gset');
        Observer.Expect('3GVAL', 'gset');
        Observer.Expect('3GVAL.id', '0');
        Observer.Expect('3GVAL.name', 'gset');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_PageVarInRepeater_OpenEdit_EmptyView_ErrorText_ReadVarSetVarReadVarFirst_NewOnceAtOpen_ErrorHeld()
    // CLAIM: A ListPlus page whose page-variable control sits inside the repeater (a second Rec field outside), opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then Value of the page-variable control, SetValue on the page-variable control, Value of the page-variable control, First(): OnNewRecord runs once while the page opens; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1, false, 'PVAL,PSET,PVAL,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<PVAL>;<PSET>;<PVAL>;<F>;<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX new raised');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1PVAL', '');
        Observer.Expect('1PVAL.id', '');
        Observer.Expect('1PVAL.name', '');
        Observer.Expect('2PSET', 'ERR:The row does not exist on the TestPage.');
        Observer.Expect('2PSET.id', '');
        Observer.Expect('2PSET.name', '');
        Observer.Expect('3PVAL', '');
        Observer.Expect('3PVAL.id', '');
        Observer.Expect('3PVAL.name', '');
        Observer.Expect('4F', 'No');
        Observer.Expect('4F.id', '');
        Observer.Expect('4F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'The row does not exist on the TestPage.');
        Observer.Expect('end.code', 'TestRowNotFound');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_PageVarInRepeater_OpenEdit_EmptyView_ErrorText_NewSetIdSetVarReadVar_NewOnceAtOpen_ErrorHeld()
    // CLAIM: A ListPlus page whose page-variable control sits inside the repeater (a second Rec field outside), opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then New(), SetValue on the Id control, SetValue on the page-variable control, Value of the page-variable control: OnNewRecord runs once while the page opens; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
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
        Observer.Expect('1NEW', 'ERR:New method failed because Insert is not allowed. Page = BRX X_PVR, Id = <pageid>.');
        Observer.Expect('1NEW.id', '');
        Observer.Expect('1NEW.name', '');
        Observer.Expect('2SET', 'ERR:The row does not exist on the TestPage.');
        Observer.Expect('2SET.id', '');
        Observer.Expect('2SET.name', '');
        Observer.Expect('3PSET', 'ERR:The row does not exist on the TestPage.');
        Observer.Expect('3PSET.id', '');
        Observer.Expect('3PSET.name', '');
        Observer.Expect('4PVAL', '');
        Observer.Expect('4PVAL.id', '');
        Observer.Expect('4PVAL.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'The row does not exist on the TestPage.');
        Observer.Expect('end.code', 'TestRowNotFound');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_PageVarInRepeater_OpenEdit_EmptyView_ErrorText_ReadNameSetNameReadNameFirst_NewOnceAtOpen_ErrorHeld()
    // CLAIM: A ListPlus page whose page-variable control sits inside the repeater (a second Rec field outside), opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then Value of the Name field outside the repeater, SetValue on the Name field outside the repeater, Value of the Name field outside the repeater, First(): OnNewRecord runs once while the page opens; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1, false, 'GVAL,GSET,GVAL,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<GVAL>;<GSET>;<GVAL>;<F>;<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX new raised');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1GVAL', '');
        Observer.Expect('1GVAL.id', '');
        Observer.Expect('1GVAL.name', '');
        Observer.Expect('2GSET', 'ERR:The row does not exist on the TestPage.');
        Observer.Expect('2GSET.id', '');
        Observer.Expect('2GSET.name', '');
        Observer.Expect('3GVAL', '');
        Observer.Expect('3GVAL.id', '');
        Observer.Expect('3GVAL.name', '');
        Observer.Expect('4F', 'No');
        Observer.Expect('4F.id', '');
        Observer.Expect('4F.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'The row does not exist on the TestPage.');
        Observer.Expect('end.code', 'TestRowNotFound');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ListPlus_PageVarInRepeater_OpenEdit_EmptyView_ErrorText_NewSetNameReadName_NewOnceAtOpen_ErrorHeld()
    // CLAIM: A ListPlus page whose page-variable control sits inside the repeater (a second Rec field outside), opened with TestPage.OpenEdit over an empty table filtered to Id 100..200 by OnOpenPage, where OnNewRecord calls Error with a text, then New(), SetValue on the Name field outside the repeater, Value of the Name field outside the repeater: OnNewRecord runs once while the page opens; the open succeeds and GetLastErrorCode is Dialog:TargetInvocation.
    begin
        Initialize(0, true, 1, false, 'NEW,GSET,GVAL');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;New(0|);|;<NEW>;<GSET>;<GVAL>;<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', 'Dialog:TargetInvocation');
        Observer.Expect('open.last', 'BRX new raised');
        Observer.Expect('o.id', '');
        Observer.Expect('o.name', '');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1NEW', 'ERR:New method failed because Insert is not allowed. Page = BRX X_PVR, Id = <pageid>.');
        Observer.Expect('1NEW.id', '');
        Observer.Expect('1NEW.name', '');
        Observer.Expect('2GSET', 'ERR:The row does not exist on the TestPage.');
        Observer.Expect('2GSET.id', '');
        Observer.Expect('2GSET.name', '');
        Observer.Expect('3GVAL', '');
        Observer.Expect('3GVAL.id', '');
        Observer.Expect('3GVAL.name', '');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', 'The row does not exist on the TestPage.');
        Observer.Expect('end.code', 'TestRowNotFound');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;
}
