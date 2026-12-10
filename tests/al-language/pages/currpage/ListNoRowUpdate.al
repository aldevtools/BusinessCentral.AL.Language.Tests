// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// local object: the objects of ListNoRowUpdateObjects.al are what is under test
// Fixtures used: Probe Observer (69160); own objects enum 63100, tables 63101 and 63114, log codeunit 63102, pages 63103 to 63113 and
//   63120, codeunit 63121, test codeunit 63130
// Probe (al-runner issue 10169, with 10024 and 10111 to 10116): CurrPage.Update on a List page that shows no stored row (its new line
//   after New(), or an empty view at open) while its view has rows when the Update runs. Which row does the page show next, which page
//   triggers run with which Rec, and where do later moves and SetValues land.
// Cells:
//   NewLine_*: OpenEdit (or Page.RunModal with a ModalPageHandler), New(), SetValue on Name. The table field's OnValidate inserts the
//     line (Insert(true), AutoIncrement key); the control's OnValidate then runs CurrPage.Update(), Update(false), Update(true),
//     SaveRecord() + Update(false) or SaveRecord() + Update(true). Rows of the group before: 0, 1, 2 and 5; the inserted line sorts
//     first, between rows or last. Pages: a plain List (key order), a List with SourceTableView sorting on a non-key field ascending
//     and descending, the sorted List without row triggers, with AutoSplitKey (the test goes to the last row before New(): New() on
//     the first row of a group fails with "The line cannot be split"), and the sorted List with each fact of the reporters' partner
//     page alone and all together: three literal controls (Editable = true with Style = None and Caption, DrillDown = false,
//     Lookup = false, a Visible expression and the Obsolete properties; Editable = true alone; Visible = false with Editable = true),
//     a control bound to an element of an array variable with a CaptionClass, a CardPart FactBox with a cuegroup field (DrillDown,
//     Style = Unfavorable, OnDrillDown) that enqueues a page background task through a local procedure, an action whose Visible
//     joins two enum comparisons with or, and a Value control with a filtered TableRelation.
//   EmptyView_*: the page opens on a group with no row (the table has a row of another group); an action inserts 1, 2 or 5 rows of
//     the group through another record and runs CurrPage.Update(false) or Update(true). Pages: plain, sorted, sorted without row
//     triggers.
//   NewLineAction_*: the same action on the page's new line after New() (no field set), with 0 or 2 rows before.
//   Readings: the log of page and table triggers (AGR = OnAfterGetRecord, AGCR = OnAfterGetCurrRecord, NEW = OnNewRecord, T.V / T.I
//   / T.M = table field OnValidate / OnInsert / OnModify, P.V = the control's OnValidate, A = the action) with the Name of Rec, the
//   row the TestPage shows, a later SetValue on Value, Previous() / Next() / First() with their answers, the stored rows.
// Result (local BC 27.5, 28.5 and 29.0 identical; the PR CI run is the evidence):
//   - New line, line inserted by the table field: after every Update form the page shows the inserted line, on every page, count and
//     position, OpenEdit and RunModal alike. Previous() and Next() then move to its neighbours in the page's order, and a SetValue
//     lands on it. Update() and Update(true) modify the line once (T.M), Update(false) does not, SaveRecord() adds one modify.
//     The triggers after the control's OnValidate: OnAfterGetRecord for the line, then for the other rows of the view (the rows after
//     it in page order, then the rows before it, nearest first), then for the line again, and OnAfterGetCurrRecord for the line.
//   - Empty view or new line, rows inserted by an action: Update(true) shows the first row of the view (after OnAfterGetRecord for
//     every row and OnAfterGetCurrRecord for the first); Update(false) reads the rows the same way and then goes back to a new line
//     (OnNewRecord, OnAfterGetCurrRecord with a blank Rec): the page shows no row, Next() answers false, Previous() goes to the last row.
// Not measured: Worksheet, ListPart and Document pages, DelayedInsert, OnFindRecord / OnNextRecord pages, page extensions and
//   subscribers of the page events, a line inserted by the control's OnValidate instead of the table field, Update called from
//   OnAfterGetCurrRecord or OnInsertRecord.
// BC versions: 27, 28, 29
codeunit 63130 "NRU Update No Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "NRU Log";

    // Rows of group G in sort order (name/value), a row of another group outside every view, the tag the relation accepts.
    local procedure Seed(Before: Integer; InsertSort: Integer; Mode: Integer; InsertCount: Integer)
    var
        Line: Record "NRU Line";
        Tag: Record "NRU Tag";
        i: Integer;
    begin
        Line.DeleteAll();
        Tag.DeleteAll();
        Tag.Code := 'V';
        Tag.Insert();
        Line.Init();
        Line."Group Code" := 'OTHER';
        Line.Name := 'Z';
        Line."Sort No." := 1;
        Line.Insert();
        for i := 1 to Before do begin
            Line.Init();
            Line."Group Code" := 'G';
            Line."Entry No." := 0;
            Line.Name := CopyStr('ABCDEFGH', i, 1);
            Line."Sort No." := i * 10;
            Line.Insert();
        end;
        Log.Reset(Mode, InsertSort, 'G', InsertCount);
    end;

    local procedure SortFor(Before: Integer; Position: Integer): Integer
    begin
        case Position of
            1:
                exit(5);
            2:
                exit((Before div 2) * 10 + 5);
        end;
        exit(Before * 10 + 10);
    end;

    local procedure Rows(): Text
    var
        Line: Record "NRU Line";
        Result: Text;
    begin
        Line.SetCurrentKey("Group Code", "Sort No.");
        Line.SetRange("Group Code", 'G');
        if Line.FindSet() then
            repeat
                Result += Line.Name + '/' + Line.Value + ',';
            until Line.Next() = 0;
        exit(Result);
    end;

    local procedure NewLineA(var Lines: TestPage "NRU List")
    begin
        Observer.Observe('open', Log.Take() + '|' + Lines.Name.Value);
        Lines.New();
        Observer.Observe('new', Log.Take() + '|' + Lines.Name.Value);
        Lines.Name.SetValue('X');
        Observer.Observe('setname', Log.Take());
        Observer.Observe('shown', Lines.Name.Value + '/' + Lines.Value.Value);
        Lines.Value.SetValue('V');
        Observer.Observe('setvalue', Log.Take() + '|' + Lines.Name.Value);
        Observer.Observe('prev', Log.Bool(Lines.Previous()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next2', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('rows', Rows());
    end;

    local procedure NewLineB(var Lines: TestPage "NRU Sorted")
    begin
        Observer.Observe('open', Log.Take() + '|' + Lines.Name.Value);
        Lines.New();
        Observer.Observe('new', Log.Take() + '|' + Lines.Name.Value);
        Lines.Name.SetValue('X');
        Observer.Observe('setname', Log.Take());
        Observer.Observe('shown', Lines.Name.Value + '/' + Lines.Value.Value);
        Lines.Value.SetValue('V');
        Observer.Observe('setvalue', Log.Take() + '|' + Lines.Name.Value);
        Observer.Observe('prev', Log.Bool(Lines.Previous()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next2', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('rows', Rows());
    end;

    local procedure NewLineC(var Lines: TestPage "NRU Sorted Desc")
    begin
        Observer.Observe('open', Log.Take() + '|' + Lines.Name.Value);
        Lines.New();
        Observer.Observe('new', Log.Take() + '|' + Lines.Name.Value);
        Lines.Name.SetValue('X');
        Observer.Observe('setname', Log.Take());
        Observer.Observe('shown', Lines.Name.Value + '/' + Lines.Value.Value);
        Lines.Value.SetValue('V');
        Observer.Observe('setvalue', Log.Take() + '|' + Lines.Name.Value);
        Observer.Observe('prev', Log.Bool(Lines.Previous()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next2', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('rows', Rows());
    end;

    local procedure NewLineD(var Lines: TestPage "NRU Sorted Quiet")
    begin
        Observer.Observe('open', Log.Take() + '|' + Lines.Name.Value);
        Lines.New();
        Observer.Observe('new', Log.Take() + '|' + Lines.Name.Value);
        Lines.Name.SetValue('X');
        Observer.Observe('setname', Log.Take());
        Observer.Observe('shown', Lines.Name.Value + '/' + Lines.Value.Value);
        Lines.Value.SetValue('V');
        Observer.Observe('setvalue', Log.Take() + '|' + Lines.Name.Value);
        Observer.Observe('prev', Log.Bool(Lines.Previous()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next2', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('rows', Rows());
    end;

    local procedure NewLineE(var Lines: TestPage "NRU Sorted Split")
    begin
        Observer.Observe('open', Log.Take() + '|' + Lines.Name.Value);
        Observer.Observe('last', Log.Bool(Lines.Last()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Lines.New();
        Observer.Observe('new', Log.Take() + '|' + Lines.Name.Value);
        Lines.Name.SetValue('X');
        Observer.Observe('setname', Log.Take());
        Observer.Observe('shown', Lines.Name.Value + '/' + Lines.Value.Value);
        Lines.Value.SetValue('V');
        Observer.Observe('setvalue', Log.Take() + '|' + Lines.Name.Value);
        Observer.Observe('prev', Log.Bool(Lines.Previous()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next2', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('rows', Rows());
    end;

    local procedure NewLineF1(var Lines: TestPage "NRU Fact Literal")
    begin
        Observer.Observe('open', Log.Take() + '|' + Lines.Name.Value);
        Lines.New();
        Observer.Observe('new', Log.Take() + '|' + Lines.Name.Value);
        Lines.Name.SetValue('X');
        Observer.Observe('setname', Log.Take());
        Observer.Observe('shown', Lines.Name.Value + '/' + Lines.Value.Value);
        Lines.Value.SetValue('V');
        Observer.Observe('setvalue', Log.Take() + '|' + Lines.Name.Value);
        Observer.Observe('prev', Log.Bool(Lines.Previous()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next2', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('rows', Rows());
    end;

    local procedure NewLineF2(var Lines: TestPage "NRU Fact Array")
    begin
        Observer.Observe('open', Log.Take() + '|' + Lines.Name.Value);
        Lines.New();
        Observer.Observe('new', Log.Take() + '|' + Lines.Name.Value);
        Lines.Name.SetValue('X');
        Observer.Observe('setname', Log.Take());
        Observer.Observe('shown', Lines.Name.Value + '/' + Lines.Value.Value);
        Lines.Value.SetValue('V');
        Observer.Observe('setvalue', Log.Take() + '|' + Lines.Name.Value);
        Observer.Observe('prev', Log.Bool(Lines.Previous()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next2', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('rows', Rows());
    end;

    local procedure NewLineF3(var Lines: TestPage "NRU Fact Cue")
    begin
        Observer.Observe('open', Log.Take() + '|' + Lines.Name.Value);
        Lines.New();
        Observer.Observe('new', Log.Take() + '|' + Lines.Name.Value);
        Lines.Name.SetValue('X');
        Observer.Observe('setname', Log.Take());
        Observer.Observe('shown', Lines.Name.Value + '/' + Lines.Value.Value);
        Lines.Value.SetValue('V');
        Observer.Observe('setvalue', Log.Take() + '|' + Lines.Name.Value);
        Observer.Observe('prev', Log.Bool(Lines.Previous()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next2', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('rows', Rows());
    end;

    local procedure NewLineF4(var Lines: TestPage "NRU Fact Joined")
    begin
        Observer.Observe('open', Log.Take() + '|' + Lines.Name.Value);
        Lines.New();
        Observer.Observe('new', Log.Take() + '|' + Lines.Name.Value);
        Lines.Name.SetValue('X');
        Observer.Observe('setname', Log.Take());
        Observer.Observe('shown', Lines.Name.Value + '/' + Lines.Value.Value);
        Lines.Value.SetValue('V');
        Observer.Observe('setvalue', Log.Take() + '|' + Lines.Name.Value);
        Observer.Observe('prev', Log.Bool(Lines.Previous()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next2', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('rows', Rows());
    end;

    local procedure NewLineF5(var Lines: TestPage "NRU Fact Relation")
    begin
        Observer.Observe('open', Log.Take() + '|' + Lines.Name.Value);
        Lines.New();
        Observer.Observe('new', Log.Take() + '|' + Lines.Name.Value);
        Lines.Name.SetValue('X');
        Observer.Observe('setname', Log.Take());
        Observer.Observe('shown', Lines.Name.Value + '/' + Lines.Value.Value);
        Lines.Value.SetValue('V');
        Observer.Observe('setvalue', Log.Take() + '|' + Lines.Name.Value);
        Observer.Observe('prev', Log.Bool(Lines.Previous()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next2', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('rows', Rows());
    end;

    local procedure NewLineF6(var Lines: TestPage "NRU Fact All")
    begin
        Observer.Observe('open', Log.Take() + '|' + Lines.Name.Value);
        Observer.Observe('last', Log.Bool(Lines.Last()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Lines.New();
        Observer.Observe('new', Log.Take() + '|' + Lines.Name.Value);
        Lines.Name.SetValue('X');
        Observer.Observe('setname', Log.Take());
        Observer.Observe('shown', Lines.Name.Value + '/' + Lines.Value.Value);
        Lines.Value.SetValue('V');
        Observer.Observe('setvalue', Log.Take() + '|' + Lines.Name.Value);
        Observer.Observe('prev', Log.Bool(Lines.Previous()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next2', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('rows', Rows());
    end;

    local procedure ActionA(var Lines: TestPage "NRU List"; NewLine: Boolean)
    begin
        Observer.Observe('open', Log.Take() + '|' + Lines.Name.Value);
        if NewLine then begin
            Lines.New();
            Observer.Observe('new', Log.Take() + '|' + Lines.Name.Value);
        end;
        Lines.InsertRows.Invoke();
        Observer.Observe('action', Log.Take() + '|' + Lines.Name.Value);
        Observer.Observe('next', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next2', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('prev', Log.Bool(Lines.Previous()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('first', Log.Bool(Lines.First()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('rows', Rows());
    end;

    local procedure ActionB(var Lines: TestPage "NRU Sorted"; NewLine: Boolean)
    begin
        Observer.Observe('open', Log.Take() + '|' + Lines.Name.Value);
        if NewLine then begin
            Lines.New();
            Observer.Observe('new', Log.Take() + '|' + Lines.Name.Value);
        end;
        Lines.InsertRows.Invoke();
        Observer.Observe('action', Log.Take() + '|' + Lines.Name.Value);
        Observer.Observe('next', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next2', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('prev', Log.Bool(Lines.Previous()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('first', Log.Bool(Lines.First()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('rows', Rows());
    end;

    local procedure ActionD(var Lines: TestPage "NRU Sorted Quiet"; NewLine: Boolean)
    begin
        Observer.Observe('open', Log.Take() + '|' + Lines.Name.Value);
        if NewLine then begin
            Lines.New();
            Observer.Observe('new', Log.Take() + '|' + Lines.Name.Value);
        end;
        Lines.InsertRows.Invoke();
        Observer.Observe('action', Log.Take() + '|' + Lines.Name.Value);
        Observer.Observe('next', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('next2', Log.Bool(Lines.Next()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('prev', Log.Bool(Lines.Previous()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('first', Log.Bool(Lines.First()) + '|' + Lines.Name.Value + '|' + Log.Take());
        Observer.Observe('rows', Rows());
    end;

    [ModalPageHandler]
    procedure ModalB(var Lines: TestPage "NRU Sorted")
    begin
        NewLineB(Lines);
        Lines.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ModalF6(var Lines: TestPage "NRU Fact All")
    begin
        NewLineF6(Lines);
        Lines.OK().Invoke();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateFalse_Rows0_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 3, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateFalse_Rows1First_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(1, SortFor(1, 1), 3, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'X/V,A/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,A/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateFalse_Rows1Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(1, SortFor(1, 3), 3, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateFalse_Rows2First_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 1), 3, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(B);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next2', 'T|B|AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('rows', 'X/V,A/,B/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,A/,B/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateFalse_Rows2Middle_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 2), 3, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(X);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T|B|AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('rows', 'A/,X/V,B/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,X/V,B/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateFalse_Rows2Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 3), 3, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateFalse_Rows5First_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 1), 3, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next2', 'T|B|AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('rows', 'X/V,A/,B/,C/,D/,E/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,A/,B/,C/,D/,E/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateFalse_Rows5Middle_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 2), 3, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(C);AGR(D);AGR(E);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T|C|AGR(C);AGR(C);AGR(C);AGCR(C);');
        Observer.Expect('rows', 'A/,B/,X/V,C/,D/,E/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,C/,D/,E/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateFalse_Rows5Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 3), 3, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(E);AGR(D);AGR(C);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|E|T.M(X/V);AGR(E);AGR(E);AGR(E);AGCR(E);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,C/,D/,E/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,C/,D/,E/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_UpdateFalse_Rows0_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 1, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);P.V.end(X);AGR(X);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_UpdateFalse_Rows1First_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(1, SortFor(1, 1), 1, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'X/V,A/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,A/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_UpdateFalse_Rows1Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(1, SortFor(1, 3), 1, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_UpdateFalse_Rows2First_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 1), 1, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(B);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next2', 'T|B|AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('rows', 'X/V,A/,B/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,A/,B/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_UpdateFalse_Rows2Middle_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 2), 1, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(X);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T|B|AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('rows', 'A/,X/V,B/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,X/V,B/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_UpdateFalse_Rows2Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 3), 1, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_UpdateFalse_Rows5First_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 1), 1, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next2', 'T|B|AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('rows', 'X/V,A/,B/,C/,D/,E/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,A/,B/,C/,D/,E/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_UpdateFalse_Rows5Middle_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 2), 1, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);P.V.end(X);AGR(X);AGR(X);AGR(C);AGR(D);AGR(E);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T|C|AGR(C);AGR(C);AGR(C);AGCR(C);');
        Observer.Expect('rows', 'A/,B/,X/V,C/,D/,E/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,C/,D/,E/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_UpdateFalse_Rows5Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 3), 1, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);P.V.end(X);AGR(X);AGR(X);AGR(E);AGR(D);AGR(C);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|E|T.M(X/V);AGR(E);AGR(E);AGR(E);AGCR(E);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,C/,D/,E/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,C/,D/,E/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_Update_Rows0_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 0, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_Update_Rows1First_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(1, SortFor(1, 1), 0, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'X/V,A/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,A/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_Update_Rows1Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(1, SortFor(1, 3), 0, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_Update_Rows2First_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 1), 0, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(B);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next2', 'T|B|AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('rows', 'X/V,A/,B/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,A/,B/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_Update_Rows2Middle_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 2), 0, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(X);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T|B|AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('rows', 'A/,X/V,B/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,X/V,B/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_Update_Rows2Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 3), 0, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_Update_Rows5First_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 1), 0, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next2', 'T|B|AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('rows', 'X/V,A/,B/,C/,D/,E/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,A/,B/,C/,D/,E/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_Update_Rows5Middle_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 2), 0, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(C);AGR(D);AGR(E);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T|C|AGR(C);AGR(C);AGR(C);AGCR(C);');
        Observer.Expect('rows', 'A/,B/,X/V,C/,D/,E/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,C/,D/,E/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_Update_Rows5Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 3), 0, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(E);AGR(D);AGR(C);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|E|T.M(X/V);AGR(E);AGR(E);AGR(E);AGCR(E);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,C/,D/,E/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,C/,D/,E/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateTrue_Rows0_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 4, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateTrue_Rows1First_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(1, SortFor(1, 1), 4, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'X/V,A/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,A/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateTrue_Rows1Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(1, SortFor(1, 3), 4, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateTrue_Rows2First_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 1), 4, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(B);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next2', 'T|B|AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('rows', 'X/V,A/,B/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,A/,B/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateTrue_Rows2Middle_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 2), 4, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(X);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T|B|AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('rows', 'A/,X/V,B/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,X/V,B/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateTrue_Rows2Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 3), 4, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateTrue_Rows5First_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 1), 4, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next2', 'T|B|AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('rows', 'X/V,A/,B/,C/,D/,E/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,A/,B/,C/,D/,E/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateTrue_Rows5Middle_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 2), 4, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(C);AGR(D);AGR(E);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T|C|AGR(C);AGR(C);AGR(C);AGCR(C);');
        Observer.Expect('rows', 'A/,B/,X/V,C/,D/,E/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,C/,D/,E/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_Sorted_SaveUpdateTrue_Rows5Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 3), 4, 0);
        Lines.OpenEdit();
        NewLineB(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(E);AGR(D);AGR(C);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|E|T.M(X/V);AGR(E);AGR(E);AGR(E);AGCR(E);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,C/,D/,E/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,C/,D/,E/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_List_SaveUpdateFalse_Rows0_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 3, 0);
        Lines.OpenEdit();
        NewLineA(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_List_SaveUpdateFalse_Rows1Last_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(1, SortFor(1, 3), 3, 0);
        Lines.OpenEdit();
        NewLineA(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(A);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|A|T.M(X/V);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_List_SaveUpdateFalse_Rows2Last_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 3), 3, 0);
        Lines.OpenEdit();
        NewLineA(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_List_SaveUpdateFalse_Rows5Last_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 3), 3, 0);
        Lines.OpenEdit();
        NewLineA(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(E);AGR(D);AGR(C);AGR(B);AGR(A);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|E|T.M(X/V);AGR(E);AGR(E);AGCR(E);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,C/,D/,E/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,C/,D/,E/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_List_UpdateFalse_Rows0_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 1, 0);
        Lines.OpenEdit();
        NewLineA(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);P.V.end(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_List_UpdateFalse_Rows1Last_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(1, SortFor(1, 3), 1, 0);
        Lines.OpenEdit();
        NewLineA(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);P.V.end(X);AGR(X);AGR(A);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|A|T.M(X/V);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_List_UpdateFalse_Rows2Last_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 3), 1, 0);
        Lines.OpenEdit();
        NewLineA(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);P.V.end(X);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_List_UpdateFalse_Rows5Last_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 3), 1, 0);
        Lines.OpenEdit();
        NewLineA(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);P.V.end(X);AGR(X);AGR(E);AGR(D);AGR(C);AGR(B);AGR(A);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|E|T.M(X/V);AGR(E);AGR(E);AGCR(E);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,C/,D/,E/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,C/,D/,E/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedDesc_SaveUpdateFalse_Rows0_ShownRow()
    var
        Lines: TestPage "NRU Sorted Desc";
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 3, 0);
        Lines.OpenEdit();
        NewLineC(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedDesc_SaveUpdateFalse_Rows1First_ShownRow()
    var
        Lines: TestPage "NRU Sorted Desc";
    begin
        Observer.Discard();
        Seed(1, SortFor(1, 1), 3, 0);
        Lines.OpenEdit();
        NewLineC(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'X/V,A/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,A/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedDesc_SaveUpdateFalse_Rows1Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted Desc";
    begin
        Observer.Discard();
        Seed(1, SortFor(1, 3), 3, 0);
        Lines.OpenEdit();
        NewLineC(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedDesc_SaveUpdateFalse_Rows2First_ShownRow()
    var
        Lines: TestPage "NRU Sorted Desc";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 1), 3, 0);
        Lines.OpenEdit();
        NewLineC(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(B);AGR(A);AGR(B);AGR(B);AGR(B);AGCR(B);|B');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(B);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'X/V,A/,B/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,A/,B/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedDesc_SaveUpdateFalse_Rows2Middle_ShownRow()
    var
        Lines: TestPage "NRU Sorted Desc";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 2), 3, 0);
        Lines.OpenEdit();
        NewLineC(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(B);AGR(A);AGR(B);AGR(B);AGR(B);AGCR(B);|B');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(X);AGR(B);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T|A|AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('rows', 'A/,X/V,B/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,X/V,B/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedDesc_SaveUpdateFalse_Rows2Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted Desc";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 3), 3, 0);
        Lines.OpenEdit();
        NewLineC(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(B);AGR(A);AGR(B);AGR(B);AGR(B);AGCR(B);|B');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next2', 'T|A|AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('rows', 'A/,B/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedDesc_SaveUpdateFalse_Rows5First_ShownRow()
    var
        Lines: TestPage "NRU Sorted Desc";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 1), 3, 0);
        Lines.OpenEdit();
        NewLineC(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(E);AGR(D);AGR(C);AGR(B);AGR(A);AGR(E);AGR(E);AGR(E);AGCR(E);|E');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'X/V,A/,B/,C/,D/,E/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,A/,B/,C/,D/,E/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedDesc_SaveUpdateFalse_Rows5Middle_ShownRow()
    var
        Lines: TestPage "NRU Sorted Desc";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 2), 3, 0);
        Lines.OpenEdit();
        NewLineC(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(E);AGR(D);AGR(C);AGR(B);AGR(A);AGR(E);AGR(E);AGR(E);AGCR(E);|E');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(A);AGR(X);AGR(C);AGR(D);AGR(E);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|C|T.M(X/V);AGR(C);AGR(C);AGR(C);AGCR(C);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T|B|AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('rows', 'A/,B/,X/V,C/,D/,E/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,C/,D/,E/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedDesc_SaveUpdateFalse_Rows5Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted Desc";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 3), 3, 0);
        Lines.OpenEdit();
        NewLineC(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(E);AGR(D);AGR(C);AGR(B);AGR(A);AGR(E);AGR(E);AGR(E);AGCR(E);|E');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(E);AGR(D);AGR(C);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T|E|T.M(X/V);AGR(E);AGR(E);AGR(E);AGCR(E);');
        Observer.Expect('next2', 'T|D|AGR(D);AGR(D);AGR(D);AGCR(D);');
        Observer.Expect('rows', 'A/,B/,C/,D/,E/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,C/,D/,E/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedQuiet_SaveUpdateFalse_Rows0_ShownRow()
    var
        Lines: TestPage "NRU Sorted Quiet";
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 3, 0);
        Lines.OpenEdit();
        NewLineD(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', '|');
        Observer.Expect('new', '|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedQuiet_SaveUpdateFalse_Rows1Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted Quiet";
    begin
        Observer.Discard();
        Seed(1, SortFor(1, 3), 3, 0);
        Lines.OpenEdit();
        NewLineD(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', '|A');
        Observer.Expect('new', '|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|A|T.M(X/V);');
        Observer.Expect('next', 'T|X|');
        Observer.Expect('next2', 'T||');
        Observer.Expect('rows', 'A/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedQuiet_SaveUpdateFalse_Rows2Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted Quiet";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 3), 3, 0);
        Lines.OpenEdit();
        NewLineD(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', '|A');
        Observer.Expect('new', '|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);');
        Observer.Expect('next', 'T|X|');
        Observer.Expect('next2', 'T||');
        Observer.Expect('rows', 'A/,B/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedQuiet_SaveUpdateFalse_Rows5Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted Quiet";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 3), 3, 0);
        Lines.OpenEdit();
        NewLineD(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', '|A');
        Observer.Expect('new', '|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|E|T.M(X/V);');
        Observer.Expect('next', 'T|X|');
        Observer.Expect('next2', 'T||');
        Observer.Expect('rows', 'A/,B/,C/,D/,E/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,C/,D/,E/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedQuiet_SaveUpdateFalse_Rows5Middle_ShownRow()
    var
        Lines: TestPage "NRU Sorted Quiet";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 2), 3, 0);
        Lines.OpenEdit();
        NewLineD(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', '|A');
        Observer.Expect('new', '|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);');
        Observer.Expect('next', 'T|X|');
        Observer.Expect('next2', 'T|C|');
        Observer.Expect('rows', 'A/,B/,X/V,C/,D/,E/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,C/,D/,E/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedSplit_SaveUpdateFalse_Rows0_ShownRow()
    var
        Lines: TestPage "NRU Sorted Split";
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 3, 0);
        Lines.OpenEdit();
        NewLineE(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('last', 'F||NEW;AGCR();NEW;AGCR();');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedSplit_SaveUpdateFalse_Rows2Last_ShownRow()
    var
        Lines: TestPage "NRU Sorted Split";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 3), 3, 0);
        Lines.OpenEdit();
        NewLineE(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('last', 'T|B|NEW;AGCR();AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_SortedSplit_SaveUpdateFalse_Rows2First_ShownRow()
    var
        Lines: TestPage "NRU Sorted Split";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 1), 3, 0);
        Lines.OpenEdit();
        NewLineE(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('last', 'T|B|NEW;AGCR();AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(A);AGR(B);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T|A|T.M(X/V);AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('next2', 'T|B|AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('rows', 'X/V,A/,B/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,A/,B/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_FactLiteral_SaveUpdateFalse_Rows0_ShownRow()
    var
        Lines: TestPage "NRU Fact Literal";
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 3, 0);
        Lines.OpenEdit();
        NewLineF1(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_FactLiteral_SaveUpdateFalse_Rows2Last_ShownRow()
    var
        Lines: TestPage "NRU Fact Literal";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 3), 3, 0);
        Lines.OpenEdit();
        NewLineF1(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_FactArray_SaveUpdateFalse_Rows0_ShownRow()
    var
        Lines: TestPage "NRU Fact Array";
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 3, 0);
        Lines.OpenEdit();
        NewLineF2(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_FactArray_SaveUpdateFalse_Rows2Last_ShownRow()
    var
        Lines: TestPage "NRU Fact Array";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 3), 3, 0);
        Lines.OpenEdit();
        NewLineF2(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_FactCue_SaveUpdateFalse_Rows0_ShownRow()
    var
        Lines: TestPage "NRU Fact Cue";
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 3, 0);
        Lines.OpenEdit();
        NewLineF3(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_FactCue_SaveUpdateFalse_Rows2Last_ShownRow()
    var
        Lines: TestPage "NRU Fact Cue";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 3), 3, 0);
        Lines.OpenEdit();
        NewLineF3(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_FactJoined_SaveUpdateFalse_Rows0_ShownRow()
    var
        Lines: TestPage "NRU Fact Joined";
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 3, 0);
        Lines.OpenEdit();
        NewLineF4(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_FactJoined_SaveUpdateFalse_Rows2Last_ShownRow()
    var
        Lines: TestPage "NRU Fact Joined";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 3), 3, 0);
        Lines.OpenEdit();
        NewLineF4(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_FactRelation_SaveUpdateFalse_Rows0_ShownRow()
    var
        Lines: TestPage "NRU Fact Relation";
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 3, 0);
        Lines.OpenEdit();
        NewLineF5(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_FactRelation_SaveUpdateFalse_Rows2Last_ShownRow()
    var
        Lines: TestPage "NRU Fact Relation";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 3), 3, 0);
        Lines.OpenEdit();
        NewLineF5(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_FactAll_SaveUpdateFalse_Rows0_ShownRow()
    var
        Lines: TestPage "NRU Fact All";
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 3, 0);
        Lines.OpenEdit();
        NewLineF6(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('last', 'F||NEW;AGCR();NEW;AGCR();');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_FactAll_SaveUpdateFalse_Rows2Last_ShownRow()
    var
        Lines: TestPage "NRU Fact All";
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 3), 3, 0);
        Lines.OpenEdit();
        NewLineF6(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('last', 'T|B|NEW;AGCR();AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLine_FactAll_SaveUpdateFalse_Rows5Middle_ShownRow()
    var
        Lines: TestPage "NRU Fact All";
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 2), 3, 0);
        Lines.OpenEdit();
        NewLineF6(Lines);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('last', 'T|E|NEW;AGCR();AGR(E);AGR(E);AGR(E);AGCR(E);');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(C);AGR(D);AGR(E);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T|C|AGR(C);AGR(C);AGR(C);AGCR(C);');
        Observer.Expect('rows', 'A/,B/,X/V,C/,D/,E/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,C/,D/,E/,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalB')]
    procedure NewLine_Sorted_RunModal_SaveUpdateFalse_Rows0_ShownRow()
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 3, 0);
        Page.RunModal(Page::"NRU Sorted");
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalB')]
    procedure NewLine_Sorted_RunModal_SaveUpdateFalse_Rows2Last_ShownRow()
    begin
        Observer.Discard();
        Seed(2, SortFor(2, 3), 3, 0);
        Page.RunModal(Page::"NRU Sorted");
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('rows', 'A/,B/,X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalB')]
    procedure NewLine_Sorted_RunModal_SaveUpdateFalse_Rows5Middle_ShownRow()
    begin
        Observer.Discard();
        Seed(5, SortFor(5, 2), 3, 0);
        Page.RunModal(Page::"NRU Sorted");
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(C);AGR(D);AGR(E);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(C);AGR(D);AGR(E);AGR(X);AGR(B);AGR(A);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'T|B|T.M(X/V);AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next', 'T|X|AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('next2', 'T|C|AGR(C);AGR(C);AGR(C);AGCR(C);');
        Observer.Expect('rows', 'A/,B/,X/V,C/,D/,E/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,X/V,C/,D/,E/,');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalF6')]
    procedure NewLine_FactAll_RunModal_SaveUpdateFalse_Rows0_ShownRow()
    begin
        Observer.Discard();
        Seed(0, SortFor(0, 3), 3, 0);
        Page.RunModal(Page::"NRU Fact All");
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('last', 'F||NEW;AGCR();NEW;AGCR();');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('setname', 'T.V(X);T.I(X);P.V(T);T.M(X/);P.V.end(X);AGR(X);AGR(X);AGR(X);AGR(X);AGCR(X);');
        Observer.Expect('shown', 'X/');
        Observer.Expect('setvalue', '|X');
        Observer.Expect('prev', 'F|X|');
        Observer.Expect('next', 'T||T.M(X/V);NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('rows', 'X/V,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'X/V,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_List_Insert1_UpdateFalse_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(0, 100, 1, 1);
        Lines.OpenEdit();
        ActionA(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N1);AGCR(N1);NEW;AGCR();|');
        Observer.Expect('next', 'F||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N1|AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('first', 'T|N1|');
        Observer.Expect('rows', 'N1/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_List_Insert1_UpdateTrue_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(0, 100, 2, 1);
        Lines.OpenEdit();
        ActionA(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N1);AGCR(N1);|N1');
        Observer.Expect('next', 'T||NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N1|AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('first', 'T|N1|');
        Observer.Expect('rows', 'N1/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_List_Insert2_UpdateFalse_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(0, 100, 1, 2);
        Lines.OpenEdit();
        ActionA(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N2);AGR(N1);AGR(N1);AGCR(N1);NEW;AGCR();|');
        Observer.Expect('next', 'F||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N2|AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('first', 'T|N1|AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('rows', 'N1/,N2/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_List_Insert2_UpdateTrue_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(0, 100, 2, 2);
        Lines.OpenEdit();
        ActionA(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N2);AGR(N1);AGR(N1);AGCR(N1);|N1');
        Observer.Expect('next', 'T|N2|AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('prev', 'T|N2|AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('first', 'T|N1|AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('rows', 'N1/,N2/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_List_Insert5_UpdateFalse_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(0, 100, 1, 5);
        Lines.OpenEdit();
        ActionA(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N2);AGR(N3);AGR(N4);AGR(N5);AGR(N1);AGR(N1);AGCR(N1);NEW;AGCR();|');
        Observer.Expect('next', 'F||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N5|AGR(N5);AGR(N5);AGCR(N5);');
        Observer.Expect('first', 'T|N1|AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('rows', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_List_Insert5_UpdateTrue_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(0, 100, 2, 5);
        Lines.OpenEdit();
        ActionA(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N2);AGR(N3);AGR(N4);AGR(N5);AGR(N1);AGR(N1);AGCR(N1);|N1');
        Observer.Expect('next', 'T|N2|AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('next2', 'T|N3|AGR(N3);AGR(N3);AGCR(N3);');
        Observer.Expect('prev', 'T|N2|AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('first', 'T|N1|AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('rows', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_Sorted_Insert1_UpdateFalse_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(0, 100, 1, 1);
        Lines.OpenEdit();
        ActionB(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N1);AGR(N1);AGCR(N1);NEW;AGCR();|');
        Observer.Expect('next', 'F||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N1|AGR(N1);AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('first', 'T|N1|');
        Observer.Expect('rows', 'N1/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_Sorted_Insert1_UpdateTrue_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(0, 100, 2, 1);
        Lines.OpenEdit();
        ActionB(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N1);AGR(N1);AGCR(N1);|N1');
        Observer.Expect('next', 'T||NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N1|AGR(N1);AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('first', 'T|N1|');
        Observer.Expect('rows', 'N1/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_Sorted_Insert2_UpdateFalse_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(0, 100, 1, 2);
        Lines.OpenEdit();
        ActionB(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N2);AGR(N1);AGR(N1);AGR(N1);AGCR(N1);NEW;AGCR();|');
        Observer.Expect('next', 'F||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N2|AGR(N2);AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('first', 'T|N1|AGR(N1);AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('rows', 'N1/,N2/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_Sorted_Insert2_UpdateTrue_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(0, 100, 2, 2);
        Lines.OpenEdit();
        ActionB(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N2);AGR(N1);AGR(N1);AGR(N1);AGCR(N1);|N1');
        Observer.Expect('next', 'T|N2|AGR(N2);AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('prev', 'T|N2|AGR(N2);AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('first', 'T|N1|AGR(N1);AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('rows', 'N1/,N2/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_Sorted_Insert5_UpdateFalse_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(0, 100, 1, 5);
        Lines.OpenEdit();
        ActionB(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N2);AGR(N3);AGR(N4);AGR(N5);AGR(N1);AGR(N1);AGR(N1);AGCR(N1);NEW;AGCR();|');
        Observer.Expect('next', 'F||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N5|AGR(N5);AGR(N5);AGR(N5);AGCR(N5);');
        Observer.Expect('first', 'T|N1|AGR(N1);AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('rows', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_Sorted_Insert5_UpdateTrue_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(0, 100, 2, 5);
        Lines.OpenEdit();
        ActionB(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N2);AGR(N3);AGR(N4);AGR(N5);AGR(N1);AGR(N1);AGR(N1);AGCR(N1);|N1');
        Observer.Expect('next', 'T|N2|AGR(N2);AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('next2', 'T|N3|AGR(N3);AGR(N3);AGR(N3);AGCR(N3);');
        Observer.Expect('prev', 'T|N2|AGR(N2);AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('first', 'T|N1|AGR(N1);AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('rows', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_SortedQuiet_Insert1_UpdateFalse_ShownRow()
    var
        Lines: TestPage "NRU Sorted Quiet";
    begin
        Observer.Discard();
        Seed(0, 100, 1, 1);
        Lines.OpenEdit();
        ActionD(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', '|');
        Observer.Expect('action', 'A();A.end();|');
        Observer.Expect('next', 'F||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N1|');
        Observer.Expect('first', 'T|N1|');
        Observer.Expect('rows', 'N1/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_SortedQuiet_Insert1_UpdateTrue_ShownRow()
    var
        Lines: TestPage "NRU Sorted Quiet";
    begin
        Observer.Discard();
        Seed(0, 100, 2, 1);
        Lines.OpenEdit();
        ActionD(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', '|');
        Observer.Expect('action', 'A();A.end();|N1');
        Observer.Expect('next', 'T||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N1|');
        Observer.Expect('first', 'T|N1|');
        Observer.Expect('rows', 'N1/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_SortedQuiet_Insert2_UpdateFalse_ShownRow()
    var
        Lines: TestPage "NRU Sorted Quiet";
    begin
        Observer.Discard();
        Seed(0, 100, 1, 2);
        Lines.OpenEdit();
        ActionD(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', '|');
        Observer.Expect('action', 'A();A.end();|');
        Observer.Expect('next', 'F||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N2|');
        Observer.Expect('first', 'T|N1|');
        Observer.Expect('rows', 'N1/,N2/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_SortedQuiet_Insert2_UpdateTrue_ShownRow()
    var
        Lines: TestPage "NRU Sorted Quiet";
    begin
        Observer.Discard();
        Seed(0, 100, 2, 2);
        Lines.OpenEdit();
        ActionD(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', '|');
        Observer.Expect('action', 'A();A.end();|N1');
        Observer.Expect('next', 'T|N2|');
        Observer.Expect('next2', 'T||');
        Observer.Expect('prev', 'T|N2|');
        Observer.Expect('first', 'T|N1|');
        Observer.Expect('rows', 'N1/,N2/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_SortedQuiet_Insert5_UpdateFalse_ShownRow()
    var
        Lines: TestPage "NRU Sorted Quiet";
    begin
        Observer.Discard();
        Seed(0, 100, 1, 5);
        Lines.OpenEdit();
        ActionD(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', '|');
        Observer.Expect('action', 'A();A.end();|');
        Observer.Expect('next', 'F||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N5|');
        Observer.Expect('first', 'T|N1|');
        Observer.Expect('rows', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Verify();
    end;

    [Test]
    procedure EmptyView_SortedQuiet_Insert5_UpdateTrue_ShownRow()
    var
        Lines: TestPage "NRU Sorted Quiet";
    begin
        Observer.Discard();
        Seed(0, 100, 2, 5);
        Lines.OpenEdit();
        ActionD(Lines, false);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', '|');
        Observer.Expect('action', 'A();A.end();|N1');
        Observer.Expect('next', 'T|N2|');
        Observer.Expect('next2', 'T|N3|');
        Observer.Expect('prev', 'T|N2|');
        Observer.Expect('first', 'T|N1|');
        Observer.Expect('rows', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLineAction_List_Insert1_UpdateFalse_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(0, 100, 1, 1);
        Lines.OpenEdit();
        ActionA(Lines, true);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N1);AGCR(N1);NEW;AGCR();|');
        Observer.Expect('next', 'F||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N1|AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('first', 'T|N1|');
        Observer.Expect('rows', 'N1/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLineAction_List_Insert1_UpdateTrue_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(0, 100, 2, 1);
        Lines.OpenEdit();
        ActionA(Lines, true);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N1);AGCR(N1);|N1');
        Observer.Expect('next', 'T||NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N1|AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('first', 'T|N1|');
        Observer.Expect('rows', 'N1/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLineAction_List_Insert2_UpdateFalse_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(0, 100, 1, 2);
        Lines.OpenEdit();
        ActionA(Lines, true);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N2);AGR(N1);AGR(N1);AGCR(N1);NEW;AGCR();|');
        Observer.Expect('next', 'F||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N2|AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('first', 'T|N1|AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('rows', 'N1/,N2/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLineAction_List_Insert2_UpdateTrue_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(0, 100, 2, 2);
        Lines.OpenEdit();
        ActionA(Lines, true);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N2);AGR(N1);AGR(N1);AGCR(N1);|N1');
        Observer.Expect('next', 'T|N2|AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('prev', 'T|N2|AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('first', 'T|N1|AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('rows', 'N1/,N2/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLineAction_List_Insert5_UpdateFalse_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(0, 100, 1, 5);
        Lines.OpenEdit();
        ActionA(Lines, true);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N2);AGR(N3);AGR(N4);AGR(N5);AGR(N1);AGR(N1);AGCR(N1);NEW;AGCR();|');
        Observer.Expect('next', 'F||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N5|AGR(N5);AGR(N5);AGCR(N5);');
        Observer.Expect('first', 'T|N1|AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('rows', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLineAction_List_Insert5_UpdateTrue_ShownRow()
    var
        Lines: TestPage "NRU List";
    begin
        Observer.Discard();
        Seed(0, 100, 2, 5);
        Lines.OpenEdit();
        ActionA(Lines, true);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N2);AGR(N3);AGR(N4);AGR(N5);AGR(N1);AGR(N1);AGCR(N1);|N1');
        Observer.Expect('next', 'T|N2|AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('next2', 'T|N3|AGR(N3);AGR(N3);AGCR(N3);');
        Observer.Expect('prev', 'T|N2|AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('first', 'T|N1|AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('rows', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLineAction_Sorted_Insert1_UpdateFalse_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(0, 100, 1, 1);
        Lines.OpenEdit();
        ActionB(Lines, true);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N1);AGR(N1);AGCR(N1);NEW;AGCR();|');
        Observer.Expect('next', 'F||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N1|AGR(N1);AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('first', 'T|N1|');
        Observer.Expect('rows', 'N1/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLineAction_Sorted_Insert1_UpdateTrue_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(0, 100, 2, 1);
        Lines.OpenEdit();
        ActionB(Lines, true);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N1);AGR(N1);AGCR(N1);|N1');
        Observer.Expect('next', 'T||NEW;AGCR();');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N1|AGR(N1);AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('first', 'T|N1|');
        Observer.Expect('rows', 'N1/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLineAction_Sorted_Insert2_UpdateFalse_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(0, 100, 1, 2);
        Lines.OpenEdit();
        ActionB(Lines, true);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N2);AGR(N1);AGR(N1);AGR(N1);AGCR(N1);NEW;AGCR();|');
        Observer.Expect('next', 'F||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N2|AGR(N2);AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('first', 'T|N1|AGR(N1);AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('rows', 'N1/,N2/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLineAction_Sorted_Insert2_UpdateTrue_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(0, 100, 2, 2);
        Lines.OpenEdit();
        ActionB(Lines, true);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N2);AGR(N1);AGR(N1);AGR(N1);AGCR(N1);|N1');
        Observer.Expect('next', 'T|N2|AGR(N2);AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('next2', 'T||NEW;AGCR();');
        Observer.Expect('prev', 'T|N2|AGR(N2);AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('first', 'T|N1|AGR(N1);AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('rows', 'N1/,N2/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLineAction_Sorted_Insert5_UpdateFalse_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(0, 100, 1, 5);
        Lines.OpenEdit();
        ActionB(Lines, true);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N2);AGR(N3);AGR(N4);AGR(N5);AGR(N1);AGR(N1);AGR(N1);AGCR(N1);NEW;AGCR();|');
        Observer.Expect('next', 'F||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N5|AGR(N5);AGR(N5);AGR(N5);AGCR(N5);');
        Observer.Expect('first', 'T|N1|AGR(N1);AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('rows', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLineAction_Sorted_Insert5_UpdateTrue_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(0, 100, 2, 5);
        Lines.OpenEdit();
        ActionB(Lines, true);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'NEW;AGCR();NEW;AGCR();|');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('action', 'A();A.end();AGR(N1);AGR(N2);AGR(N3);AGR(N4);AGR(N5);AGR(N1);AGR(N1);AGR(N1);AGCR(N1);|N1');
        Observer.Expect('next', 'T|N2|AGR(N2);AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('next2', 'T|N3|AGR(N3);AGR(N3);AGR(N3);AGCR(N3);');
        Observer.Expect('prev', 'T|N2|AGR(N2);AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('first', 'T|N1|AGR(N1);AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('rows', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'N1/,N2/,N3/,N4/,N5/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLineAction_Sorted_Insert2_UpdateFalse_Rows2_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(2, 120, 1, 2);
        Lines.OpenEdit();
        ActionB(Lines, true);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('action', 'AGR();A();A.end();AGR(A);AGR(A);AGR(B);AGR(N1);AGR(N2);AGR(A);AGR(A);AGR(A);AGCR(A);NEW;AGCR();|');
        Observer.Expect('next', 'F||');
        Observer.Expect('next2', 'F||');
        Observer.Expect('prev', 'T|N2|AGR(N2);AGR(N2);AGR(N2);AGCR(N2);');
        Observer.Expect('first', 'T|A|AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('rows', 'A/,B/,N1/,N2/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,N1/,N2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewLineAction_Sorted_Insert2_UpdateTrue_Rows2_ShownRow()
    var
        Lines: TestPage "NRU Sorted";
    begin
        Observer.Discard();
        Seed(2, 120, 2, 2);
        Lines.OpenEdit();
        ActionB(Lines, true);
        Lines.Close();
        Observer.Observe('closed', Log.Take());
        Observer.Observe('rows after', Rows());
        Observer.Expect('open', 'AGR(A);AGR(B);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('new', 'NEW;AGCR();|');
        Observer.Expect('action', 'AGR();A();A.end();AGR(A);AGR(B);AGR(N1);AGR(N2);AGR(A);AGR(A);AGR(A);AGCR(A);|A');
        Observer.Expect('next', 'T|B|AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('next2', 'T|N1|AGR(N1);AGR(N1);AGR(N1);AGCR(N1);');
        Observer.Expect('prev', 'T|B|AGR(B);AGR(B);AGR(B);AGCR(B);');
        Observer.Expect('first', 'T|A|AGR(A);AGR(A);AGR(A);AGCR(A);');
        Observer.Expect('rows', 'A/,B/,N1/,N2/,');
        Observer.Expect('closed', '');
        Observer.Expect('rows after', 'A/,B/,N1/,N2/,');
        Observer.Verify();
    end;
}
