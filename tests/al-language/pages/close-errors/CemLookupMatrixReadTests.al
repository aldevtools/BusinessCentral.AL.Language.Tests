// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the CEM fixtures of CemFixtures.al
// Area: the handler of a TableRelation lookup on the plain lookup page "CEM Codes" from the stored row R1 of "CEM List" (field blank), opened with OpenEdit or OpenView, 2 or 3 code rows. The handler
//   reads the field Description after GoToKey (the Description of the code rows is 'first' and 'second', or blank), reads Description and Code in both orders, goes to C1 and reads Code, changes C2 before or
//   after GoToKey, goes to C2 twice, and raises errors (the handler, OnQueryClosePage, OnClosePage, an unhandled Confirm) after GoToKey and OK or Cancel. Each test states its cell in the CLAIM line
//   and asserts: 'returned' (written only when the call came back: the field value, the log so far, the rows, the code table), 'closed' (the same after the List page was closed with Close()), 'end|text'
//   and 'end|code' (CEM_NO_ERROR when the call came back; the text of BC's own errors is not asserted, it is localized), 'log', 'rows' and, after an error, 'fieldAfter', 'closeAfter',
//   'logAfterClose' and 'rowsAfterClose'. In the log 'Q-codes' is OnQueryClosePage of the lookup page with the close action it saw, 'goto=' the Boolean GoToKey gave, 'desc' and 'code' what reading the
//   field of the current row gave (the value, or the error code).
// Facts: after GoToKey on the plain page (OpenEdit and OpenView, 2 and 3 rows, the Description of the rows 'first' and 'second' or blank) reading any field of the current row raises TestFieldNotFound
//   every time: the Description, the field Code (after GoToKey C2 and after GoToKey C1), the Description and then Code, Code and then the Description. The call is otherwise as without the read: GoToKey
//   gives true, OK writes the row GoToKey went to (stored at the List close), a return writes nothing (the page is asked once with LookupOK, the List Close() then logs Q-list OK; C-list). A modify or a
//   delete of C2 before GoToKey, and a second GoToKey C2, change nothing for a return. Delete C2 before GoToKey C2, read the Description, OK ends TestValidation and the List Close() then runs no trigger
//   and stores nothing; so does GoToKey C2, delete C2, GoToKey C2 again, OK. Errors after GoToKey: an error of the handler after OK ends TestWrapped:Dialog and the field holds C2, stored at the List
//   close; an error of OnQueryClosePage after Cancel (OpenEdit, 2 rows) or OK (OpenView, 3 rows) ends TestWrapped:MissingUIHandler after one ask with LookupOK and a blank field; an error of
//   OnClosePage and an unhandled Confirm there end TestWrapped with a blank field; the List Close() then comes back.
//   A read that the handler does not catch ends the lookup with TestFieldNotFound (the handler stops, OnQueryClosePage is asked once with LookupOK, the field stays blank, the List Close() comes back) after GoToKey C2
//   (the Description, the field Code) and after GoToKey C1 (Code), OpenEdit over 2 rows and OpenView over 2 and 3 rows. GoToKey C2, delete C2, OK ends TestValidation and the next List Close() runs no
//   trigger, as for a delete before GoToKey; GoToKey C2, OK, delete C2 afterwards writes C2 (stored at the List close, no validation). Modify C2, GoToKey C2, Cancel leaves the field blank (asked once, LookupOK).
// local object: none of its own
// BC versions: measured on 29.0 (two observe runs); 27.5 and 28.5 by CI
// File: Lookup of a TableRelation field: reads of other controls after GoToKey, changes around GoToKey, and the errors of a handler that went through GoToKey (al-runner issue 10499).

