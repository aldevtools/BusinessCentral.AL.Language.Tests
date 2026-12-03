// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC 27.5, 28.5 and 29.0 (standalone app observed locally on all three, equal; confirmed by the corpus CI matrix); every literal asserted below is what BC produced.
// Facts: Evaluate(Guid, Text) of the hex-group text ({0x..,0x..,0x..,{0x..,...}}) with whitespace anywhere: a blank right after either brace, before a comma,
//   after some commas only, two blanks, a tab, before a closing brace, between the closing braces, inside a group and after 0x are all accepted.
//   Groups with extra leading zeros (6 digits in the second or third group, 9 in the first, 3 in a byte) and 5 digits in the third group are accepted.
//   Evaluate with format number 10, 0, 1 and 2 reads the hex-group text like no number; number 10 also reads the plain forms and rejects the text without 0x;
//   the statement form with number 10 raises InvalidGuidFormat. The main shapes are in EvaluateGuidHexGroups.al.
// BC versions: 27, 28, 29

codeunit 97459 "SSX Evaluate Guid Blanks"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Ev(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        G: Guid;
        Ok: Boolean;
    begin
        Clear(G);
        Ok := Evaluate(G, Txt);
        O.Observe(Name, Format(Ok) + '|' + Format(G, 0, 9));
    end;

    local procedure EvN(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text; Number: Integer)
    var
        G: Guid;
        Ok: Boolean;
    begin
        Clear(G);
        Ok := Evaluate(G, Txt, Number);
        O.Observe(Name, Format(Ok) + '|' + Format(G, 0, 9));
    end;

    [TryFunction]
    local procedure TryStmtN(Txt: Text; Number: Integer; var G: Guid)
    begin
        Evaluate(G, Txt, Number);
    end;

    local procedure StmtN(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text; Number: Integer)
    var
        G: Guid;
    begin
        Clear(G);
        ClearLastError();
        if TryStmtN(Txt, Number, G) then
            O.Observe(Name, 'ok|' + Format(G, 0, 9))
        else
            O.Observe(Name, 'err:' + GetLastErrorCode() + '|' + GetLastErrorText() + '|' + Format(G, 0, 9));
    end;

    [Test]
    procedure Guid_HexGroups_BlankPlaces()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'blank after inner brace', '{0x6B1F3C2E,0x8D4A,0x4F6B,{ 0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'blank after outer brace', '{ 0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'blank after both braces', '{ 0x6B1F3C2E,0x8D4A,0x4F6B,{ 0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'blanks after some commas', '{0x6B1F3C2E, 0x8D4A,0x4F6B,{0x9A, 0x1E,0x91,0x55, 0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'blank only before inner brace', '{0x6B1F3C2E,0x8D4A,0x4F6B, {0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'blank after first comma only', '{0x6B1F3C2E, 0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'blank after last comma only', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0, 0x01}}');
        Ev(O, 'two blanks after a comma', '{0x6B1F3C2E,  0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'blank before a comma', '{0x6B1F3C2E ,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'blank before inner close', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01 }}');
        Ev(O, 'blank between closing braces', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01} }');
        Ev(O, 'blank inside a group', '{0x6B1F 3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'blank after 0x', '{0x 6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        O.Expect('blank after inner brace', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('blank after outer brace', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('blank after both braces', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('blanks after some commas', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('blank only before inner brace', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('blank after first comma only', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('blank after last comma only', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('two blanks after a comma', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('blank before a comma', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('blank before inner close', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('blank between closing braces', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('blank inside a group', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('blank after 0x', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Verify();
    end;

    [Test]
    procedure Guid_HexGroups_OtherWhitespaceAndLengths()
    var
        O: Codeunit "Probe Observer";
        Tab: Text[1];
    begin
        Tab[1] := 9;
        Ev(O, 'tab after a comma', '{0x6B1F3C2E,' + Tab + '0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'blanks after every comma and both braces', '{ 0x6B1F3C2E, 0x8D4A, 0x4F6B, { 0x9A, 0x1E, 0x91, 0x55, 0x0C, 0x0D, 0xE0, 0x01 } }');
        Ev(O, 'six digits in second group', '{0x6B1F3C2E,0x008D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'five digits in third group', '{0x6B1F3C2E,0x8D4A,0x04F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'five digits in third group nonzero', '{0x6B1F3C2E,0x8D4A,0x14F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'six digits in third group', '{0x6B1F3C2E,0x8D4A,0x004F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'nine digits first group leading zero', '{0x06B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'three digit byte leading zero', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x09A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        O.Expect('tab after a comma', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('blanks after every comma and both braces', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('six digits in second group', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('five digits in third group', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('five digits in third group nonzero', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('six digits in third group', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('nine digits first group leading zero', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('three digit byte leading zero', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Verify();
    end;

    [Test]
    procedure Guid_HexGroups_FormatNumbers()
    var
        O: Codeunit "Probe Observer";
    begin
        EvN(O, 'number 10 hex groups', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}', 10);
        EvN(O, 'number 10 hex groups upper 0X', '{0X6B1F3C2E,0X8D4A,0X4F6B,{0X9A,0X1E,0X91,0X55,0X0C,0X0D,0XE0,0X01}}', 10);
        EvN(O, 'number 10 braced dashed', '{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}', 10);
        EvN(O, 'number 10 dashed', '6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001', 10);
        EvN(O, 'number 10 no 0x', '{6B1F3C2E,8D4A,4F6B,{9A,1E,91,55,0C,0D,E0,01}}', 10);
        EvN(O, 'number 0 hex groups', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}', 0);
        EvN(O, 'number 1 hex groups', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}', 1);
        EvN(O, 'number 2 hex groups', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}', 2);
        EvN(O, 'number 1 braced dashed', '{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}', 1);
        EvN(O, 'number 9 blank after inner brace', '{0x6B1F3C2E,0x8D4A,0x4F6B,{ 0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}', 9);
        StmtN(O, 'stmt number 10 hex groups', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}', 10);
        StmtN(O, 'stmt number 10 no inner braces', '{0x6B1F3C2E,0x8D4A,0x4F6B,0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}', 10);
        O.Expect('number 10 hex groups', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('number 10 hex groups upper 0X', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('number 10 braced dashed', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('number 10 dashed', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('number 10 no 0x', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('number 0 hex groups', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('number 1 hex groups', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('number 2 hex groups', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('number 1 braced dashed', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('number 9 blank after inner brace', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('stmt number 10 hex groups', 'ok|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('stmt number 10 no inner braces', 'err:InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|{00000000-0000-0000-0000-000000000000}');
        O.Verify();
    end;
}
