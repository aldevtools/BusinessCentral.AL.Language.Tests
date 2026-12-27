// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the CEM fixtures of CemFixtures.al
// Area: the handler of a TableRelation lookup on the plain lookup page "CEM Codes" from the stored row R1 of "CEM List" (field blank), opened with OpenEdit or OpenView, 2 or 3 code rows.
// Facts: the handler reads the field Code or the Description of the lookup page, without GoToKey, after GoToKey C1 and after GoToKey C2, on all four plain blank cells (OpenEdit over 2 and 3 rows, OpenView over 2 and 3 rows), and ends with a return, OK, Cancel or Close(): the read raises TestFieldNotFound in every one of the 96 cells, with or without GoToKey, and the call is otherwise as without the read: OK writes the row the page stands on (C1 without GoToKey or after GoToKey C1, C2 after GoToKey C2, stored at the List close), a return, Cancel and Close() write nothing, the page is asked once with LookupOK, the List Close() then logs Q-list OK; C-list. GoToKey C1 without a read and then a return, OK, Cancel or Close() behaves as the same on every cell (OK writes C1). Modify C2, GoToKey C2, Cancel: the field stays blank, asked once with LookupOK, on OpenEdit over 3 rows and OpenView over 2 and 3 rows. GoToKey calls: a key that is no row gives false and leaves the page where it was (a lower case c2 is no row; the integer 2 raises TestRowNotFound and leaves it); the row the page stands on after any number of GoToKey calls is the last row hit, the first row when none hit; every pair of two calls (C1, C2, a missing key) ended with a return or OK behaves like one call to that row; two calls to C1 ended with Close(), Cancel, an error (TestWrapped:Dialog, the field blank, the List Close() comes back) or a veto behave like two calls to C2 (cells of CemLookupMatrixReadTests.al). A miss before GoToKey C2 with C2 deleted, then OK ends TestValidation and the List Close() then runs no trigger.
// local object: none of its own
// BC versions: measured on 29.0 (two observe runs); 27.5 and 28.5 by CI
// File: Lookup of a TableRelation field: reads of each field of the lookup page after GoToKey or without it, ended four ways, and repeated, missed and changed GoToKey sequences (al-runner issue 10499).