codeunit 99757 "CEM Lookup Matrix Read Tests"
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
    local procedure TryReadCode(var P: TestPage "CEM Codes"; var Result: Text)
    begin
        Result := P."Code".Value();
    end;

    [TryFunction]
    local procedure TryReadDescription(var P: TestPage "CEM Codes"; var Result: Text)
    begin
        Result := P.Description.Value();
    end;

    // What reading a field of the current row of the lookup page gave: the value, or the error code.
    local procedure ReadCode(var P: TestPage "CEM Codes")
    var
        Current: Text;
    begin
        if TryReadCode(P, Current) then
            Cfg.Add('code=' + Current)
        else begin
            Cfg.Add('code read ' + GetLastErrorCode());
            ClearLastError();
        end;
    end;

    local procedure ReadDescription(var P: TestPage "CEM Codes")
    var
        Current: Text;
    begin
        if TryReadDescription(P, Current) then
            Cfg.Add('desc=' + Current)
        else begin
            Cfg.Add('desc read ' + GetLastErrorCode());
            ClearLastError();
        end;
    end;

    // The stored row R1 (field blank) of a list opened with OpenEdit or OpenView; Rows: 2 or 3 code rows; BlankDescription: the Description of every code row is blank. After an error the field is read, the
    // List page is closed again, then the log and the rows are read.
    local procedure LookupPlain(var O: Codeunit "Probe Observer"; Source: Text; Scope: Text; Mode: Integer; Rows: Integer; View: Boolean; BlankDescription: Boolean)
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
        end;
        if BlankDescription then
            if CodeRec.FindSet() then
                repeat
                    CodeRec.Description := '';
                    CodeRec.Modify();
                until CodeRec.Next() = 0;
        Commit();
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

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows with a blank Description, the handler goes to C2 with GoToKey, reads the Description, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2BlankDescriptionHandlerGoToC2ReadDescription_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 101, 2, false, true);
        O.Expect('returned', 'value=C2 | goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1= C2=');
        O.Expect('closed', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1= C2=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1= C2=');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the Description, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2ReadDescription_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 101, 2, false, false);
        O.Expect('returned', 'value=C2 | goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the Description, then returns.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2ReadDescription_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 102, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the field Code, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1ReadCode_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 103, 2, false, false);
        O.Expect('returned', 'value=C1 | goto=Yes; code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows with a blank Description, the handler goes to C2 with GoToKey, reads the Description, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListFieldOpenView_Lookup_Rows3BlankDescriptionHandlerGoToC2ReadDescription_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 101, 3, true, true);
        O.Expect('returned', 'value=C2 | goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1= C2= C3=');
        O.Expect('closed', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1= C2= C3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1= C2= C3=');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the Description, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerGoToC2ReadDescription_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 101, 3, true, false);
        O.Expect('returned', 'value=C2 | goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the field Code, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerGoToC1ReadCode_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 103, 3, true, false);
        O.Expect('returned', 'value=C1 | goto=Yes; code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the Description, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerGoToC2ReadDescription_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 101, 2, true, false);
        O.Expect('returned', 'value=C2 | goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the Description, then returns.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerGoToC2ReadDescription_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 102, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler deletes C2, goes to C2 with GoToKey, reads the Description, then returns.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerDeleteC2GoToC2ReadDescription_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 111, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first');
        O.Expect('closed', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler deletes C2, goes to C2 with GoToKey, reads the Description, goes to C2 again, then returns.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerDeleteC2GoToC2ReadDescriptionGoToC2Again_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 112, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; desc read TestFieldNotFound; goto again=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first');
        O.Expect('closed', 'goto=Yes; desc read TestFieldNotFound; goto again=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; desc read TestFieldNotFound; goto again=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler modifies C2, goes to C2 with GoToKey, reads the Description, then returns.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerModifyC2GoToC2ReadDescription_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 113, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('closed', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler deletes C2, goes to C2 with GoToKey, reads the Description, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerDeleteC2GoToC2ReadDescription_Ok_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 114, 2, false, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'goto=Yes; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', '');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, deletes C2, goes to C2 again, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2DeleteC2GoToC2Again_Ok_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 115, 2, false, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', '');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the Description, then the field Code, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2ReadDescriptionThenCode_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 121, 2, false, false);
        O.Expect('returned', 'value=C2 | goto=Yes; desc read TestFieldNotFound; code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; desc read TestFieldNotFound; code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; desc read TestFieldNotFound; code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the field Code, then the Description, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2ReadCodeThenDescription_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 122, 2, false, false);
        O.Expect('returned', 'value=C2 | goto=Yes; code read TestFieldNotFound; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; code read TestFieldNotFound; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; code read TestFieldNotFound; desc read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, raises an error after OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2Ok_ThenError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 131, 2, false, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('fieldAfter', 'C2');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey and cancels, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2Cancel_QueryCloseError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 'codes', 132, 2, false, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey and cancels, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2Cancel_ClosePageError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'close', 'codes', 132, 2, false, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey and cancels, OnClosePage of the lookup page asks a Confirm no handler takes.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2Cancel_ClosePageConfirmUnhandled_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'confirm', 'codes', 132, 2, false, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C2 with GoToKey, raises an error after OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerGoToC2Ok_ThenError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 131, 3, true, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('fieldAfter', 'C2');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C2 with GoToKey and invokes OK, OnQueryClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerGoToC2Ok_QueryCloseError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 'codes', 133, 3, true, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C2 with GoToKey and invokes OK, OnClosePage of the lookup page raises an Error.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerGoToC2Ok_ClosePageError_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'close', 'codes', 133, 3, true, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C2 with GoToKey and invokes OK, OnClosePage of the lookup page asks a Confirm no handler takes.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerGoToC2Ok_ClosePageConfirmUnhandled_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'confirm', 'codes', 133, 3, true, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows with a blank Description, the handler goes to C2 with GoToKey and reads the Description without catching an error (the handler raises its own error when it is blank), then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2BlankDescriptionHandlerGoToC2ReadDescriptionUncaught_Ok_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 141, 2, false, true);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestFieldNotFound');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1= C2=');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows with a blank Description, the handler goes to C2 with GoToKey and reads the Description without catching an error (the handler raises its own error when it is blank), then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListFieldOpenView_Lookup_Rows3BlankDescriptionHandlerGoToC2ReadDescriptionUncaught_Ok_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 141, 3, true, true);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestFieldNotFound');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1= C2= C3=');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C2 with GoToKey and reads the Description without catching an error, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerGoToC2ReadDescriptionUncaught_Ok_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 141, 2, true, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestFieldNotFound');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey and reads the field Code without catching an error, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1ReadCodeUncaught_Ok_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 142, 2, false, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestFieldNotFound');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C1 with GoToKey and reads the field Code without catching an error, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerGoToC1ReadCodeUncaught_Ok_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 142, 3, true, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestFieldNotFound');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey and reads the field Code without catching an error, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2ReadCodeUncaught_Ok_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 143, 2, false, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestFieldNotFound');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler modifies C2, goes to C2 with GoToKey, then cancels.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerModifyC2GoToC2_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 144, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, deletes C2, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2DeleteC2_Ok_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 145, 2, false, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', '');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C2 with GoToKey, deletes C2, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows3HandlerGoToC2DeleteC2_Ok_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 145, 3, false, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', '');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, invokes OK, then deletes C2.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2Ok_ThenDeleteC2_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 146, 2, false, false);
        O.Expect('returned', 'value=C2 | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C2 with GoToKey, invokes OK, then deletes C2.
    [Test]
    [HandlerFunctions('CodesReadModal')]
    procedure ListField_Lookup_Rows3HandlerGoToC2Ok_ThenDeleteC2_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 146, 3, false, false);
        O.Expect('returned', 'value=C2 | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C3=third');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // Modes: 101 go to C2, read the Description, OK; 102 the same, then return; 103 go to C1, read the field Code, OK; 111 delete C2, go to C2, read the Description, return; 112 the same, go to C2 again; 113 modify C2
    // instead of the delete; 114 delete C2, go to C2, read the Description, OK; 115 go to C2, delete C2, go to C2 again, OK; 121 go to C2, read the Description, then Code, OK; 122 Code, then Description, OK;
    // 131 go to C2, OK, then an error; 132 go to C2, Cancel; 133 go to C2, OK; 141 go to C2, read the Description uncaught, OK; 142 go to C1, read Code uncaught, OK; 143 go to C2, read Code uncaught, OK; 144 modify C2,
    // go to C2, Cancel; 145 go to C2, delete C2, OK; 146 go to C2, OK, delete C2.
    [ModalPageHandler]
    procedure CodesReadModal(var P: TestPage "CEM Codes")
    var
        CodeRec: Record "CEM Code";
        Found: Boolean;
    begin
        case Cfg.Mode() of
            101, 102:
                begin
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    ReadDescription(P);
                    if Cfg.Mode() = 101 then
                        P.OK().Invoke();
                end;
            103:
                begin
                    Found := P.GoToKey('C1');
                    Cfg.Add('goto=' + Format(Found));
                    ReadCode(P);
                    P.OK().Invoke();
                end;
            111 .. 114:
                begin
                    CodeRec.Get('C2');
                    if Cfg.Mode() = 113 then begin
                        CodeRec.Description := 'changed';
                        CodeRec.Modify();
                    end else
                        CodeRec.Delete();
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    ReadDescription(P);
                    if Cfg.Mode() = 112 then begin
                        Found := P.GoToKey('C2');
                        Cfg.Add('goto again=' + Format(Found));
                    end;
                    if Cfg.Mode() = 114 then
                        P.OK().Invoke();
                end;
            115:
                begin
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    CodeRec.Get('C2');
                    CodeRec.Delete();
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto again=' + Format(Found));
                    P.OK().Invoke();
                end;
            121, 122:
                begin
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    if Cfg.Mode() = 121 then begin
                        ReadDescription(P);
                        ReadCode(P);
                    end else begin
                        ReadCode(P);
                        ReadDescription(P);
                    end;
                    P.OK().Invoke();
                end;
            131:
                begin
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    P.OK().Invoke();
                    Error('CEM handler error');
                end;
            132:
                begin
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    P.Cancel().Invoke();
                end;
            141:
                begin
                    Found := P.GoToKey('C2');
                    if P.Description.Value() = '' then
                        Error('CEM blank');
                    P.OK().Invoke();
                end;
            142:
                begin
                    Found := P.GoToKey('C1');
                    if P."Code".Value() = '' then
                        Error('CEM blank');
                    P.OK().Invoke();
                end;
            143:
                begin
                    Found := P.GoToKey('C2');
                    if P."Code".Value() = '' then
                        Error('CEM blank');
                    P.OK().Invoke();
                end;
            144:
                begin
                    CodeRec.Get('C2');
                    CodeRec.Description := 'changed';
                    CodeRec.Modify();
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    P.Cancel().Invoke();
                end;
            145:
                begin
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    CodeRec.Get('C2');
                    CodeRec.Delete();
                    P.OK().Invoke();
                end;
            146:
                begin
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    P.OK().Invoke();
                    CodeRec.Get('C2');
                    CodeRec.Delete();
                end;
            133:
                begin
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    P.OK().Invoke();
                end;
        end;
    end;
}
