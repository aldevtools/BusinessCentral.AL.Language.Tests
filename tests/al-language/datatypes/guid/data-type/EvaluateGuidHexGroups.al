// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against BC 27.5, 28.5 and 29.0 (observed locally, confirmed by the corpus CI matrix); every literal asserted below is what BC produced.
// Facts: Evaluate(Guid, Text) with the hex-group text of .NET Guid.ToString("X") ({0x..,0x..,0x..,{0x..,...}}), with 0x, 0X and no prefix, upper and lower case digits,
//   missing braces, the wrong number of groups and of bytes, short and long groups, blanks around the groups; the Boolean form, the format 9 form and the statement form.
//   The plain dashed, braced, parenthesised and 32-digit forms are controls. Format(Guid, 0, 6) writes the 0X form (FMGuid.al:106); this file pins reading both prefixes back.
// BC versions: 27, 28, 29

codeunit 97410 "SSX Evaluate Guid"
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

    local procedure Ev9(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        G: Guid;
        Ok: Boolean;
    begin
        Clear(G);
        Ok := Evaluate(G, Txt, 9);
        O.Observe(Name, Format(Ok) + '|' + Format(G, 0, 9));
    end;

    [TryFunction]
    local procedure TryStmt(Txt: Text; var G: Guid)
    begin
        Evaluate(G, Txt);
    end;

    local procedure Stmt(var O: Codeunit "Probe Observer"; Name: Text; Txt: Text)
    var
        G: Guid;
    begin
        Clear(G);
        ClearLastError();
        if TryStmt(Txt, G) then
            O.Observe(Name, 'ok|' + Format(G, 0, 9))
        else
            O.Observe(Name, 'err:' + GetLastErrorCode() + '|' + GetLastErrorText() + '|' + Format(G, 0, 9));
    end;

    [Test]
    procedure Guid_HexGroups_Prefix()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'lower 0x', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'upper 0X', '{0X6B1F3C2E,0X8D4A,0X4F6B,{0X9A,0X1E,0X91,0X55,0X0C,0X0D,0XE0,0X01}}');
        Ev(O, 'lower digits', '{0x6b1f3c2e,0x8d4a,0x4f6b,{0x9a,0x1e,0x91,0x55,0x0c,0x0d,0xe0,0x01}}');
        Ev(O, 'upper 0X lower digits', '{0X6b1f3c2e,0X8d4a,0X4f6b,{0X9a,0X1e,0X91,0X55,0X0c,0X0d,0Xe0,0X01}}');
        Ev(O, 'mixed 0x 0X', '{0x6B1F3C2E,0X8D4A,0x4F6B,{0X9A,0x1E,0X91,0x55,0X0C,0x0D,0XE0,0x01}}');
        Ev(O, 'no 0x', '{6B1F3C2E,8D4A,4F6B,{9A,1E,91,55,0C,0D,E0,01}}');
        Ev(O, 'some 0x', '{0x6B1F3C2E,8D4A,0x4F6B,{9A,1E,91,55,0C,0D,E0,01}}');
        Ev(O, 'zero', '{0x00000000,0x0000,0x0000,{0x00,0x00,0x00,0x00,0x00,0x00,0x00,0x00}}');
        Ev(O, 'upper 0X zero', '{0X00000000,0X0000,0X0000,{0X00,0X00,0X00,0X00,0X00,0X00,0X00,0X00}}');
        Ev(O, 'with spaces', '{0x6B1F3C2E, 0x8D4A, 0x4F6B, {0x9A, 0x1E, 0x91, 0x55, 0x0C, 0x0D, 0xE0, 0x01}}');
        Ev(O, 'leading trailing space', ' {0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}} ');
        Ev9(O, 'format 9 lower 0x', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev9(O, 'format 9 upper 0X', '{0X6B1F3C2E,0X8D4A,0X4F6B,{0X9A,0X1E,0X91,0X55,0X0C,0X0D,0XE0,0X01}}');
        Stmt(O, 'stmt lower 0x', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Stmt(O, 'stmt upper 0X', '{0X6B1F3C2E,0X8D4A,0X4F6B,{0X9A,0X1E,0X91,0X55,0X0C,0X0D,0XE0,0X01}}');
        Stmt(O, 'stmt no braces inner', '{0x6B1F3C2E,0x8D4A,0x4F6B,0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}');
        O.Expect('lower 0x', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('upper 0X', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('lower digits', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('upper 0X lower digits', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('mixed 0x 0X', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('no 0x', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('some 0x', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('zero', 'Yes|{00000000-0000-0000-0000-000000000000}');
        O.Expect('upper 0X zero', 'Yes|{00000000-0000-0000-0000-000000000000}');
        O.Expect('with spaces', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('leading trailing space', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('format 9 lower 0x', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('format 9 upper 0X', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('stmt lower 0x', 'ok|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('stmt upper 0X', 'ok|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('stmt no braces inner', 'err:InvalidGuidFormat|Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits.|{00000000-0000-0000-0000-000000000000}');
        O.Verify();
    end;

    [Test]
    procedure Guid_HexGroups_Shapes()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'no inner braces', '{0x6B1F3C2E,0x8D4A,0x4F6B,0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}');
        Ev(O, 'no outer braces', '0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}');
        Ev(O, 'no braces at all', '0x6B1F3C2E,0x8D4A,0x4F6B,0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01');
        Ev(O, 'only inner brace open', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}');
        Ev(O, 'only outer close', '{0x6B1F3C2E,0x8D4A,0x4F6B,0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'parentheses', '(0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01})');
        Ev(O, 'seven bytes', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0}}');
        Ev(O, 'nine bytes', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01,0x02}}');
        Ev(O, 'two groups', '{0x6B1F3C2E,0x8D4A,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'four groups', '{0x6B1F3C2E,0x8D4A,0x4F6B,0x1234,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'no bytes group', '{0x6B1F3C2E,0x8D4A,0x4F6B}');
        Ev(O, 'short first group', '{0x6B1F3C,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'short all groups', '{0x1,0x2,0x3,{0x4,0x5,0x6,0x7,0x8,0x9,0xA,0xB}}');
        Ev(O, 'short byte digits', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x9,0x1,0x9,0x5,0xC,0xD,0xE,0x1}}');
        Ev(O, 'long first group', '{0x16B1F3C2E,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'long second group', '{0x6B1F3C2E,0x18D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'long byte', '{0x6B1F3C2E,0x8D4A,0x4F6B,{0x19A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'non hex digit', '{0x6B1F3C2G,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'empty group', '{0x,0x8D4A,0x4F6B,{0x9A,0x1E,0x91,0x55,0x0C,0x0D,0xE0,0x01}}');
        Ev(O, 'semicolons', '{0x6B1F3C2E;0x8D4A;0x4F6B;{0x9A;0x1E;0x91;0x55;0x0C;0x0D;0xE0;0x01}}');
        Ev(O, 'braces only', '{}');
        Ev(O, 'empty', '');
        O.Expect('no inner braces', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('no outer braces', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('no braces at all', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('only inner brace open', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('only outer close', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('parentheses', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('seven bytes', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('nine bytes', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('two groups', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('four groups', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('no bytes group', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('short first group', 'Yes|{006B1F3C-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('short all groups', 'Yes|{00000001-0002-0003-0405-060708090A0B}');
        O.Expect('short byte digits', 'Yes|{6B1F3C2E-8D4A-4F6B-0901-09050C0D0E01}');
        O.Expect('long first group', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('long second group', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('long byte', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('non hex digit', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('empty group', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('semicolons', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('braces only', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('empty', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Verify();
    end;

    [Test]
    procedure Guid_Plain_Controls()
    var
        O: Codeunit "Probe Observer";
    begin
        Ev(O, 'braced dashed', '{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        Ev(O, 'dashed', '6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001');
        Ev(O, 'no hyphens', '6B1F3C2E8D4A4F6B9A1E91550C0DE001');
        Ev(O, 'parentheses', '(6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001)');
        Ev(O, 'lower', '{6b1f3c2e-8d4a-4f6b-9a1e-91550c0de001}');
        Ev(O, 'too short', '{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE00}');
        Ev(O, 'format 6 text via 0X', '{0X6B1F3C2E,0X8D4A,0X4F6B,{0X9A,0X1E,0X91,0X55,0X0C,0X0D,0XE0,0X01}}');
        O.Expect('braced dashed', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('dashed', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('no hyphens', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('parentheses', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('lower', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Expect('too short', 'No|{00000000-0000-0000-0000-000000000000}');
        O.Expect('format 6 text via 0X', 'Yes|{6B1F3C2E-8D4A-4F6B-9A1E-91550C0DE001}');
        O.Verify();
    end;
}
