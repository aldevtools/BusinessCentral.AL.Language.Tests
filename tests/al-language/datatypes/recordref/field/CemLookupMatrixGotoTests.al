// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the CEM fixtures of CemFixtures.al and CemLookupPageCodeFixtures.al
// Area: errors and unhandled UI when a page closes, the lookup of a TableRelation field from the repeater of a List page ("CEM List X", opened
//   with OpenEdit, a blank field) whose lookup page is one of the ten lookup lists of CemLookupPageCodeFixtures.al (A, B, C, D, E, F, G, H, I and
//   K, each Editable = false, three related rows, two for A, B and C). This file: where the handler goes: GoToKey to the first or to the second
//   row, then OK.Invoke, a return, Cancel.Invoke or Close(); Cancel.Invoke and Close() alone on G and H (the other pages have them in
//   CemLookupBarePageTests.al and CemLookupPageTriggerTests.al). Each test states its cell in the CLAIM line and asserts: 'returned' (written
//   only when the call came back: the field value, the log so far, the rows), 'closed' (the same after the List page was closed with Close()),
//   'end|text' and 'end|code' (CEM_NO_ERROR when the call came back; the text of BC's own errors is not asserted, it is localized), 'log' (the
//   triggers that ran in order: 'O-' OnOpenPage, 'R:', 'R-extG:' and 'R-subH:' OnAfterGetRecord, 'C:', 'C-extG:' and 'C-subH:'
//   OnAfterGetCurrRecord, 'Q-' OnQueryClosePage with the close action it saw, 'C-codesX' OnClosePage), 'rows' (read after the asserterror, so
//   the last Commit() state) and 'fieldAfter' (the field of the List page after a call that ended with an error).
// Facts: The handler picks a row with GoToKey (first or second) and presses OK.Invoke: the field of the List page holds that row's code, and the
//   stored row gets it when the List page closes, on every page A to K. Returning, Cancel.Invoke or Close() after GoToKey leave the field blank, on
//   every page; so do Cancel.Invoke and Close() alone on G and H. OnQueryClosePage sees LookupOK in every cell. Page D logs OnAfterGetRecord for the
//   three rows and once more for the row the page sits on ('R:D1; R:D2; R:D3; R:D2' after GoToKey to the second row); Cancel.Invoke adds
//   'R:Dn; C:Dn' before OnQueryClosePage (G: 'R-extG:G1; C-extG:G1', H: 'R-subH:H1; C-subH:H1'). Page E shows only the rows from E2 on: GoToKey to
//   the first row (E1) raises TestRowNotFound in all four modes, GoToKey to the second row works as on the other pages.
// local object: the lookup pages need switchable code of their own (CemLookupPageCodeFixtures.al)
// BC versions: measured on 29.0 (two observe runs); 27.5 and 28.5 by CI
// File: Lookup of a TableRelation field from a List whose lookup page carries page code: GoToKey cells, and the helper codeunit of the matrix files (al-runner issue 10499).