codeunit 99758 "CEM Lookup Read Matrix Tests"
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

    [TryFunction]
    local procedure TryGoToInteger(var P: TestPage "CEM Codes"; Number: Integer)
    begin
        P.GoToKey(Number);
    end;

    local procedure PairKey(Index: Integer): Text
    begin
        case Index of
            0:
                exit('C1');
            1:
                exit('C2');
        end;
        exit('C9');
    end;

    local procedure ReadField(var P: TestPage "CEM Codes"; Field: Text)
    var
        Current: Text;
        Ok: Boolean;
    begin
        if Field = 'Code' then
            Ok := TryReadCode(P, Current)
        else
            Ok := TryReadDescription(P, Current);
        if Ok then
            Cfg.Add(Field + '=' + Current)
        else begin
            Cfg.Add(Field + ' read ' + GetLastErrorCode());
            ClearLastError();
        end;
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler does not call GoToKey, reads the field Code of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadCodeNoGoTo_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 200, 2, false, false);
        O.Expect('returned', 'value= | Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler does not call GoToKey, reads the field Code of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadCodeNoGoTo_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 201, 2, false, false);
        O.Expect('returned', 'value=C1 | Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler does not call GoToKey, reads the field Code of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadCodeNoGoTo_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 202, 2, false, false);
        O.Expect('returned', 'value= | Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler does not call GoToKey, reads the field Code of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadCodeNoGoTo_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 203, 2, false, false);
        O.Expect('returned', 'value= | Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the field Code of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadCodeGoToC1_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 210, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the field Code of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadCodeGoToC1_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 211, 2, false, false);
        O.Expect('returned', 'value=C1 | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the field Code of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadCodeGoToC1_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 212, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the field Code of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadCodeGoToC1_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 213, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the field Code of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadCodeGoToC2_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 220, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the field Code of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadCodeGoToC2_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 221, 2, false, false);
        O.Expect('returned', 'value=C2 | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the field Code of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadCodeGoToC2_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 222, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the field Code of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadCodeGoToC2_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 223, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler does not call GoToKey, reads the Description of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadDescriptionNoGoTo_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 240, 2, false, false);
        O.Expect('returned', 'value= | Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler does not call GoToKey, reads the Description of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadDescriptionNoGoTo_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 241, 2, false, false);
        O.Expect('returned', 'value=C1 | Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler does not call GoToKey, reads the Description of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadDescriptionNoGoTo_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 242, 2, false, false);
        O.Expect('returned', 'value= | Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler does not call GoToKey, reads the Description of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadDescriptionNoGoTo_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 243, 2, false, false);
        O.Expect('returned', 'value= | Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the Description of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadDescriptionGoToC1_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 250, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the Description of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadDescriptionGoToC1_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 251, 2, false, false);
        O.Expect('returned', 'value=C1 | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the Description of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadDescriptionGoToC1_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 252, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the Description of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadDescriptionGoToC1_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 253, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the Description of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadDescriptionGoToC2_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 260, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the Description of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadDescriptionGoToC2_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 261, 2, false, false);
        O.Expect('returned', 'value=C2 | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the Description of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadDescriptionGoToC2_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 262, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the Description of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerReadDescriptionGoToC2_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 263, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler does not call GoToKey, reads the field Code of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadCodeNoGoTo_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 200, 3, false, false);
        O.Expect('returned', 'value= | Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler does not call GoToKey, reads the field Code of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadCodeNoGoTo_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 201, 3, false, false);
        O.Expect('returned', 'value=C1 | Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler does not call GoToKey, reads the field Code of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadCodeNoGoTo_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 202, 3, false, false);
        O.Expect('returned', 'value= | Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler does not call GoToKey, reads the field Code of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadCodeNoGoTo_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 203, 3, false, false);
        O.Expect('returned', 'value= | Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the field Code of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadCodeGoToC1_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 210, 3, false, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the field Code of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadCodeGoToC1_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 211, 3, false, false);
        O.Expect('returned', 'value=C1 | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the field Code of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadCodeGoToC1_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 212, 3, false, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the field Code of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadCodeGoToC1_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 213, 3, false, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the field Code of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadCodeGoToC2_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 220, 3, false, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the field Code of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadCodeGoToC2_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 221, 3, false, false);
        O.Expect('returned', 'value=C2 | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the field Code of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadCodeGoToC2_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 222, 3, false, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the field Code of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadCodeGoToC2_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 223, 3, false, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler does not call GoToKey, reads the Description of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadDescriptionNoGoTo_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 240, 3, false, false);
        O.Expect('returned', 'value= | Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler does not call GoToKey, reads the Description of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadDescriptionNoGoTo_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 241, 3, false, false);
        O.Expect('returned', 'value=C1 | Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler does not call GoToKey, reads the Description of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadDescriptionNoGoTo_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 242, 3, false, false);
        O.Expect('returned', 'value= | Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler does not call GoToKey, reads the Description of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadDescriptionNoGoTo_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 243, 3, false, false);
        O.Expect('returned', 'value= | Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the Description of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadDescriptionGoToC1_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 250, 3, false, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the Description of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadDescriptionGoToC1_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 251, 3, false, false);
        O.Expect('returned', 'value=C1 | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the Description of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadDescriptionGoToC1_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 252, 3, false, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the Description of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadDescriptionGoToC1_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 253, 3, false, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the Description of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadDescriptionGoToC2_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 260, 3, false, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the Description of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadDescriptionGoToC2_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 261, 3, false, false);
        O.Expect('returned', 'value=C2 | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the Description of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadDescriptionGoToC2_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 262, 3, false, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the Description of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerReadDescriptionGoToC2_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 263, 3, false, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler does not call GoToKey, reads the field Code of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadCodeNoGoTo_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 200, 2, true, false);
        O.Expect('returned', 'value= | Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler does not call GoToKey, reads the field Code of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadCodeNoGoTo_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 201, 2, true, false);
        O.Expect('returned', 'value=C1 | Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler does not call GoToKey, reads the field Code of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadCodeNoGoTo_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 202, 2, true, false);
        O.Expect('returned', 'value= | Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler does not call GoToKey, reads the field Code of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadCodeNoGoTo_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 203, 2, true, false);
        O.Expect('returned', 'value= | Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the field Code of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadCodeGoToC1_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 210, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the field Code of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadCodeGoToC1_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 211, 2, true, false);
        O.Expect('returned', 'value=C1 | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the field Code of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadCodeGoToC1_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 212, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the field Code of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadCodeGoToC1_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 213, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the field Code of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadCodeGoToC2_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 220, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the field Code of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadCodeGoToC2_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 221, 2, true, false);
        O.Expect('returned', 'value=C2 | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the field Code of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadCodeGoToC2_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 222, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the field Code of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadCodeGoToC2_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 223, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler does not call GoToKey, reads the Description of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadDescriptionNoGoTo_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 240, 2, true, false);
        O.Expect('returned', 'value= | Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler does not call GoToKey, reads the Description of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadDescriptionNoGoTo_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 241, 2, true, false);
        O.Expect('returned', 'value=C1 | Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler does not call GoToKey, reads the Description of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadDescriptionNoGoTo_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 242, 2, true, false);
        O.Expect('returned', 'value= | Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler does not call GoToKey, reads the Description of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadDescriptionNoGoTo_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 243, 2, true, false);
        O.Expect('returned', 'value= | Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the Description of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadDescriptionGoToC1_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 250, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the Description of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadDescriptionGoToC1_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 251, 2, true, false);
        O.Expect('returned', 'value=C1 | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the Description of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadDescriptionGoToC1_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 252, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C1 with GoToKey, reads the Description of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadDescriptionGoToC1_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 253, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the Description of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadDescriptionGoToC2_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 260, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the Description of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadDescriptionGoToC2_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 261, 2, true, false);
        O.Expect('returned', 'value=C2 | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the Description of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadDescriptionGoToC2_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 262, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C2 with GoToKey, reads the Description of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerReadDescriptionGoToC2_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 263, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler does not call GoToKey, reads the field Code of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadCodeNoGoTo_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 200, 3, true, false);
        O.Expect('returned', 'value= | Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler does not call GoToKey, reads the field Code of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadCodeNoGoTo_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 201, 3, true, false);
        O.Expect('returned', 'value=C1 | Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler does not call GoToKey, reads the field Code of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadCodeNoGoTo_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 202, 3, true, false);
        O.Expect('returned', 'value= | Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler does not call GoToKey, reads the field Code of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadCodeNoGoTo_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 203, 3, true, false);
        O.Expect('returned', 'value= | Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the field Code of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadCodeGoToC1_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 210, 3, true, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the field Code of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadCodeGoToC1_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 211, 3, true, false);
        O.Expect('returned', 'value=C1 | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the field Code of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadCodeGoToC1_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 212, 3, true, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the field Code of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadCodeGoToC1_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 213, 3, true, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the field Code of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadCodeGoToC2_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 220, 3, true, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the field Code of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadCodeGoToC2_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 221, 3, true, false);
        O.Expect('returned', 'value=C2 | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the field Code of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadCodeGoToC2_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 222, 3, true, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the field Code of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadCodeGoToC2_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 223, 3, true, false);
        O.Expect('returned', 'value= | goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Code read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler does not call GoToKey, reads the Description of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadDescriptionNoGoTo_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 240, 3, true, false);
        O.Expect('returned', 'value= | Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler does not call GoToKey, reads the Description of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadDescriptionNoGoTo_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 241, 3, true, false);
        O.Expect('returned', 'value=C1 | Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler does not call GoToKey, reads the Description of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadDescriptionNoGoTo_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 242, 3, true, false);
        O.Expect('returned', 'value= | Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler does not call GoToKey, reads the Description of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadDescriptionNoGoTo_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 243, 3, true, false);
        O.Expect('returned', 'value= | Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the Description of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadDescriptionGoToC1_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 250, 3, true, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the Description of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadDescriptionGoToC1_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 251, 3, true, false);
        O.Expect('returned', 'value=C1 | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the Description of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadDescriptionGoToC1_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 252, 3, true, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C1 with GoToKey, reads the Description of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadDescriptionGoToC1_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 253, 3, true, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the Description of the current row, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadDescriptionGoToC2_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 260, 3, true, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the Description of the current row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadDescriptionGoToC2_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 261, 3, true, false);
        O.Expect('returned', 'value=C2 | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the Description of the current row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadDescriptionGoToC2_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 262, 3, true, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C2 with GoToKey, reads the Description of the current row, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerReadDescriptionGoToC2_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 263, 3, true, false);
        O.Expect('returned', 'value= | goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Description read TestFieldNotFound; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler modifies C2, goes to C2 with GoToKey, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerModifyC2GoToC2_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 301, 3, false, false);
        O.Expect('returned', 'value= | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler modifies C2, goes to C2 with GoToKey, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerModifyC2GoToC2_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 301, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler modifies C2, goes to C2 with GoToKey, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerModifyC2GoToC2_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 301, 3, true, false);
        O.Expect('returned', 'value= | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler deletes C2, calls GoToKey with a key that is no row (C9), goes to C2 with GoToKey, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerMissThenGoToC2DeletedC2_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 311, 2, false, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'goto miss=No; goto=Yes; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', '');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler deletes C2, calls GoToKey with a key that is no row (C9), goes to C2 with GoToKey, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerMissThenGoToC2DeletedC2_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 312, 2, false, false);
        O.Expect('returned', 'value= | goto miss=No; goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first');
        O.Expect('closed', 'goto miss=No; goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto miss=No; goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with a key that is no row (C9), goes to C2 with GoToKey, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerMissThenGoToC2_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 313, 2, false, false);
        O.Expect('returned', 'value=C2 | goto miss=No; goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto miss=No; goto=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto miss=No; goto=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with a key that is no row (C9), goes to C2 with GoToKey, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerMissThenGoToC2_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 314, 2, false, false);
        O.Expect('returned', 'value= | goto miss=No; goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto miss=No; goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto miss=No; goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, then GoToKey with the lowercase key c9x, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2ThenLowercaseKey_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 315, 2, false, false);
        O.Expect('returned', 'value=C2 | goto=Yes; goto miss=No; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; goto miss=No; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; goto miss=No; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, then GoToKey with a key that is no row (C9), then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2ThenMiss_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 316, 2, false, false);
        O.Expect('returned', 'value=C2 | goto=Yes; goto miss=No; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; goto miss=No; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; goto miss=No; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey twice, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1Twice_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 317, 2, false, false);
        O.Expect('returned', 'value=C1 | goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey twice, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1Twice_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 318, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey twice, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2Twice_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 319, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey twice, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2Twice_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 320, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey twice, then raises an error.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2Twice_Error_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 321, 2, false, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey twice, then returns, OnQueryClosePage refuses the close every time.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2Twice_Returns_Veto_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'veto', 'codes', 322, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; goto again=Yes; Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; goto again=Yes; Q-codes LookupOK; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; goto again=Yes; Q-codes LookupOK; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey twice, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2Twice_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 323, 2, false, false);
        O.Expect('returned', 'value=C2 | goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, then to C1 with GoToKey, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2ThenC1_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 324, 2, false, false);
        O.Expect('returned', 'value=C1 | goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to the key c2 (lower case) with GoToKey, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToLowercaseC2_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 325, 2, false, false);
        O.Expect('returned', 'value=C1 | goto=No; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=No; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=No; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, then to the key c2 (lower case), then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2ThenLowercaseC2_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 326, 2, false, false);
        O.Expect('returned', 'value=C2 | goto=Yes; goto lower=No; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; goto lower=No; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; goto lower=No; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C2 with GoToKey, then calls GoToKey with the integer 2 (a key of the wrong type), then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2ThenIntegerKey_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 327, 2, false, false);
        O.Expect('returned', 'value=C2 | goto=Yes; goto integer TestRowNotFound; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; goto integer TestRowNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; goto integer TestRowNotFound; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C1, then GoToKey with C1, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1ThenGoToC1_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 340, 2, false, false);
        O.Expect('returned', 'value=C1 | goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C1, then GoToKey with C1, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1ThenGoToC1_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 380, 2, false, false);
        O.Expect('returned', 'value= | goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C1, then GoToKey with C2, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1ThenGoToC2_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 341, 2, false, false);
        O.Expect('returned', 'value=C2 | goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C1, then GoToKey with C2, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1ThenGoToC2_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 381, 2, false, false);
        O.Expect('returned', 'value= | goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C1, then GoToKey with C9 (no row), then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1ThenGoToMiss_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 342, 2, false, false);
        O.Expect('returned', 'value=C1 | goto 1=Yes; goto 2=No; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=Yes; goto 2=No; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=Yes; goto 2=No; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C1, then GoToKey with C9 (no row), then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1ThenGoToMiss_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 382, 2, false, false);
        O.Expect('returned', 'value= | goto 1=Yes; goto 2=No; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=Yes; goto 2=No; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=Yes; goto 2=No; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C2, then GoToKey with C1, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2ThenGoToC1_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 343, 2, false, false);
        O.Expect('returned', 'value=C1 | goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C2, then GoToKey with C1, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2ThenGoToC1_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 383, 2, false, false);
        O.Expect('returned', 'value= | goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C2, then GoToKey with C2, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2ThenGoToC2_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 344, 2, false, false);
        O.Expect('returned', 'value=C2 | goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C2, then GoToKey with C2, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2ThenGoToC2_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 384, 2, false, false);
        O.Expect('returned', 'value= | goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=Yes; goto 2=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C2, then GoToKey with C9 (no row), then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2ThenGoToMiss_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 345, 2, false, false);
        O.Expect('returned', 'value=C2 | goto 1=Yes; goto 2=No; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=Yes; goto 2=No; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=Yes; goto 2=No; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C2, then GoToKey with C9 (no row), then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC2ThenGoToMiss_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 385, 2, false, false);
        O.Expect('returned', 'value= | goto 1=Yes; goto 2=No; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=Yes; goto 2=No; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=Yes; goto 2=No; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C9, then GoToKey with C1, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToMissThenGoToC1_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 346, 2, false, false);
        O.Expect('returned', 'value=C1 | goto 1=No; goto 2=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=No; goto 2=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=No; goto 2=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C9, then GoToKey with C1, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToMissThenGoToC1_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 386, 2, false, false);
        O.Expect('returned', 'value= | goto 1=No; goto 2=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=No; goto 2=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=No; goto 2=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C9, then GoToKey with C2, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToMissThenGoToC2_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 347, 2, false, false);
        O.Expect('returned', 'value=C2 | goto 1=No; goto 2=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=No; goto 2=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=No; goto 2=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C9, then GoToKey with C2, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToMissThenGoToC2_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 387, 2, false, false);
        O.Expect('returned', 'value= | goto 1=No; goto 2=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=No; goto 2=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=No; goto 2=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C9, then GoToKey with C9 (no row), then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToMissThenGoToMiss_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 348, 2, false, false);
        O.Expect('returned', 'value=C1 | goto 1=No; goto 2=No; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=No; goto 2=No; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=No; goto 2=No; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with C9, then GoToKey with C9 (no row), then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToMissThenGoToMiss_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 388, 2, false, false);
        O.Expect('returned', 'value= | goto 1=No; goto 2=No; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto 1=No; goto 2=No; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto 1=No; goto 2=No; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey twice, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1Twice_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 360, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey twice, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1Twice_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 361, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey twice, then raises an error.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1Twice_Error_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 362, 2, false, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'goto=Yes; goto again=Yes; Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('fieldAfter', '');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-list OK; C-list; ');
        O.Expect('rowsAfterClose', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey twice, then returns, OnQueryClosePage refuses the close every time.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1Twice_Returns_Veto_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'veto', 'codes', 363, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; goto again=Yes; Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; goto again=Yes; Q-codes LookupOK; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; goto again=Yes; Q-codes LookupOK; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with a key that is no row (C9), then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToMiss_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 370, 2, false, false);
        O.Expect('returned', 'value=C1 | goto miss=No; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto miss=No; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto miss=No; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler calls GoToKey with a key that is no row (C9), then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToMiss_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 371, 2, false, false);
        O.Expect('returned', 'value= | goto miss=No; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto miss=No; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto miss=No; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey and reads nothing, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 400, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey and reads nothing, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 401, 2, false, false);
        O.Expect('returned', 'value=C1 | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey and reads nothing, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 402, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 2 rows, the handler goes to C1 with GoToKey and reads nothing, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows2HandlerGoToC1_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 403, 2, false, false);
        O.Expect('returned', 'value= | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C1 with GoToKey and reads nothing, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerGoToC1_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 400, 3, false, false);
        O.Expect('returned', 'value= | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C1 with GoToKey and reads nothing, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerGoToC1_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 401, 3, false, false);
        O.Expect('returned', 'value=C1 | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C1 with GoToKey and reads nothing, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerGoToC1_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 402, 3, false, false);
        O.Expect('returned', 'value= | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListField: plain lookup page from a stored row (field blank) of a list opened with OpenEdit, the code table holds 3 rows, the handler goes to C1 with GoToKey and reads nothing, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListField_Lookup_Rows3HandlerGoToC1_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 403, 3, false, false);
        O.Expect('returned', 'value= | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C1 with GoToKey and reads nothing, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerGoToC1_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 400, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C1 with GoToKey and reads nothing, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerGoToC1_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 401, 2, true, false);
        O.Expect('returned', 'value=C1 | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C1 with GoToKey and reads nothing, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerGoToC1_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 402, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 2 rows, the handler goes to C1 with GoToKey and reads nothing, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerGoToC1_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 403, 2, true, false);
        O.Expect('returned', 'value= | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C1 with GoToKey and reads nothing, then returns.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerGoToC1_Returns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 400, 3, true, false);
        O.Expect('returned', 'value= | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C1 with GoToKey and reads nothing, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerGoToC1_Ok_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 401, 3, true, false);
        O.Expect('returned', 'value=C1 | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C1 (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C1 with GoToKey and reads nothing, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerGoToC1_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 402, 3, true, false);
        O.Expect('returned', 'value= | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // CLAIM: ListFieldOpenView: plain lookup page from a stored row (field blank) of a list opened with OpenView, the code table holds 3 rows, the handler goes to C1 with GoToKey and reads nothing, then Close().
    [Test]
    [HandlerFunctions('CodesMatrixModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerGoToC1_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 'codes', 403, 3, true, false);
        O.Expect('returned', 'value= | goto=Yes; Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('closed', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'goto=Yes; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Verify();
    end;

    // Modes: 200 + 40 * field (0 Code, 1 Description) + 10 * position (0 none, 1 GoToKey C1, 2 GoToKey C2) + end (0 return, 1 OK, 2 Cancel, 3 Close()); 301 modify C2, go to C2, Cancel; 311 delete C2, miss, go to C2,
    // OK; 312 the same, return; 313 miss, go to C2, OK; 314 miss, go to C2, return; 315 go to C2, miss (c9x), OK; 316 go to C2, miss (C9), OK; 317 go to C1 twice, OK; 318 twice, return; 319 go to C2 twice, Close();
    // 320 twice, Cancel; 321 twice, error; 322 twice, return; 323 twice, OK; 324 go to C2, go to C1, OK; 340 + 3 * first + second: two GoToKey calls (first, second: 0 C1, 1 C2, 2 C9 = no row) then OK, 360 + 3 * first + second the same then return; 360 go to C1 twice, Close(); 361 twice, Cancel; 362 twice, error; 363 twice, return with a veto; 370 go to C9, OK; 400 + end: go to C1, no read, then a return, OK, Cancel, Close(); 371 go to C9, return; 325 go to c2 (lower case), OK; 326 go to C2, go to c2, OK; 327 go to C2, GoToKey with an integer, OK.
    [ModalPageHandler]
    procedure CodesMatrixModal(var P: TestPage "CEM Codes")
    var
        CodeRec: Record "CEM Code";
        Found: Boolean;
        Mode: Integer;
        Field: Text;
    begin
        Mode := Cfg.Mode();
        if Mode < 300 then begin
            if (Mode - 200) div 40 = 0 then
                Field := 'Code'
            else
                Field := 'Description';
            case ((Mode - 200) mod 40) div 10 of
                1:
                    Found := P.GoToKey('C1');
                2:
                    Found := P.GoToKey('C2');
            end;
            if ((Mode - 200) mod 40) div 10 > 0 then
                Cfg.Add('goto=' + Format(Found));
            ReadField(P, Field);
            case (Mode - 200) mod 10 of
                1:
                    P.OK().Invoke();
                2:
                    P.Cancel().Invoke();
                3:
                    P.Close();
            end;
            exit;
        end;
        case Mode of
            301:
                begin
                    CodeRec.Get('C2');
                    CodeRec.Description := 'changed';
                    CodeRec.Modify();
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    P.Cancel().Invoke();
                end;
            311, 312:
                begin
                    CodeRec.Get('C2');
                    CodeRec.Delete();
                    Found := P.GoToKey('C9');
                    Cfg.Add('goto miss=' + Format(Found));
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    if Mode = 311 then
                        P.OK().Invoke();
                end;
            313, 314:
                begin
                    Found := P.GoToKey('C9');
                    Cfg.Add('goto miss=' + Format(Found));
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    if Mode = 313 then
                        P.OK().Invoke();
                end;
            315, 316:
                begin
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    if Mode = 315 then
                        Found := P.GoToKey('c9x')
                    else
                        Found := P.GoToKey('C9');
                    Cfg.Add('goto miss=' + Format(Found));
                    P.OK().Invoke();
                end;
            317, 318:
                begin
                    Found := P.GoToKey('C1');
                    Cfg.Add('goto=' + Format(Found));
                    Found := P.GoToKey('C1');
                    Cfg.Add('goto again=' + Format(Found));
                    if Mode = 317 then
                        P.OK().Invoke();
                end;
            319 .. 323:
                begin
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto again=' + Format(Found));
                    case Mode of
                        319:
                            P.Close();
                        320:
                            P.Cancel().Invoke();
                        321:
                            Error('CEM handler error');
                        323:
                            P.OK().Invoke();
                    end;
                end;
            325:
                begin
                    Found := P.GoToKey('c2');
                    Cfg.Add('goto=' + Format(Found));
                    P.OK().Invoke();
                end;
            326:
                begin
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    Found := P.GoToKey('c2');
                    Cfg.Add('goto lower=' + Format(Found));
                    P.OK().Invoke();
                end;
            327:
                begin
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    if TryGoToInteger(P, 2) then
                        Cfg.Add('goto integer ok')
                    else begin
                        Cfg.Add('goto integer ' + GetLastErrorCode());
                        ClearLastError();
                    end;
                    P.OK().Invoke();
                end;
            340 .. 348, 360 .. 363, 370, 371, 380 .. 388:
                begin
                    if Mode in [370, 371] then begin
                        Found := P.GoToKey('C9');
                        Cfg.Add('goto miss=' + Format(Found));
                    end else
                        if Mode in [360 .. 363] then begin
                            Found := P.GoToKey('C1');
                            Cfg.Add('goto=' + Format(Found));
                            Found := P.GoToKey('C1');
                            Cfg.Add('goto again=' + Format(Found));
                        end else begin
                            Found := P.GoToKey(PairKey((Mode - 340) mod 40 div 3));
                            Cfg.Add('goto 1=' + Format(Found));
                            Found := P.GoToKey(PairKey((Mode - 340) mod 40 mod 3));
                            Cfg.Add('goto 2=' + Format(Found));
                        end;
                    if (Mode in [340 .. 348, 370]) then
                        P.OK().Invoke();
                    case Mode of
                        360:
                            P.Close();
                        361:
                            P.Cancel().Invoke();
                        362:
                            Error('CEM handler error');
                    end;
                end;
            400 .. 403:
                begin
                    Found := P.GoToKey('C1');
                    Cfg.Add('goto=' + Format(Found));
                    case Mode of
                        401:
                            P.OK().Invoke();
                        402:
                            P.Cancel().Invoke();
                        403:
                            P.Close();
                    end;
                end;
            324:
                begin
                    Found := P.GoToKey('C2');
                    Cfg.Add('goto=' + Format(Found));
                    Found := P.GoToKey('C1');
                    Cfg.Add('goto again=' + Format(Found));
                    P.OK().Invoke();
                end;
        end;
    end;
}
