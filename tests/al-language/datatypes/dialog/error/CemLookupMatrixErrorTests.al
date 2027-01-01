// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the CEM fixtures of CemFixtures.al and CemLookupPageCodeFixtures.al
// Area: errors and unhandled UI when a page closes, the lookup of a TableRelation field from the repeater of a List page ("CEM List X", opened
//   with OpenEdit, a blank field) whose lookup page is one of the ten lookup lists of CemLookupPageCodeFixtures.al (A, B, C, D, E, F, G, H, I and
//   K). This file: what the handler does wrong (raises an Error before any close or after OK.Invoke, Cancel.Invoke or Close()) and what the lookup
//   page does wrong while it closes (OnQueryClosePage raises, OnClosePage raises, OnClosePage calls Confirm and nobody handles it, the first with
//   and without a MessageHandler), with a handler that returns or presses OK.Invoke. Each test states its cell in the CLAIM line and asserts the
//   observations of CemLookupMatrixGotoTests.al ('returned', 'closed', 'end|text', 'end|code', 'log', 'rows', 'fieldAfter').
// Facts: A handler error ends the call with the handler's text and TestWrapped:Dialog on every page, the log shows the lookup page closed (O, Q,
//   C; with 'R:Dn; C:Dn' before Q after Cancel.Invoke on D, G and H as in the other cells) and the field of the List page is blank, except after
//   OK.Invoke (the picked row: A1, B1, C1, D1, E2, F1, G1, H1, I1, K1). The handler returns and OnQueryClosePage raises: the call comes back with a
//   blank field and no OnClosePage line. OK.Invoke and OnQueryClosePage raises: TestWrapped:MissingUIHandler without a MessageHandler; with one
//   the call comes back with a blank field, and the message is shown once after a return and twice after OK.Invoke (the trigger is asked twice).
//   OnClosePage raises, or Confirm is unhandled there: after a return the call comes back and nothing shows an error; after OK.Invoke it ends with
//   TestWrapped. The same on all ten pages.
// local object: the lookup pages need switchable code of their own (CemLookupPageCodeFixtures.al)
// BC versions: measured on 29.0 (two observe runs); 27.5 and 28.5 by CI
// File: Lookup of a TableRelation field from a List whose lookup page carries page code: handler errors and close errors (al-runner issue 10499).