codeunit 99750 "CEM Lookup Matrix Help"
{
    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";

    // Which: the letter of the lookup page; the code tables of A, B and C hold two rows (A1, A2), the others three; Held: the value the field holds before the lookup.
    procedure Seed(Source: Text; Mode: Integer; Which: Text; Held: Text)
    var
        RowX: Record "CEM Row X";
        CodeA: Record "CEM Code A";
        CodeB: Record "CEM Code B";
        CodeC: Record "CEM Code C";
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
        CodeB.DeleteAll();
        CodeC.DeleteAll();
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
            'B':
                RowX.RefB := CopyStr(Held, 1, 10);
            'C':
                RowX.RefC := CopyStr(Held, 1, 10);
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
            if i <= 2 then begin
                CodeA."Code" := 'A' + Format(i);
                CodeA.Insert();
            end;
            if i <= 2 then begin
                CodeB."Code" := 'B' + Format(i);
                CodeB.Insert();
            end;
            if i <= 2 then begin
                CodeC."Code" := 'C' + Format(i);
                CodeC.Insert();
            end;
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

    procedure NamesX() Result: Text
    var
        RowX: Record "CEM Row X";
    begin
        if RowX.FindSet() then
            repeat
                Result += RowX."Code" + '=' + RowX.Name;
                if RowX.RefA <> '' then
                    Result += ' RefA=' + RowX.RefA;
                if RowX.RefB <> '' then
                    Result += ' RefB=' + RowX.RefB;
                if RowX.RefC <> '' then
                    Result += ' RefC=' + RowX.RefC;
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

    procedure CodesNow(Which: Text) Result: Text
    var
        RecRef: RecordRef;
        Code: Text;
        Description: Text;
        TableNo: Integer;
    begin
        case Which of
            'A':
                TableNo := 99656;
            'B':
                TableNo := 99657;
            'C':
                TableNo := 99658;
            'D':
                TableNo := 99704;
            'E':
                TableNo := 99705;
            'F':
                TableNo := 99706;
            'G':
                TableNo := 99707;
            'H':
                TableNo := 99708;
            'I':
                TableNo := 99709;
            'K':
                TableNo := 99710;
        end;
        Result := ' codes:';
        RecRef.Open(TableNo);
        if RecRef.FindSet() then
            repeat
                Code := Format(RecRef.Field(1).Value());
                Description := Format(RecRef.Field(2).Value());
                Result += ' ' + Code + '=' + Description;
            until RecRef.Next() = 0;
        RecRef.Close();
    end;

    local procedure DoLookup(var List: TestPage "CEM List X"; Which: Text)
    begin
        case Which of
            'A':
                List.RefA.Lookup();
            'B':
                List.RefB.Lookup();
            'C':
                List.RefC.Lookup();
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
    end;

    local procedure ValueOfList(var List: TestPage "CEM List X"; Which: Text): Text
    begin
        case Which of
            'A':
                exit(List.RefA.Value());
            'B':
                exit(List.RefB.Value());
            'C':
                exit(List.RefC.Value());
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

    [TryFunction]
    local procedure TryReadField(var List: TestPage "CEM List X"; Which: Text; var Result: Text)
    begin
        Result := ValueOfList(List, Which);
    end;

    // The field of the List page after the lookup: observed whether the call came back (then the List page is closed again) or ended with an error.
    procedure Lookup(var O: Codeunit "Probe Observer"; Which: Text; Source: Text; Mode: Integer; ShowCodes: Boolean)
    var
        Row: Record "CEM Row X";
        List: TestPage "CEM List X";
        Closed: Boolean;
        Value: Text;
        Extra: Text;
    begin
        Seed(Source, Mode, Which, '');
        Row.Get('X1');
        List.OpenEdit();
        List.GoToRecord(Row);
        asserterror begin
            DoLookup(List, Which);
            if ShowCodes then
                Extra := CodesNow(Which);
            O.Observe('returned', 'value=' + ValueOfList(List, Which) + ' | ' + Cfg.Peek() + '| ' + NamesX() + Extra);
            Closed := true;
            List.Close();
            O.Observe('closed', Cfg.Peek() + '| ' + NamesX() + Extra);
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', NamesX());
        if not Closed then
            if TryReadField(List, Which, Value) then
                O.Observe('fieldAfter', Value)
            else
                O.ObserveError('fieldAfter');
        Cfg.Quiet();
    end;

    procedure HandleA(var P: TestPage "CEM Codes A")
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
            31:
                begin
                    P.GoToKey('A1');
                    P.OK().Invoke();
                end;
            32:
                P.GoToKey('A1');
            33:
                begin
                    P.GoToKey('A1');
                    P.Cancel().Invoke();
                end;
            34:
                begin
                    P.GoToKey('A1');
                    P.Close();
                end;
            41:
                begin
                    P.GoToKey('A2');
                    P.OK().Invoke();
                end;
            42:
                P.GoToKey('A2');
            43:
                begin
                    P.GoToKey('A2');
                    P.Cancel().Invoke();
                end;
            44:
                begin
                    P.GoToKey('A2');
                    P.Close();
                end;
        end;
    end;

    procedure HandleB(var P: TestPage "CEM Codes B")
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
            31:
                begin
                    P.GoToKey('B1');
                    P.OK().Invoke();
                end;
            32:
                P.GoToKey('B1');
            33:
                begin
                    P.GoToKey('B1');
                    P.Cancel().Invoke();
                end;
            34:
                begin
                    P.GoToKey('B1');
                    P.Close();
                end;
            41:
                begin
                    P.GoToKey('B2');
                    P.OK().Invoke();
                end;
            42:
                P.GoToKey('B2');
            43:
                begin
                    P.GoToKey('B2');
                    P.Cancel().Invoke();
                end;
            44:
                begin
                    P.GoToKey('B2');
                    P.Close();
                end;
        end;
    end;

    procedure HandleC(var P: TestPage "CEM Codes C")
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
            31:
                begin
                    P.GoToKey('C1');
                    P.OK().Invoke();
                end;
            32:
                P.GoToKey('C1');
            33:
                begin
                    P.GoToKey('C1');
                    P.Cancel().Invoke();
                end;
            34:
                begin
                    P.GoToKey('C1');
                    P.Close();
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

    procedure HandleD(var P: TestPage "CEM Codes D")
    var
        CodeRec: Record "CEM Code D";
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
            31:
                begin
                    P.GoToKey('D1');
                    P.OK().Invoke();
                end;
            32:
                P.GoToKey('D1');
            33:
                begin
                    P.GoToKey('D1');
                    P.Cancel().Invoke();
                end;
            34:
                begin
                    P.GoToKey('D1');
                    P.Close();
                end;
            41:
                begin
                    P.GoToKey('D2');
                    P.OK().Invoke();
                end;
            42:
                P.GoToKey('D2');
            43:
                begin
                    P.GoToKey('D2');
                    P.Cancel().Invoke();
                end;
            44:
                begin
                    P.GoToKey('D2');
                    P.Close();
                end;
            51:
                begin
                    CodeRec.Get('D2');
                    CodeRec.Description := 'changed';
                    CodeRec.Modify();
                    P.GoToKey('D2');
                    P.OK().Invoke();
                end;
            52:
                begin
                    P.GoToKey('D2');
                    CodeRec.Get('D2');
                    CodeRec.Description := 'changed';
                    CodeRec.Modify();
                    P.OK().Invoke();
                end;
            53:
                begin
                    CodeRec.Get('D2');
                    CodeRec.Delete();
                    P.GoToKey('D2');
                    P.OK().Invoke();
                end;
            54:
                begin
                    P.GoToKey('D2');
                    CodeRec.Get('D2');
                    CodeRec.Delete();
                    P.OK().Invoke();
                end;
            61:
                begin
                    CodeRec.Get('D2');
                    CodeRec.Description := 'changed';
                    CodeRec.Modify();
                    P.GoToKey('D1');
                    P.OK().Invoke();
                end;
            62:
                begin
                    P.GoToKey('D1');
                    CodeRec.Get('D2');
                    CodeRec.Description := 'changed';
                    CodeRec.Modify();
                    P.OK().Invoke();
                end;
            63:
                begin
                    CodeRec.Get('D2');
                    CodeRec.Delete();
                    P.GoToKey('D1');
                    P.OK().Invoke();
                end;
            64:
                begin
                    P.GoToKey('D1');
                    CodeRec.Get('D2');
                    CodeRec.Delete();
                    P.OK().Invoke();
                end;
            71:
                begin
                    CodeRec.Get('D1');
                    CodeRec.Description := 'changed';
                    CodeRec.Modify();
                    P.GoToKey('D2');
                    P.OK().Invoke();
                end;
            72:
                begin
                    P.GoToKey('D2');
                    CodeRec.Get('D1');
                    CodeRec.Description := 'changed';
                    CodeRec.Modify();
                    P.OK().Invoke();
                end;
            73:
                begin
                    CodeRec.Get('D1');
                    CodeRec.Delete();
                    P.GoToKey('D2');
                    P.OK().Invoke();
                end;
            74:
                begin
                    P.GoToKey('D2');
                    CodeRec.Get('D1');
                    CodeRec.Delete();
                    P.OK().Invoke();
                end;
            81:
                begin
                    CodeRec.Get('D1');
                    CodeRec.Description := 'changed';
                    CodeRec.Modify();
                    P.GoToKey('D1');
                    P.OK().Invoke();
                end;
            82:
                begin
                    P.GoToKey('D1');
                    CodeRec.Get('D1');
                    CodeRec.Description := 'changed';
                    CodeRec.Modify();
                    P.OK().Invoke();
                end;
            83:
                begin
                    CodeRec.Get('D1');
                    CodeRec.Delete();
                    P.GoToKey('D1');
                    P.OK().Invoke();
                end;
            84:
                begin
                    P.GoToKey('D1');
                    CodeRec.Get('D1');
                    CodeRec.Delete();
                    P.OK().Invoke();
                end;
        end;
    end;

    procedure HandleE(var P: TestPage "CEM Codes E")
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
            31:
                begin
                    P.GoToKey('E1');
                    P.OK().Invoke();
                end;
            32:
                P.GoToKey('E1');
            33:
                begin
                    P.GoToKey('E1');
                    P.Cancel().Invoke();
                end;
            34:
                begin
                    P.GoToKey('E1');
                    P.Close();
                end;
            41:
                begin
                    P.GoToKey('E2');
                    P.OK().Invoke();
                end;
            42:
                P.GoToKey('E2');
            43:
                begin
                    P.GoToKey('E2');
                    P.Cancel().Invoke();
                end;
            44:
                begin
                    P.GoToKey('E2');
                    P.Close();
                end;
        end;
    end;

    procedure HandleF(var P: TestPage "CEM Codes F")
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
            31:
                begin
                    P.GoToKey('F1');
                    P.OK().Invoke();
                end;
            32:
                P.GoToKey('F1');
            33:
                begin
                    P.GoToKey('F1');
                    P.Cancel().Invoke();
                end;
            34:
                begin
                    P.GoToKey('F1');
                    P.Close();
                end;
            41:
                begin
                    P.GoToKey('F2');
                    P.OK().Invoke();
                end;
            42:
                P.GoToKey('F2');
            43:
                begin
                    P.GoToKey('F2');
                    P.Cancel().Invoke();
                end;
            44:
                begin
                    P.GoToKey('F2');
                    P.Close();
                end;
        end;
    end;

    procedure HandleG(var P: TestPage "CEM Codes G")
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
            31:
                begin
                    P.GoToKey('G1');
                    P.OK().Invoke();
                end;
            32:
                P.GoToKey('G1');
            33:
                begin
                    P.GoToKey('G1');
                    P.Cancel().Invoke();
                end;
            34:
                begin
                    P.GoToKey('G1');
                    P.Close();
                end;
            41:
                begin
                    P.GoToKey('G2');
                    P.OK().Invoke();
                end;
            42:
                P.GoToKey('G2');
            43:
                begin
                    P.GoToKey('G2');
                    P.Cancel().Invoke();
                end;
            44:
                begin
                    P.GoToKey('G2');
                    P.Close();
                end;
        end;
    end;

    procedure HandleH(var P: TestPage "CEM Codes H")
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
            31:
                begin
                    P.GoToKey('H1');
                    P.OK().Invoke();
                end;
            32:
                P.GoToKey('H1');
            33:
                begin
                    P.GoToKey('H1');
                    P.Cancel().Invoke();
                end;
            34:
                begin
                    P.GoToKey('H1');
                    P.Close();
                end;
            41:
                begin
                    P.GoToKey('H2');
                    P.OK().Invoke();
                end;
            42:
                P.GoToKey('H2');
            43:
                begin
                    P.GoToKey('H2');
                    P.Cancel().Invoke();
                end;
            44:
                begin
                    P.GoToKey('H2');
                    P.Close();
                end;
        end;
    end;

    procedure HandleI(var P: TestPage "CEM Codes I")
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
            31:
                begin
                    P.GoToKey('I1');
                    P.OK().Invoke();
                end;
            32:
                P.GoToKey('I1');
            33:
                begin
                    P.GoToKey('I1');
                    P.Cancel().Invoke();
                end;
            34:
                begin
                    P.GoToKey('I1');
                    P.Close();
                end;
            41:
                begin
                    P.GoToKey('I2');
                    P.OK().Invoke();
                end;
            42:
                P.GoToKey('I2');
            43:
                begin
                    P.GoToKey('I2');
                    P.Cancel().Invoke();
                end;
            44:
                begin
                    P.GoToKey('I2');
                    P.Close();
                end;
        end;
    end;

    procedure HandleK(var P: TestPage "CEM Codes K")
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
            31:
                begin
                    P.GoToKey('K1');
                    P.OK().Invoke();
                end;
            32:
                P.GoToKey('K1');
            33:
                begin
                    P.GoToKey('K1');
                    P.Cancel().Invoke();
                end;
            34:
                begin
                    P.GoToKey('K1');
                    P.Close();
                end;
            41:
                begin
                    P.GoToKey('K2');
                    P.OK().Invoke();
                end;
            42:
                P.GoToKey('K2');
            43:
                begin
                    P.GoToKey('K2');
                    P.Cancel().Invoke();
                end;
            44:
                begin
                    P.GoToKey('K2');
                    P.Close();
                end;
        end;
    end;
}

