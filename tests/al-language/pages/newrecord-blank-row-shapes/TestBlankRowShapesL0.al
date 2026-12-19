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
codeunit 55721 "BRY T L0"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BRY Log";
        Observer: Codeunit "Probe Observer";

    [TryFunction]
    local procedure TryOpen(var P: TestPage "BRY L0"; Kind: Text)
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
                Page.Run(Page::"BRY L0");
            1:
                begin
                    R.SetRange(Id, 100, 200);
                    Page.Run(Page::"BRY L0", R);
                end;
            2:
                begin
                    R.SetRange(Id, 0);
                    Page.Run(Page::"BRY L0", R);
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
                Page.RunModal(Page::"BRY L0");
            1:
                begin
                    R.SetRange(Id, 100, 200);
                    Page.RunModal(Page::"BRY L0", R);
                end;
            2:
                begin
                    R.SetRange(Id, 0);
                    Page.RunModal(Page::"BRY L0", R);
                end;
        end;
    end;

    [TryFunction]
    local procedure TryFirst(var P: TestPage "BRY L0"; var R: Boolean)
    begin
        R := P.First();
    end;

    [TryFunction]
    local procedure TryNewRow(var P: TestPage "BRY L0")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryId(var P: TestPage "BRY L0"; var R: Text)
    begin
        R := P.Id.Value();
    end;

    [TryFunction]
    local procedure TryName(var P: TestPage "BRY L0"; var R: Text)
    begin
        R := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryEdId(var P: TestPage "BRY L0"; var R: Boolean)
    begin
        R := P.Id.Editable();
    end;

    [TryFunction]
    local procedure TryEdName(var P: TestPage "BRY L0"; var R: Boolean)
    begin
        R := P.Name.Editable();
    end;

    [TryFunction]
    local procedure TryEdPv(var P: TestPage "BRY L0"; var R: Boolean)
    begin
        R := P.PV.Editable();
    end;

    [TryFunction]
    local procedure TryPVal(var P: TestPage "BRY L0"; var R: Text)
    begin
        R := P.PV.Value();
    end;

    [TryFunction]
    local procedure TrySetId(var P: TestPage "BRY L0")
    begin
        P.Id.SetValue(77);
    end;

    [TryFunction]
    local procedure TrySetName(var P: TestPage "BRY L0")
    begin
        P.Name.SetValue('chg');
    end;

    [TryFunction]
    local procedure TryPSet(var P: TestPage "BRY L0")
    begin
        P.PV.SetValue('pv');
    end;

    [TryFunction]
    local procedure TryFilt(var P: TestPage "BRY L0")
    begin
        P.Filter.SetFilter(Id, '100..200');
    end;

    [TryFunction]
    local procedure TryDel(var P: TestPage "BRY L0")
    begin
        P.Del.Invoke();
    end;

    [TryFunction]
    local procedure TryGoto(var P: TestPage "BRY L0")
    begin
        P.GoToKey(150);
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "BRY L0")
    begin
        P.Close();
    end;

    local procedure Clean(T: Text): Text
    begin
        exit(T.Replace(Format(Page::"BRY L0"), '<pageid>'));
    end;

    local procedure Rep(Name: Text; Ok: Boolean; Val: Text)
    begin
        if Ok then
            Log.Fact(Name, Val)
        else
            Log.Fact(Name, 'ERR:' + Clean(GetLastErrorText()));
    end;

    local procedure Reads(var P: TestPage "BRY L0"; Tag: Text; WithEd: Boolean)
    var
        B: Boolean;
        T: Text;
    begin
        Rep(Tag + 'id', TryId(P, T), T);
        Rep(Tag + 'name', TryName(P, T), T);
        if WithEd then
            Rep(Tag + 'edId', TryEdId(P, B), Format(B));
    end;

    local procedure Exec(var P: TestPage "BRY L0"; Op: Text; Idx: Integer)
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

    local procedure RunOps(var P: TestPage "BRY L0")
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
        P: TestPage "BRY L0";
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
    procedure ModH(var P: TestPage "BRY L0")
    begin
        Log.Step('<handler>');
        Reads(P, 'h.', true);
        RunOps(P);
    end;

    [PageHandler]
    procedure RunH(var P: TestPage "BRY L0")
    begin
        Log.Step('<handler>');
        Reads(P, 'h.', true);
        RunOps(P);
    end;

    [Test]
    procedure L0_OpenNew_OneRow_Quiet_First()
    // CLAIM: A List page (L0), opened with TestPage.OpenNew over a table with one row, where OnNewRecord only logs, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(1, false, 0, 'F');
        OpenAndRun('New');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure L0_OpenNew_OneRow_ErrorText_First()
    // CLAIM: A List page (L0), opened with TestPage.OpenNew over a table with one row, where OnNewRecord calls Error with a text, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(1, false, 1, 'F');
        OpenAndRun('New');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure L0_OpenNew_OneRow_TestField_First()
    // CLAIM: A List page (L0), opened with TestPage.OpenNew over a table with one row, where OnNewRecord calls TestField on the Id field, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(1, false, 3, 'F');
        OpenAndRun('New');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure L0_OpenNew_FourRows_Quiet_First()
    // CLAIM: A List page (L0), opened with TestPage.OpenNew over a table with four rows, where OnNewRecord only logs, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(4, false, 0, 'F');
        OpenAndRun('New');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure L0_OpenNew_FourRows_ErrorText_First()
    // CLAIM: A List page (L0), opened with TestPage.OpenNew over a table with four rows, where OnNewRecord calls Error with a text, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(4, false, 1, 'F');
        OpenAndRun('New');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure L0_OpenNew_FourRows_TestField_First()
    // CLAIM: A List page (L0), opened with TestPage.OpenNew over a table with four rows, where OnNewRecord calls TestField on the Id field, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(4, false, 3, 'F');
        OpenAndRun('New');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure L0_OpenEdit_TwoRowsOutsideView_ErrorText_FilterFirst()
    // CLAIM: A List page (L0), opened with TestPage.OpenEdit over a table with two rows, where OnNewRecord calls Error with a text, then a test filter Id 100..200, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(2, false, 1, 'FILT,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;

    [Test]
    procedure L0_OpenEdit_TwoRowsOutsideView_TestField_FilterFirst()
    // CLAIM: A List page (L0), opened with TestPage.OpenEdit over a table with two rows, where OnNewRecord calls TestField on the Id field, then a test filter Id 100..200, then First(): this test records the page triggers that run in order and the result or error text of each call; BC's answer is asserted below.
    begin
        Initialize(2, false, 3, 'FILT,F');
        OpenAndRun('Edit');
        Dump();
        Observer.Finish();
    end;
}
