// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Assert; own objects in PgffSupport.al and PgffFirstFillPages.al
// local object: the page's triggers and properties are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Probe: measured on BC 28.5; every literal is what the service tier produced.
// Facts: a Worksheet over a stored table opens without a row. A header field's OnValidate deletes and inserts the rows, finds
//   one (or none) and calls CurrPage.Update. Then the client reads and walks the rows.
// Text: {O} = OnOpenPage; T / E = start / end of the refill; R<line> = OnAfterGetRecord (R101..103 = R101 R102 R103);
//   x{..} = notes at Close. Then one entry per step: S = header field set, O = other header field set, V = read the row,
//   F N P L = First, Next, Previous, Last, W = Next until it returns false (one N entry each). "!" = the move returned false.
//   The row is its line number; ":qty" follows when Qty differs from 11, 12, 13 (lines 101 to 103) and from 0.
// Names: N<rows of the fill>; F_ = modes "fo", K_ = "fk", Q_ = "fq", KQ_ = "fokq" (see PgffSupport.al); the find is
//   FindFirst unless the name says NoFind, LastRow (FindLast) or Get (row 102); UpdT = CurrPage.Update(true);
//   View = OpenView; Twice = two fills.
codeunit 64313 "PGFF Agr Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGFF Cfg";
        Ws: TestPage "PGFF Agr";
        Out: Text;

    local procedure Cell(Modes: Text; Rows: Integer; FindMode: Integer; UpdateMode: Integer; View: Boolean; Ops: Text; Name: Text; Expected: Text)
    var
        Closing: Text;
        I: Integer;
    begin
        Clear(Ws);
        Cfg.Setup(Modes, Rows, FindMode, UpdateMode);
        if View then
            Ws.OpenView()
        else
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
            'F':
                Moved := Ws.First();
            'N':
                Moved := Ws.Next();
            'P':
                Moved := Ws.Previous();
            'L':
                Moved := Ws.Last();
        end;
        if Op = 'W' then begin
            repeat
                Moved := Ws.Next();
                Note('N', Moved, true);
            until not Moved;
            exit;
        end;
        Note(Op, Moved or not (Op in ['F', 'N', 'P', 'L']), Op in ['V', 'F', 'N', 'P', 'L']);
    end;

    local procedure Note(Op: Text; Moved: Boolean; ShowRow: Boolean)
    begin
        Out += ' ' + Op;
        if not Moved then
            Out += '!';
        if ShowRow then
            Out += Cfg.Row(Ws.LineNo.Value(), Ws.Qty.Value());
        Out += Cfg.Take();
    end;

    [Test] procedure N1_First() begin Cell('', 1, 1, 1, false, 'SVFWL', 'N1_First', '{O} S{T E R101} V101 F101 N!101 L101'); end;
    [Test] procedure N2_First() begin Cell('', 2, 1, 1, false, 'SVFWL', 'N2_First', '{O} S{T E R101 R102 R101} V101 F101 N102 N!102 L102 x{R102}'); end;
    [Test] procedure N3_First() begin Cell('', 3, 1, 1, false, 'SVFWL', 'N3_First', '{O} S{T E R101..103 R101} V101 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure N20_First() begin Cell('', 20, 1, 1, false, 'SVFWL', 'N20_First', '{O} S{T E R101..120 R101} V101 F101 N102 N103 N104 N105 N106 N107 N108 N109 N110 N111 N112 N113 N114 N115 N116 N117 N118 N119 N120 N!120 L120 x{R120}'); end;
    [Test] procedure N21_First() begin Cell('', 21, 1, 1, false, 'SVFWL', 'N21_First', '{O} S{T E R101..120 R101} V101 F101 N102 N103 N104 N105 N106 N107 N108 N109 N110 N111 N112 N113 N114 N115 N116 N117 N118 N119 N120{R119..121} N121 N!121 L121'); end;
    [Test] procedure N45_First() begin Cell('', 45, 1, 1, false, 'SVFWL', 'N45_First', '{O} S{T E R101..120 R101} V101 F101 N102 N103 N104 N105 N106 N107 N108 N109 N110 N111 N112 N113 N114 N115 N116 N117 N118 N119 N120{R119..140} N121 N122 N123 N124 N125 N126 N127 N128 N129 N130 N131 N132 N133 N134 N135 N136 N137 N138 N139 N140{R139..145} N141 N142 N143 N144 N145 N!145 L145'); end;
    [Test] procedure N3_First_Next() begin Cell('', 3, 1, 1, false, 'SVWL', 'N3_First_Next', '{O} S{T E R101..103 R101} V101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure N3_NoFind() begin Cell('', 3, 0, 1, false, 'SVFWL', 'N3_NoFind', '{O} S{T E R101..103 R101} V101 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure N3_LastRow() begin Cell('', 3, 2, 1, false, 'SVFWL', 'N3_LastRow', '{O} S{T E R103..101} V103 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure N3_Get() begin Cell('', 3, 3, 1, false, 'SVFWL', 'N3_Get', '{O} S{T E R102 R103..101} V102 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure N3_Get_Next() begin Cell('', 3, 3, 1, false, 'SVNPP', 'N3_Get_Next', '{O} S{T E R102 R103..101} V102 N103 P102 P101'); end;
    [Test] procedure N3_UpdT() begin Cell('', 3, 1, 2, false, 'SVFWL', 'N3_UpdT', '{O} S{T E R101..103 R101} V101 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure N3_View() begin Cell('', 3, 1, 1, true, 'SVFWL', 'N3_View', '{O} S{T E R101..103 R101} V101 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure F_N3_Others() begin Cell('fo', 3, 1, 1, false, 'SVFWL', 'F_N3_Others', '{O} S{T E R101..103 R101} V101 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure F_N3_Others_NoFind() begin Cell('fo', 3, 0, 1, false, 'SVFWL', 'F_N3_Others_NoFind', '{O} S{T E R101..103 R101} V101 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure F_N3_Others_Get() begin Cell('fo', 3, 3, 1, false, 'SVFWL', 'F_N3_Others_Get', '{O} S{T E R102 R103..101} V102 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure K_After_N3() begin Cell('fk', 3, 1, 1, false, 'SVFWL', 'K_After_N3', '{O} S{T E R103..101 R103} V103 F103 N102 N101 N!101 L101 x{R101}'); end;
    [Test] procedure K_After_N3_Get() begin Cell('fk', 3, 3, 1, false, 'SVFWL', 'K_After_N3_Get', '{O} S{T E R102 R101..103} V102 F103 N102 N101 N!101 L101 x{R101}'); end;
    [Test] procedure Q_After_N3() begin Cell('fq', 3, 1, 1, false, 'SVFWL', 'Q_After_N3', '{O} S{T E R101..103 R101} V101:1 F101:1 N102 N103 N!103 L103:3 x{R103}'); end;
    [Test] procedure KQ_After_N3_Others() begin Cell('fokq', 3, 1, 1, false, 'SVFWL', 'KQ_After_N3_Others', '{O} S{T E R103..101 R103} V103:3 F103:3 N102 N101 N!101 L101:1 x{R101}'); end;
    [Test] procedure Twice_N3() begin Cell('', 3, 1, 1, false, 'SVSVFWL', 'Twice_N3', '{O} S{T E R101..103 R101} V101 S{T E R101..103 R101} V101 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure Twice_F_N3_Others() begin Cell('fo', 3, 1, 1, false, 'SVFNSVFWL', 'Twice_F_N3_Others', '{O} S{T E R101..103 R101} V101 F101 N102 S{R102 T E R102 R102 R103..101} V102 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure Twice_F_N3_NoRead() begin Cell('fo', 3, 1, 1, false, 'SSVFWL', 'Twice_F_N3_NoRead', '{O} S{T E R101..103 R101} S{T E R101..103 R101} V101 F101 N102 N103 N!103 L103 x{R103}'); end;
    [Test] procedure OtherField_F_N3() begin Cell('fo', 3, 1, 1, false, 'OSVFWL', 'OtherField_F_N3', '{O} O S{T E R101..103 R101} V101 F101 N102 N103 N!103 L103 x{R103}'); end;
}

codeunit 64314 "PGFF None Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGFF Cfg";
        Ws: TestPage "PGFF None";
        Out: Text;

    local procedure Cell(Modes: Text; Rows: Integer; FindMode: Integer; UpdateMode: Integer; View: Boolean; Ops: Text; Name: Text; Expected: Text)
    var
        Closing: Text;
        I: Integer;
    begin
        Clear(Ws);
        Cfg.Setup(Modes, Rows, FindMode, UpdateMode);
        if View then
            Ws.OpenView()
        else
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
            'F':
                Moved := Ws.First();
            'N':
                Moved := Ws.Next();
            'P':
                Moved := Ws.Previous();
            'L':
                Moved := Ws.Last();
        end;
        if Op = 'W' then begin
            repeat
                Moved := Ws.Next();
                Note('N', Moved, true);
            until not Moved;
            exit;
        end;
        Note(Op, Moved or not (Op in ['F', 'N', 'P', 'L']), Op in ['V', 'F', 'N', 'P', 'L']);
    end;

    local procedure Note(Op: Text; Moved: Boolean; ShowRow: Boolean)
    begin
        Out += ' ' + Op;
        if not Moved then
            Out += '!';
        if ShowRow then
            Out += Cfg.Row(Ws.LineNo.Value(), Ws.Qty.Value());
        Out += Cfg.Take();
    end;

    [Test] procedure N1_First() begin Cell('', 1, 1, 1, false, 'SVFWL', 'N1_First', '{O} S{T E} V101 F101 N!101 L101'); end;
    [Test] procedure N3_First() begin Cell('', 3, 1, 1, false, 'SVFWL', 'N3_First', '{O} S{T E} V101 F101 N102 N103 N!103 L103'); end;
    [Test] procedure N21_First() begin Cell('', 21, 1, 1, false, 'SVFWL', 'N21_First', '{O} S{T E} V101 F101 N102 N103 N104 N105 N106 N107 N108 N109 N110 N111 N112 N113 N114 N115 N116 N117 N118 N119 N120 N121 N!121 L121'); end;
    [Test] procedure N3_NoFind() begin Cell('', 3, 0, 1, false, 'SVFWL', 'N3_NoFind', '{O} S{T E} V101 F101 N102 N103 N!103 L103'); end;
    [Test] procedure N3_LastRow() begin Cell('', 3, 2, 1, false, 'SVFWL', 'N3_LastRow', '{O} S{T E} V103 F101 N102 N103 N!103 L103'); end;
    [Test] procedure N3_Get_Next() begin Cell('', 3, 3, 1, false, 'SVNPP', 'N3_Get_Next', '{O} S{T E} V102 N103 P102 P101'); end;
    [Test] procedure F_N3_Others() begin Cell('fo', 3, 1, 1, false, 'SVFWL', 'F_N3_Others', '{O} S{T E} V101 F101 N102 N103 N!103 L103'); end;
    [Test] procedure F_N3_Others_View() begin Cell('fo', 3, 1, 1, true, 'SVFWL', 'F_N3_Others_View', '{O} S{T E} V101 F101 N102 N103 N!103 L103'); end;
    [Test] procedure K_After_N3_Get() begin Cell('fk', 3, 3, 1, false, 'SVFWL', 'K_After_N3_Get', '{O} S{T E} V102 F103 N102 N101 N!101 L101'); end;
    [Test] procedure Twice_F_N3_Others() begin Cell('fo', 3, 1, 1, false, 'SVFNSVFWL', 'Twice_F_N3_Others', '{O} S{T E} V101 F101 N102 S{T E} V102 F101 N102 N103 N!103 L103'); end;
}

codeunit 64315 "PGFF Tree Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGFF Cfg";
        Ws: TestPage "PGFF Tree";
        Out: Text;

    local procedure Cell(Modes: Text; Rows: Integer; FindMode: Integer; UpdateMode: Integer; View: Boolean; Ops: Text; Name: Text; Expected: Text)
    var
        Closing: Text;
        I: Integer;
    begin
        Clear(Ws);
        Cfg.Setup(Modes, Rows, FindMode, UpdateMode);
        if View then
            Ws.OpenView()
        else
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
            'F':
                Moved := Ws.First();
            'N':
                Moved := Ws.Next();
            'L':
                Moved := Ws.Last();
        end;
        if Op = 'W' then begin
            repeat
                Moved := Ws.Next();
                Note('N', Moved, true);
            until not Moved;
            exit;
        end;
        Note(Op, Moved or not (Op in ['F', 'N', 'L']), Op in ['V', 'F', 'N', 'L']);
    end;

    local procedure Note(Op: Text; Moved: Boolean; ShowRow: Boolean)
    begin
        Out += ' ' + Op;
        if not Moved then
            Out += '!';
        if ShowRow then
            Out += Cfg.Row(Ws.LineNo.Value(), Ws.Qty.Value());
        Out += Cfg.Take();
    end;

    [Test] procedure N3_First() begin Cell('', 3, 1, 1, false, 'SVFWL', 'N3_First', '{O} S{T E R101..103 R101} V101 F101 N102 N!102 L102 x{R102}'); end;
    [Test] procedure N3_Get() begin Cell('', 3, 3, 1, false, 'SVFWL', 'N3_Get', '{O} S{T E R102 R103..101} V101 F101 N102 N!102 L102 x{R102}'); end;
    [Test] procedure N21_First() begin Cell('', 21, 1, 1, false, 'SVFWL', 'N21_First', '{O} S{T E R101..120 R101 R120 R121} V101 F101 N102 N104 N106 N108 N110 N112 N114 N116 N118 N120 N!120 L120 x{R120}'); end;
    [Test] procedure F_N1() begin Cell('fo', 1, 1, 1, false, 'SVFWL', 'F_N1', '{O} S{T E R101} V101 F101 N!101 L101'); end;
    [Test] procedure F_N2() begin Cell('fo', 2, 1, 1, false, 'SVFWL', 'F_N2', '{O} S{T E R101 R102 R101} V101 F101 N102 N!102 L102 x{R102}'); end;
    [Test] procedure F_N3() begin Cell('fo', 3, 1, 1, false, 'SVFWL', 'F_N3', '{O} S{T E R101..103 R101} V101 F101 N102 N!102 L102 x{R102}'); end;
    [Test] procedure F_N3_Next() begin Cell('fo', 3, 1, 1, false, 'SVWL', 'F_N3_Next', '{O} S{T E R101..103 R101} V101 N102 N!102 L102 x{R102}'); end;
    [Test] procedure F_N3_NoFind() begin Cell('fo', 3, 0, 1, false, 'SVFWL', 'F_N3_NoFind', '{O} S{T E R101..103 R101} V101 F101 N102 N!102 L102 x{R102}'); end;
    [Test] procedure F_N3_LastRow() begin Cell('fo', 3, 2, 1, false, 'SVFWL', 'F_N3_LastRow', '{O} S{T E R103..101} V101 F101 N102 N!102 L102 x{R102}'); end;
    [Test] procedure F_N3_View() begin Cell('fo', 3, 1, 1, true, 'SVFWL', 'F_N3_View', '{O} S{T E R101..103 R101} V101 F101 N102 N!102 L102 x{R102}'); end;
    [Test] procedure KQ_N3() begin Cell('fokq', 3, 1, 1, false, 'SVFWL', 'KQ_N3', '{O} S{T E R103..101 R103} V103:3 F103:3 N102 N!102 L102:2 x{R102}'); end;
    [Test] procedure KQ_N3_Get() begin Cell('fokq', 3, 3, 1, false, 'SVFWL', 'KQ_N3_Get', '{O} S{T E R102 R101..103} V103:3 F103:3 N102 N!102 L102:2 x{R102}'); end;
    [Test] procedure KQ_N3_Twice() begin Cell('fokq', 3, 1, 1, false, 'SVFNSVFWL', 'KQ_N3_Twice', '{O} S{T E R103..101 R103} V103:3 F103:3 N102:2 S{R102 T E R102 R102 R101..103} V102:2 F103:3 N102 N!102 L102:2 x{R102}'); end;
    [Test] procedure KQ_N3_OtherField() begin Cell('fokq', 3, 1, 1, false, 'OSVFWL', 'KQ_N3_OtherField', '{O} O S{T E R103..101 R103} V103:3 F103:3 N102 N!102 L102:2 x{R102}'); end;
}
