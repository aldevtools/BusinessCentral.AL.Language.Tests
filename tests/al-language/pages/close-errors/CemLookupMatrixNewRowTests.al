// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the CEM fixtures of CemFixtures.al and CemLookupBarePageTests.al
// Area: errors and unhandled UI when a page closes, the lookup of a TableRelation field from a new row (key typed) of a List page opened with OpenEdit,
//   and from a stored row of a List opened with OpenEdit or OpenView, when the handler goes to C2 with GoToKey. The new row of a bare lookup ("CEM Codes N",
//   origin "CEM List Y", 3 related rows): a handler error alone, and after OK.Invoke, Cancel.Invoke or Close(). The new row of the plain lookup ("CEM Codes",
//   origin "CEM List", row key R9 typed, 2 code rows): the origin page's OnInsertRecord raises ('insrec' of "CEM Cfg"), the table's OnInsert raises (Name
//   FAILINS typed before the key); Cancel.Invoke, a return, OK.Invoke and Close(); a handler error after Cancel.Invoke; OnQueryClosePage raises (also with
//   a MessageHandler), OnClosePage raises, a Confirm nobody handles, each after a return and after Cancel.Invoke; OnQueryClosePage vetoes (always, once)
//   after a return, OK.Invoke, Cancel.Invoke and Close(). The stored row R1 of a list opened with OpenEdit or OpenView, 2 or 3 code rows, the code table
//   unchanged: GoToKey C2 then OK.Invoke, a return or Close(). Each test states its cell in the CLAIM line and asserts: 'returned' (written only when the
//   call came back: the field value, the log so far, the rows, the code table), 'closed' (the same after the List page was closed with Close()),
//   'end|text' and 'end|code' (CEM_NO_ERROR when the call came back; the text of BC's own errors is not asserted, it is localized), 'log', 'rows'
//   and, after a call that ended with an error, 'fieldAfter', 'closeAfter' (whether List.Close() then comes back), 'logAfterClose' and 'rowsAfterClose'.
//   Also: the plain new row with a raising store and Cancel.Invoke where the test does not close the List page (the next test reads the log and the rows after
//   the test ended, 'logAfterTestEnd' and 'rowsAfterTestEnd'); handler Close() with a Confirm nobody handles or an OnQueryClosePage error (also with a MessageHandler);
//   OpenEdit and OpenView over 2 and 3 code rows, GoToKey C2 then Cancel.Invoke.
//   The bare lookup page has no OnQueryClosePage and no OnClosePage, so it has no close-error and no veto cells.
// Facts: Bare new row, a handler error: before any close or after Close() the call ends TestWrapped:Dialog with a blank field and List.Close() stores
//   Y9 with a blank Ref; after OK.Invoke the field holds N1 and List.Close() stores Y9 with N1; after Cancel.Invoke OnInsertRecord already ran in the call,
//   the error rolls the row back and List.Close() stores nothing. Plain new row with a raising store (OnInsertRecord or the table's OnInsert): Cancel.Invoke
//   ends the lookup call with TestValidation, nothing stored, List.Close() then comes back; a return, OK.Invoke and Close() come back and List.Close()
//   ends TestWrapped. A handler error after Cancel.Invoke: TestWrapped:Dialog, OnInsertRecord and OnInsert already ran, List.Close() stores nothing. A
//   return after an OnQueryClosePage, OnClosePage or Confirm error comes back and List.Close() stores R9; Cancel.Invoke ends TestWrapped:MissingUIHandler
//   (query error) or TestWrapped (the others), and nothing is stored. With a MessageHandler Cancel.Invoke comes back, the message is shown twice, and
//   List.Close() stores R9. A veto (OnQueryClosePage returns false) after a return, OK.Invoke, Cancel.Invoke or Close() never ends with an error: the
//   page is asked once after a return or Close(), twice after OK.Invoke or Cancel.Invoke, and OnClosePage does not run, except that a veto once lets
//   OnClosePage run after OK.Invoke or Cancel.Invoke. OK.Invoke writes C1 only with a veto once. GoToKey C2 and OK.Invoke on a stored row writes C2 (stored
//   at the List close, with M-list and T-mod); a return or Close() after GoToKey leaves the field blank, over 2 and over 3 rows, from OpenEdit and OpenView.
//   Left open at the end of the test, a plain new row whose store raised at Cancel.Invoke runs nothing at the end of the test: no OnQueryClosePage, no OnClosePage, no
//   OnInsertRecord, no error, and R9 is not stored (the page's OnInsertRecord and the table's OnInsert, the same). Handler Close() on the plain new row: an unhandled
//   Confirm in OnClosePage ends the call with TestWrapped, an OnQueryClosePage error with TestWrapped:MissingUIHandler (the field blank, List.Close() then stores R9);
//   with a MessageHandler the call comes back, the message is shown once and List.Close() stores R9. GoToKey C2 then Cancel.Invoke on a stored row leaves the field blank and
//   writes nothing, over 2 and 3 rows from OpenEdit and OpenView.
// local object: none of its own (the origin pages and tables of CemLookupBarePageTests.al and CemFixtures.al)
// BC versions: measured on 29.0 (two observe runs); 27.5 and 28.5 by CI
// File: Lookup of a TableRelation field from a new row, with a raising store, close errors and a veto, and GoToKey C2 on an unchanged code table (al-runner issue 10499).

