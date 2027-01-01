// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the CEM fixtures of CemFixtures.al and CemLookupPageCodeFixtures.al
// Area: errors and unhandled UI when a page closes, the lookup of a TableRelation field whose lookup page (a List with Editable = false)
//   carries the triggers the platform schedules itself: OnAfterGetRecord and OnAfterGetCurrRecord on the page (D), in a page extension (G)
//   and as event subscribers (H), an OnOpenPage that filters Rec (E) or positions it with FindLast (F), two page extensions with OnOpenPage
//   and OnClosePage (I), a CardPageID (K). The origin is the repeater of a List opened with OpenEdit, and, as a control, a Card over the
//   same table. The field is blank, holds the middle row or holds a value that is no row. Each test states its cell in the CLAIM line and
//   asserts the observations of CemLookupTests.al: 'returned' (written only when the call came back: the field value, the trigger log so far,
//   the rows), 'end|text' and 'end|code' (CEM_NO_ERROR when the call came back), 'log' (the triggers that ran in order, the close action
//   OnQueryClosePage saw; 'O-' OnOpenPage, 'R:' OnAfterGetRecord, 'C:' OnAfterGetCurrRecord, 'Q-' OnQueryClosePage, 'C-' OnClosePage)
//   and 'rows'. Handler modes: 0 returns, 1 OK.Invoke on the first row, 2 Cancel.Invoke, 3 Close(), 11 picks the second row then OK,
//   12 picks the second row then returns, 13 picks the second row then Close(), 21 picks the first row then OK, 22 picks the first row then returns.
// Facts: OnOpenPage of the lookup page runs once when the lookup starts from the repeater of a List and twice when it starts from a Card, for
//   page D (OnAfterGetRecord and OnAfterGetCurrRecord) and for page A (an action and OnOpenPage, no OnAfterGetRecord), both Editable = false, the
//   field blank or holding the middle row: the count follows the origin. From a List OnQueryClosePage sees LookupOK in every cell; from a Card
//   it sees LookupCancel when the handler returns, cancels or closes. Page D logs OnAfterGetRecord for each of the three rows and once more for the
//   row the page sits on ('R:D1; R:D2; R:D3; R:D1'; with the field holding D2 the page sits on D2); OnAfterGetCurrRecord ('C:') shows only after
//   the handler's Cancel.Invoke and from a Card. OK writes the row the page sits on: D2 when the field holds D2, D1 when the handler picked D1,
//   and the held value stays when the handler only returns or picks a row without OK. A page extension (G) and a subscriber (H) run
//   OnAfterGetRecord as the page does; no OnAfterGetCurrRecord line shows there. A filter set in filter group 2 by OnOpenPage (E) is the filter of the lookup
//   (OK on the first row writes E2); FindLast in OnOpenPage (F) does not move the page (OK on the first row writes F1). Two page extensions (I)
//   run OnOpenPage and OnClosePage once each, in the order extension one, extension two, after the page's own. CardPageID (K) changes nothing.
// local object: the lookup pages need switchable code of their own (CemLookupPageCodeFixtures.al)
// BC versions: 27, 28, 29
// File: Lookup of a TableRelation field from a List or a Card whose lookup page has page triggers the platform schedules itself (al-runner issue 10499).
codeunit 99724 "CEM Lookup Trigger Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";

    // Which: the letter of the lookup page (A, D, E, F, G, H, I or K); Held: the value the field holds before the lookup.
    local procedure Seed(Source: Text; Mode: Integer; Which: Text; Held: Text)
    var
        RowX: Record "CEM Row X";
        CodeA: Record "CEM Code A";
        CodeD: Record "CEM Code D";
        CodeE: Record "CEM Code E";
        CodeF: Record "CEM Code F";
        CodeG: Record "CEM Code G";
        CodeH: Record "CEM Code H";
        CodeI: Record "CEM Code I";
        CodeK: Record "CEM Code K";
        i: Integer;
    begin
        Help.Setup(Source, 'codes' + Which, Mode);
        RowX.DeleteAll();
        CodeA.DeleteAll();
        CodeD.DeleteAll();
        CodeE.DeleteAll();
        CodeF.DeleteAll();
        CodeG.DeleteAll();
        CodeH.DeleteAll();
        CodeI.DeleteAll();
        CodeK.DeleteAll();
        RowX."Code" := 'X1';
        RowX.Name := 'start';
        case Which of
            'A':
                RowX.RefA := CopyStr(Held, 1, 10);
            'D':
                RowX.RefD := CopyStr(Held, 1, 10);
            'E':
                RowX.RefE := CopyStr(Held, 1, 10);
            'F':
                RowX.RefF := CopyStr(Held, 1, 10);
            'G':
                RowX.RefG := CopyStr(Held, 1, 10);
            'H':
                RowX.RefH := CopyStr(Held, 1, 10);
            'I':
                RowX.RefI := CopyStr(Held, 1, 10);
            'K':
                RowX.RefK := CopyStr(Held, 1, 10);
        end;
        RowX.Insert();
        for i := 1 to 3 do begin
            CodeA."Code" := 'A' + Format(i);
            CodeA.Insert();
            CodeD."Code" := 'D' + Format(i);
            CodeD.Insert();
            CodeE."Code" := 'E' + Format(i);
            CodeE.Insert();
            CodeF."Code" := 'F' + Format(i);
            CodeF.Insert();
            CodeG."Code" := 'G' + Format(i);
            CodeG.Insert();
            CodeH."Code" := 'H' + Format(i);
            CodeH.Insert();
            CodeI."Code" := 'I' + Format(i);
            CodeI.Insert();
            CodeK."Code" := 'K' + Format(i);
            CodeK.Insert();
        end;
        Commit();
    end;

    local procedure NamesX() Result: Text
    var
        RowX: Record "CEM Row X";
    begin
        if RowX.FindSet() then
            repeat
                Result += RowX."Code" + '=' + RowX.Name;
                if RowX.RefA <> '' then
                    Result += ' RefA=' + RowX.RefA;
                if RowX.RefD <> '' then
                    Result += ' RefD=' + RowX.RefD;
                if RowX.RefE <> '' then
                    Result += ' RefE=' + RowX.RefE;
                if RowX.RefF <> '' then
                    Result += ' RefF=' + RowX.RefF;
                if RowX.RefG <> '' then
                    Result += ' RefG=' + RowX.RefG;
                if RowX.RefH <> '' then
                    Result += ' RefH=' + RowX.RefH;
                if RowX.RefI <> '' then
                    Result += ' RefI=' + RowX.RefI;
                if RowX.RefK <> '' then
                    Result += ' RefK=' + RowX.RefK;
                Result += ' ';
            until RowX.Next() = 0;
        Result += '(' + Format(RowX.Count()) + ' rows)';
    end;

    local procedure ValueOfList(var List: TestPage "CEM List X"; Which: Text): Text
    begin
        case Which of
            'A':
                exit(List.RefA.Value());
            'D':
                exit(List.RefD.Value());
            'E':
                exit(List.RefE.Value());
            'F':
                exit(List.RefF.Value());
            'G':
                exit(List.RefG.Value());
            'H':
                exit(List.RefH.Value());
            'I':
                exit(List.RefI.Value());
            'K':
                exit(List.RefK.Value());
        end;
    end;

    local procedure ValueOfCard(var CardX: TestPage "CEM Card X"; Which: Text): Text
    begin
        case Which of
            'A':
                exit(CardX.RefA.Value());
            'D':
                exit(CardX.RefD.Value());
        end;
    end;

    local procedure LookupList(var O: Codeunit "Probe Observer"; Which: Text; Mode: Integer; Held: Text)
    var
        Row: Record "CEM Row X";
        List: TestPage "CEM List X";
    begin
        Seed('none', Mode, Which, Held);
        Row.Get('X1');
        List.OpenEdit();
        List.GoToRecord(Row);
        asserterror begin
            case Which of
                'A':
                    List.RefA.Lookup();
                'D':
                    List.RefD.Lookup();
                'E':
                    List.RefE.Lookup();
                'F':
                    List.RefF.Lookup();
                'G':
                    List.RefG.Lookup();
                'H':
                    List.RefH.Lookup();
                'I':
                    List.RefI.Lookup();
                'K':
                    List.RefK.Lookup();
            end;
            O.Observe('returned', 'value=' + ValueOfList(List, Which) + ' | ' + Cfg.Peek() + '| ' + NamesX());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', NamesX());
        Cfg.Quiet();
    end;

    local procedure LookupCard(var O: Codeunit "Probe Observer"; Which: Text; Mode: Integer; Held: Text)
    var
        Row: Record "CEM Row X";
        CardX: TestPage "CEM Card X";
    begin
        Seed('none', Mode, Which, Held);
        Row.Get('X1');
        CardX.OpenEdit();
        CardX.GoToRecord(Row);
        asserterror begin
            case Which of
                'A':
                    CardX.RefA.Lookup();
                'D':
                    CardX.RefD.Lookup();
            end;
            O.Observe('returned', 'value=' + ValueOfCard(CardX, Which) + ' | ' + Cfg.Peek() + '| ' + NamesX());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', NamesX());
        Cfg.Quiet();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 0, '');
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 1, '');
        O.Expect('returned', 'value=D1 | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 2, '');
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 3, '');
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler picks the second row then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HandlerPicksSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 11, '');
        O.Expect('returned', 'value=D2 | O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler picks the second row then returns, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HandlerPicksSecondReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 12, '');
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler picks the second row then Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HandlerPicksSecondClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 13, '');
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler picks the first row then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HandlerPicksFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 21, '');
        O.Expect('returned', 'value=D1 | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler picks the first row then returns, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HandlerPicksFirstReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 22, '');
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field holds the middle row, lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HoldsMiddleHandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 0, 'D2');
        O.Expect('returned', 'value=D2 | O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; Q-codesD LookupOK; C-codesD; | X1=start RefD=D2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start RefD=D2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field holds the middle row, lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HoldsMiddleHandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 1, 'D2');
        O.Expect('returned', 'value=D2 | O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; Q-codesD LookupOK; C-codesD; | X1=start RefD=D2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start RefD=D2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field holds the middle row, lookup handler picks the second row then returns, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HoldsMiddleHandlerPicksSecondReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 12, 'D2');
        O.Expect('returned', 'value=D2 | O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; Q-codesD LookupOK; C-codesD; | X1=start RefD=D2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start RefD=D2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field holds the middle row, lookup handler picks the first row then returns, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HoldsMiddleHandlerPicksFirstReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 22, 'D2');
        O.Expect('returned', 'value=D2 | O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; Q-codesD LookupOK; C-codesD; | X1=start RefD=D2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start RefD=D2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field holds the middle row, lookup handler picks the first row then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HoldsMiddleHandlerPicksFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 21, 'D2');
        O.Expect('returned', 'value=D1 | O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; Q-codesD LookupOK; C-codesD; | X1=start RefD=D2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start RefD=D2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field holds a value that is no row, lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HoldsNoRowHandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 0, 'D9');
        O.Expect('returned', 'value=D9 | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start RefD=D9 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start RefD=D9 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field holds a value that is no row, lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HoldsNoRowHandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 1, 'D9');
        O.Expect('returned', 'value=D1 | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start RefD=D9 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start RefD=D9 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field holds a value that is no row, lookup handler picks the second row then returns, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HoldsNoRowHandlerPicksSecondReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'D', 12, 'D9');
        O.Expect('returned', 'value=D9 | O-codesD; R:D1; R:D2; R:D3; R:D1; R:D2; Q-codesD LookupOK; C-codesD; | X1=start RefD=D9 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; R:D2; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start RefD=D9 (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from a Card, the field is blank, lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure CardFieldGetRecord_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCard(O, 'D', 0, '');
        O.Expect('returned', 'value=D1 | O-codesD; O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupCancel; C-codesD; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupCancel; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from a Card, the field is blank, lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure CardFieldGetRecord_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCard(O, 'D', 1, '');
        O.Expect('returned', 'value=D1 | O-codesD; O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from a Card, the field is blank, lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure CardFieldGetRecord_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCard(O, 'D', 2, '');
        O.Expect('returned', 'value= | O-codesD; O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupCancel; C-codesD; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupCancel; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from a Card, the field is blank, lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure CardFieldGetRecord_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCard(O, 'D', 3, '');
        O.Expect('returned', 'value=D1 | O-codesD; O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupCancel; C-codesD; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupCancel; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from a Card, the field holds the middle row, lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure CardFieldGetRecord_Lookup_HoldsMiddleHandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCard(O, 'D', 0, 'D2');
        O.Expect('returned', 'value=D2 | O-codesD; O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; R:D2; C:D2; Q-codesD LookupCancel; C-codesD; | X1=start RefD=D2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; R:D2; C:D2; Q-codesD LookupCancel; C-codesD; ');
        O.Expect('rows', 'X1=start RefD=D2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from a Card, the field holds the middle row, lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure CardFieldGetRecord_Lookup_HoldsMiddleHandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCard(O, 'D', 1, 'D2');
        O.Expect('returned', 'value=D2 | O-codesD; O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; R:D2; C:D2; Q-codesD LookupOK; C-codesD; | X1=start RefD=D2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; R:D2; C:D2; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start RefD=D2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from a Card, the field holds the middle row, lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure CardFieldGetRecord_Lookup_HoldsMiddleHandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCard(O, 'D', 2, 'D2');
        O.Expect('returned', 'value=D2 | O-codesD; O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; R:D2; C:D2; Q-codesD LookupCancel; C-codesD; | X1=start RefD=D2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; R:D2; C:D2; Q-codesD LookupCancel; C-codesD; ');
        O.Expect('rows', 'X1=start RefD=D2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldActionOnOpen: lookup page with an action and an OnOpenPage trigger, from a Card, the field is blank, lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure CardFieldActionOnOpen_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCard(O, 'A', 0, '');
        O.Expect('returned', 'value=A1 | O-codesA; O-codesA; Q-codesA LookupCancel; C-codesA; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; O-codesA; Q-codesA LookupCancel; C-codesA; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldActionOnOpen: lookup page with an action and an OnOpenPage trigger, from a Card, the field is blank, lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure CardFieldActionOnOpen_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCard(O, 'A', 1, '');
        O.Expect('returned', 'value=A1 | O-codesA; O-codesA; Q-codesA LookupOK; C-codesA; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldActionOnOpen: lookup page with an action and an OnOpenPage trigger, from a Card, the field is blank, lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure CardFieldActionOnOpen_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCard(O, 'A', 2, '');
        O.Expect('returned', 'value= | O-codesA; O-codesA; Q-codesA LookupCancel; C-codesA; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; O-codesA; Q-codesA LookupCancel; C-codesA; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenPageFilter: lookup page whose OnOpenPage sets a filter in filter group 2, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldOpenPageFilter_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'E', 0, '');
        O.Expect('returned', 'value= | O-codesE; Q-codesE LookupOK; C-codesE; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenPageFilter: lookup page whose OnOpenPage sets a filter in filter group 2, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldOpenPageFilter_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'E', 1, '');
        O.Expect('returned', 'value=E2 | O-codesE; Q-codesE LookupOK; C-codesE; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenPageFilter: lookup page whose OnOpenPage sets a filter in filter group 2, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler picks the second row then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldOpenPageFilter_Lookup_HandlerPicksSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'E', 11, '');
        O.Expect('returned', 'value=E2 | O-codesE; Q-codesE LookupOK; C-codesE; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenPageFindLast: lookup page whose OnOpenPage calls FindLast, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldOpenPageFindLast_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'F', 0, '');
        O.Expect('returned', 'value= | O-codesF; Q-codesF LookupOK; C-codesF; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenPageFindLast: lookup page whose OnOpenPage calls FindLast, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldOpenPageFindLast_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'F', 1, '');
        O.Expect('returned', 'value=F1 | O-codesF; Q-codesF LookupOK; C-codesF; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenPageFindLast: lookup page whose OnOpenPage calls FindLast, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler picks the second row then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldOpenPageFindLast_Lookup_HandlerPicksSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'F', 11, '');
        O.Expect('returned', 'value=F2 | O-codesF; Q-codesF LookupOK; C-codesF; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldExtGetRecord: lookup page with a page extension that declares OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldExtGetRecord_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'G', 0, '');
        O.Expect('returned', 'value= | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldExtGetRecord: lookup page with a page extension that declares OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldExtGetRecord_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'G', 1, '');
        O.Expect('returned', 'value=G1 | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldExtGetRecord: lookup page with a page extension that declares OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler picks the second row then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldExtGetRecord_Lookup_HandlerPicksSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'G', 11, '');
        O.Expect('returned', 'value=G2 | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G2; Q-codesG LookupOK; C-codesG; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G2; Q-codesG LookupOK; C-codesG; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldSubscriberGetRecord: lookup page with a subscriber to OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldSubscriberGetRecord_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'H', 0, '');
        O.Expect('returned', 'value= | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldSubscriberGetRecord: lookup page with a subscriber to OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldSubscriberGetRecord_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'H', 1, '');
        O.Expect('returned', 'value=H1 | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldSubscriberGetRecord: lookup page with a subscriber to OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler picks the second row then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldSubscriberGetRecord_Lookup_HandlerPicksSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'H', 11, '');
        O.Expect('returned', 'value=H2 | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H2; Q-codesH LookupOK; C-codesH; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H2; Q-codesH LookupOK; C-codesH; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldTwoExtensions: lookup page with two page extensions that declare OnOpenPage and OnClosePage, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldTwoExtensions_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'I', 0, '');
        O.Expect('returned', 'value= | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldTwoExtensions: lookup page with two page extensions that declare OnOpenPage and OnClosePage, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldTwoExtensions_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'I', 1, '');
        O.Expect('returned', 'value=I1 | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldCardPageId: lookup page with a CardPageID, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldCardPageId_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'K', 0, '');
        O.Expect('returned', 'value= | O-codesK; Q-codesK LookupOK; C-codesK; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldCardPageId: lookup page with a CardPageID, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldCardPageId_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'K', 1, '');
        O.Expect('returned', 'value=K1 | O-codesK; Q-codesK LookupOK; C-codesK; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldCardPageId: lookup page with a CardPageID, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldCardPageId_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'K', 3, '');
        O.Expect('returned', 'value= | O-codesK; Q-codesK LookupOK; C-codesK; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldCardPageId: lookup page with a CardPageID, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler picks the second row then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldCardPageId_Lookup_HandlerPicksSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupList(O, 'K', 11, '');
        O.Expect('returned', 'value=K2 | O-codesK; Q-codesK LookupOK; C-codesK; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    [ModalPageHandler]
    procedure CodesAModal(var P: TestPage "CEM Codes A")
    begin
        case Cfg.Mode() of
            0:
                ;
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            11:
                begin
                    P.GoToKey('A2');
                    P.OK().Invoke();
                end;
            12:
                P.GoToKey('A2');
            13:
                begin
                    P.GoToKey('A2');
                    P.Close();
                end;
            21:
                begin
                    P.GoToKey('A1');
                    P.OK().Invoke();
                end;
            22:
                P.GoToKey('A1');
        end;
    end;

    [ModalPageHandler]
    procedure CodesDModal(var P: TestPage "CEM Codes D")
    begin
        case Cfg.Mode() of
            0:
                ;
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            11:
                begin
                    P.GoToKey('D2');
                    P.OK().Invoke();
                end;
            12:
                P.GoToKey('D2');
            13:
                begin
                    P.GoToKey('D2');
                    P.Close();
                end;
            21:
                begin
                    P.GoToKey('D1');
                    P.OK().Invoke();
                end;
            22:
                P.GoToKey('D1');
        end;
    end;

    [ModalPageHandler]
    procedure CodesEModal(var P: TestPage "CEM Codes E")
    begin
        case Cfg.Mode() of
            0:
                ;
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            11:
                begin
                    P.GoToKey('E2');
                    P.OK().Invoke();
                end;
            12:
                P.GoToKey('E2');
            13:
                begin
                    P.GoToKey('E2');
                    P.Close();
                end;
            21:
                begin
                    P.GoToKey('E1');
                    P.OK().Invoke();
                end;
            22:
                P.GoToKey('E1');
        end;
    end;

    [ModalPageHandler]
    procedure CodesFModal(var P: TestPage "CEM Codes F")
    begin
        case Cfg.Mode() of
            0:
                ;
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            11:
                begin
                    P.GoToKey('F2');
                    P.OK().Invoke();
                end;
            12:
                P.GoToKey('F2');
            13:
                begin
                    P.GoToKey('F2');
                    P.Close();
                end;
            21:
                begin
                    P.GoToKey('F1');
                    P.OK().Invoke();
                end;
            22:
                P.GoToKey('F1');
        end;
    end;

    [ModalPageHandler]
    procedure CodesGModal(var P: TestPage "CEM Codes G")
    begin
        case Cfg.Mode() of
            0:
                ;
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            11:
                begin
                    P.GoToKey('G2');
                    P.OK().Invoke();
                end;
            12:
                P.GoToKey('G2');
            13:
                begin
                    P.GoToKey('G2');
                    P.Close();
                end;
            21:
                begin
                    P.GoToKey('G1');
                    P.OK().Invoke();
                end;
            22:
                P.GoToKey('G1');
        end;
    end;

    [ModalPageHandler]
    procedure CodesHModal(var P: TestPage "CEM Codes H")
    begin
        case Cfg.Mode() of
            0:
                ;
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            11:
                begin
                    P.GoToKey('H2');
                    P.OK().Invoke();
                end;
            12:
                P.GoToKey('H2');
            13:
                begin
                    P.GoToKey('H2');
                    P.Close();
                end;
            21:
                begin
                    P.GoToKey('H1');
                    P.OK().Invoke();
                end;
            22:
                P.GoToKey('H1');
        end;
    end;

    [ModalPageHandler]
    procedure CodesIModal(var P: TestPage "CEM Codes I")
    begin
        case Cfg.Mode() of
            0:
                ;
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            11:
                begin
                    P.GoToKey('I2');
                    P.OK().Invoke();
                end;
            12:
                P.GoToKey('I2');
            13:
                begin
                    P.GoToKey('I2');
                    P.Close();
                end;
            21:
                begin
                    P.GoToKey('I1');
                    P.OK().Invoke();
                end;
            22:
                P.GoToKey('I1');
        end;
    end;

    [ModalPageHandler]
    procedure CodesKModal(var P: TestPage "CEM Codes K")
    begin
        case Cfg.Mode() of
            0:
                ;
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            11:
                begin
                    P.GoToKey('K2');
                    P.OK().Invoke();
                end;
            12:
                P.GoToKey('K2');
            13:
                begin
                    P.GoToKey('K2');
                    P.Close();
                end;
            21:
                begin
                    P.GoToKey('K1');
                    P.OK().Invoke();
                end;
            22:
                P.GoToKey('K1');
        end;
    end;
}
