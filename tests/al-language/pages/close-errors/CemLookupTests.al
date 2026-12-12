// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the CEM fixtures of CemFixtures.al (objects 99500..99512, codeunit 99512 sets the scene)
// Area: errors and unhandled UI when a page closes, matrix of WHERE the error is raised (OnQueryClosePage, OnClosePage, the page's
//   OnModifyRecord or OnInsertRecord while the page saves on close, the table's OnModify or OnInsert, a handler, a Confirm nobody handles)
//   crossed with HOW the page closes (TestPage.Close, OK, Cancel, Close() in a handler, a handler that returns, end of a test) and the
//   page shape (card, list, document with parts, lookup list opened from a TableRelation). Each test states its cell in the CLAIM line
//   and asserts: how the call ended (the RunModal result or the error text and code), the triggers that ran in order, the rows afterwards.
//   Conventions of the observation: 'returned' is written only when the call came back; it holds the result, the trigger log so far and
//   the rows (inside the failed statement the rows are the page's writes). 'end|text' is CEM_NO_ERROR when the call came back, else the
//   error. 'log' and 'rows' are read after the statement; an error rolls the rows back to the last Commit().
// local object: the matrix needs its own pages with switchable failing triggers
// BC versions: 27, 28, 29
// File: Lookup of a TableRelation field whose LookupPageId is a list: from a card field and from a ListPart field of a document (al-runner 7479),
//   and from the repeater of a List page (ListField*, al-runner issue 10499; the cells with code on the lookup page are in CemLookupPageCodeTests.al).
codeunit 99524 "CEM Lookup Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [TryFunction]
    local procedure TryCloseDoc(var Doc: TestPage "CEM Doc")
    begin
        Doc.Close();
    end;

    // CLAIM: CardField: lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('none', 'codes', 0);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value=C1 | Q-codes LookupCancel; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupCancel; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('none', 'codes', 1);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value=C1 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('none', 'codes', 2);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value= | Q-codes LookupCancel; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupCancel; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('none', 'codes', 3);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value=C1 | Q-codes LookupCancel; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupCancel; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler raises Error, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerError_NoError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('none', 'codes', 7);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupCancel; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler picks C2 then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerPicksC2Ok_NoError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('none', 'codes', 11);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler picks C2 then returns, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerPicksC2Returns_NoError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('none', 'codes', 12);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value=C2 | Q-codes LookupCancel; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupCancel; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler picks C2 then Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerPicksC2Close_NoError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('none', 'codes', 13);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value=C2 | Q-codes LookupCancel; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupCancel; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler returns without closing, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerReturns_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('query', 'codes', 0);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value= | Q-codes LookupCancel; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupCancel; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler OK.Invoke on the first row, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerOkFirstRow_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('query', 'codes', 1);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'Unhandled UI: Message CEM query close error');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler Cancel.Invoke, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerCancel_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('query', 'codes', 2);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'Unhandled UI: Message CEM query close error');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupCancel; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler Close(), OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerClose_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('query', 'codes', 3);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'Unhandled UI: Message CEM query close error');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupCancel; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler raises Error, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerError_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('query', 'codes', 7);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupCancel; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler picks C2 then OK, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerPicksC2Ok_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('query', 'codes', 11);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'Unhandled UI: Message CEM query close error');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler picks C2 then returns, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerPicksC2Returns_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('query', 'codes', 12);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value= | Q-codes LookupCancel; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupCancel; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler picks C2 then Close(), OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerPicksC2Close_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('query', 'codes', 13);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'Unhandled UI: Message CEM query close error');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupCancel; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler returns without closing, OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerReturns_ClosePageError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('close', 'codes', 0);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value= | Q-codes LookupCancel; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupCancel; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler OK.Invoke on the first row, OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerOkFirstRow_ClosePageError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('close', 'codes', 1);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler Close(), OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerClose_ClosePageError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('close', 'codes', 3);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupCancel; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler picks C2 then OK, OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerPicksC2Ok_ClosePageError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('close', 'codes', 11);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler returns without closing, OnClosePage asks a Confirm nobody handles.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerReturns_ClosePageConfirmUnhandled()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('confirm', 'codes', 0);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value= | Q-codes LookupCancel; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupCancel; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler OK.Invoke on the first row, OnClosePage asks a Confirm nobody handles.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerOkFirstRow_ClosePageConfirmUnhandled()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('confirm', 'codes', 1);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm?');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler Close(), OnClosePage asks a Confirm nobody handles.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerClose_ClosePageConfirmUnhandled()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('confirm', 'codes', 3);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm?');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupCancel; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardField: lookup handler picks C2 then OK, OnClosePage asks a Confirm nobody handles.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure CardField_Lookup_HandlerPicksC2Ok_ClosePageConfirmUnhandled()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Card: TestPage "CEM Card";
    begin
        Help.Setup('confirm', 'codes', 11);
        Row.Get('R1');
        Card.OpenEdit();
        Card.GoToRecord(Row);
        asserterror begin
            Card.Ref.Lookup();
            O.Observe('returned', 'value=' + Card.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm?');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('none', 'codes', 0);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('none', 'codes', 1);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value=C1 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('none', 'codes', 2);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('none', 'codes', 3);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler raises Error, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerError_NoError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('none', 'codes', 7);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler picks C2 then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerPicksC2Ok_NoError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('none', 'codes', 11);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler returns without closing, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerReturns_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('query', 'codes', 0);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler OK.Invoke on the first row, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerOkFirstRow_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('query', 'codes', 1);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'Unhandled UI: Message CEM query close error');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler Cancel.Invoke, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerCancel_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('query', 'codes', 2);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'Unhandled UI: Message CEM query close error');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler Close(), OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerClose_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('query', 'codes', 3);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'Unhandled UI: Message CEM query close error');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler raises Error, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerError_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('query', 'codes', 7);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler picks C2 then OK, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerPicksC2Ok_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('query', 'codes', 11);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'Unhandled UI: Message CEM query close error');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler returns without closing, OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerReturns_ClosePageError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('close', 'codes', 0);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        if not TryCloseDoc(Doc) then
            O.ObserveError('close after');
        Cfg.Quiet();
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler OK.Invoke on the first row, OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerOkFirstRow_ClosePageError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('close', 'codes', 1);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler Cancel.Invoke, OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerCancel_ClosePageError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('close', 'codes', 2);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler Close(), OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerClose_ClosePageError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('close', 'codes', 3);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler raises Error, OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerError_ClosePageError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('close', 'codes', 7);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListPartField: lookup handler picks C2 then OK, OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListPartField_Lookup_HandlerPicksC2Ok_ClosePageError()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Doc: TestPage "CEM Doc";
    begin
        Help.Setup('close', 'codes', 11);
        Row.Get('R1');
        Doc.OpenEdit();
        Doc.GoToRecord(Row);
        Doc.Lines.First();
        asserterror begin
            Doc.Lines.RefCode.Lookup();
            O.Observe('returned', 'value=' + Doc.Lines.RefCode.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    [ModalPageHandler]
    procedure CemCodesModal(var P: TestPage "CEM Codes")
    begin
        case Cfg.Mode() of
            0:
                ;
            1:
                begin
                    P.OK().Invoke();
                end;
            2:
                begin
                    P.Cancel().Invoke();
                end;
            3:
                begin
                    P.Close();
                end;
            7:
                begin
                    Error('CEM handler error');
                end;
            11:
                begin
                    P.GoToKey('C2');
                    P.OK().Invoke();
                end;
            12:
                begin
                    P.GoToKey('C2');
                end;
            13:
                begin
                    P.GoToKey('C2');
                    P.Close();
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
                    P.GoToKey('C1');
                    P.OK().Invoke();
                end;
            22:
                begin
                    P.GoToKey('C1');
                end;
            23:
                begin
                    P.GoToKey('C1');
                    P.Close();
                end;
        end;
    end;

    // ---- Lookup of the TableRelation field from a List page opened with OpenEdit (al-runner: relation-lookup-close-list) ----
    // The CardField and ListPartField cells above on the third page shape, the repeater of CEM List: every handler mode on the stored
    // row R1, the two closing modes on a new row, and OK from a list opened with OpenView. No page raises an error.

    local procedure ListLookup(var O: Codeunit "Probe Observer"; Mode: Integer)
    var
        Row: Record "CEM Row";
        List: TestPage "CEM List";
    begin
        Help.Setup('none', 'codes', Mode);
        Row.Get('R1');
        List.OpenEdit();
        List.GoToRecord(Row);
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
    end;

    // CLAIM: ListField: lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookup(O, 0);
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookup(O, 1);
        O.Expect('returned', 'value=C1 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookup(O, 2);
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookup(O, 3);
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler raises Error, no error anywhere else.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookup(O, 7);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerPicksC2Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookup(O, 11);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 then returns, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerPicksC2Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookup(O, 12);
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 then Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerPicksC2Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookup(O, 13);
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    local procedure ListNewRowLookup(var O: Codeunit "Probe Observer"; Mode: Integer)
    var
        List: TestPage "CEM List";
    begin
        Help.Setup('none', 'codes', Mode);
        List.OpenEdit();
        List.New();
        List."Code".SetValue('R9');
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
    end;

    // CLAIM: ListField on a new row: lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldNewRow_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListNewRowLookup(O, 3);
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row: lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldNewRow_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListNewRowLookup(O, 1);
        O.Expect('returned', 'value=C1 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler OK.Invoke on the first row.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldOpenView_Lookup_HandlerOkFirstRow()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        List: TestPage "CEM List";
    begin
        Help.Setup('none', 'codes', 1);
        Row.Get('R1');
        List.OpenView();
        List.GoToRecord(Row);
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Expect('returned', 'value=C1 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // ---- The List origin with errors in the lookup page's triggers, and with OpenView (al-runner 10499, review of the runner change) ----
    // Two values of the ListField cells above differ from what a reader expects:
    // - The close action OnQueryClosePage of the lookup page sees is LookupOK in every ListField cell, also when the handler returns,
    //   cancels, closes or raises an error. The Card origin reports LookupCancel there (CardField cells) and the ListPart origin LookupOK.
    // - ListFieldNewRow_Lookup_HandlerOkFirstRow_NoError: on a new row OK writes C1 into the field (value=C1) but no row R9 is stored.
    //   The Card origin, when the handler returns or closes, keeps the current row's value (value=C1 or C2); the List origin gives an empty value.
    // The same handler modes as the Card and the ListPart cells above, on the repeater of CEM List. OnQueryClosePage raises (Source
    // 'query'), OnClosePage raises ('close') or asks a Confirm nobody handles ('confirm').

    local procedure ListLookupSrc(var O: Codeunit "Probe Observer"; Source: Text; Mode: Integer)
    var
        Row: Record "CEM Row";
        List: TestPage "CEM List";
    begin
        Help.Setup(Source, 'codes', Mode);
        Row.Get('R1');
        List.OpenEdit();
        List.GoToRecord(Row);
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
    end;

    local procedure ListLookupView(var O: Codeunit "Probe Observer"; Mode: Integer)
    var
        Row: Record "CEM Row";
        List: TestPage "CEM List";
    begin
        Help.Setup('none', 'codes', Mode);
        Row.Get('R1');
        List.OpenView();
        List.GoToRecord(Row);
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
    end;

    // CLAIM: ListField: lookup handler returns without closing, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerReturns_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'query', 0);
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler OK.Invoke on the first row, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerOkFirstRow_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'query', 1);
        O.Expect('end|text', 'Unhandled UI: Message CEM query close error');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler Cancel.Invoke, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerCancel_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'query', 2);
        O.Expect('end|text', 'Unhandled UI: Message CEM query close error');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler Close(), OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerClose_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'query', 3);
        O.Expect('end|text', 'Unhandled UI: Message CEM query close error');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler raises Error, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerError_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'query', 7);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler picks C2 then OK, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerPicksC2Ok_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'query', 11);
        O.Expect('end|text', 'Unhandled UI: Message CEM query close error');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler picks C2 then returns, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerPicksC2Returns_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'query', 12);
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler picks C2 then Close(), OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerPicksC2Close_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'query', 13);
        O.Expect('end|text', 'Unhandled UI: Message CEM query close error');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler returns without closing, OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerReturns_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'close', 0);
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler OK.Invoke on the first row, OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerOkFirstRow_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'close', 1);
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler Cancel.Invoke, OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerCancel_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'close', 2);
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler Close(), OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerClose_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'close', 3);
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler raises Error, OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerError_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'close', 7);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler picks C2 then OK, OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerPicksC2Ok_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'close', 11);
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler picks C2 then returns, OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerPicksC2Returns_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'close', 12);
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler picks C2 then Close(), OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerPicksC2Close_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'close', 13);
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\CEM close page error');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler returns without closing, OnClosePage asks a Confirm nobody handles.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerReturns_ClosePageConfirmUnhandled()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'confirm', 0);
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler OK.Invoke on the first row, OnClosePage asks a Confirm nobody handles.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerOkFirstRow_ClosePageConfirmUnhandled()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'confirm', 1);
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm?');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler Close(), OnClosePage asks a Confirm nobody handles.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerClose_ClosePageConfirmUnhandled()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'confirm', 3);
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm?');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler picks C2 then OK, OnClosePage asks a Confirm nobody handles.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerPicksC2Ok_ClosePageConfirmUnhandled()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'confirm', 11);
        O.Expect('end|text', 'One or more errors occurred while closing the page.\\Unhandled UI: Confirm CEM close confirm?');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldOpenView_Lookup_HandlerReturns()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupView(O, 0);
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldOpenView_Lookup_HandlerCancel()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupView(O, 2);
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldOpenView_Lookup_HandlerClose()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupView(O, 3);
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // ---- The List origin, the review of the runner change (al-runner 10499): a field that holds a value, an OnQueryClosePage that
    // vetoes, a handler that raises an error after the page closed, OpenView with a handler error and with a pick ----
    // Handler modes 14, 15 and 16 raise Error after OK.Invoke, Cancel.Invoke and Close(); 21, 22 and 23 pick C1 (the first row) and then
    // OK, return or Close(). The code table has three rows C1 to C3 here. Source 'veto': OnQueryClosePage of the lookup page returns false
    // always; 'vetoonce': the first time only.
    // What BC 29 shows:
    // - The field holds C2: the lookup page opens on C2. OK on the first row, Cancel.Invoke, Close() and a plain return leave C2; picking C1 then OK
    //   writes C1; picking C1 and then returning or Close() leaves C2. A value that is no row (C9): OK on the first row writes C1, a return leaves C9.
    //   OpenView keeps C2 in every mode. The close action is LookupOK in every cell.
    // - Veto always: nothing is written, OnClosePage does not run, no error comes back; the handler's OK.Invoke and Cancel.Invoke make OnQueryClosePage
    //   run twice, a plain return and Close() once. Veto once: OK.Invoke writes C1 (asked twice, then closes), Cancel.Invoke closes after two asks and writes
    //   nothing; a plain return and Close() ask once and the page stays open (no OnClosePage). OpenView with a plain return: asked once, no error.
    // - An error raised after OK.Invoke, Cancel.Invoke or Close() (modes 14 to 16): the call ends with the error text of the handler and the code
    //   TestWrapped:Dialog, from the OpenEdit list, from the OpenView list and from page A; the page has closed (OnQueryClosePage and OnClosePage ran).
    // - OpenView: a handler error gives the same text and code, a pick of C2 then OK writes C2.

    local procedure ListLookupHeld(var O: Codeunit "Probe Observer"; Source: Text; Mode: Integer; Held: Text; View: Boolean)
    var
        Row: Record "CEM Row";
        CodeRec: Record "CEM Code";
        List: TestPage "CEM List";
    begin
        Help.Setup(Source, 'codes', Mode);
        CodeRec."Code" := 'C3';
        CodeRec.Description := 'third';
        CodeRec.Insert();
        Row.Get('R1');
        Row.Ref := CopyStr(Held, 1, 10);
        Row.Modify(false);
        Commit();
        if View then
            List.OpenView()
        else
            List.OpenEdit();
        List.GoToRecord(Row);
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
    end;

    local procedure ListLookupViewSrc(var O: Codeunit "Probe Observer"; Source: Text; Mode: Integer)
    var
        Row: Record "CEM Row";
        List: TestPage "CEM List";
    begin
        Help.Setup(Source, 'codes', Mode);
        Row.Get('R1');
        List.OpenView();
        List.GoToRecord(Row);
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
    end;

    // CLAIM: ListField, the field holds C2: lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldHolds_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupHeld(O, 'none', 0, 'C2', false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField, the field holds C2: lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldHolds_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupHeld(O, 'none', 1, 'C2', false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField, the field holds C2: lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldHolds_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupHeld(O, 'none', 2, 'C2', false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField, the field holds C2: lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldHolds_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupHeld(O, 'none', 3, 'C2', false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField, the field holds C2: lookup handler picks the C2 row then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldHolds_Lookup_HandlerPicksC2Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupHeld(O, 'none', 11, 'C2', false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField, the field holds C2: lookup handler picks the C2 row then returns, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldHolds_Lookup_HandlerPicksC2Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupHeld(O, 'none', 12, 'C2', false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField, the field holds C2: lookup handler picks the C2 row then Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldHolds_Lookup_HandlerPicksC2Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupHeld(O, 'none', 13, 'C2', false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField, the field holds C2: lookup handler picks the C1 row then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldHolds_Lookup_HandlerPicksC1Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupHeld(O, 'none', 21, 'C2', false);
        O.Expect('returned', 'value=C1 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField, the field holds C2: lookup handler picks the C1 row then returns, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldHolds_Lookup_HandlerPicksC1Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupHeld(O, 'none', 22, 'C2', false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField, the field holds C2: lookup handler picks the C1 row then Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldHolds_Lookup_HandlerPicksC1Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupHeld(O, 'none', 23, 'C2', false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField, the field holds a value that is no row of the code table: lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldHoldsNoRow_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupHeld(O, 'none', 1, 'C9', false);
        O.Expect('returned', 'value=C1 | Q-codes LookupOK; C-codes; | R1=start/C9 (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C9 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField, the field holds a value that is no row of the code table: lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldHoldsNoRow_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupHeld(O, 'none', 0, 'C9', false);
        O.Expect('returned', 'value=C9 | Q-codes LookupOK; C-codes; | R1=start/C9 (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C9 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView, the field holds C2: lookup handler returns without closing, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldOpenViewHolds_Lookup_HandlerReturns()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupHeld(O, 'none', 0, 'C2', true);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView, the field holds C2: lookup handler OK.Invoke on the first row, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldOpenViewHolds_Lookup_HandlerOkFirstRow()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupHeld(O, 'none', 1, 'C2', true);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView, the field holds C2: lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldOpenViewHolds_Lookup_HandlerCancel()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupHeld(O, 'none', 2, 'C2', true);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView, the field holds C2: lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldOpenViewHolds_Lookup_HandlerClose()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupHeld(O, 'none', 3, 'C2', true);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler returns without closing, OnQueryClosePage of the lookup page returns false always.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerReturns_VetoAlways()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'veto', 0);
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler OK.Invoke on the first row, OnQueryClosePage of the lookup page returns false always.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerOkFirstRow_VetoAlways()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'veto', 1);
        O.Expect('returned', 'value= | Q-codes LookupOK; Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler Cancel.Invoke, OnQueryClosePage of the lookup page returns false always.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerCancel_VetoAlways()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'veto', 2);
        O.Expect('returned', 'value= | Q-codes LookupOK; Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler Close(), OnQueryClosePage of the lookup page returns false always.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerClose_VetoAlways()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'veto', 3);
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler returns without closing, OnQueryClosePage of the lookup page returns false always.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldOpenView_Lookup_HandlerReturns_VetoAlways()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupViewSrc(O, 'veto', 0);
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler returns without closing, OnQueryClosePage of the lookup page returns false the first time only.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerReturns_VetoOnce()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'vetoonce', 0);
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler OK.Invoke on the first row, OnQueryClosePage of the lookup page returns false the first time only.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerOkFirstRow_VetoOnce()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'vetoonce', 1);
        O.Expect('returned', 'value=C1 | Q-codes LookupOK; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler Cancel.Invoke, OnQueryClosePage of the lookup page returns false the first time only.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerCancel_VetoOnce()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'vetoonce', 2);
        O.Expect('returned', 'value= | Q-codes LookupOK; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler Close(), OnQueryClosePage of the lookup page returns false the first time only.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerClose_VetoOnce()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'vetoonce', 3);
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler returns without closing, OnQueryClosePage of the lookup page returns false the first time only.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldOpenView_Lookup_HandlerReturns_VetoOnce()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupViewSrc(O, 'vetoonce', 0);
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler OK.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerOkThenError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'none', 14);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler OK.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldOpenView_Lookup_HandlerOkThenError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupView(O, 14);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler Cancel.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerCancelThenError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'none', 15);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler Cancel.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldOpenView_Lookup_HandlerCancelThenError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupView(O, 15);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler Close() then raises Error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListField_Lookup_HandlerCloseThenError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupSrc(O, 'none', 16);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler Close() then raises Error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldOpenView_Lookup_HandlerCloseThenError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupView(O, 16);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler raises Error.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldOpenView_Lookup_HandlerError()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupView(O, 7);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler picks the C2 row then OK.
    [Test]
    [HandlerFunctions('CemCodesModal')]
    procedure ListFieldOpenView_Lookup_HandlerPicksC2Ok()
    var
        O: Codeunit "Probe Observer";
    begin
        ListLookupView(O, 11);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;
}
