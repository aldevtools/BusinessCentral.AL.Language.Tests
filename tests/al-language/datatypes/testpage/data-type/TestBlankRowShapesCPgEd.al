// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects: this folder (tables, log, pages, test codeunits)
// local object: pages, tables and the SingleInstance log of the blank-row shapes probe; each test codeunit opens one page shape
// Probe: al-runner issue 6924, pull request 10950; every literal asserted below is what BC produced on 27.5, 28.5 and 29.0.
// Not asserted here: the cells that make BC abort the open with an uncatchable FormAbortException (OpenNew over a table with rows and a held error, TestField after a filter); TestBlankRowShapesC0.al describes them.
// Existing cases compared (corpus standing rule 4): pages/newrecord-blank-row (open pull request) pins the empty-view open of the plain page types,
//   the held OnNewRecord error and the calls on the blank row. The cells here add what that folder does not hold: the calls after a row appears,
//   page variable and Rec field controls after the held error, InsertAllowed = false with the repeater Editable true and false, pages with a part,
//   a handed record whose filter excludes the blank row, OpenNew over a table with rows, TestField after a filter, a Card with Editable = false,
//   and the number of OnFindRecord reads under Page.Run and RunModal.
// OnNewRecord does not run in this Card with Editable = false: the trail of every cell has no OnNewRecord entry, in Quiet (mode 0) and ErrorText (mode 1) cells alike (CPgEd_OpenView, OpenNew, PageRun and PageRunModal _EmptyView_Quiet_First and _ErrorText_First).
// Facts: a TestPage (or Page.Run / Page.RunModal with a handler) opens a page; the trail records which page triggers run and in what order,
//   and each call after the open records its result or error text.
// singleinstance-shared-on-purpose: the page triggers and the test share one log; every test resets it with Start() first and no test reads what another left
// BC versions: 27, 28, 29
codeunit 55084 "BRY T CPgEd"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BRY Log";
        Observer: Codeunit "Probe Observer";

    [TryFunction]
    local procedure TryOpen(var P: TestPage "BRY C_PgEd"; Kind: Text)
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
                Page.Run(Page::"BRY C_PgEd");
            1:
                begin
                    R.SetRange(Id, 100, 200);
                    Page.Run(Page::"BRY C_PgEd", R);
                end;
            2:
                begin
                    R.SetRange(Id, 0);
                    Page.Run(Page::"BRY C_PgEd", R);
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
                Page.RunModal(Page::"BRY C_PgEd");
            1:
                begin
                    R.SetRange(Id, 100, 200);
                    Page.RunModal(Page::"BRY C_PgEd", R);
                end;
            2:
                begin
                    R.SetRange(Id, 0);
                    Page.RunModal(Page::"BRY C_PgEd", R);
                end;
        end;
    end;

    [TryFunction]
    local procedure TryFirst(var P: TestPage "BRY C_PgEd"; var R: Boolean)
    begin
        R := P.First();
    end;

    [TryFunction]
    local procedure TryNewRow(var P: TestPage "BRY C_PgEd")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure TryId(var P: TestPage "BRY C_PgEd"; var R: Text)
    begin
        R := P.Id.Value();
    end;

    [TryFunction]
    local procedure TryName(var P: TestPage "BRY C_PgEd"; var R: Text)
    begin
        R := P.Name.Value();
    end;

    [TryFunction]
    local procedure TryEdId(var P: TestPage "BRY C_PgEd"; var R: Boolean)
    begin
        R := P.Id.Editable();
    end;

    [TryFunction]
    local procedure TryEdName(var P: TestPage "BRY C_PgEd"; var R: Boolean)
    begin
        R := P.Name.Editable();
    end;

    [TryFunction]
    local procedure TryEdPv(var P: TestPage "BRY C_PgEd"; var R: Boolean)
    begin
        R := P.PV.Editable();
    end;

    [TryFunction]
    local procedure TryPVal(var P: TestPage "BRY C_PgEd"; var R: Text)
    begin
        R := P.PV.Value();
    end;

    [TryFunction]
    local procedure TrySetId(var P: TestPage "BRY C_PgEd")
    begin
        P.Id.SetValue(77);
    end;

    [TryFunction]
    local procedure TrySetName(var P: TestPage "BRY C_PgEd")
    begin
        P.Name.SetValue('chg');
    end;

    [TryFunction]
    local procedure TryPSet(var P: TestPage "BRY C_PgEd")
    begin
        P.PV.SetValue('pv');
    end;

    [TryFunction]
    local procedure TryFilt(var P: TestPage "BRY C_PgEd")
    begin
        P.Filter.SetFilter(Id, '100..200');
    end;

    [TryFunction]
    local procedure TryDel(var P: TestPage "BRY C_PgEd")
    begin
        P.Del.Invoke();
    end;

    [TryFunction]
    local procedure TryGoto(var P: TestPage "BRY C_PgEd")
    begin
        P.GoToKey(150);
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "BRY C_PgEd")
    begin
        P.Close();
    end;

    local procedure Clean(T: Text): Text
    begin
        exit(T.Replace(Format(Page::"BRY C_PgEd"), '<pageid>'));
    end;

    local procedure Rep(Name: Text; Ok: Boolean; Val: Text)
    begin
        if Ok then
            Log.Fact(Name, Val)
        else
            Log.Fact(Name, 'ERR:' + Clean(GetLastErrorText()));
    end;

    local procedure Reads(var P: TestPage "BRY C_PgEd"; Tag: Text; WithEd: Boolean)
    var
        B: Boolean;
        T: Text;
    begin
        Rep(Tag + 'id', TryId(P, T), T);
        Rep(Tag + 'name', TryName(P, T), T);
        if WithEd then
            Rep(Tag + 'edId', TryEdId(P, B), Format(B));
    end;

    local procedure Exec(var P: TestPage "BRY C_PgEd"; Op: Text; Idx: Integer)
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

    local procedure RunOps(var P: TestPage "BRY C_PgEd")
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
        P: TestPage "BRY C_PgEd";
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
    procedure ModH(var P: TestPage "BRY C_PgEd")
    begin
        Log.Step('<handler>');
        Reads(P, 'h.', true);
        RunOps(P);
    end;

    [PageHandler]
    procedure RunH(var P: TestPage "BRY C_PgEd")
    begin
        Log.Step('<handler>');
        Reads(P, 'h.', true);
        RunOps(P);
    end;

    [Test]
    procedure CPgEd_OpenEdit_EmptyView_ErrorText_First()
    // CLAIM: A Card page (C_PgEd), opened with TestPage.OpenEdit over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then First(): BC ran these page triggers and steps, in order: Init;Open;|;<F>;<close>;QClose(0|);Close(0|); (rows and call results follow in the Expect lines).
    begin
        Initialize(0, true, 1, 'F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;|;<F>;<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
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
    procedure CPgEd_OpenView_EmptyView_Quiet_First()
    // CLAIM: A Card page (C_PgEd), opened with TestPage.OpenView over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord only logs, then First(): BC ran these page triggers and steps, in order: Init;Open;|;<F>;<close>;QClose(0|);Close(0|); (rows and call results follow in the Expect lines).
    begin
        Initialize(0, true, 0, 'F');
        OpenAndRun('View');
        Dump();
        Observer.Expect('trail', 'Init;Open;|;<F>;<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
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
    procedure CPgEd_OpenView_EmptyView_ErrorText_First()
    // CLAIM: A Card page (C_PgEd), opened with TestPage.OpenView over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then First(): BC ran these page triggers and steps, in order: Init;Open;|;<F>;<close>;QClose(0|);Close(0|); (rows and call results follow in the Expect lines).
    begin
        Initialize(0, true, 1, 'F');
        OpenAndRun('View');
        Dump();
        Observer.Expect('trail', 'Init;Open;|;<F>;<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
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
    procedure CPgEd_OpenNew_EmptyView_Quiet_First()
    // CLAIM: A Card page (C_PgEd), opened with TestPage.OpenNew over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord only logs, then First(): BC ran these page triggers and steps, in order: Init;Open;|;<F>;<close>;QClose(0|);Close(0|); (rows and call results follow in the Expect lines).
    begin
        Initialize(0, true, 0, 'F');
        OpenAndRun('New');
        Dump();
        Observer.Expect('trail', 'Init;Open;|;<F>;<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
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
    procedure CPgEd_OpenNew_EmptyView_ErrorText_First()
    // CLAIM: A Card page (C_PgEd), opened with TestPage.OpenNew over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then First(): BC ran these page triggers and steps, in order: Init;Open;|;<F>;<close>;QClose(0|);Close(0|); (rows and call results follow in the Expect lines).
    begin
        Initialize(0, true, 1, 'F');
        OpenAndRun('New');
        Dump();
        Observer.Expect('trail', 'Init;Open;|;<F>;<close>;QClose(0|);Close(0|);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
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
    [HandlerFunctions('RunH')]
    procedure CPgEd_PageRun_EmptyView_Quiet_First()
    // CLAIM: A Card page (C_PgEd), opened with Page.Run with a page handler over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord only logs, then First(): BC ran these page triggers and steps, in order: Init;Open;<handler>;<F>;QClose(0|);Close(0|); (rows and call results follow in the Expect lines).
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 0, 'F');
        ClearLastError();
        Ok := TryRun(0);
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Expect('trail', 'Init;Open;<handler>;<F>;QClose(0|);Close(0|);');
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
    procedure CPgEd_PageRun_EmptyView_ErrorText_First()
    // CLAIM: A Card page (C_PgEd), opened with Page.Run with a page handler over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then First(): BC ran these page triggers and steps, in order: Init;Open;<handler>;<F>;QClose(0|);Close(0|); (rows and call results follow in the Expect lines).
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 1, 'F');
        ClearLastError();
        Ok := TryRun(0);
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Expect('trail', 'Init;Open;<handler>;<F>;QClose(0|);Close(0|);');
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
    procedure CPgEd_PageRunModal_EmptyView_Quiet_First()
    // CLAIM: A Card page (C_PgEd), opened with Page.RunModal with a modal handler over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord only logs, then First(): BC ran these page triggers and steps, in order: Init;Open;<handler>;<F>;QClose(0|);Close(0|); (rows and call results follow in the Expect lines).
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 0, 'F');
        ClearLastError();
        Ok := TryRunModal(0);
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Expect('trail', 'Init;Open;<handler>;<F>;QClose(0|);Close(0|);');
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
    procedure CPgEd_PageRunModal_EmptyView_ErrorText_First()
    // CLAIM: A Card page (C_PgEd), opened with Page.RunModal with a modal handler over an empty table whose view OnOpenPage filters to Id 100..200, where OnNewRecord calls Error with a text, then First(): BC ran these page triggers and steps, in order: Init;Open;<handler>;<F>;QClose(0|);Close(0|); (rows and call results follow in the Expect lines).
    var
        Ok: Boolean;
    begin
        Initialize(0, true, 1, 'F');
        ClearLastError();
        Ok := TryRunModal(0);
        if Ok then
            Log.Fact('run', 'ok')
        else
            Log.Fact('run', 'ERR:' + Clean(GetLastErrorText()));
        Log.Fact('run.last', Clean(GetLastErrorText()));
        Log.Fact('run.code', GetLastErrorCode());
        Dump();
        Observer.Expect('trail', 'Init;Open;<handler>;<F>;QClose(0|);Close(0|);');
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
    procedure CPgEd_OpenEdit_OneRow_Quiet_First()
    // CLAIM: A Card page (C_PgEd), opened with TestPage.OpenEdit over a table with one row, where OnNewRecord only logs, then First(): BC ran these page triggers and steps, in order: Init;Open;AGR(1|row1);AGCR(1|row1);|;<F>;AGR(1|row1);AGCR(1|row1);<close>;QClose(1|row1);Close(1|row1); (rows and call results follow in the Expect lines).
    begin
        Initialize(1, false, 0, 'F');
        OpenAndRun('Edit');
        Dump();
        Observer.Expect('trail', 'Init;Open;AGR(1|row1);AGCR(1|row1);|;<F>;AGR(1|row1);AGCR(1|row1);<close>;QClose(1|row1);Close(1|row1);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('o.id', '1');
        Observer.Expect('o.name', 'row1');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'Yes');
        Observer.Expect('1F.id', '1');
        Observer.Expect('1F.name', 'row1');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure CPgEd_OpenNew_OneRow_Quiet_First()
    // CLAIM: A Card page (C_PgEd), opened with TestPage.OpenNew over a table with one row, where OnNewRecord only logs, then First(): BC ran these page triggers and steps, in order: Init;Open;AGR(1|row1);AGCR(1|row1);|;<F>;AGR(1|row1);AGCR(1|row1);<close>;QClose(1|row1);Close(1|row1); (rows and call results follow in the Expect lines).
    begin
        Initialize(1, false, 0, 'F');
        OpenAndRun('New');
        Dump();
        Observer.Expect('trail', 'Init;Open;AGR(1|row1);AGCR(1|row1);|;<F>;AGR(1|row1);AGCR(1|row1);<close>;QClose(1|row1);Close(1|row1);');
        Observer.Expect('open', 'ok');
        Observer.Expect('open.code', '');
        Observer.Expect('o.id', '1');
        Observer.Expect('o.name', 'row1');
        Observer.Expect('o.edId', 'No');
        Observer.Expect('1F', 'Yes');
        Observer.Expect('1F.id', '1');
        Observer.Expect('1F.name', 'row1');
        Observer.Expect('close', 'ok');
        Observer.Expect('end.last', '');
        Observer.Expect('end.code', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;
}