codeunit 99754 "CEM Lookup Matrix NewRow Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";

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

    local procedure NamesY() Result: Text
    var
        RowY: Record "CEM Row Y";
    begin
        if RowY.FindSet() then
            repeat
                Result += RowY."Code" + '=' + RowY.Name;
                if RowY.Ref <> '' then
                    Result += ' Ref=' + RowY.Ref;
                Result += ' ';
            until RowY.Next() = 0;
        Result += '(' + Format(RowY.Count()) + ' rows)';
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

    [TryFunction]
    local procedure TryReadRefY(var List: TestPage "CEM List Y"; var Result: Text)
    begin
        Result := List.Ref.Value();
    end;

    [TryFunction]
    local procedure TryCloseY(var List: TestPage "CEM List Y")
    begin
        List.Close();
    end;

    // New: a new row (key R9 typed, Name typed when NameTyped is not blank) instead of the stored row R1. Rows: 2 or 3 code rows. View: OpenView instead of OpenEdit.
    // An error ends the call: then the field is read, the List page is closed again and the log and the rows are read after that close.
    local procedure LookupPlain(var O: Codeunit "Probe Observer"; Source: Text; Scope: Text; Mode: Integer; Rows: Integer; View: Boolean; New: Boolean; NameTyped: Text)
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
        if New then begin
            List.New();
            if NameTyped <> '' then
                List.Name.SetValue(NameTyped);
            List."Code".SetValue('R9');
        end else begin
            Row.Get('R1');
            List.GoToRecord(Row);
        end;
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
        O.Observe('rows', Help.Names());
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

    // The List page is a local variable and is not closed by the test: the next test reads what ran when the test ended.
    local procedure LookupPlainOpen(var O: Codeunit "Probe Observer"; Source: Text; Scope: Text; Mode: Integer; NameTyped: Text)
    var
        ListHeld: TestPage "CEM List";
        Value: Text;
    begin
        Help.Setup(Source, Scope, Mode);
        ListHeld.OpenEdit();
        ListHeld.New();
        if NameTyped <> '' then
            ListHeld.Name.SetValue(NameTyped);
        ListHeld."Code".SetValue('R9');
        asserterror begin
            ListHeld.Ref.Lookup();
            O.Observe('returned', 'value=' + ListHeld.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Peek());
        O.Observe('rows', Help.Names());
        if TryReadRef(ListHeld, Value) then
            O.Observe('fieldAfter', Value)
        else
            O.ObserveError('fieldAfter');
        Cfg.Add('test ends');
    end;

    local procedure ReadAfterTestEnd(var O: Codeunit "Probe Observer")
    begin
        O.Observe('logAfterTestEnd', Cfg.Take());
        O.Observe('rowsAfterTestEnd', Help.Names());
        Cfg.Quiet();
    end;

    local procedure LookupBareDraft(var O: Codeunit "Probe Observer"; Mode: Integer)
    var
        RowY: Record "CEM Row Y";
        CodeN: Record "CEM Code N";
        List: TestPage "CEM List Y";
        Closed: Boolean;
        Value: Text;
        i: Integer;
    begin
        Help.Setup('none', 'codesN', Mode);
        RowY.DeleteAll();
        CodeN.DeleteAll();
        RowY."Code" := 'Y1';
        RowY.Name := 'start';
        RowY.Insert();
        for i := 1 to 3 do begin
            CodeN."Code" := 'N' + Format(i);
            CodeN.Insert();
        end;
        Commit();
        List.OpenEdit();
        List.New();
        List."Code".SetValue('Y9');
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + NamesY());
            Closed := true;
            List.Close();
            O.Observe('closed', Cfg.Peek() + '| ' + NamesY());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', NamesY());
        if not Closed then begin
            if TryReadRefY(List, Value) then
                O.Observe('fieldAfter', Value)
            else
                O.ObserveError('fieldAfter');
            if TryCloseY(List) then
                O.Observe('closeAfter', 'ok')
            else
                O.ObserveError('closeAfter');
            O.Observe('logAfterClose', Cfg.Take());
            O.Observe('rowsAfterClose', NamesY());
        end;
        Cfg.Quiet();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, lookup handler raises Error before any close, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRow_Lookup_Rows3HandlerError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareDraft(O, 7);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', '');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'I-listy  ; Q-listy OK; C-listy; ');
        O.Expect('rowsAfterClose', 'Y1=start Y9= (2 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, lookup handler OK.Invoke then raises Error, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRow_Lookup_Rows3HandlerOkThenError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareDraft(O, 14);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', '');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Expect('fieldAfter', 'N1');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'I-listy  N1; Q-listy OK; C-listy; ');
        O.Expect('rowsAfterClose', 'Y1=start Y9= Ref=N1 (2 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, lookup handler Cancel.Invoke then raises Error, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRow_Lookup_Rows3HandlerCancelThenError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareDraft(O, 15);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'I-listy  ; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-listy OK; C-listy; ');
        O.Expect('rowsAfterClose', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, lookup handler Close() then raises Error, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRow_Lookup_Rows3HandlerCloseThenError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareDraft(O, 16);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', '');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'I-listy  ; Q-listy OK; C-listy; ');
        O.Expect('rowsAfterClose', 'Y1=start Y9= (2 rows)');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, the List page's OnInsertRecord raises an Error, lookup handler Cancel.Invoke, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowPageInsertRaises_Lookup_HandlerCancel_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'insrec', 'list', 2, 2, false, true, '');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'I-list ; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', '');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, the List page's OnInsertRecord raises an Error, lookup handler returns without closing, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowPageInsertRaises_Lookup_HandlerReturns_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'insrec', 'list', 0, 2, false, true, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; I-list ; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, the List page's OnInsertRecord raises an Error, lookup handler OK.Invoke on the first row, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowPageInsertRaises_Lookup_HandlerOkFirstRow_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'insrec', 'list', 1, 2, false, true, '');
        O.Expect('returned', 'value=C1 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; I-list ; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, the List page's OnInsertRecord raises an Error, lookup handler Close(), then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowPageInsertRaises_Lookup_HandlerClose_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'insrec', 'list', 3, 2, false, true, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; I-list ; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, the table's OnInsert raises an Error (Name FAILINS typed), lookup handler Cancel.Invoke, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowTableInsertRaises_Lookup_HandlerCancel_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 2, 2, false, true, 'FAILINS');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'I-list FAILINS; T-ins R9 FAILINS; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', '');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, the table's OnInsert raises an Error (Name FAILINS typed), lookup handler returns without closing, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowTableInsertRaises_Lookup_HandlerReturns_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 0, 2, false, true, 'FAILINS');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; I-list FAILINS; T-ins R9 FAILINS; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, the table's OnInsert raises an Error (Name FAILINS typed), lookup handler OK.Invoke on the first row, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowTableInsertRaises_Lookup_HandlerOkFirstRow_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 1, 2, false, true, 'FAILINS');
        O.Expect('returned', 'value=C1 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; I-list FAILINS; T-ins R9 FAILINS; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, the table's OnInsert raises an Error (Name FAILINS typed), lookup handler Close(), then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowTableInsertRaises_Lookup_HandlerClose_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 3, 2, false, true, 'FAILINS');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; I-list FAILINS; T-ins R9 FAILINS; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler Cancel.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowErr_HandlerCancelThenError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 15, 2, false, true, '');
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'I-list ; T-ins R9 ; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowQueryCloseError_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 'codes', 0, 2, false, true, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; I-list ; T-ins R9 ; Q-list OK; C-list; | R1=start/ R9=/ (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; I-list ; T-ins R9 ; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler Cancel.Invoke, OnQueryClosePage of the lookup page raises an Error, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowQueryCloseError_Lookup_HandlerCancel_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 'codes', 2, 2, false, true, '');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'I-list ; T-ins R9 ; Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler returns without closing, OnClosePage of the lookup page raises an Error, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowClosePageError_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'close', 'codes', 0, 2, false, true, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; I-list ; T-ins R9 ; Q-list OK; C-list; | R1=start/ R9=/ (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; I-list ; T-ins R9 ; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler Cancel.Invoke, OnClosePage of the lookup page raises an Error, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowClosePageError_Lookup_HandlerCancel_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'close', 'codes', 2, 2, false, true, '');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'I-list ; T-ins R9 ; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler returns without closing, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowClosePageConfirmUnhandled_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'confirm', 'codes', 0, 2, false, true, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; I-list ; T-ins R9 ; Q-list OK; C-list; | R1=start/ R9=/ (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; I-list ; T-ins R9 ; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler Cancel.Invoke, OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowClosePageConfirmUnhandled_Lookup_HandlerCancel_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'confirm', 'codes', 2, 2, false, true, '');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'I-list ; T-ins R9 ; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler returns without closing, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal,CemMessage')]
    procedure ListFieldNewRowQueryCloseError_Lookup_HandlerReturnsMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 'codes', 0, 2, false, true, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; Msg CEM query close error; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; Msg CEM query close error; I-list ; T-ins R9 ; Q-list OK; C-list; | R1=start/ R9=/ (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Msg CEM query close error; I-list ; T-ins R9 ; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler Cancel.Invoke, OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal,CemMessage')]
    procedure ListFieldNewRowQueryCloseError_Lookup_HandlerCancelMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 'codes', 2, 2, false, true, '');
        O.Expect('returned', 'value= | I-list ; T-ins R9 ; Q-codes LookupOK; Msg CEM query close error; Q-codes LookupOK; Msg CEM query close error; | R1=start/ R9=/ (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'I-list ; T-ins R9 ; Q-codes LookupOK; Msg CEM query close error; Q-codes LookupOK; Msg CEM query close error; Q-list OK; C-list; | R1=start/ R9=/ (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-list ; T-ins R9 ; Q-codes LookupOK; Msg CEM query close error; Q-codes LookupOK; Msg CEM query close error; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler returns without closing, OnQueryClosePage of the lookup page returns false always, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowVetoAlways_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'veto', 'codes', 0, 2, false, true, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; I-list ; T-ins R9 ; Q-list OK; C-list; | R1=start/ R9=/ (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; I-list ; T-ins R9 ; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler OK.Invoke on the first row, OnQueryClosePage of the lookup page returns false always, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowVetoAlways_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'veto', 'codes', 1, 2, false, true, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; Q-codes LookupOK; I-list ; T-ins R9 ; Q-list OK; C-list; | R1=start/ R9=/ (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Q-codes LookupOK; I-list ; T-ins R9 ; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler Cancel.Invoke, OnQueryClosePage of the lookup page returns false always, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowVetoAlways_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'veto', 'codes', 2, 2, false, true, '');
        O.Expect('returned', 'value= | I-list ; T-ins R9 ; Q-codes LookupOK; Q-codes LookupOK; | R1=start/ R9=/ (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'I-list ; T-ins R9 ; Q-codes LookupOK; Q-codes LookupOK; Q-list OK; C-list; | R1=start/ R9=/ (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-list ; T-ins R9 ; Q-codes LookupOK; Q-codes LookupOK; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler Close(), OnQueryClosePage of the lookup page returns false always, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowVetoAlways_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'veto', 'codes', 3, 2, false, true, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; I-list ; T-ins R9 ; Q-list OK; C-list; | R1=start/ R9=/ (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; I-list ; T-ins R9 ; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler returns without closing, OnQueryClosePage of the lookup page returns false the first time, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowVetoOnce_Lookup_HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'vetoonce', 'codes', 0, 2, false, true, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; I-list ; T-ins R9 ; Q-list OK; C-list; | R1=start/ R9=/ (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; I-list ; T-ins R9 ; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler OK.Invoke on the first row, OnQueryClosePage of the lookup page returns false the first time, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowVetoOnce_Lookup_HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'vetoonce', 'codes', 1, 2, false, true, '');
        O.Expect('returned', 'value=C1 | Q-codes LookupOK; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; Q-codes LookupOK; C-codes; I-list ; T-ins R9 ; Q-list OK; C-list; | R1=start/ R9=/C1 (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Q-codes LookupOK; C-codes; I-list ; T-ins R9 ; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler Cancel.Invoke, OnQueryClosePage of the lookup page returns false the first time, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowVetoOnce_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'vetoonce', 'codes', 2, 2, false, true, '');
        O.Expect('returned', 'value= | I-list ; T-ins R9 ; Q-codes LookupOK; Q-codes LookupOK; C-codes; | R1=start/ R9=/ (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'I-list ; T-ins R9 ; Q-codes LookupOK; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ R9=/ (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-list ; T-ins R9 ; Q-codes LookupOK; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler Close(), OnQueryClosePage of the lookup page returns false the first time, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowVetoOnce_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'vetoonce', 'codes', 3, 2, false, true, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; I-list ; T-ins R9 ; Q-list OK; C-list; | R1=start/ R9=/ (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; I-list ; T-ins R9 ; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 and the code table unchanged; the field is blank; the list is opened with OpenEdit and the code table holds 2 rows; lookup handler GoToKey C2 then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerPicksC2Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 41, 2, false, false, '');
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 and the code table unchanged; the field is blank; the list is opened with OpenEdit and the code table holds 2 rows; lookup handler GoToKey C2 then returns.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerPicksC2Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 42, 2, false, false, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 and the code table unchanged; the field is blank; the list is opened with OpenEdit and the code table holds 2 rows; lookup handler GoToKey C2 then Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerPicksC2Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 44, 2, false, false, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 and the code table unchanged; the field is blank; the list is opened with OpenEdit and the code table holds 3 rows; lookup handler GoToKey C2 then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows3HandlerPicksC2Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 41, 3, false, false, '');
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 and the code table unchanged; the field is blank; the list is opened with OpenEdit and the code table holds 3 rows; lookup handler GoToKey C2 then returns.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows3HandlerPicksC2Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 42, 3, false, false, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 and the code table unchanged; the field is blank; the list is opened with OpenEdit and the code table holds 3 rows; lookup handler GoToKey C2 then Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows3HandlerPicksC2Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 44, 3, false, false, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 and the code table unchanged; the field is blank; the list is opened with OpenView and the code table holds 2 rows; lookup handler GoToKey C2 then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerPicksC2Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 41, 2, true, false, '');
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 and the code table unchanged; the field is blank; the list is opened with OpenView and the code table holds 2 rows; lookup handler GoToKey C2 then returns.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerPicksC2Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 42, 2, true, false, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 and the code table unchanged; the field is blank; the list is opened with OpenView and the code table holds 2 rows; lookup handler GoToKey C2 then Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerPicksC2Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 44, 2, true, false, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 and the code table unchanged; the field is blank; the list is opened with OpenView and the code table holds 3 rows; lookup handler GoToKey C2 then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerPicksC2Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 41, 3, true, false, '');
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 and the code table unchanged; the field is blank; the list is opened with OpenView and the code table holds 3 rows; lookup handler GoToKey C2 then returns.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerPicksC2Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 42, 3, true, false, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 and the code table unchanged; the field is blank; the list is opened with OpenView and the code table holds 3 rows; lookup handler GoToKey C2 then Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerPicksC2Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 44, 3, true, false, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, the List page's OnInsertRecord raises an Error, lookup handler Cancel.Invoke, the List page stays open when the test method ends (this test observes the call).
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowPageInsertRaisesOpenAtTestEnd_Lookup_HandlerCancel_Write_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainOpen(O, 'insrec', 'list', 2, '');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'I-list ; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, the List page's OnInsertRecord raises an Error, lookup handler Cancel.Invoke, the List page stayed open at the end of the previous test (this test observes what the close at the end of that test ran).
    [Test]
    procedure ListFieldNewRowPageInsertRaisesOpenAtTestEnd_Lookup_HandlerCancel_Read()
    var
        O: Codeunit "Probe Observer";
    begin
        ReadAfterTestEnd(O);
        O.Expect('logAfterTestEnd', 'I-list ; Q-codes LookupOK; C-codes; test ends; ');
        O.Expect('rowsAfterTestEnd', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, the table's OnInsert raises an Error (Name FAILINS typed first), lookup handler Cancel.Invoke, the List page stays open when the test method ends (this test observes the call).
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowTableInsertRaisesOpenAtTestEnd_Lookup_HandlerCancel_Write_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainOpen(O, 'none', 'codes', 2, 'FAILINS');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'I-list FAILINS; T-ins R9 FAILINS; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, the table's OnInsert raises an Error (Name FAILINS typed first), lookup handler Cancel.Invoke, the List page stayed open at the end of the previous test (this test observes what the close at the end of that test ran).
    [Test]
    procedure ListFieldNewRowTableInsertRaisesOpenAtTestEnd_Lookup_HandlerCancel_Read()
    var
        O: Codeunit "Probe Observer";
    begin
        ReadAfterTestEnd(O);
        O.Expect('logAfterTestEnd', 'I-list FAILINS; T-ins R9 FAILINS; Q-codes LookupOK; C-codes; test ends; ');
        O.Expect('rowsAfterTestEnd', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler Close(), OnClosePage of the lookup page calls Confirm and no ConfirmHandler exists, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowClosePageConfirmUnhandled_Lookup_HandlerClose_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'confirm', 'codes', 3, 2, false, true, '');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'I-list ; T-ins R9 ; Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ R9=/ (2 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler Close(), OnQueryClosePage of the lookup page raises an Error, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowQueryCloseError_Lookup_HandlerClose_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 'codes', 3, 2, false, true, '');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'I-list ; T-ins R9 ; Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ R9=/ (2 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed, 2 related rows, plain lookup page, lookup handler Close(), OnQueryClosePage of the lookup page raises an Error and a MessageHandler exists, then the List page is closed with Close().
    [Test]
    [HandlerFunctions('CodesPlainModal,CemMessage')]
    procedure ListFieldNewRowQueryCloseError_Lookup_HandlerCloseMessageHandler_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 'codes', 3, 2, false, true, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; Msg CEM query close error; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; Msg CEM query close error; I-list ; T-ins R9 ; Q-list OK; C-list; | R1=start/ R9=/ (2 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Msg CEM query close error; I-list ; T-ins R9 ; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 then Cancel.Invoke and the code table unchanged; the field is blank; the list is opened with OpenView on an existing row and the code table holds 2 rows.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerPicksC2Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 43, 2, true, false, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 then Cancel.Invoke and the code table unchanged; the field is blank; the list is opened with OpenView on an existing row and the code table holds 3 rows.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerPicksC2Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 43, 3, true, false, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 then Cancel.Invoke and the code table unchanged; the field is blank; the list is opened with OpenEdit on an existing row and the code table holds 2 rows.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerPicksC2Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 43, 2, false, false, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler GoToKey C2 then Cancel.Invoke and the code table unchanged; the field is blank; the list is opened with OpenEdit on an existing row and the code table holds 3 rows.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows3HandlerPicksC2Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 43, 3, false, false, '');
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;


    [ModalPageHandler]
    procedure CodesPlainModal(var P: TestPage "CEM Codes")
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
            7:
                Error('CEM handler error');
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
            41:
                begin
                    P.GoToKey('C2');
                    P.OK().Invoke();
                end;
            42:
                P.GoToKey('C2');
            43:
                begin
                    P.GoToKey('C2');
                    P.Cancel().Invoke();
                end;
            44:
                begin
                    P.GoToKey('C2');
                    P.Close();
                end;
        end;
    end;

    [ModalPageHandler]
    procedure CodesNModal(var P: TestPage "CEM Codes N")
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
            7:
                Error('CEM handler error');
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
        end;
    end;

    [MessageHandler]
    procedure CemMessage(Message: Text[1024])
    begin
        Cfg.Add('Msg ' + Message);
    end;
}
