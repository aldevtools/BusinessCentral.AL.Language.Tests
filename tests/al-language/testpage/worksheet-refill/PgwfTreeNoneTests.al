// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-showastree-property
// Scope: in-scope
// Fixtures used: Assert; own objects in PgwfSupport.al and PgwfPages.al (94666 - 94691)
// local object: the page's triggers and properties are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Probe: measured on BC 28.5; every literal is what the service tier produced.
// Facts: a ShowAsTree Worksheet without row triggers over a stored table opens without a row. A header field's OnValidate
//   fills 1 to 45 rows, may set a key or the FlowFilter, may find a row, and may call CurrPage.Update. The client then moves,
//   expands, filters, runs actions or presses OK.
// Text: {O} = OnOpenPage; T / E = start / end of the refill; M<line> = the action Nop. One entry per step: S / O = header
//   field Zone / Other set, V = read the row, F N P L = First, Next, Previous, Last, G = GoToKey(U, 102), H = filter
//   Line No. 102.., X = Expand, I = IsExpanded, A = the refill from an action, M = the action Nop, K = OK. "!" = the call
//   returned false. The row is its line number; ":qty" follows when Qty differs from 11, 12, 13 (lines 101 to 103) and
//   from 0 (all others). O and M also read the row.
// Names: N<rows>, levels (A = 0,1,2; B = 2,1,0; C = 0,0,1; E = 0,1; Z = all 0; none = 1,0), then the find or the steps.
codeunit 94678 "PGWF Tree None Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGWF Cfg";
        Ws: TestPage "PGWF Tree None";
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
            'X':
                Ws.Expand(true);
            'I':
                Moved := Ws.IsExpanded();
            'K':
                Ws.OK().Invoke();
        end;
        if Op = 'W' then begin
            repeat
                Moved := Ws.Next();
                Out += ' N';
                if not Moved then
                    Out += '!';
                Out += Cfg.Row(Ws.LineNo.Value(), Ws.Qty.Value()) + Cfg.Take();
            until not Moved;
            exit;
        end;
        Out += ' ' + Op;
        if (Op in ['F', 'N', 'P', 'L', 'G', 'I']) and not Moved then
            Out += '!';
        if Op in ['V', 'F', 'N', 'P', 'L', 'G', 'H', 'X', 'M', 'O'] then
            Out += Cfg.Row(Ws.LineNo.Value(), Ws.Qty.Value());
        Out += Cfg.Take();
    end;

    [Test] procedure N3_A_First() begin Cell('fa', 3, 1, 1, 'SVFWL', 'N3_A_First', '{O} S{T E} V101 F101 N!101 L101'); end;
    [Test] procedure N5_A_First() begin Cell('fa', 5, 1, 1, 'SVFWL', 'N5_A_First', '{O} S{T E} V101 F101 N104 N!104 L104'); end;
    [Test] procedure N5_A_NoFilter() begin Cell('a', 5, 1, 1, 'SVFWL', 'N5_A_NoFilter', '{O} S{T E} V101 F101 N104 N!104 L104'); end;
    [Test] procedure N5_A_Get() begin Cell('fa', 5, 3, 1, 'SVFWL', 'N5_A_Get', '{O} S{T E} V101 F101 N104 N!104 L104'); end;
    [Test] procedure N5_A_Get_Next() begin Cell('fa', 5, 3, 1, 'SVNPP', 'N5_A_Get_Next', '{O} S{T E} V101 N104 P101 P!101'); end;
    [Test] procedure N5_A_Last() begin Cell('fa', 5, 2, 1, 'SVFWL', 'N5_A_Last', '{O} S{T E} V101 F101 N104 N!104 L104'); end;
    [Test] procedure N4_A_Last() begin Cell('fa', 4, 2, 1, 'SVFWL', 'N4_A_Last', '{O} S{T E} V101 F101 N104 N!104 L104'); end;
    [Test] procedure N4_A_Last_Next() begin Cell('fa', 4, 2, 1, 'SVNPP', 'N4_A_Last_Next', '{O} S{T E} V101 N104 P101 P!101'); end;
    [Test] procedure N5_A_NoFind_Others() begin Cell('foa', 5, 0, 1, 'SVFWL', 'N5_A_NoFind_Others', '{O} S{T E} V101 F101 N104 N!104 L104'); end;
    [Test] procedure N5_A_UpdT() begin Cell('fa', 5, 1, 2, 'SVFWL', 'N5_A_UpdT', '{O} S{T E} V101 F101 N104 N!104 L104'); end;
    [Test] procedure N5_A_NoUpd() begin Cell('fa', 5, 1, 0, 'SVFWL', 'N5_A_NoUpd', '{O} S{T E} V101 F101 N104 N!104 L104'); end;
    [Test] procedure N5_A_LastFirst() begin Cell('fa', 5, 1, 1, 'SLPP', 'N5_A_LastFirst', '{O} S{T E} L104 P101 P!101'); end;
    [Test] procedure N5_B_First() begin Cell('fb', 5, 1, 1, 'SVFWL', 'N5_B_First', '{O} S{T E} V101 F101 N102 N103 N!103 L103'); end;
    [Test] procedure N5_B_Get() begin Cell('fb', 5, 3, 1, 'SVFWL', 'N5_B_Get', '{O} S{T E} V101 F101 N102 N103 N!103 L103'); end;
    [Test] procedure N5_C_First() begin Cell('fc', 5, 1, 1, 'SVFWL', 'N5_C_First', '{O} S{T E} V101 F101 N102 N104 N105 N!105 L105'); end;
    [Test] procedure N5_C_Get() begin Cell('fc', 5, 3, 1, 'SVFWL', 'N5_C_Get', '{O} S{T E} V101 F101 N102 N104 N105 N!105 L105'); end;
    [Test] procedure N2_E_First() begin Cell('fe', 2, 1, 1, 'SVFWL', 'N2_E_First', '{O} S{T E} V101 F101 N!101 L101'); end;
    [Test] procedure N3_Z_First() begin Cell('fz', 3, 1, 1, 'SVFWL', 'N3_Z_First', '{O} S{T E} V101 F101 N102 N103 N!103 L103'); end;
    [Test] procedure N3_Z_Get() begin Cell('fz', 3, 3, 1, 'SVFWL', 'N3_Z_Get', '{O} S{T E} V101 F101 N102 N103 N!103 L103'); end;
    [Test] procedure N3_First() begin Cell('f', 3, 1, 1, 'SVFWL', 'N3_First', '{O} S{T E} V101 F101 N102 N!102 L102'); end;
    [Test] procedure N1_First() begin Cell('f', 1, 1, 1, 'SVFWL', 'N1_First', '{O} S{T E} V101 F101 N!101 L101'); end;
    [Test] procedure N20_A_First() begin Cell('fa', 20, 1, 1, 'SVFWL', 'N20_A_First', '{O} S{T E} V101 F101 N104 N107 N110 N113 N116 N119 N!119 L119'); end;
    [Test] procedure N21_A_First() begin Cell('fa', 21, 1, 1, 'SVFWL', 'N21_A_First', '{O} S{T E} V101 F101 N104 N107 N110 N113 N116 N119 N!119 L119'); end;
    [Test] procedure N45_A_First() begin Cell('fa', 45, 1, 1, 'SVFWL', 'N45_A_First', '{O} S{T E} V101 F101 N104 N107 N110 N113 N116 N119 N122 N125 N128 N131 N134 N137 N140 N143 N!143 L143'); end;
    [Test] procedure KQ_N5_A() begin Cell('fkqa', 5, 1, 1, 'SVFWL', 'KQ_N5_A', '{O} S{T E} V105 F105 N104 N101:1 N!101:1 L101:1'); end;
    [Test] procedure KQ_N5_B() begin Cell('fkqb', 5, 1, 1, 'SVFWL', 'KQ_N5_B', '{O} S{T E} V105 F105 N103:3 N!103:3 L103:3'); end;
    [Test] procedure KQ_N3() begin Cell('fkq', 3, 1, 1, 'SVFWL', 'KQ_N3', '{O} S{T E} V103:3 F103:3 N102:2 N!102:2 L102:2'); end;
    [Test] procedure Twice_N5_A() begin Cell('fa', 5, 1, 1, 'SVFNSVFWL', 'Twice_N5_A', '{O} S{T E} V101 F101 N104 S{T E} V104 F101 N104 N!104 L104'); end;
    [Test] procedure Twice_N5_A_AtOnce() begin Cell('fa', 5, 1, 1, 'SSVFWL', 'Twice_N5_A_AtOnce', '{O} S{T E} S{T E} V101 F101 N104 N!104 L104'); end;
    [Test] procedure Twice_N5_A_Get() begin Cell('fa', 5, 3, 1, 'SVFNSVFWL', 'Twice_N5_A_Get', '{O} S{T E} V101 F101 N104 S{T E} V104 F101 N104 N!104 L104'); end;
    [Test] procedure Twice_N5_A_NewKeys() begin Cell('fan', 5, 1, 1, 'SVFNSVFWL', 'Twice_N5_A_NewKeys', '{O} S{T E} V101 F101 N104 S{T E} V201 F201 N204 N!204 L204'); end;
    [Test] procedure Thrice_N5_A() begin Cell('fa', 5, 1, 1, 'SFNSSVFWL', 'Thrice_N5_A', '{O} S{T E} F101 N104 S{T E} S{T E} V104 F101 N104 N!104 L104'); end;
    [Test] procedure Expand_N5_A() begin Cell('fa', 5, 1, 1, 'SFXVWL', 'Expand_N5_A', '{O} S{T E} F101 X101 V101 N102 N104 N!104 L104'); end;
    [Test] procedure Expand_N5_A_Twice() begin Cell('fa', 5, 1, 1, 'SFXNSVFWL', 'Expand_N5_A_Twice', '{O} S{T E} F101 X101 N102 S{T E} V102 F101 N102 N104 N!104 L104'); end;
    [Test] procedure Expanded_N5_A_Get() begin Cell('fa', 5, 3, 1, 'SVI', 'Expanded_N5_A_Get', '{O} S{T E} V101 I!'); end;
    [Test] procedure GoTo_N5_A() begin Cell('fa', 5, 1, 1, 'SGV', 'GoTo_N5_A', '{O} S{T E} G!101 V101'); end;
    [Test] procedure GoTo_N3() begin Cell('f', 3, 1, 1, 'SGVWL', 'GoTo_N3', '{O} S{T E} G102 V102 N!102 L102'); end;
    [Test] procedure Filter_N5_A() begin Cell('fa', 5, 1, 1, 'SHFWL', 'Filter_N5_A', '{O} S{T E} H102 F102 N104 N!104 L104'); end;
    [Test] procedure Nop_N5_A() begin Cell('fa', 5, 1, 1, 'SFNMFWL', 'Nop_N5_A', '{O} S{T E} F101 N104 M104{M104} F101 N104 N!104 L104'); end;
    [Test] procedure Nop_N5_A_Get() begin Cell('fa', 5, 3, 1, 'SMFWL', 'Nop_N5_A_Get', '{O} S{T E} M101{M101} F101 N104 N!104 L104'); end;
    [Test] procedure Other_N5_A() begin Cell('fa', 5, 1, 1, 'SFNOFWL', 'Other_N5_A', '{O} S{T E} F101 N104 O104 F101 N104 N!104 L104'); end;
    [Test] procedure Action_N5_A() begin Cell('fa', 5, 1, 1, 'SFNAVFWL', 'Action_N5_A', '{O} S{T E} F101 N104 A{T E} V101 F101 N104 N!104 L104'); end;
    [Test] procedure Action_N5_A_First() begin Cell('fa', 5, 1, 1, 'AVFWL', 'Action_N5_A_First', '{O} A{T E} V101 F101 N104 N!104 L104'); end;
    [Test] procedure Ok_N5_A() begin Cell('fa', 5, 1, 1, 'SFNK', 'Ok_N5_A', '{O} S{T E} F101 N104 K'); end;
}
