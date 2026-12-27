// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the CEM fixtures of CemFixtures.al and CemLookupPageCodeFixtures.al; the helper codeunit of CemLookupMatrixGotoTests.al
// Area: errors and unhandled UI when a page closes, the lookup of a TableRelation field. Plain lookup page "CEM Codes" from the stored row R1 of "CEM List" (field blank), opened
//   with OpenEdit or OpenView, 2 or 3 code rows: OnQueryClosePage raises, handler returns or OK.Invoke, with and without a MessageHandler (OpenView); the handler leaves C2
//   unchanged, modifies it or deletes it before GoToKey C2, logs what GoToKey gives and tries to read the current row, then returns, Close() or OK.Invoke. Page D ("CEM List X",
//   OpenEdit, blank field): the handler goes to D2 with GoToKey and invokes OK, then modifies or deletes D2 through a Record variable before it returns; controls: the same
//   change before OK, and an unchanged store. Each test states its cell in the CLAIM line and asserts: 'returned' (written only when the call came back: the field value, the
//   log so far, the rows, the code table), 'closed' (the same after the List page was closed with Close()), 'end|text' and 'end|code' (CEM_NO_ERROR when the call came back; the
//   text of BC's own errors is not asserted, it is localized), 'log', 'rows' and, after an error, 'fieldAfter', 'closeAfter', 'logAfterClose' and 'rowsAfterClose'. In the log
//   'Q-codes' is OnQueryClosePage of the lookup page with the close action it saw, 'Msg' a message shown, 'goto=' the Boolean GoToKey gave, 'current read' what reading the field of the
//   current row gave.
// Facts: OpenView, plain page, OnQueryClosePage raises, over 2 and over 3 code rows alike: a return comes back with a blank field (asked once, LookupOK, nothing stored); with a
//   MessageHandler the message shows once. OK.Invoke without a MessageHandler ends TestWrapped:MissingUIHandler after one ask (LookupOK); with one the call comes back, the page is
//   asked twice (LookupOK both times, the message shown twice) and the field is blank. GoToKey C2 on the plain page gives true in every cell, also when the handler modified or deleted
//   C2 before; reading a field of the current row in the handler raises TestFieldNotFound (OpenEdit and OpenView, 2 and 3 rows). After GoToKey: a return and Close() leave the field blank and
//   write nothing; OK.Invoke writes C2 (stored at the List close) when C2 is unchanged or modified, and ends with TestValidation when C2 was deleted (nothing written, List.Close() then
//   comes back). Page D: OK.Invoke then a modify or a delete of D2 before the handler returns changes nothing (the field holds D2, stored at the List close, the log is that of the
//   unchanged store); a modify before OK the same; a delete before OK ends with TestValidation.
// local object: none of its own
// BC versions: measured on 29.0 (two observe runs); 27.5 and 28.5 by CI
// File: Lookup of a TableRelation field: OnQueryClosePage errors from OpenView, GoToKey after changes to the code table, page D with a change after OK (al-runner issue 10499).