codeunit 99748 "CEM Lookup Matrix Error Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mx: Codeunit "CEM Lookup Matrix Help";
        Cfg: Codeunit "CEM Cfg";

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_ErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'none', 7, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_OkThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'none', 14, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', 'A1');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_CancelThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'none', 15, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close() then raises Error.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_CloseThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'none', 16, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_Returns_QueryCloseError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'query', 0, false);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesA; Q-codesA LookupOK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_OkCurrent_QueryCloseError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'query', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_Returns_ClosePageError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'close', 0, false);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_OkCurrent_ClosePageError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'close', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_Returns_ClosePageConfirmUnhandled_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'confirm', 0, false);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_OkCurrent_ClosePageConfirmUnhandled_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'confirm', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesAModal,CemMessage')]
    procedure ListFieldMxA_Lookup_Returns_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'query', 0, false);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesA; Q-codesA LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesAModal,CemMessage')]
    procedure ListFieldMxA_Lookup_OkCurrent_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'query', 1, false);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; Msg CEM query close error; Q-codesA LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesA; Q-codesA LookupOK; Msg CEM query close error; Q-codesA LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; Msg CEM query close error; Q-codesA LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_ErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'none', 7, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_OkThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'none', 14, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', 'B1');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_CancelThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'none', 15, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close() then raises Error.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_CloseThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'none', 16, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_Returns_QueryCloseError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'query', 0, false);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; | X1=start (1 rows)');
        O.Expect('closed', 'O-extB; Q-codesB LookupOK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_OkCurrent_QueryCloseError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'query', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_Returns_ClosePageError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'close', 0, false);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; C-codesB; | X1=start (1 rows)');
        O.Expect('closed', 'O-extB; Q-codesB LookupOK; C-codesB; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_OkCurrent_ClosePageError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'close', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_Returns_ClosePageConfirmUnhandled_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'confirm', 0, false);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; C-codesB; | X1=start (1 rows)');
        O.Expect('closed', 'O-extB; Q-codesB LookupOK; C-codesB; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_OkCurrent_ClosePageConfirmUnhandled_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'confirm', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesBModal,CemMessage')]
    procedure ListFieldMxB_Lookup_Returns_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'query', 0, false);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-extB; Q-codesB LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesBModal,CemMessage')]
    procedure ListFieldMxB_Lookup_OkCurrent_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'query', 1, false);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; Msg CEM query close error; Q-codesB LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-extB; Q-codesB LookupOK; Msg CEM query close error; Q-codesB LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; Msg CEM query close error; Q-codesB LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_ErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'none', 7, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_OkThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'none', 14, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', 'C1');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_CancelThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'none', 15, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close() then raises Error.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_CloseThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'none', 16, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_Returns_QueryCloseError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'query', 0, false);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; | X1=start (1 rows)');
        O.Expect('closed', 'O-subC; Q-codesC LookupOK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_OkCurrent_QueryCloseError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'query', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_Returns_ClosePageError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'close', 0, false);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; C-codesC; | X1=start (1 rows)');
        O.Expect('closed', 'O-subC; Q-codesC LookupOK; C-codesC; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_OkCurrent_ClosePageError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'close', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_Returns_ClosePageConfirmUnhandled_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'confirm', 0, false);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; C-codesC; | X1=start (1 rows)');
        O.Expect('closed', 'O-subC; Q-codesC LookupOK; C-codesC; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_OkCurrent_ClosePageConfirmUnhandled_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'confirm', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesCModal,CemMessage')]
    procedure ListFieldMxC_Lookup_Returns_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'query', 0, false);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-subC; Q-codesC LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesCModal,CemMessage')]
    procedure ListFieldMxC_Lookup_OkCurrent_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'query', 1, false);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; Msg CEM query close error; Q-codesC LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-subC; Q-codesC LookupOK; Msg CEM query close error; Q-codesC LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; Msg CEM query close error; Q-codesC LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_ErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 7, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_OkThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 14, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', 'D1');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_CancelThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 15, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close() then raises Error.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_CloseThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 16, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_Returns_QueryCloseError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'query', 0, false);
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_OkCurrent_QueryCloseError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'query', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_Returns_ClosePageError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'close', 0, false);
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_OkCurrent_ClosePageError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'close', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_Returns_ClosePageConfirmUnhandled_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'confirm', 0, false);
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_OkCurrent_ClosePageConfirmUnhandled_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'confirm', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesDModal,CemMessage')]
    procedure ListFieldMxD_Lookup_Returns_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'query', 0, false);
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesDModal,CemMessage')]
    procedure ListFieldMxD_Lookup_OkCurrent_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'query', 1, false);
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; Msg CEM query close error; Q-codesD LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; Msg CEM query close error; Q-codesD LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; Msg CEM query close error; Q-codesD LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_ErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'none', 7, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_OkThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'none', 14, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', 'E2');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_CancelThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'none', 15, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close() then raises Error.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_CloseThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'none', 16, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_Returns_QueryCloseError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'query', 0, false);
        O.Expect('returned', 'value= | O-codesE; Q-codesE LookupOK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesE; Q-codesE LookupOK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_OkCurrent_QueryCloseError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'query', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_Returns_ClosePageError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'close', 0, false);
        O.Expect('returned', 'value= | O-codesE; Q-codesE LookupOK; C-codesE; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesE; Q-codesE LookupOK; C-codesE; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_OkCurrent_ClosePageError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'close', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_Returns_ClosePageConfirmUnhandled_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'confirm', 0, false);
        O.Expect('returned', 'value= | O-codesE; Q-codesE LookupOK; C-codesE; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesE; Q-codesE LookupOK; C-codesE; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_OkCurrent_ClosePageConfirmUnhandled_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'confirm', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesEModal,CemMessage')]
    procedure ListFieldMxE_Lookup_Returns_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'query', 0, false);
        O.Expect('returned', 'value= | O-codesE; Q-codesE LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesE; Q-codesE LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesEModal,CemMessage')]
    procedure ListFieldMxE_Lookup_OkCurrent_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'query', 1, false);
        O.Expect('returned', 'value= | O-codesE; Q-codesE LookupOK; Msg CEM query close error; Q-codesE LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesE; Q-codesE LookupOK; Msg CEM query close error; Q-codesE LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; Msg CEM query close error; Q-codesE LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_ErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'none', 7, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_OkThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'none', 14, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', 'F1');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_CancelThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'none', 15, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close() then raises Error.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_CloseThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'none', 16, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_Returns_QueryCloseError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'query', 0, false);
        O.Expect('returned', 'value= | O-codesF; Q-codesF LookupOK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesF; Q-codesF LookupOK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_OkCurrent_QueryCloseError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'query', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_Returns_ClosePageError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'close', 0, false);
        O.Expect('returned', 'value= | O-codesF; Q-codesF LookupOK; C-codesF; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_OkCurrent_ClosePageError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'close', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_Returns_ClosePageConfirmUnhandled_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'confirm', 0, false);
        O.Expect('returned', 'value= | O-codesF; Q-codesF LookupOK; C-codesF; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_OkCurrent_ClosePageConfirmUnhandled_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'confirm', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesFModal,CemMessage')]
    procedure ListFieldMxF_Lookup_Returns_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'query', 0, false);
        O.Expect('returned', 'value= | O-codesF; Q-codesF LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesF; Q-codesF LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesFModal,CemMessage')]
    procedure ListFieldMxF_Lookup_OkCurrent_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'query', 1, false);
        O.Expect('returned', 'value= | O-codesF; Q-codesF LookupOK; Msg CEM query close error; Q-codesF LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesF; Q-codesF LookupOK; Msg CEM query close error; Q-codesF LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; Msg CEM query close error; Q-codesF LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_ErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'none', 7, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_OkThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'none', 14, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', 'G1');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_CancelThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'none', 15, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; R-extG:G1; C-extG:G1; Q-codesG LookupOK; C-codesG; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close() then raises Error.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_CloseThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'none', 16, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_Returns_QueryCloseError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'query', 0, false);
        O.Expect('returned', 'value= | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_OkCurrent_QueryCloseError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'query', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_Returns_ClosePageError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'close', 0, false);
        O.Expect('returned', 'value= | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_OkCurrent_ClosePageError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'close', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_Returns_ClosePageConfirmUnhandled_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'confirm', 0, false);
        O.Expect('returned', 'value= | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_OkCurrent_ClosePageConfirmUnhandled_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'confirm', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesGModal,CemMessage')]
    procedure ListFieldMxG_Lookup_Returns_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'query', 0, false);
        O.Expect('returned', 'value= | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesGModal,CemMessage')]
    procedure ListFieldMxG_Lookup_OkCurrent_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'query', 1, false);
        O.Expect('returned', 'value= | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; Msg CEM query close error; Q-codesG LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; Msg CEM query close error; Q-codesG LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; Msg CEM query close error; Q-codesG LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_ErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'none', 7, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_OkThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'none', 14, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', 'H1');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_CancelThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'none', 15, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; R-subH:H1; C-subH:H1; Q-codesH LookupOK; C-codesH; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close() then raises Error.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_CloseThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'none', 16, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_Returns_QueryCloseError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'query', 0, false);
        O.Expect('returned', 'value= | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_OkCurrent_QueryCloseError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'query', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_Returns_ClosePageError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'close', 0, false);
        O.Expect('returned', 'value= | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_OkCurrent_ClosePageError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'close', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_Returns_ClosePageConfirmUnhandled_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'confirm', 0, false);
        O.Expect('returned', 'value= | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_OkCurrent_ClosePageConfirmUnhandled_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'confirm', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesHModal,CemMessage')]
    procedure ListFieldMxH_Lookup_Returns_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'query', 0, false);
        O.Expect('returned', 'value= | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesHModal,CemMessage')]
    procedure ListFieldMxH_Lookup_OkCurrent_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'query', 1, false);
        O.Expect('returned', 'value= | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; Msg CEM query close error; Q-codesH LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; Msg CEM query close error; Q-codesH LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; Msg CEM query close error; Q-codesH LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_ErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'none', 7, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_OkThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'none', 14, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', 'I1');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_CancelThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'none', 15, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close() then raises Error.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_CloseThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'none', 16, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_Returns_QueryCloseError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'query', 0, false);
        O.Expect('returned', 'value= | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_OkCurrent_QueryCloseError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'query', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_Returns_ClosePageError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'close', 0, false);
        O.Expect('returned', 'value= | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_OkCurrent_ClosePageError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'close', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_Returns_ClosePageConfirmUnhandled_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'confirm', 0, false);
        O.Expect('returned', 'value= | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_OkCurrent_ClosePageConfirmUnhandled_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'confirm', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesIModal,CemMessage')]
    procedure ListFieldMxI_Lookup_Returns_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'query', 0, false);
        O.Expect('returned', 'value= | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesIModal,CemMessage')]
    procedure ListFieldMxI_Lookup_OkCurrent_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'query', 1, false);
        O.Expect('returned', 'value= | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; Msg CEM query close error; Q-codesI LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; Msg CEM query close error; Q-codesI LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; Msg CEM query close error; Q-codesI LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_ErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'none', 7, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_OkThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'none', 14, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', 'K1');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_CancelThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'none', 15, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close() then raises Error.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_CloseThenErrorHandler_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'none', 16, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_Returns_QueryCloseError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'query', 0, false);
        O.Expect('returned', 'value= | O-codesK; Q-codesK LookupOK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesK; Q-codesK LookupOK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_OkCurrent_QueryCloseError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'query', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_Returns_ClosePageError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'close', 0, false);
        O.Expect('returned', 'value= | O-codesK; Q-codesK LookupOK; C-codesK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_OkCurrent_ClosePageError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'close', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_Returns_ClosePageConfirmUnhandled_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'confirm', 0, false);
        O.Expect('returned', 'value= | O-codesK; Q-codesK LookupOK; C-codesK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_OkCurrent_ClosePageConfirmUnhandled_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'confirm', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesKModal,CemMessage')]
    procedure ListFieldMxK_Lookup_Returns_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'query', 0, false);
        O.Expect('returned', 'value= | O-codesK; Q-codesK LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesK; Q-codesK LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke without picking a row, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesKModal,CemMessage')]
    procedure ListFieldMxK_Lookup_OkCurrent_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'query', 1, false);
        O.Expect('returned', 'value= | O-codesK; Q-codesK LookupOK; Msg CEM query close error; Q-codesK LookupOK; Msg CEM query close error; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesK; Q-codesK LookupOK; Msg CEM query close error; Q-codesK LookupOK; Msg CEM query close error; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; Msg CEM query close error; Q-codesK LookupOK; Msg CEM query close error; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    [ModalPageHandler]
    procedure CodesAModal(var P: TestPage "CEM Codes A")
    begin
        Mx.HandleA(P);
    end;

    [ModalPageHandler]
    procedure CodesBModal(var P: TestPage "CEM Codes B")
    begin
        Mx.HandleB(P);
    end;

    [ModalPageHandler]
    procedure CodesCModal(var P: TestPage "CEM Codes C")
    begin
        Mx.HandleC(P);
    end;

    [ModalPageHandler]
    procedure CodesDModal(var P: TestPage "CEM Codes D")
    begin
        Mx.HandleD(P);
    end;

    [ModalPageHandler]
    procedure CodesEModal(var P: TestPage "CEM Codes E")
    begin
        Mx.HandleE(P);
    end;

    [ModalPageHandler]
    procedure CodesFModal(var P: TestPage "CEM Codes F")
    begin
        Mx.HandleF(P);
    end;

    [ModalPageHandler]
    procedure CodesGModal(var P: TestPage "CEM Codes G")
    begin
        Mx.HandleG(P);
    end;

    [ModalPageHandler]
    procedure CodesHModal(var P: TestPage "CEM Codes H")
    begin
        Mx.HandleH(P);
    end;

    [ModalPageHandler]
    procedure CodesIModal(var P: TestPage "CEM Codes I")
    begin
        Mx.HandleI(P);
    end;

    [ModalPageHandler]
    procedure CodesKModal(var P: TestPage "CEM Codes K")
    begin
        Mx.HandleK(P);
    end;

    [MessageHandler]
    procedure CemMessage(Message: Text[1024])
    begin
        Cfg.Add('Msg ' + Message);
    end;
}

