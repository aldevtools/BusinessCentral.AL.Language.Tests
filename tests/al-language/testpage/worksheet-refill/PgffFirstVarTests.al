// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Assert; own objects in PgffSupport.al and PgffFirstFillPages.al
// local object: the page's triggers and properties are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Probe: measured on BC 28.5; every literal is what the service tier produced.
// Facts: as in PgffFirstFillTests.al, on a flat page and a tree page that set a page variable Shown in OnAfterGetRecord.
//   Every fill calls CurrPage.Update(false).
// Text: the steps of PgffFirstFillTests.al and G = GoToKey (row 102), H = filter "Line No." 102.., X = Expand(true),
//   M = action Nop (note M<line>/<shown>), A = action Fill, K = OK. The row is as there; "/shown" follows when Shown differs
//   from line * 100 + Qty.
// Names: N<rows of the fill>; F_ = modes "f", KQ_ = "fkq", A_ / B_ / E_ = indentation levels a / b / e (see PgffSupport.al);
//   the find is FindFirst unless the name says Get (row 102) or Last (FindLast).
codeunit 64316 "PGFF Flat Var Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGFF Cfg";
        Ws: TestPage "PGFF Flat Var";
        Out: Text;

    local procedure Cell(Modes: Text; Rows: Integer; FindMode: Integer; UpdateMode: Integer; Ops: Text; Name: Text; Expected: Text)
    var
        Closing: Text;
        I: Integer;
    begin
        Clear(Ws);
        Cfg.Setup(Modes, Rows, FindMode, UpdateMode);
        Ws.OpenEdit();
        Out := Cfg.Take();
        for I := 1 to StrLen(Ops) do
            Step(CopyStr(Ops, I, 1));
        if CopyStr(Ops, StrLen(Ops)) <> 'K' then
            Ws.Close();
        Closing := Cfg.Take();
        if Closing <> '' then
            Out += ' x' + Closing;
        Assert.AreEqual(Expected, Out, Name);
    end;

    local procedure Step(Op: Text)
    var
        Moved: Boolean;
    begin
        case Op of
            'S':
                Ws.Zone.SetValue('X');
            'O':
                Ws.Other.SetValue('X');
            'A':
                Ws.Fill.Invoke();
            'M':
                Ws.Nop.Invoke();
            'F':
                Moved := Ws.First();
            'N':
                Moved := Ws.Next();
            'P':
                Moved := Ws.Previous();
            'L':
                Moved := Ws.Last();
            'G':
                Moved := Ws.GoToKey('U', 102);
            'H':
                Ws.Filter.SetFilter("Line No.", '102..');
            'K':
                Ws.OK().Invoke();
        end;
        if Op = 'W' then begin
            repeat
                Moved := Ws.Next();
                Note('N', Moved, true);
            until not Moved;
            exit;
        end;
        Note(Op, Moved or not (Op in ['F', 'N', 'P', 'L', 'G']), Op in ['V', 'F', 'N', 'P', 'L', 'G', 'H', 'M', 'O']);
    end;

    local procedure Note(Op: Text; Moved: Boolean; ShowRow: Boolean)
    begin
        Out += ' ' + Op;
        if not Moved then
            Out += '!';
        if ShowRow then
            Out += Cfg.RowShown(Ws.LineNo.Value(), Ws.Qty.Value(), Ws.Shown.Value());
        Out += Cfg.Take();
    end;

    [Test] procedure F_N1_First() begin Cell('f', 1, 1, 1, 'SVFWL', 'F_N1_First', '{O} S{T E R101} V101 F101 N!101 L101'); end;
    [Test] procedure F_N2_First() begin Cell('f', 2, 1, 1, 'SVFWL', 'F_N2_First', '{O} S{T E R101 R102 R101} V101 F101 N102 N!102 L102 x{R102}'); end;
    [Test] procedure F_N3_First() begin Cell('f', 3, 1, 1, 'SVFWL', 'F_N3_First', '{O} S{T E R101..103 R101} V101 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure F_N3_Get() begin Cell('f', 3, 3, 1, 'SVFWL', 'F_N3_Get', '{O} S{T E R102 R103..101} V102 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure F_N20_First() begin Cell('f', 20, 1, 1, 'SVFWL', 'F_N20_First', '{O} S{T E R101..120 R101} V101 F101 N102 N103 N104 N105 N106 N107 N108 N109 N110 N111 N112 N113 N114 N115 N116 N117 N118 N119 N120 N!120 L120 x{R120}'); end;
    [Test] procedure F_N21_First() begin Cell('f', 21, 1, 1, 'SVFWL', 'F_N21_First', '{O} S{T E R101..120 R101} V101 F101 N102 N103 N104 N105 N106 N107 N108 N109 N110 N111 N112 N113 N114 N115 N116 N117 N118 N119 N120{R119..121} N121 N!121 L121'); end;
    [Test] procedure KQ_N3_First() begin Cell('fkq', 3, 1, 1, 'SVFWL', 'KQ_N3_First', '{O} S{T E R103..101 R103} V103:3 F103:3 N102:2 N101:1 N!101:1 L101:1 x{R101}'); end;
    [Test] procedure KQ_N3_Get() begin Cell('fkq', 3, 3, 1, 'SVFWL', 'KQ_N3_Get', '{O} S{T E R102 R101..103} V102:2 F103:3 N102:2 N101:1 N!101:1 L101:1 x{R101}'); end;
    [Test] procedure Close_First() begin Cell('f', 3, 1, 1, 'S', 'Close_First', '{O} S{T E R101..103 R101}'); end;
    [Test] procedure Close_Get() begin Cell('f', 3, 3, 1, 'S', 'Close_Get', '{O} S{T E R102 R103..101} x{R102}'); end;
    [Test] procedure Close_Get_Read() begin Cell('f', 3, 3, 1, 'SV', 'Close_Get_Read', '{O} S{T E R102 R103..101} V102 x{R102}'); end;
    [Test] procedure Close_Last() begin Cell('f', 3, 2, 1, 'S', 'Close_Last', '{O} S{T E R103..101} x{R103}'); end;
    [Test] procedure Close_Next() begin Cell('f', 3, 1, 1, 'SN', 'Close_Next', '{O} S{T E R101..103 R101} N102 x{R102}'); end;
    [Test] procedure Close_NextPrevious() begin Cell('f', 3, 1, 1, 'SNP', 'Close_NextPrevious', '{O} S{T E R101..103 R101} N102 P101'); end;
    [Test] procedure Close_Ok() begin Cell('f', 3, 1, 1, 'SNK', 'Close_Ok', '{O} S{T E R101..103 R101} N102 K{R102}'); end;
    [Test] procedure Nop_AfterNext() begin Cell('f', 3, 1, 1, 'SNMNM', 'Nop_AfterNext', '{O} S{T E R101..103 R101} N102 M102{R102 R102 M102/10212 R102 R102 R103..101} N103 M103{R103 R103 M103/10313 R103 R103..101} x{R103}'); end;
    [Test] procedure Nop_Get() begin Cell('f', 3, 3, 1, 'SM', 'Nop_Get', '{O} S{T E R102 R103..101} M102{R102 R102 M102/10212 R102 R102 R103..101} x{R102}'); end;
    [Test] procedure Other_AfterNext() begin Cell('f', 3, 1, 1, 'SNONO', 'Other_AfterNext', '{O} S{T E R101..103 R101} N102 O102{R102} N103 O103{R103}'); end;
    [Test] procedure Other_Get() begin Cell('f', 3, 3, 1, 'SO', 'Other_Get', '{O} S{T E R102 R103..101} O102{R102}'); end;
    [Test] procedure Action_AfterNext() begin Cell('f', 3, 1, 1, 'SNAVFWL', 'Action_AfterNext', '{O} S{T E R101..103 R101} N102 A{R102 R102 T E R101 R101..103 R101} V101 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure GoTo_N3() begin Cell('f', 3, 1, 1, 'SGWL', 'GoTo_N3', '{O} S{T E R101..103 R101} G102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure Filter_N3() begin Cell('f', 3, 1, 1, 'SHFWL', 'Filter_N3', '{O} S{T E R101..103 R101} H102{R102 R103} F102 N103 N!103 L103'); end;
    [Test] procedure Twice_First() begin Cell('f', 3, 1, 1, 'SSVFWL', 'Twice_First', '{O} S{T E R101..103 R101} S{T E R101..103 R101} V101 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure Twice_Get() begin Cell('f', 3, 3, 1, 'SSVFWL', 'Twice_Get', '{O} S{T E R102 R103..101} S{R102 T E R102 R103..101} V102 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure Twice_Last() begin Cell('f', 3, 2, 1, 'SSVFWL', 'Twice_Last', '{O} S{T E R103..101} S{R103 T E R103..101} V103 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure Twice_FirstLastRow() begin Cell('f', 3, 1, 1, 'SLSVFWL', 'Twice_FirstLastRow', '{O} S{T E R101..103 R101} L103 S{R103 T E R103 R103..101} V103 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure Twice_AfterNext() begin Cell('f', 3, 1, 1, 'SFNSVFWL', 'Twice_AfterNext', '{O} S{T E R101..103 R101} F101 N102 S{R102 T E R102 R102 R103..101} V102 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure Twice_AfterNextGet() begin Cell('f', 3, 3, 1, 'SFNNSVFWL', 'Twice_AfterNextGet', '{O} S{T E R102 R103..101} F101 N102 N103 S{R103 T E R103 R103..101} V103 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure Twice_AfterNext_Close() begin Cell('f', 3, 1, 1, 'SFNS', 'Twice_AfterNext_Close', '{O} S{T E R101..103 R101} F101 N102 S{R102 T E R102 R102 R103..101} x{R102}'); end;
    [Test] procedure Twice_NewKeys() begin Cell('fn', 3, 1, 1, 'SFNSVFWL', 'Twice_NewKeys', '{O} S{T E R101..103 R101} F101 N102 S{R102 T E R201..203 R201} V201 F201 N202 N203 N!203 L203 x{R203}'); end;
    [Test] procedure Twice_NewKeys_Last() begin Cell('fn', 3, 2, 1, 'SFNSVFWL', 'Twice_NewKeys_Last', '{O} S{T E R103..101} F101 N102 S{R102 T E R203..201} V203 F201 N202 N203 N!203 L203 x{R203}'); end;
    [Test] procedure Twice_KQ() begin Cell('fkq', 3, 1, 1, 'SFNSVFWL', 'Twice_KQ', '{O} S{T E R103..101 R103} F103:3 N102:2 S{R102 T E R102 R102 R101..103} V102:2 F103:3 N102:2 N101:1 N!101:1 L101:1 x{R101}'); end;
    [Test] procedure Thrice_KQ() begin Cell('fkq', 3, 1, 1, 'SFNSNSVFWL', 'Thrice_KQ', '{O} S{T E R103..101 R103} F103:3 N102:2 S{R102 T E R102 R102 R101..103} N101:1 S{R101 T E R101 R101..103} V101:1 F103:3 N102:2 N101:1 N!101:1 L101:1 x{R101}'); end;
    [Test] procedure Twice_N20() begin Cell('f', 20, 1, 1, 'SFNNSVFWL', 'Twice_N20', '{O} S{T E R101..120 R101} F101 N102 N103 S{R103 T E R103 R103..120 R103..101} V103 F101 N102 N103 N104 N105 N106 N107 N108 N109 N110 N111 N112 N113 N114 N115 N116 N117 N118 N119 N120 N!120 L120 x{R120}'); end;
}

codeunit 64317 "PGFF Tree Var Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGFF Cfg";
        Ws: TestPage "PGFF Tree Var";
        Out: Text;

    local procedure Cell(Modes: Text; Rows: Integer; FindMode: Integer; UpdateMode: Integer; Ops: Text; Name: Text; Expected: Text)
    var
        Closing: Text;
        I: Integer;
    begin
        Clear(Ws);
        Cfg.Setup(Modes, Rows, FindMode, UpdateMode);
        Ws.OpenEdit();
        Out := Cfg.Take();
        for I := 1 to StrLen(Ops) do
            Step(CopyStr(Ops, I, 1));
        Ws.Close();
        Closing := Cfg.Take();
        if Closing <> '' then
            Out += ' x' + Closing;
        Assert.AreEqual(Expected, Out, Name);
    end;

    local procedure Step(Op: Text)
    var
        Moved: Boolean;
    begin
        case Op of
            'S':
                Ws.Zone.SetValue('X');
            'O':
                Ws.Other.SetValue('X');
            'M':
                Ws.Nop.Invoke();
            'F':
                Moved := Ws.First();
            'N':
                Moved := Ws.Next();
            'L':
                Moved := Ws.Last();
            'X':
                Ws.Expand(true);
        end;
        if Op = 'W' then begin
            repeat
                Moved := Ws.Next();
                Note('N', Moved, true);
            until not Moved;
            exit;
        end;
        Note(Op, Moved or not (Op in ['F', 'N', 'L']), Op in ['V', 'F', 'N', 'L', 'X', 'M', 'O']);
    end;

    local procedure Note(Op: Text; Moved: Boolean; ShowRow: Boolean)
    begin
        Out += ' ' + Op;
        if not Moved then
            Out += '!';
        if ShowRow then
            Out += Cfg.RowShown(Ws.LineNo.Value(), Ws.Qty.Value(), Ws.Shown.Value());
        Out += Cfg.Take();
    end;

    [Test] procedure N2_E_First() begin Cell('fe', 2, 1, 1, 'SVFWL', 'N2_E_First', '{O} S{T E R101 R102 R101} V101 F101 N!101 L101'); end;
    [Test] procedure N5_A_First() begin Cell('fa', 5, 1, 1, 'SVFWL', 'N5_A_First', '{O} S{T E R101..105 R101} V101 F101 N104 N!104 L104 x{R104}'); end;
    [Test] procedure N5_A_Get() begin Cell('fa', 5, 3, 1, 'SVFWL', 'N5_A_Get', '{O} S{T E R102..105 R102 R101} V101 F101 N104 N!104 L104 x{R104}'); end;
    [Test] procedure N4_A_Last() begin Cell('fa', 4, 2, 1, 'SVFWL', 'N4_A_Last', '{O} S{T E R104..101} V101 F101 N104 N!104 L104 x{R104}'); end;
    [Test] procedure N5_B_First() begin Cell('fb', 5, 1, 1, 'SVFWL', 'N5_B_First', '{O} S{T E R101..105 R101} V101 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure KQ_N5_A() begin Cell('fkqa', 5, 1, 1, 'SVFWL', 'KQ_N5_A', '{O} S{T E R105..101 R105} V105 F105 N104 N101:1 N!101:1 L101:1 x{R101}'); end;
    [Test] procedure KQ_N5_B() begin Cell('fkqb', 5, 1, 1, 'SVFWL', 'KQ_N5_B', '{O} S{T E R105..101 R105} V105 F105 N103:3 N!103:3 L103:3 x{R103}'); end;
    [Test] procedure N20_A_First() begin Cell('fa', 20, 1, 1, 'SVFWL', 'N20_A_First', '{O} S{T E R101..120 R101} V101 F101 N104 N107 N110 N113 N116 N119 N!119 L119 x{R119}'); end;
    [Test] procedure N21_A_First() begin Cell('fa', 21, 1, 1, 'SVFWL', 'N21_A_First', '{O} S{T E R101..120 R101 R120 R121} V101 F101 N104 N107 N110 N113 N116 N119 N!119 L119 x{R119}'); end;
    [Test] procedure Close_N5_A_Get() begin Cell('fa', 5, 3, 1, 'S', 'Close_N5_A_Get', '{O} S{T E R102..105 R102 R101}'); end;
    [Test] procedure Close_N3_Get() begin Cell('f', 3, 3, 1, 'S', 'Close_N3_Get', '{O} S{T E R102 R103..101}'); end;
    [Test] procedure Close_N5_A_First() begin Cell('fa', 5, 1, 1, 'S', 'Close_N5_A_First', '{O} S{T E R101..105 R101}'); end;
    [Test] procedure Nop_N5_A() begin Cell('fa', 5, 1, 1, 'SFNM', 'Nop_N5_A', '{O} S{T E R101..105 R101} F101 N104 M104{R104 R104 M104/10400 R104 R104 R105..101} x{R104}'); end;
    [Test] procedure Other_N5_A() begin Cell('fa', 5, 1, 1, 'SFNO', 'Other_N5_A', '{O} S{T E R101..105 R101} F101 N104 O104{R104}'); end;
    [Test] procedure Expand_N5_A() begin Cell('fa', 5, 1, 1, 'SFXWL', 'Expand_N5_A', '{O} S{T E R101..105 R101} F101 X101 N102 N104 N!104 L104 x{R104}'); end;
    [Test] procedure Twice_N5_A() begin Cell('fa', 5, 1, 1, 'SFNSVFWL', 'Twice_N5_A', '{O} S{T E R101..105 R101} F101 N104 S{R104 T E R104 R104 R105..101} V104 F101 N104 N!104 L104 x{R104}'); end;
    [Test] procedure Twice_N5_A_AtOnce() begin Cell('fa', 5, 3, 1, 'SSVFWL', 'Twice_N5_A_AtOnce', '{O} S{T E R102..105 R102 R101} S{T E R101 R101..105 R101} V101 F101 N104 N!104 L104 x{R104}'); end;
    [Test] procedure Twice_N5_A_NewKeys() begin Cell('fan', 5, 1, 1, 'SFNSVFWL', 'Twice_N5_A_NewKeys', '{O} S{T E R101..105 R101} F101 N104 S{R104 T E R201..205 R201} V201 F201 N204 N!204 L204 x{R204}'); end;
    [Test] procedure Twice_KQ_N5_B() begin Cell('fkqb', 5, 1, 1, 'SFNSVFWL', 'Twice_KQ_N5_B', '{O} S{T E R105..101 R105} F105 N103:3 S{R103 T E R103 R103..101 R103..105} V103:3 F105 N103:3 N!103:3 L103:3 x{R103}'); end;
}