codeunit 99755 "CEM Lookup Matrix Edge Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Mx: Codeunit "CEM Lookup Matrix Help";

    local procedure CodesNow() Result: Text
    var
        CodeRec: Record "CEM Code";
    begin
        Result := ' codes:';
        if CodeRec.FindSet() then
            repeat
                Result += ' ' + CodeRec."Code" + '=' + CodeRec.Description;
            until CodeRec.Next() = 0;
    end;

    [TryFunction]
    local procedure TryReadRef(var List: TestPage "CEM List"; var Result: Text)
    begin
        Result := List.Ref.Value();
    end;

    [TryFunction]
    local procedure TryClose(var List: TestPage "CEM List")
    begin
        List.Close();
    end;

    // The stored row R1 (field blank) of a list opened with OpenEdit or OpenView; Rows: 2 or 3 code rows. After an error the field is read, the List page is closed again, then the log and the rows are read.
    local procedure LookupPlain(var O: Codeunit "Probe Observer"; Source: Text; Scope: Text; Mode: Integer; Rows: Integer; View: Boolean)
    var
        Row: Record "CEM Row";
        CodeRec: Record "CEM Code";
        List: TestPage "CEM List";
        Closed: Boolean;
        Value: Text;
    begin
        Help.Setup(Source, Scope, Mode);
        if Rows = 3 then begin
            CodeRec."Code" := 'C3';
            CodeRec.Description := 'third';
            CodeRec.Insert();
            Commit();
        end;
        if View then
            List.OpenView()
        else
            List.OpenEdit();
        Row.Get('R1');
        List.GoToRecord(Row);
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names() + CodesNow());
            Closed := true;
            List.Close();
            O.Observe('closed', Cfg.Peek() + '| ' + Help.Names() + CodesNow());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names() + CodesNow());
        if not Closed then begin
            if TryReadRef(List, Value) then
                O.Observe('fieldAfter', Value)
            else
                O.ObserveError('fieldAfter');
            if TryClose(List) then
                O.Observe('closeAfter', 'ok')
            else
                O.ObserveError('closeAfter');
            O.Observe('logAfterClose', Cfg.Take());
            O.Observe('rowsAfterClose', Help.Names());
        end;
        Cfg.Quiet();
    end;

    [TryFunction]
    local procedure TryReadCurrent(var P: TestPage "CEM Codes"; var Result: Text)
    begin
        Result := P."Code".Value();
    end;

    local procedure LookupD(var O: Codeunit "Probe Observer"; Mode: Integer)
    begin
        Mx.Lookup(O, 'D', 'none', Mode, true);
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReturns_QueryCloseError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 'codes', 0, 2, true);
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesPlainModal,CemMessage')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReturns_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 'codes', 0, 2, true);
        O.Expect('returned', 'value= | Q-codes LookupOK; Msg CEM query close error; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; Msg CEM query close error; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Msg CEM query close error; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, lookup handler OK.Invoke on the first row, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerOkFirstRow_QueryCloseError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 'codes', 1, 2, true);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, lookup handler OK.Invoke on the first row, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesPlainModal,CemMessage')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerOkFirstRow_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 'codes', 1, 2, true);
        O.Expect('returned', 'value= | Q-codes LookupOK; Msg CEM query close error; Q-codes LookupOK; Msg CEM query close error; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; Msg CEM query close error; Q-codes LookupOK; Msg CEM query close error; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Msg CEM query close error; Q-codes LookupOK; Msg CEM query close error; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReturns_QueryCloseError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 'codes', 0, 3, true);
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Q-codes LookupOK; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesPlainModal,CemMessage')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReturns_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 'codes', 0, 3, true);
        O.Expect('returned', 'value= | Q-codes LookupOK; Msg CEM query close error; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Q-codes LookupOK; Msg CEM query close error; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Msg CEM query close error; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, lookup handler OK.Invoke on the first row, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerOkFirstRow_QueryCloseError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 'codes', 1, 3, true);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, lookup handler OK.Invoke on the first row, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists.
    [Test]
    [HandlerFunctions('CodesPlainModal,CemMessage')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerOkFirstRow_QueryCloseErrorMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 'codes', 1, 3, true);
        O.Expect('returned', 'value= | Q-codes LookupOK; Msg CEM query close error; Q-codes LookupOK; Msg CEM query close error; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Q-codes LookupOK; Msg CEM query close error; Q-codes LookupOK; Msg CEM query close error; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Msg CEM query close error; Q-codes LookupOK; Msg CEM query close error; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, lookup handler leaves C2 unchanged before GoToKey C2, records what GoToKey gives and the current row, then returns.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerC2UnchangedBeforeGoToKey_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 50, 2, false);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, lookup handler leaves C2 unchanged before GoToKey C2, records what GoToKey gives and the current row, then Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerC2UnchangedBeforeGoToKey_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 51, 2, false);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, lookup handler leaves C2 unchanged before GoToKey C2, records what GoToKey gives and the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerC2UnchangedBeforeGoToKey_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 52, 2, false);
        O.Expect('returned', 'value=C2 | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, lookup handler modifies C2 before GoToKey C2, records what GoToKey gives and the current row, then returns.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerC2ModifiedBeforeGoToKey_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 60, 2, false);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, lookup handler modifies C2 before GoToKey C2, records what GoToKey gives and the current row, then Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerC2ModifiedBeforeGoToKey_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 61, 2, false);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, lookup handler modifies C2 before GoToKey C2, records what GoToKey gives and the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerC2ModifiedBeforeGoToKey_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 62, 2, false);
        O.Expect('returned', 'value=C2 | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, lookup handler deletes C2 before GoToKey C2, records what GoToKey gives and the current row, then returns.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerC2DeletedBeforeGoToKey_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 70, 2, false);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, lookup handler deletes C2 before GoToKey C2, records what GoToKey gives and the current row, then Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerC2DeletedBeforeGoToKey_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 71, 2, false);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, lookup handler deletes C2 before GoToKey C2, records what GoToKey gives and the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerC2DeletedBeforeGoToKey_Ok_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 72, 2, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', '');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, lookup handler leaves C2 unchanged before GoToKey C2, records what GoToKey gives and the current row, then returns.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows3HandlerC2UnchangedBeforeGoToKey_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 50, 3, false);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, lookup handler leaves C2 unchanged before GoToKey C2, records what GoToKey gives and the current row, then Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows3HandlerC2UnchangedBeforeGoToKey_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 51, 3, false);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, lookup handler leaves C2 unchanged before GoToKey C2, records what GoToKey gives and the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows3HandlerC2UnchangedBeforeGoToKey_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 52, 3, false);
        O.Expect('returned', 'value=C2 | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, lookup handler modifies C2 before GoToKey C2, records what GoToKey gives and the current row, then returns.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows3HandlerC2ModifiedBeforeGoToKey_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 60, 3, false);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, lookup handler modifies C2 before GoToKey C2, records what GoToKey gives and the current row, then Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows3HandlerC2ModifiedBeforeGoToKey_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 61, 3, false);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, lookup handler modifies C2 before GoToKey C2, records what GoToKey gives and the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows3HandlerC2ModifiedBeforeGoToKey_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 62, 3, false);
        O.Expect('returned', 'value=C2 | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, lookup handler deletes C2 before GoToKey C2, records what GoToKey gives and the current row, then returns.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows3HandlerC2DeletedBeforeGoToKey_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 70, 3, false);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C3=third');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, lookup handler deletes C2 before GoToKey C2, records what GoToKey gives and the current row, then Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows3HandlerC2DeletedBeforeGoToKey_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 71, 3, false);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C3=third');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, lookup handler deletes C2 before GoToKey C2, records what GoToKey gives and the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows3HandlerC2DeletedBeforeGoToKey_Ok_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 72, 3, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', '');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, lookup handler leaves C2 unchanged before GoToKey C2, records what GoToKey gives and the current row, then returns.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerC2UnchangedBeforeGoToKey_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 50, 2, true);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, lookup handler leaves C2 unchanged before GoToKey C2, records what GoToKey gives and the current row, then Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerC2UnchangedBeforeGoToKey_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 51, 2, true);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, lookup handler leaves C2 unchanged before GoToKey C2, records what GoToKey gives and the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerC2UnchangedBeforeGoToKey_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 52, 2, true);
        O.Expect('returned', 'value=C2 | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, lookup handler modifies C2 before GoToKey C2, records what GoToKey gives and the current row, then returns.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerC2ModifiedBeforeGoToKey_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 60, 2, true);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, lookup handler modifies C2 before GoToKey C2, records what GoToKey gives and the current row, then Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerC2ModifiedBeforeGoToKey_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 61, 2, true);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, lookup handler modifies C2 before GoToKey C2, records what GoToKey gives and the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerC2ModifiedBeforeGoToKey_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 62, 2, true);
        O.Expect('returned', 'value=C2 | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, lookup handler deletes C2 before GoToKey C2, records what GoToKey gives and the current row, then returns.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerC2DeletedBeforeGoToKey_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 70, 2, true);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, lookup handler deletes C2 before GoToKey C2, records what GoToKey gives and the current row, then Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerC2DeletedBeforeGoToKey_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 71, 2, true);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, lookup handler deletes C2 before GoToKey C2, records what GoToKey gives and the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerC2DeletedBeforeGoToKey_Ok_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 72, 2, true);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', '');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, lookup handler leaves C2 unchanged before GoToKey C2, records what GoToKey gives and the current row, then returns.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerC2UnchangedBeforeGoToKey_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 50, 3, true);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, lookup handler leaves C2 unchanged before GoToKey C2, records what GoToKey gives and the current row, then Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerC2UnchangedBeforeGoToKey_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 51, 3, true);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, lookup handler leaves C2 unchanged before GoToKey C2, records what GoToKey gives and the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerC2UnchangedBeforeGoToKey_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 52, 3, true);
        O.Expect('returned', 'value=C2 | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, lookup handler modifies C2 before GoToKey C2, records what GoToKey gives and the current row, then returns.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerC2ModifiedBeforeGoToKey_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 60, 3, true);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, lookup handler modifies C2 before GoToKey C2, records what GoToKey gives and the current row, then Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerC2ModifiedBeforeGoToKey_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 61, 3, true);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, lookup handler modifies C2 before GoToKey C2, records what GoToKey gives and the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerC2ModifiedBeforeGoToKey_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 62, 3, true);
        O.Expect('returned', 'value=C2 | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, lookup handler deletes C2 before GoToKey C2, records what GoToKey gives and the current row, then returns.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerC2DeletedBeforeGoToKey_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 70, 3, true);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C3=third');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, lookup handler deletes C2 before GoToKey C2, records what GoToKey gives and the current row, then Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerC2DeletedBeforeGoToKey_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 71, 3, true);
        O.Expect('returned', 'value= | before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C3=third');
        O.Expect('closed', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, lookup handler deletes C2 before GoToKey C2, records what GoToKey gives and the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerC2DeletedBeforeGoToKey_Ok_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 72, 3, true);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'before; goto=Yes; current read TestFieldNotFound; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', '');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey D2, OK.Invoke, the store unchanged.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldPageD_Lookup_HandlerUnchanged_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupD(O, 80);
        O.Expect('returned', 'value=D2 | O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows) codes: D1= D2= D3=');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D2 (1 rows) codes: D1= D2= D3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey D2, OK.Invoke, then modifies D2 through a Record variable before the handler returns.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldPageD_Lookup_HandlerModifiedAfterOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupD(O, 81);
        O.Expect('returned', 'value=D2 | O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows) codes: D1= D2=changed D3=');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D2 (1 rows) codes: D1= D2=changed D3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey D2, OK.Invoke, then deletes D2 through a Record variable before the handler returns.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldPageD_Lookup_HandlerDeletedAfterOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupD(O, 82);
        O.Expect('returned', 'value=D2 | O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows) codes: D1= D3=');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D2 (1 rows) codes: D1= D3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey D2, modifies D2, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldPageD_Lookup_HandlerModifiedBeforeOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupD(O, 83);
        O.Expect('returned', 'value=D2 | O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows) codes: D1= D2=changed D3=');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D2 (1 rows) codes: D1= D2=changed D3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey D2, deletes D2, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldPageD_Lookup_HandlerDeletedBeforeOk_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupD(O, 84);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;


    // Modes 50 to 72: the handler changes C2 (60 to 62 modify it, 70 to 72 delete it), moves with GoToKey C2, logs the Boolean GoToKey gives and the code of the current row, then
    // returns (x0), Close() (x1) or OK.Invoke (x2).
    [ModalPageHandler]
    procedure CodesPlainModal(var P: TestPage "CEM Codes")
    var
        CodeRec: Record "CEM Code";
        Found: Boolean;
        Current: Text;
    begin
        case Cfg.Mode() of
            0:
                ;
            1:
                P.OK().Invoke();
            50 .. 52, 60 .. 62, 70 .. 72:
                begin
                    if Cfg.Mode() in [60 .. 62] then begin
                        CodeRec.Get('C2');
                        CodeRec.Description := 'changed';
                        CodeRec.Modify();
                    end;
                    if Cfg.Mode() in [70 .. 72] then begin
                        CodeRec.Get('C2');
                        CodeRec.Delete();
                    end;
                    Cfg.Add('before');
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    if TryReadCurrent(P, Current) then
                        Cfg.Add('current=' + Current)
                    else begin
                        Cfg.Add('current read ' + GetLastErrorCode());
                        ClearLastError();
                    end;
                    case Cfg.Mode() mod 10 of
                        1:
                            P.Close();
                        2:
                            P.OK().Invoke();
                    end;
                end;
        end;
    end;

    [ModalPageHandler]
    procedure CodesDModal(var P: TestPage "CEM Codes D")
    var
        CodeRec: Record "CEM Code D";
    begin
        case Cfg.Mode() of
            80:
                begin
                    P.GoToKey('D2');
                    P.OK().Invoke();
                end;
            81:
                begin
                    P.GoToKey('D2');
                    P.OK().Invoke();
                    CodeRec.Get('D2');
                    CodeRec.Description := 'changed';
                    CodeRec.Modify();
                end;
            82:
                begin
                    P.GoToKey('D2');
                    P.OK().Invoke();
                    CodeRec.Get('D2');
                    CodeRec.Delete();
                end;
            83:
                begin
                    P.GoToKey('D2');
                    CodeRec.Get('D2');
                    CodeRec.Description := 'changed';
                    CodeRec.Modify();
                    P.OK().Invoke();
                end;
            84:
                begin
                    P.GoToKey('D2');
                    CodeRec.Get('D2');
                    CodeRec.Delete();
                    P.OK().Invoke();
                end;
        end;
    end;

    [MessageHandler]
    procedure CemMessage(Message: Text[1024])
    begin
        Cfg.Add('Msg ' + Message);
    end;
}
