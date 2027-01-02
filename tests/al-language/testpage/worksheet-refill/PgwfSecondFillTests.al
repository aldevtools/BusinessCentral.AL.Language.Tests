// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Assert; own objects in PgwfSupport.al and PgwfPages.al (94666 - 94691)
// local object: the page's triggers and properties are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Probe: measured on BC 28.5; every literal is what the service tier produced.
// Facts: a Worksheet over a stored table (Insert/Modify/DeleteAllowed false) opens without a row. A header field's OnValidate
//   deletes and inserts the rows, finds one (FindFirst or Get) and may call CurrPage.Update. Then the client reads, moves,
//   runs an action, and sets the field a second time.
// Text: {O} = OnOpenPage; T / E = start / end of the refill; R<line> = OnAfterGetRecord (R101..103 = R101 R102 R103);
//   C<line>/<xRec line> = OnAfterGetCurrRecord; M<line>/<indent>, A<line>, Y<line> = action notes; x{..} = notes at Close.
//   Then one entry per step: S = header field set, V = read the row, F N L = First, Next, Last, G = GoToRecord(U 102),
//   R T Y Z = actions, u = the next fill calls no CurrPage.Update. "!" = the move returned false.
//   The row is its line number; ":qty" follows when Qty differs from 11, 12, 13 (lines 101 to 103) and from 0 (all others).
// Action tests: <find mode>_<move before>_<action>. F1 = FindFirst, F3 = Get(U, 102).
// Second-fill tests: rows of the second fill (More 5, Fewer 2, Other = keys 201.., Empty 0, Same 3), then NoUpd = the second
//   fill calls no CurrPage.Update, AtOnce = no move between the fills, Plain = no fill calls CurrPage.Update.
codeunit 94681 "PGWF Act Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGWF Cfg";
        Ws: TestPage "PGWF SF None";
        Out: Text;

    local procedure Cell(FindMode: Integer; Ops: Text; Name: Text; Expected: Text)
    var
        Closing: Text;
        I: Integer;
    begin
        Clear(Ws);
        Cfg.Setup('f', 3, FindMode, 1);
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
        PgwfRow: Record "PGWF Row";
        Moved: Boolean;
    begin
        case Op of
            'S':
                Ws.Zone.SetValue('X');
            'F':
                Moved := Ws.First();
            'N':
                Moved := Ws.Next();
            'G':
                begin
                    PgwfRow.Get('U', 102);
                    Moved := Ws.GoToRecord(PgwfRow);
                end;
            'R':
                Ws.Read.Invoke();
            'T':
                Ws.Move.Invoke();
            'Y':
                Ws.Change.Invoke();
            'Z':
                Ws.Idle.Invoke();
        end;
        Out += ' ' + Op;
        if (Op in ['F', 'N', 'G']) and not Moved then
            Out += '!';
        Out += Cfg.Row(Ws.LineNo.Value(), Ws.Qty.Value()) + Cfg.Take();
    end;

    [Test] procedure F1_Read() begin Cell(1, 'SRVNVFVR', 'F1_Read', '{O} S101{T E} R101{M101/1} V101 N102 V102 F101 V101 R101{M101/1}'); end;
    [Test] procedure F1_First_Read() begin Cell(1, 'SFRVNVFVR', 'F1_First_Read', '{O} S101{T E} F101 R101{M101/1} V101 N102 V102 F101 V101 R101{M101/1}'); end;
    [Test] procedure F1_Next_Read() begin Cell(1, 'SNRVNVFVR', 'F1_Next_Read', '{O} S101{T E} N102 R102{M102/0} V102 N103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F1_Goto_Read() begin Cell(1, 'SGRVNVFVR', 'F1_Goto_Read', '{O} S101{T E} G102 R102{M102/0} V102 N103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F1_Move() begin Cell(1, 'STVNVFVR', 'F1_Move', '{O} S101{T E} T102{A102} V102 N103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F1_First_Move() begin Cell(1, 'SFTVNVFVR', 'F1_First_Move', '{O} S101{T E} F101 T102{A102} V102 N103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F1_Next_Move() begin Cell(1, 'SNTVNVFVR', 'F1_Next_Move', '{O} S101{T E} N102 T103{A103} V103 N!103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F1_Goto_Move() begin Cell(1, 'SGTVNVFVR', 'F1_Goto_Move', '{O} S101{T E} G102 T103{A103} V103 N!103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F1_Change() begin Cell(1, 'SYVNVFVR', 'F1_Change', '{O} S101{T E} Y101{Y101} V101 N102 V102 F101 V101 R101{M101/6}'); end;
    [Test] procedure F1_First_Change() begin Cell(1, 'SFYVNVFVR', 'F1_First_Change', '{O} S101{T E} F101 Y101{Y101} V101 N102 V102 F101 V101 R101{M101/6}'); end;
    [Test] procedure F1_Next_Change() begin Cell(1, 'SNYVNVFVR', 'F1_Next_Change', '{O} S101{T E} N102 Y102{Y102} V102 N103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F1_Goto_Change() begin Cell(1, 'SGYVNVFVR', 'F1_Goto_Change', '{O} S101{T E} G102 Y102{Y102} V102 N103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F1_Idle() begin Cell(1, 'SZVNVFVR', 'F1_Idle', '{O} S101{T E} Z101 V101 N102 V102 F101 V101 R101{M101/1}'); end;
    [Test] procedure F1_First_Idle() begin Cell(1, 'SFZVNVFVR', 'F1_First_Idle', '{O} S101{T E} F101 Z101 V101 N102 V102 F101 V101 R101{M101/1}'); end;
    [Test] procedure F1_Next_Idle() begin Cell(1, 'SNZVNVFVR', 'F1_Next_Idle', '{O} S101{T E} N102 Z102 V102 N103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F1_Goto_Idle() begin Cell(1, 'SGZVNVFVR', 'F1_Goto_Idle', '{O} S101{T E} G102 Z102 V102 N103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F3_Read() begin Cell(3, 'SRVNVFVR', 'F3_Read', '{O} S102{T E} R102{M102/0} V102 N103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F3_First_Read() begin Cell(3, 'SFRVNVFVR', 'F3_First_Read', '{O} S102{T E} F101 R101{M101/1} V101 N102 V102 F101 V101 R101{M101/1}'); end;
    [Test] procedure F3_Next_Read() begin Cell(3, 'SNRVNVFVR', 'F3_Next_Read', '{O} S102{T E} N103 R103{M103/1} V103 N!103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F3_Goto_Read() begin Cell(3, 'SGRVNVFVR', 'F3_Goto_Read', '{O} S102{T E} G102 R102{M102/0} V102 N103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F3_Move() begin Cell(3, 'STVNVFVR', 'F3_Move', '{O} S102{T E} T103{A103} V103 N!103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F3_First_Move() begin Cell(3, 'SFTVNVFVR', 'F3_First_Move', '{O} S102{T E} F101 T102{A102} V102 N103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F3_Next_Move() begin Cell(3, 'SNTVNVFVR', 'F3_Next_Move', '{O} S102{T E} N103 T103{A103} V103 N!103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F3_Goto_Move() begin Cell(3, 'SGTVNVFVR', 'F3_Goto_Move', '{O} S102{T E} G102 T103{A103} V103 N!103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F3_Change() begin Cell(3, 'SYVNVFVR', 'F3_Change', '{O} S102{T E} Y102{Y102} V102 N103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F3_First_Change() begin Cell(3, 'SFYVNVFVR', 'F3_First_Change', '{O} S102{T E} F101 Y101{Y101} V101 N102 V102 F101 V101 R101{M101/6}'); end;
    [Test] procedure F3_Next_Change() begin Cell(3, 'SNYVNVFVR', 'F3_Next_Change', '{O} S102{T E} N103 Y103{Y103} V103 N!103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F3_Goto_Change() begin Cell(3, 'SGYVNVFVR', 'F3_Goto_Change', '{O} S102{T E} G102 Y102{Y102} V102 N103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F3_Idle() begin Cell(3, 'SZVNVFVR', 'F3_Idle', '{O} S102{T E} Z102 V102 N103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F3_First_Idle() begin Cell(3, 'SFZVNVFVR', 'F3_First_Idle', '{O} S102{T E} F101 Z101 V101 N102 V102 F101 V101 R101{M101/1}'); end;
    [Test] procedure F3_Next_Idle() begin Cell(3, 'SNZVNVFVR', 'F3_Next_Idle', '{O} S102{T E} N103 Z103 V103 N!103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure F3_Goto_Idle() begin Cell(3, 'SGZVNVFVR', 'F3_Goto_Idle', '{O} S102{T E} G102 Z102 V102 N103 V103 F101 V101 R101{M101/1}'); end;
}

codeunit 94689 "PGWF SF None Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGWF Cfg";
        Ws: TestPage "PGWF SF None";
        Out: Text;

    local procedure Cell(Modes: Text; Second: Integer; UpdateMode: Integer; Ops: Text; Name: Text; Expected: Text)
    var
        Closing: Text;
        I: Integer;
    begin
        Clear(Ws);
        Cfg.Setup(Modes, 3, 1, UpdateMode);
        Cfg.Second(Second);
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
        Steps: Integer;
    begin
        case Op of
            'S':
                Ws.Zone.SetValue('X' + Format(StrLen(Out)));
            'u':
                Cfg.NoUpdate();
            'F':
                Moved := Ws.First();
            'N':
                Moved := Ws.Next();
            'L':
                Moved := Ws.Last();
            'R':
                Ws.Read.Invoke();
        end;
        if Op = 'W' then begin
            repeat
                Moved := Ws.Next();
                Steps += 1;
                Note('N', Moved);
            until (not Moved) or (Steps > 8);
            exit;
        end;
        Note(Op, Moved or not (Op in ['F', 'N', 'L']));
    end;

    local procedure Note(Op: Text; Moved: Boolean)
    begin
        Out += ' ' + Op;
        if not Moved then
            Out += '!';
        Out += Cfg.Row(Ws.LineNo.Value(), Ws.Qty.Value()) + Cfg.Take();
    end;

    [Test] procedure More() begin Cell('f', 5, 1, 'SNSVFWLVR', 'More', '{O} S101{T E} N102 S102{T E} V102 F101 N102 N103 N104 N105 N!105 L105 V105 R105{M105/1}'); end;
    [Test] procedure Fewer() begin Cell('f', 2, 1, 'SNSVFWLVR', 'Fewer', '{O} S101{T E} N102 S102{T E} V102 F101 N102 N!102 L102 V102 R102{M102/0}'); end;
    [Test] procedure Other() begin Cell('fn', 3, 1, 'SNSVFWLVR', 'Other', '{O} S101{T E} N102 S201{T E} V201 F201 N202 N203 N!203 L203 V203 R203{M203/1}'); end;
    [Test] procedure Empty() begin Cell('f', 0, 1, 'SNSVFWLVR', 'Empty', '{O} S101{T E} N102 S:{T E} V: F!: N!: L!: V: R:{M0/0}'); end;
    [Test] procedure Same() begin Cell('f', 3, 1, 'SNSVFWLVR', 'Same', '{O} S101{T E} N102 S102{T E} V102 F101 N102 N103 N!103 L103 V103 R103{M103/1}'); end;
    [Test] procedure More_NoUpd() begin Cell('f', 5, 1, 'SNuSVFWLVR', 'More_NoUpd', '{O} S101{T E} N102 u102 S102{T E} V102 F101 N102 N103 N104 N105 N!105 L105 V105 R105{M105/1}'); end;
    [Test] procedure Fewer_NoUpd() begin Cell('f', 2, 1, 'SNuSVFWLVR', 'Fewer_NoUpd', '{O} S101{T E} N102 u102 S102{T E} V102 F101 N102 N!102 L102 V102 R102{M102/0}'); end;
    [Test] procedure Other_NoUpd() begin Cell('fn', 3, 1, 'SNuSVFWLVR', 'Other_NoUpd', '{O} S101{T E} N102 u102 S201{T E} V201 F201 N202 N203 N!203 L203 V203 R203{M203/1}'); end;
    [Test] procedure Empty_NoUpd() begin Cell('f', 0, 1, 'SNuSVFWLVR', 'Empty_NoUpd', '{O} S101{T E} N102 u102 S:{T E} V: F!: N!: L!: V: R:{M0/0}'); end;
    [Test] procedure Same_NoUpd() begin Cell('f', 3, 1, 'SNuSVFWLVR', 'Same_NoUpd', '{O} S101{T E} N102 u102 S102{T E} V102 F101 N102 N103 N!103 L103 V103 R103{M103/1}'); end;
    [Test] procedure More_AtOnce() begin Cell('f', 5, 1, 'SSVFWLVR', 'More_AtOnce', '{O} S101{T E} S101{T E} V101 F101 N102 N103 N104 N105 N!105 L105 V105 R105{M105/1}'); end;
    [Test] procedure Fewer_AtOnce() begin Cell('f', 2, 1, 'SSVFWLVR', 'Fewer_AtOnce', '{O} S101{T E} S101{T E} V101 F101 N102 N!102 L102 V102 R102{M102/0}'); end;
    [Test] procedure Other_AtOnce() begin Cell('fn', 3, 1, 'SSVFWLVR', 'Other_AtOnce', '{O} S101{T E} S201{T E} V201 F201 N202 N203 N!203 L203 V203 R203{M203/1}'); end;
    [Test] procedure Empty_AtOnce() begin Cell('f', 0, 1, 'SSVFWLVR', 'Empty_AtOnce', '{O} S101{T E} S:{T E} V: F!: N!: L!: V: R:{M0/0}'); end;
    [Test] procedure Same_AtOnce() begin Cell('f', 3, 1, 'SSVFWLVR', 'Same_AtOnce', '{O} S101{T E} S101{T E} V101 F101 N102 N103 N!103 L103 V103 R103{M103/1}'); end;
}

codeunit 94683 "PGWF SF Agr Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGWF Cfg";
        Ws: TestPage "PGWF SF Agr";
        Out: Text;

    local procedure Cell(Modes: Text; Second: Integer; UpdateMode: Integer; Ops: Text; Name: Text; Expected: Text)
    var
        Closing: Text;
        I: Integer;
    begin
        Clear(Ws);
        Cfg.Setup(Modes, 3, 1, UpdateMode);
        Cfg.Second(Second);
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
        Steps: Integer;
    begin
        case Op of
            'S':
                Ws.Zone.SetValue('X' + Format(StrLen(Out)));
            'u':
                Cfg.NoUpdate();
            'F':
                Moved := Ws.First();
            'N':
                Moved := Ws.Next();
            'L':
                Moved := Ws.Last();
            'R':
                Ws.Read.Invoke();
        end;
        if Op = 'W' then begin
            repeat
                Moved := Ws.Next();
                Steps += 1;
                Note('N', Moved);
            until (not Moved) or (Steps > 8);
            exit;
        end;
        Note(Op, Moved or not (Op in ['F', 'N', 'L']));
    end;

    local procedure Note(Op: Text; Moved: Boolean)
    begin
        Out += ' ' + Op;
        if not Moved then
            Out += '!';
        Out += Cfg.Row(Ws.LineNo.Value(), Ws.Qty.Value()) + Cfg.Take();
    end;

    [Test] procedure More() begin Cell('f', 5, 1, 'SNSVFWLVR', 'More', '{O} S101{T E R101..103 R101} N102 S102{R102 T E R102 R102..105 R102 R101} V102 F101 N102 N103 N104 N105 N!105 L105 V105 R105{R105 R105 M105/1 R105 R105..101} x{R105}'); end;
    [Test] procedure Fewer() begin Cell('f', 2, 1, 'SNSVFWLVR', 'Fewer', '{O} S101{T E R101..103 R101} N102 S102{R102 T E R102 R102 R101} V102 F101 N102 N!102 L102 V102 R102{R102 R102 M102/0 R102 R102 R101} x{R102}'); end;
    [Test] procedure Other() begin Cell('fn', 3, 1, 'SNSVFWLVR', 'Other', '{O} S101{T E R101..103 R101} N102 S201{R102 T E R201..203 R201} V201 F201 N202 N203 N!203 L203 V203 R203{R203 R203 M203/1 R203 R203..201} x{R203}'); end;
    [Test] procedure Empty() begin Cell('f', 0, 1, 'SNSVFWLVR', 'Empty', '{O} S101{T E R101..103 R101} N102 S:{R102 T E} V: F!: N!: L!: V: R:{M0/0}'); end;
    [Test] procedure Same() begin Cell('f', 3, 1, 'SNSVFWLVR', 'Same', '{O} S101{T E R101..103 R101} N102 S102{R102 T E R102 R102 R103..101} V102 F101 N102 N103 N!103 L103 V103 R103{R103 R103 M103/1 R103 R103..101} x{R103}'); end;
    [Test] procedure More_NoUpd() begin Cell('f', 5, 1, 'SNuSVFWLVR', 'More_NoUpd', '{O} S101{T E R101..103 R101} N102 u102 S102{R102 T E R102 R102..105 R102 R101} V102 F101 N102 N103 N104 N105 N!105 L105 V105 R105{R105 R105 M105/1 R105 R105..101} x{R105}'); end;
    [Test] procedure Fewer_NoUpd() begin Cell('f', 2, 1, 'SNuSVFWLVR', 'Fewer_NoUpd', '{O} S101{T E R101..103 R101} N102 u102 S102{R102 T E R102 R102 R101} V102 F101 N102 N!102 L102 V102 R102{R102 R102 M102/0 R102 R102 R101} x{R102}'); end;
    [Test] procedure Other_NoUpd() begin Cell('fn', 3, 1, 'SNuSVFWLVR', 'Other_NoUpd', '{O} S101{T E R101..103 R101} N102 u102 S201{R102 T E R201..203 R201} V201 F201 N202 N203 N!203 L203 V203 R203{R203 R203 M203/1 R203 R203..201} x{R203}'); end;
    [Test] procedure Empty_NoUpd() begin Cell('f', 0, 1, 'SNuSVFWLVR', 'Empty_NoUpd', '{O} S101{T E R101..103 R101} N102 u102 S:{R102 T E} V: F!: N!: L!: V: R:{M0/0}'); end;
    [Test] procedure Same_NoUpd() begin Cell('f', 3, 1, 'SNuSVFWLVR', 'Same_NoUpd', '{O} S101{T E R101..103 R101} N102 u102 S102{R102 T E R102 R102 R103..101} V102 F101 N102 N103 N!103 L103 V103 R103{R103 R103 M103/1 R103 R103..101} x{R103}'); end;
    [Test] procedure More_AtOnce() begin Cell('f', 5, 1, 'SSVFWLVR', 'More_AtOnce', '{O} S101{T E R101..103 R101} S101{T E R101..105 R101} V101 F101 N102 N103 N104 N105 N!105 L105 V105 R105{R105 R105 M105/1 R105 R105..101} x{R105}'); end;
    [Test] procedure Fewer_AtOnce() begin Cell('f', 2, 1, 'SSVFWLVR', 'Fewer_AtOnce', '{O} S101{T E R101..103 R101} S101{T E R101 R102 R101} V101 F101 N102 N!102 L102 V102 R102{R102 R102 M102/0 R102 R102 R101} x{R102}'); end;
    [Test] procedure Other_AtOnce() begin Cell('fn', 3, 1, 'SSVFWLVR', 'Other_AtOnce', '{O} S101{T E R101..103 R101} S201{T E R201..203 R201} V201 F201 N202 N203 N!203 L203 V203 R203{R203 R203 M203/1 R203 R203..201} x{R203}'); end;
    [Test] procedure Empty_AtOnce() begin Cell('f', 0, 1, 'SSVFWLVR', 'Empty_AtOnce', '{O} S101{T E R101..103 R101} S:{T E} V: F!: N!: L!: V: R:{M0/0}'); end;
    [Test] procedure Same_AtOnce() begin Cell('f', 3, 1, 'SSVFWLVR', 'Same_AtOnce', '{O} S101{T E R101..103 R101} S101{T E R101..103 R101} V101 F101 N102 N103 N!103 L103 V103 R103{R103 R103 M103/1 R103 R103..101} x{R103}'); end;
}

codeunit 94684 "PGWF SF Both Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGWF Cfg";
        Ws: TestPage "PGWF SF Both";
        Out: Text;

    local procedure Cell(Modes: Text; Second: Integer; UpdateMode: Integer; Ops: Text; Name: Text; Expected: Text)
    var
        Closing: Text;
        I: Integer;
    begin
        Clear(Ws);
        Cfg.Setup(Modes, 3, 1, UpdateMode);
        Cfg.Second(Second);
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
        Steps: Integer;
    begin
        case Op of
            'S':
                Ws.Zone.SetValue('X' + Format(StrLen(Out)));
            'u':
                Cfg.NoUpdate();
            'F':
                Moved := Ws.First();
            'N':
                Moved := Ws.Next();
            'L':
                Moved := Ws.Last();
            'R':
                Ws.Read.Invoke();
        end;
        if Op = 'W' then begin
            repeat
                Moved := Ws.Next();
                Steps += 1;
                Note('N', Moved);
            until (not Moved) or (Steps > 8);
            exit;
        end;
        Note(Op, Moved or not (Op in ['F', 'N', 'L']));
    end;

    local procedure Note(Op: Text; Moved: Boolean)
    begin
        Out += ' ' + Op;
        if not Moved then
            Out += '!';
        Out += Cfg.Row(Ws.LineNo.Value(), Ws.Qty.Value()) + Cfg.Take();
    end;

    [Test] procedure More() begin Cell('f', 5, 1, 'SNSVFWLVR', 'More', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} N102{R102 R102 C102/101} S102{T E R102 R102..105 R102 R101 R102 R102 C102/102} V102 F101{R101 R101 C101/102} N102{R102 R102 C102/101} N103{R103 R103 C103/102} N104{R104 R104 C104/103} N105{R105 R105 C105/104} N!105 L105 V105 R105{R105 M105/1 R105 R105..101 R105 R105 C105/105}'); end;
    [Test] procedure Fewer() begin Cell('f', 2, 1, 'SNSVFWLVR', 'Fewer', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} N102{R102 R102 C102/101} S102{T E R102 R102 R101 R102 R102 C102/102} V102 F101{R101 R101 C101/102} N102{R102 R102 C102/101} N!102 L102 V102 R102{R102 M102/0 R102 R102 R101 R102 R102 C102/102}'); end;
    [Test] procedure Other() begin Cell('fn', 3, 1, 'SNSVFWLVR', 'Other', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} N102{R102 R102 C102/101} S201{T E R201..203 R201 R201 C201/102} V201 F201 N202{R202 R202 C202/201} N203{R203 R203 C203/202} N!203 L203 V203 R203{R203 M203/1 R203 R203..201 R203 R203 C203/203}'); end;
    [Test] procedure Empty() begin Cell('f', 0, 1, 'SNSVFWLVR', 'Empty', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} N102{R102 R102 C102/101} S:{T E C0/0} V: F!: N!: L!: V: R:{M0/0 C0/0}'); end;
    [Test] procedure Same() begin Cell('f', 3, 1, 'SNSVFWLVR', 'Same', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} N102{R102 R102 C102/101} S102{T E R102 R102 R103..101 R102 R102 C102/102} V102 F101{R101 R101 C101/102} N102{R102 R102 C102/101} N103{R103 R103 C103/102} N!103 L103 V103 R103{R103 M103/1 R103 R103..101 R103 R103 C103/103}'); end;
    [Test] procedure More_NoUpd() begin Cell('f', 5, 1, 'SNuSVFWLVR', 'More_NoUpd', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} N102{R102 R102 C102/101} u102 S102{T E R102 R102..105 R102 R101 R102 R102 C102/102} V102 F101{R101 R101 C101/102} N102{R102 R102 C102/101} N103{R103 R103 C103/102} N104{R104 R104 C104/103} N105{R105 R105 C105/104} N!105 L105 V105 R105{R105 M105/1 R105 R105..101 R105 R105 C105/105}'); end;
    [Test] procedure Fewer_NoUpd() begin Cell('f', 2, 1, 'SNuSVFWLVR', 'Fewer_NoUpd', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} N102{R102 R102 C102/101} u102 S102{T E R102 R102 R101 R102 R102 C102/102} V102 F101{R101 R101 C101/102} N102{R102 R102 C102/101} N!102 L102 V102 R102{R102 M102/0 R102 R102 R101 R102 R102 C102/102}'); end;
    [Test] procedure Other_NoUpd() begin Cell('fn', 3, 1, 'SNuSVFWLVR', 'Other_NoUpd', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} N102{R102 R102 C102/101} u102 S201{T E R201..203 R201 R201 C201/102} V201 F201 N202{R202 R202 C202/201} N203{R203 R203 C203/202} N!203 L203 V203 R203{R203 M203/1 R203 R203..201 R203 R203 C203/203}'); end;
    [Test] procedure Empty_NoUpd() begin Cell('f', 0, 1, 'SNuSVFWLVR', 'Empty_NoUpd', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} N102{R102 R102 C102/101} u102 S:{T E C0/0} V: F!: N!: L!: V: R:{M0/0 C0/0}'); end;
    [Test] procedure Same_NoUpd() begin Cell('f', 3, 1, 'SNuSVFWLVR', 'Same_NoUpd', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} N102{R102 R102 C102/101} u102 S102{T E R102 R102 R103..101 R102 R102 C102/102} V102 F101{R101 R101 C101/102} N102{R102 R102 C102/101} N103{R103 R103 C103/102} N!103 L103 V103 R103{R103 M103/1 R103 R103..101 R103 R103 C103/103}'); end;
    [Test] procedure More_AtOnce() begin Cell('f', 5, 1, 'SSVFWLVR', 'More_AtOnce', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} S101{T E R101..105 R101 R101 C101/101} V101 F101 N102{R102 R102 C102/101} N103{R103 R103 C103/102} N104{R104 R104 C104/103} N105{R105 R105 C105/104} N!105 L105 V105 R105{R105 M105/1 R105 R105..101 R105 R105 C105/105}'); end;
    [Test] procedure Fewer_AtOnce() begin Cell('f', 2, 1, 'SSVFWLVR', 'Fewer_AtOnce', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} S101{T E R101 R102 R101 R101 C101/101} V101 F101 N102{R102 R102 C102/101} N!102 L102 V102 R102{R102 M102/0 R102 R102 R101 R102 R102 C102/102}'); end;
    [Test] procedure Other_AtOnce() begin Cell('fn', 3, 1, 'SSVFWLVR', 'Other_AtOnce', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} S201{T E R201..203 R201 R201 C201/101} V201 F201 N202{R202 R202 C202/201} N203{R203 R203 C203/202} N!203 L203 V203 R203{R203 M203/1 R203 R203..201 R203 R203 C203/203}'); end;
    [Test] procedure Empty_AtOnce() begin Cell('f', 0, 1, 'SSVFWLVR', 'Empty_AtOnce', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} S:{T E C0/0} V: F!: N!: L!: V: R:{M0/0 C0/0}'); end;
    [Test] procedure Same_AtOnce() begin Cell('f', 3, 1, 'SSVFWLVR', 'Same_AtOnce', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} S101{T E R101..103 R101 R101 C101/101} V101 F101 N102{R102 R102 C102/101} N103{R103 R103 C103/102} N!103 L103 V103 R103{R103 M103/1 R103 R103..101 R103 R103 C103/103}'); end;
    [Test] procedure More_Plain() begin Cell('f', 5, 0, 'SNSVFWLVR', 'More_Plain', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} N102{R102 R102 C102/101} S102{T E R102 R102..105 R102 R101 R102 R102 C102/102} V102 F101{R101 R101 C101/102} N102{R102 R102 C102/101} N103{R103 R103 C103/102} N104{R104 R104 C104/103} N105{R105 R105 C105/104} N!105 L105 V105 R105{R105 M105/1 R105 R105..101 R105 R105 C105/105}'); end;
    [Test] procedure Fewer_Plain() begin Cell('f', 2, 0, 'SNSVFWLVR', 'Fewer_Plain', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} N102{R102 R102 C102/101} S102{T E R102 R102 R101 R102 R102 C102/102} V102 F101{R101 R101 C101/102} N102{R102 R102 C102/101} N!102 L102 V102 R102{R102 M102/0 R102 R102 R101 R102 R102 C102/102}'); end;
    [Test] procedure Other_Plain() begin Cell('fn', 3, 0, 'SNSVFWLVR', 'Other_Plain', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} N102{R102 R102 C102/101} S201{T E R201..203 R201 R201 C201/102} V201 F201 N202{R202 R202 C202/201} N203{R203 R203 C203/202} N!203 L203 V203 R203{R203 M203/1 R203 R203..201 R203 R203 C203/203}'); end;
    [Test] procedure Empty_Plain() begin Cell('f', 0, 0, 'SNSVFWLVR', 'Empty_Plain', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} N102{R102 R102 C102/101} S:{T E C0/0} V: F!: N!: L!: V: R:{M0/0 C0/0}'); end;
    [Test] procedure Same_Plain() begin Cell('f', 3, 0, 'SNSVFWLVR', 'Same_Plain', '{O C0/0} S101{T E R101..103 R101 R101 C101/0} N102{R102 R102 C102/101} S102{T E R102 R102 R103..101 R102 R102 C102/102} V102 F101{R101 R101 C101/102} N102{R102 R102 C102/101} N103{R103 R103 C103/102} N!103 L103 V103 R103{R103 M103/1 R103 R103..101 R103 R103 C103/103}'); end;
}