codeunit 99747 "CEM Lookup Matrix Goto Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mx: Codeunit "CEM Lookup Matrix Help";
        Cfg: Codeunit "CEM Cfg";

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_GoToFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'none', 31, false);
        O.Expect('returned', 'value=A1 | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; | X1=start RefA=A1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then returns.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_GoToFirstReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'none', 32, false);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_GoToFirstCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'none', 33, false);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Close().
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_GoToFirstClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'none', 34, false);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_GoToSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'none', 41, false);
        O.Expect('returned', 'value=A2 | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; | X1=start RefA=A2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then returns.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_GoToSecondReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'none', 42, false);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_GoToSecondCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'none', 43, false);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Close().
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldMxA_Lookup_GoToSecondClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'A', 'none', 44, false);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_GoToFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'none', 31, false);
        O.Expect('returned', 'value=B1 | O-extB; Q-codesB LookupOK; C-codesB; C-extB; | X1=start (1 rows)');
        O.Expect('closed', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; Q-listx OK; C-listx; | X1=start RefB=B1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then returns.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_GoToFirstReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'none', 32, false);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; C-codesB; C-extB; | X1=start (1 rows)');
        O.Expect('closed', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_GoToFirstCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'none', 33, false);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; C-codesB; C-extB; | X1=start (1 rows)');
        O.Expect('closed', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Close().
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_GoToFirstClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'none', 34, false);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; C-codesB; C-extB; | X1=start (1 rows)');
        O.Expect('closed', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_GoToSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'none', 41, false);
        O.Expect('returned', 'value=B2 | O-extB; Q-codesB LookupOK; C-codesB; C-extB; | X1=start (1 rows)');
        O.Expect('closed', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; Q-listx OK; C-listx; | X1=start RefB=B2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then returns.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_GoToSecondReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'none', 42, false);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; C-codesB; C-extB; | X1=start (1 rows)');
        O.Expect('closed', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_GoToSecondCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'none', 43, false);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; C-codesB; C-extB; | X1=start (1 rows)');
        O.Expect('closed', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Close().
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldMxB_Lookup_GoToSecondClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'B', 'none', 44, false);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; C-codesB; C-extB; | X1=start (1 rows)');
        O.Expect('closed', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_GoToFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'none', 31, false);
        O.Expect('returned', 'value=C1 | O-subC; Q-codesC LookupOK; C-codesC; C-subC; | X1=start (1 rows)');
        O.Expect('closed', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; Q-listx OK; C-listx; | X1=start RefC=C1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then returns.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_GoToFirstReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'none', 32, false);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; C-codesC; C-subC; | X1=start (1 rows)');
        O.Expect('closed', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_GoToFirstCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'none', 33, false);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; C-codesC; C-subC; | X1=start (1 rows)');
        O.Expect('closed', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Close().
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_GoToFirstClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'none', 34, false);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; C-codesC; C-subC; | X1=start (1 rows)');
        O.Expect('closed', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_GoToSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'none', 41, false);
        O.Expect('returned', 'value=C2 | O-subC; Q-codesC LookupOK; C-codesC; C-subC; | X1=start (1 rows)');
        O.Expect('closed', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; Q-listx OK; C-listx; | X1=start RefC=C2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then returns.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_GoToSecondReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'none', 42, false);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; C-codesC; C-subC; | X1=start (1 rows)');
        O.Expect('closed', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_GoToSecondCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'none', 43, false);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; C-codesC; C-subC; | X1=start (1 rows)');
        O.Expect('closed', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: page C (an event subscriber on OnOpenPageEvent and OnClosePageEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Close().
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldMxC_Lookup_GoToSecondClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'C', 'none', 44, false);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; C-codesC; C-subC; | X1=start (1 rows)');
        O.Expect('closed', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_GoToFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 31, false);
        O.Expect('returned', 'value=D1 | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then returns.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_GoToFirstReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 32, false);
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_GoToFirstCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 33, false);
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Close().
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_GoToFirstClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 34, false);
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_GoToSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 41, false);
        O.Expect('returned', 'value=D2 | O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then returns.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_GoToSecondReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 42, false);
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_GoToSecondCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 43, false);
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D2; R:D2; C:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D2; R:D2; C:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; R:D2; C:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Close().
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_GoToSecondClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 44, false);
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_GoToFirstOk_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'none', 31, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestRowNotFound');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then returns.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_GoToFirstReturns_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'none', 32, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestRowNotFound');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_GoToFirstCancel_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'none', 33, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestRowNotFound');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Close().
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_GoToFirstClose_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'none', 34, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestRowNotFound');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_GoToSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'none', 41, false);
        O.Expect('returned', 'value=E2 | O-codesE; Q-codesE LookupOK; C-codesE; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesE; Q-codesE LookupOK; C-codesE; Q-listx OK; C-listx; | X1=start RefE=E2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then returns.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_GoToSecondReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'none', 42, false);
        O.Expect('returned', 'value= | O-codesE; Q-codesE LookupOK; C-codesE; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesE; Q-codesE LookupOK; C-codesE; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_GoToSecondCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'none', 43, false);
        O.Expect('returned', 'value= | O-codesE; Q-codesE LookupOK; C-codesE; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesE; Q-codesE LookupOK; C-codesE; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: page E (an OnOpenPage that filters Rec in filter group 2 to the second row and on), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Close().
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldMxE_Lookup_GoToSecondClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'E', 'none', 44, false);
        O.Expect('returned', 'value= | O-codesE; Q-codesE LookupOK; C-codesE; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesE; Q-codesE LookupOK; C-codesE; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_GoToFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'none', 31, false);
        O.Expect('returned', 'value=F1 | O-codesF; Q-codesF LookupOK; C-codesF; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; | X1=start RefF=F1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then returns.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_GoToFirstReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'none', 32, false);
        O.Expect('returned', 'value= | O-codesF; Q-codesF LookupOK; C-codesF; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_GoToFirstCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'none', 33, false);
        O.Expect('returned', 'value= | O-codesF; Q-codesF LookupOK; C-codesF; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Close().
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_GoToFirstClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'none', 34, false);
        O.Expect('returned', 'value= | O-codesF; Q-codesF LookupOK; C-codesF; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_GoToSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'none', 41, false);
        O.Expect('returned', 'value=F2 | O-codesF; Q-codesF LookupOK; C-codesF; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; | X1=start RefF=F2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then returns.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_GoToSecondReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'none', 42, false);
        O.Expect('returned', 'value= | O-codesF; Q-codesF LookupOK; C-codesF; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_GoToSecondCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'none', 43, false);
        O.Expect('returned', 'value= | O-codesF; Q-codesF LookupOK; C-codesF; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: page F (an OnOpenPage that calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Close().
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldMxF_Lookup_GoToSecondClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'F', 'none', 44, false);
        O.Expect('returned', 'value= | O-codesF; Q-codesF LookupOK; C-codesF; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_GoToFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'none', 31, false);
        O.Expect('returned', 'value=G1 | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; | X1=start RefG=G1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then returns.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_GoToFirstReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'none', 32, false);
        O.Expect('returned', 'value= | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_GoToFirstCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'none', 33, false);
        O.Expect('returned', 'value= | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; R-extG:G1; C-extG:G1; Q-codesG LookupOK; C-codesG; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; R-extG:G1; C-extG:G1; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; R-extG:G1; C-extG:G1; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Close().
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_GoToFirstClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'none', 34, false);
        O.Expect('returned', 'value= | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_GoToSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'none', 41, false);
        O.Expect('returned', 'value=G2 | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G2; Q-codesG LookupOK; C-codesG; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G2; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; | X1=start RefG=G2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G2; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then returns.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_GoToSecondReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'none', 42, false);
        O.Expect('returned', 'value= | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G2; Q-codesG LookupOK; C-codesG; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G2; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G2; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_GoToSecondCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'none', 43, false);
        O.Expect('returned', 'value= | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G2; R-extG:G2; C-extG:G2; Q-codesG LookupOK; C-codesG; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G2; R-extG:G2; C-extG:G2; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G2; R-extG:G2; C-extG:G2; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Close().
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_GoToSecondClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'none', 44, false);
        O.Expect('returned', 'value= | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G2; Q-codesG LookupOK; C-codesG; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G2; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G2; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'none', 2, false);
        O.Expect('returned', 'value= | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; R-extG:G1; C-extG:G1; Q-codesG LookupOK; C-codesG; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; R-extG:G1; C-extG:G1; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; R-extG:G1; C-extG:G1; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageG: page G (OnOpenPage; a page extension with OnAfterGetRecord and OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close().
    [Test]
    [HandlerFunctions('CodesGModal')]
    procedure ListFieldMxG_Lookup_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'G', 'none', 3, false);
        O.Expect('returned', 'value= | O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesG; R-extG:G1; R-extG:G2; R-extG:G3; R-extG:G1; Q-codesG LookupOK; C-codesG; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_GoToFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'none', 31, false);
        O.Expect('returned', 'value=H1 | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; | X1=start RefH=H1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then returns.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_GoToFirstReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'none', 32, false);
        O.Expect('returned', 'value= | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_GoToFirstCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'none', 33, false);
        O.Expect('returned', 'value= | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; R-subH:H1; C-subH:H1; Q-codesH LookupOK; C-codesH; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; R-subH:H1; C-subH:H1; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; R-subH:H1; C-subH:H1; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Close().
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_GoToFirstClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'none', 34, false);
        O.Expect('returned', 'value= | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_GoToSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'none', 41, false);
        O.Expect('returned', 'value=H2 | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H2; Q-codesH LookupOK; C-codesH; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H2; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; | X1=start RefH=H2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H2; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then returns.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_GoToSecondReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'none', 42, false);
        O.Expect('returned', 'value= | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H2; Q-codesH LookupOK; C-codesH; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H2; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H2; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_GoToSecondCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'none', 43, false);
        O.Expect('returned', 'value= | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H2; R-subH:H2; C-subH:H2; Q-codesH LookupOK; C-codesH; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H2; R-subH:H2; C-subH:H2; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H2; R-subH:H2; C-subH:H2; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Close().
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_GoToSecondClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'none', 44, false);
        O.Expect('returned', 'value= | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H2; Q-codesH LookupOK; C-codesH; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H2; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H2; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_Cancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'none', 2, false);
        O.Expect('returned', 'value= | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; R-subH:H1; C-subH:H1; Q-codesH LookupOK; C-codesH; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; R-subH:H1; C-subH:H1; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; R-subH:H1; C-subH:H1; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageH: page H (OnOpenPage; a subscriber on OnAfterGetRecordEvent and OnAfterGetCurrRecordEvent), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close().
    [Test]
    [HandlerFunctions('CodesHModal')]
    procedure ListFieldMxH_Lookup_Close_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'H', 'none', 3, false);
        O.Expect('returned', 'value= | O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesH; R-subH:H1; R-subH:H2; R-subH:H3; R-subH:H1; Q-codesH LookupOK; C-codesH; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_GoToFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'none', 31, false);
        O.Expect('returned', 'value=I1 | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; Q-listx OK; C-listx; | X1=start RefI=I1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then returns.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_GoToFirstReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'none', 32, false);
        O.Expect('returned', 'value= | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_GoToFirstCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'none', 33, false);
        O.Expect('returned', 'value= | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Close().
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_GoToFirstClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'none', 34, false);
        O.Expect('returned', 'value= | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_GoToSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'none', 41, false);
        O.Expect('returned', 'value=I2 | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; Q-listx OK; C-listx; | X1=start RefI=I2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then returns.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_GoToSecondReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'none', 42, false);
        O.Expect('returned', 'value= | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_GoToSecondCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'none', 43, false);
        O.Expect('returned', 'value= | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: page I (OnOpenPage and OnClosePage; two page extensions with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Close().
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldMxI_Lookup_GoToSecondClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'I', 'none', 44, false);
        O.Expect('returned', 'value= | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_GoToFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'none', 31, false);
        O.Expect('returned', 'value=K1 | O-codesK; Q-codesK LookupOK; C-codesK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; | X1=start RefK=K1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then returns.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_GoToFirstReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'none', 32, false);
        O.Expect('returned', 'value= | O-codesK; Q-codesK LookupOK; C-codesK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_GoToFirstCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'none', 33, false);
        O.Expect('returned', 'value= | O-codesK; Q-codesK LookupOK; C-codesK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the first row, then Close().
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_GoToFirstClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'none', 34, false);
        O.Expect('returned', 'value= | O-codesK; Q-codesK LookupOK; C-codesK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_GoToSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'none', 41, false);
        O.Expect('returned', 'value=K2 | O-codesK; Q-codesK LookupOK; C-codesK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; | X1=start RefK=K2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then returns.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_GoToSecondReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'none', 42, false);
        O.Expect('returned', 'value= | O-codesK; Q-codesK LookupOK; C-codesK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Cancel.Invoke.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_GoToSecondCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'none', 43, false);
        O.Expect('returned', 'value= | O-codesK; Q-codesK LookupOK; C-codesK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: page K (as page A, with a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey to the second row, then Close().
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldMxK_Lookup_GoToSecondClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'K', 'none', 44, false);
        O.Expect('returned', 'value= | O-codesK; Q-codesK LookupOK; C-codesK; | X1=start (1 rows)');
        O.Expect('closed', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; Q-listx OK; C-listx; ');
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
}

