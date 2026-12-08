// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the CEM fixtures of CemFixtures.al and CemLookupPageCodeFixtures.al
// Area: errors and unhandled UI when a page closes, the lookup of a TableRelation field from the repeater of a List page opened with
//   OpenEdit, when the lookup page carries more code than the plain "CEM Codes": an action and an OnOpenPage trigger (page A), a page
//   extension with OnOpenPage and OnClosePage (page B), an event subscriber on OnOpenPageEvent and OnClosePageEvent (page C). Each test
//   states its cell in the CLAIM line and asserts the same observations as CemLookupTests.al: 'returned' (written only when the call came
//   back: the field value, the trigger log so far, the rows), 'end|text' and 'end|code' (CEM_NO_ERROR when the call came back), 'log'
//   (the triggers that ran in order, the close action OnQueryClosePage saw) and 'rows'. Handler modes as there: returns, OK.Invoke on the
//   first row, Cancel.Invoke, Close(), picks the second row then OK.
// local object: the lookup pages need switchable code of their own (CemLookupPageCodeFixtures.al)
// BC versions: 27, 28, 29
// File: Lookup of a TableRelation field from a List page whose lookup page has an action, a page extension or an event subscriber (al-runner issue 10499).
codeunit 99665 "CEM Lookup Page Code Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";

    local procedure Seed(Source: Text; Scope: Text; Mode: Integer)
    var
        RowX: Record "CEM Row X";
        CodeA: Record "CEM Code A";
        CodeB: Record "CEM Code B";
        CodeC: Record "CEM Code C";
    begin
        Help.Setup(Source, Scope, Mode);
        RowX.DeleteAll();
        CodeA.DeleteAll();
        CodeB.DeleteAll();
        CodeC.DeleteAll();
        RowX."Code" := 'X1';
        RowX.Name := 'start';
        RowX.Insert();
        CodeA."Code" := 'A1';
        CodeA.Insert();
        CodeA."Code" := 'A2';
        CodeA.Insert();
        CodeB."Code" := 'B1';
        CodeB.Insert();
        CodeB."Code" := 'B2';
        CodeB.Insert();
        CodeC."Code" := 'C1';
        CodeC.Insert();
        CodeC."Code" := 'C2';
        CodeC.Insert();
        Commit();
    end;

    local procedure NamesX() Result: Text
    var
        RowX: Record "CEM Row X";
    begin
        if RowX.FindSet() then
            repeat
                Result += RowX."Code" + '=' + RowX.Name + '/' + RowX.RefA + '/' + RowX.RefB + '/' + RowX.RefC + ' ';
            until RowX.Next() = 0;
        Result += '(' + Format(RowX.Count()) + ' rows)';
    end;

    local procedure ValueOf(var List: TestPage "CEM List X"; Which: Integer): Text
    begin
        case Which of
            1:
                exit(List.RefA.Value());
            2:
                exit(List.RefB.Value());
            3:
                exit(List.RefC.Value());
        end;
    end;

    // Which: 1 = the field RefA (lookup page A), 2 = RefB (page B with its extension), 3 = RefC (page C with its subscriber).
    local procedure LookupX(var O: Codeunit "Probe Observer"; Source: Text; Scope: Text; Mode: Integer; Which: Integer)
    var
        Row: Record "CEM Row X";
        List: TestPage "CEM List X";
    begin
        Seed(Source, Scope, Mode);
        Row.Get('X1');
        List.OpenEdit();
        List.GoToRecord(Row);
        asserterror begin
            case Which of
                1:
                    List.RefA.Lookup();
                2:
                    List.RefB.Lookup();
                3:
                    List.RefC.Lookup();
            end;
            O.Observe('returned', 'value=' + ValueOf(List, Which) + ' | ' + Cfg.Peek() + '| ' + NamesX());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', NamesX());
        Cfg.Quiet();
    end;

    // ---- page A: lookup page with an action and an OnOpenPage trigger ----

    // CLAIM: ListFieldActionOnOpen: lookup page with an action and an OnOpenPage trigger, lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpen_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesA', 0, 1);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen: lookup page with an action and an OnOpenPage trigger, lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpen_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesA', 1, 1);
        O.Expect('returned', 'value=A1 | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen: lookup page with an action and an OnOpenPage trigger, lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpen_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesA', 2, 1);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen: lookup page with an action and an OnOpenPage trigger, lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpen_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesA', 3, 1);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen: lookup page with an action and an OnOpenPage trigger, lookup handler picks C2 then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpen_Lookup_HandlerPicksC2Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesA', 11, 1);
        O.Expect('returned', 'value=A2 | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // ---- page B: lookup page extended by a page extension ----

    // CLAIM: ListFieldPageExt: lookup page extended by a page extension, lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldPageExt_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesB', 0, 2);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; C-codesB; C-extB; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageExt: lookup page extended by a page extension, lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldPageExt_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesB', 1, 2);
        O.Expect('returned', 'value=B1 | O-extB; Q-codesB LookupOK; C-codesB; C-extB; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageExt: lookup page extended by a page extension, lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldPageExt_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesB', 2, 2);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; C-codesB; C-extB; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageExt: lookup page extended by a page extension, lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldPageExt_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesB', 3, 2);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; C-codesB; C-extB; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageExt: lookup page extended by a page extension, lookup handler picks C2 then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldPageExt_Lookup_HandlerPicksC2Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesB', 11, 2);
        O.Expect('returned', 'value=B2 | O-extB; Q-codesB LookupOK; C-codesB; C-extB; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // ---- page C: lookup page with an event subscriber ----

    // CLAIM: ListFieldSubscriber: lookup page with an event subscriber, lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldSubscriber_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesC', 0, 3);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; C-codesC; C-subC; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldSubscriber: lookup page with an event subscriber, lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldSubscriber_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesC', 1, 3);
        O.Expect('returned', 'value=C1 | O-subC; Q-codesC LookupOK; C-codesC; C-subC; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldSubscriber: lookup page with an event subscriber, lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldSubscriber_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesC', 2, 3);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; C-codesC; C-subC; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldSubscriber: lookup page with an event subscriber, lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldSubscriber_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesC', 3, 3);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; C-codesC; C-subC; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldSubscriber: lookup page with an event subscriber, lookup handler picks C2 then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldSubscriber_Lookup_HandlerPicksC2Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesC', 11, 3);
        O.Expect('returned', 'value=C2 | O-subC; Q-codesC LookupOK; C-codesC; C-subC; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // ---- page A: OnQueryClosePage of the lookup page raises an error ----

    // CLAIM: ListFieldActionOnOpen: lookup handler returns without closing, OnQueryClosePage of the lookup page raises an error.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpen_Lookup_HandlerReturns_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'query', 'codesA', 0, 1);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen: lookup handler OK.Invoke on the first row, OnQueryClosePage of the lookup page raises an error.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpen_Lookup_HandlerOkFirstRow_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'query', 'codesA', 1, 1);
        O.Expect('end|text', 'Unhandled UI: Message CEM query close error');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // ---- page A: OnClosePage of the lookup page raises an error ----

    // CLAIM: ListFieldActionOnOpen: lookup handler returns without closing, OnClosePage of the lookup page raises an error.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpen_Lookup_HandlerReturns_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'close', 'codesA', 0, 1);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen: lookup handler OK.Invoke on the first row, OnClosePage of the lookup page raises an error.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpen_Lookup_HandlerOkFirstRow_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'close', 'codesA', 1, 1);
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // ---- page B: OnClosePage of the page extension raises an error ----

    // CLAIM: ListFieldPageExt: lookup handler returns without closing, OnClosePage of the page extension raises an error.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldPageExt_Lookup_HandlerReturns_ExtClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'close', 'extB', 0, 2);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; C-codesB; C-extB; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageExt: lookup handler OK.Invoke on the first row, OnClosePage of the page extension raises an error.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldPageExt_Lookup_HandlerOkFirstRow_ExtClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'close', 'extB', 1, 2);
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // ---- page B: OnClosePage of the extended page raises an error ----

    // CLAIM: ListFieldPageExt: lookup handler returns without closing, OnClosePage of the extended page raises an error.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldPageExt_Lookup_HandlerReturns_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'close', 'codesB', 0, 2);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; C-codesB; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageExt: lookup handler OK.Invoke on the first row, OnClosePage of the extended page raises an error.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldPageExt_Lookup_HandlerOkFirstRow_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'close', 'codesB', 1, 2);
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // ---- page C: the OnClosePageEvent subscriber raises an error ----

    // CLAIM: ListFieldSubscriber: lookup handler returns without closing, the OnClosePageEvent subscriber raises an error.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldSubscriber_Lookup_HandlerReturns_SubscriberClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'close', 'subC', 0, 3);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; C-codesC; C-subC; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldSubscriber: lookup handler OK.Invoke on the first row, the OnClosePageEvent subscriber raises an error.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldSubscriber_Lookup_HandlerOkFirstRow_SubscriberClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'close', 'subC', 1, 3);
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // ---- page C: OnClosePage of the lookup page raises an error ----

    // CLAIM: ListFieldSubscriber: lookup handler returns without closing, OnClosePage of the lookup page raises an error.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldSubscriber_Lookup_HandlerReturns_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'close', 'codesC', 0, 3);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; C-codesC; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldSubscriber: lookup handler OK.Invoke on the first row, OnClosePage of the lookup page raises an error.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldSubscriber_Lookup_HandlerOkFirstRow_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'close', 'codesC', 1, 3);
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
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
            14:
                begin
                    P.OK().Invoke();
                    Error('CEM handler error');
                end;
            15:
                begin
                    P.Cancel().Invoke();
                    Error('CEM handler error');
                end;
            16:
                begin
                    P.Close();
                    Error('CEM handler error');
                end;
            21:
                begin
                    P.GoToKey('A1');
                    P.OK().Invoke();
                end;
        end;
    end;

    [ModalPageHandler]
    procedure CodesBModal(var P: TestPage "CEM Codes B")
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
                    P.GoToKey('B2');
                    P.OK().Invoke();
                end;
        end;
    end;

    [ModalPageHandler]
    procedure CodesCModal(var P: TestPage "CEM Codes C")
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
                    P.GoToKey('C2');
                    P.OK().Invoke();
                end;
        end;
    end;

    // ---- page A, the review of the runner change (al-runner 10499): a field that holds a value, an OnQueryClosePage that vetoes, a
    // handler that raises an error after the page closed. Handler modes 14, 15 and 16 raise Error after OK.Invoke, Cancel.Invoke and
    // Close(); 21 picks A1 then OK. Source 'veto': OnQueryClosePage of the lookup page returns false always; 'vetoonce': the first time only. ----
    // BC 29: the field holds A2: OnOpenPage runs once, return, Cancel.Invoke, Close() and OK.Invoke leave A2 (the page sits on A2), picking A1 then OK writes A1.
    // The veto and the error after the close behave as with "CEM Codes" in CemLookupTests.al, with OnOpenPage running once.

    local procedure LookupXHeld(var O: Codeunit "Probe Observer"; Mode: Integer; Held: Text)
    var
        Row: Record "CEM Row X";
        List: TestPage "CEM List X";
    begin
        Seed('none', 'codesA', Mode);
        Row.Get('X1');
        Row.RefA := CopyStr(Held, 1, 10);
        Row.Modify();
        Commit();
        List.OpenEdit();
        List.GoToRecord(Row);
        asserterror begin
            List.RefA.Lookup();
            O.Observe('returned', 'value=' + List.RefA.Value() + ' | ' + Cfg.Peek() + '| ' + NamesX());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', NamesX());
        Cfg.Quiet();
    end;

    // CLAIM: ListFieldActionOnOpen, the field holds A2: lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpenHolds_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupXHeld(O, 0, 'A2');
        O.Expect('returned', 'value=A2 | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start/A2// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start/A2// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen, the field holds A2: lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpenHolds_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupXHeld(O, 1, 'A2');
        O.Expect('returned', 'value=A2 | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start/A2// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start/A2// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen, the field holds A2: lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpenHolds_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupXHeld(O, 2, 'A2');
        O.Expect('returned', 'value=A2 | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start/A2// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start/A2// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen, the field holds A2: lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpenHolds_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupXHeld(O, 3, 'A2');
        O.Expect('returned', 'value=A2 | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start/A2// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start/A2// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen, the field holds A2: lookup handler picks the A1 row then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpenHolds_Lookup_HandlerPicksA1Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupXHeld(O, 21, 'A2');
        O.Expect('returned', 'value=A1 | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start/A2// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start/A2// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen: lookup handler returns without closing, OnQueryClosePage of the lookup page returns false always.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpen_Lookup_HandlerReturns_VetoAlways()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'veto', 'codesA', 0, 1);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen: lookup handler OK.Invoke on the first row, OnQueryClosePage of the lookup page returns false always.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpen_Lookup_HandlerOkFirstRow_VetoAlways()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'veto', 'codesA', 1, 1);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; Q-codesA LookupOK; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; Q-codesA LookupOK; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen: lookup handler returns without closing, OnQueryClosePage of the lookup page returns false the first time only.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpen_Lookup_HandlerReturns_VetoOnce()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'vetoonce', 'codesA', 0, 1);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen: lookup handler OK.Invoke on the first row, OnQueryClosePage of the lookup page returns false the first time only.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpen_Lookup_HandlerOkFirstRow_VetoOnce()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'vetoonce', 'codesA', 1, 1);
        O.Expect('returned', 'value=A1 | O-codesA; Q-codesA LookupOK; Q-codesA LookupOK; C-codesA; | X1=start/// (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen: lookup handler OK.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpen_Lookup_HandlerOkThenError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesA', 14, 1);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen: lookup handler Cancel.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpen_Lookup_HandlerCancelThenError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesA', 15, 1);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldActionOnOpen: lookup handler Close() then raises Error.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldActionOnOpen_Lookup_HandlerCloseThenError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupX(O, 'none', 'codesA', 16, 1);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start/// (1 rows)');
        O.Verify();
    end;
}
