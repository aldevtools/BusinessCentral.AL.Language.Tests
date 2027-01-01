// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-showastree-property
// Scope: in-scope
// Fixtures used: Assert; own objects in PgwfSupport.al and PgwfPages.al (94666 - 94691)
// local object: the page's triggers and properties are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Probe: measured on BC 28.5; every literal is what the service tier produced.
// Facts: the second-fill tests of PgwfSecondFillTests.al (text and names are explained there) on a ShowAsTree repeater
//   without a row trigger and with OnAfterGetRecord, and on a flat repeater with IndentationColumn only. The rows have the
//   levels 0, 1, 2, 0, 1.
codeunit 94685 "PGWF SF Tree None Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGWF Cfg";
        Ws: TestPage "PGWF SF Tree None";
        Out: Text;

    local procedure Cell(Modes: Text; Second: Integer; UpdateMode: Integer; Ops: Text; Name: Text; Expected: Text)
    var
        Closing: Text;
        I: Integer;
    begin
        Clear(Ws);
        Cfg.Setup(Modes + 'a', 3, 1, UpdateMode);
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

    [Test] procedure More() begin Cell('f', 5, 1, 'SNSVFWLVR', 'More', '{O} S101{T E} N!101 S101{T E} V101 F101 N104 N!104 L104 V104 R104{M104/0}'); end;
    [Test] procedure Fewer() begin Cell('f', 2, 1, 'SNSVFWLVR', 'Fewer', '{O} S101{T E} N!101 S101{T E} V101 F101 N!101 L101 V101 R101{M101/0}'); end;
    [Test] procedure Other() begin Cell('fn', 3, 1, 'SNSVFWLVR', 'Other', '{O} S101{T E} N!101 S201{T E} V201 F201 N!201 L201 V201 R201{M201/0}'); end;
    [Test] procedure Empty() begin Cell('f', 0, 1, 'SNSVFWLVR', 'Empty', '{O} S101{T E} N!101 S:{T E} V: F!: N!: L!: V: R:{M0/0}'); end;
    [Test] procedure Same() begin Cell('f', 3, 1, 'SNSVFWLVR', 'Same', '{O} S101{T E} N!101 S101{T E} V101 F101 N!101 L101 V101 R101{M101/0}'); end;
    [Test] procedure More_NoUpd() begin Cell('f', 5, 1, 'SNuSVFWLVR', 'More_NoUpd', '{O} S101{T E} N!101 u101 S101{T E} V101 F101 N104 N!104 L104 V104 R104{M104/0}'); end;
    [Test] procedure Fewer_NoUpd() begin Cell('f', 2, 1, 'SNuSVFWLVR', 'Fewer_NoUpd', '{O} S101{T E} N!101 u101 S101{T E} V101 F101 N!101 L101 V101 R101{M101/0}'); end;
    [Test] procedure Other_NoUpd() begin Cell('fn', 3, 1, 'SNuSVFWLVR', 'Other_NoUpd', '{O} S101{T E} N!101 u101 S201{T E} V201 F201 N!201 L201 V201 R201{M201/0}'); end;
    [Test] procedure Empty_NoUpd() begin Cell('f', 0, 1, 'SNuSVFWLVR', 'Empty_NoUpd', '{O} S101{T E} N!101 u101 S:{T E} V: F!: N!: L!: V: R:{M0/0}'); end;
    [Test] procedure Same_NoUpd() begin Cell('f', 3, 1, 'SNuSVFWLVR', 'Same_NoUpd', '{O} S101{T E} N!101 u101 S101{T E} V101 F101 N!101 L101 V101 R101{M101/0}'); end;
    [Test] procedure More_AtOnce() begin Cell('f', 5, 1, 'SSVFWLVR', 'More_AtOnce', '{O} S101{T E} S101{T E} V101 F101 N104 N!104 L104 V104 R104{M104/0}'); end;
    [Test] procedure Fewer_AtOnce() begin Cell('f', 2, 1, 'SSVFWLVR', 'Fewer_AtOnce', '{O} S101{T E} S101{T E} V101 F101 N!101 L101 V101 R101{M101/0}'); end;
    [Test] procedure Other_AtOnce() begin Cell('fn', 3, 1, 'SSVFWLVR', 'Other_AtOnce', '{O} S101{T E} S201{T E} V201 F201 N!201 L201 V201 R201{M201/0}'); end;
    [Test] procedure Empty_AtOnce() begin Cell('f', 0, 1, 'SSVFWLVR', 'Empty_AtOnce', '{O} S101{T E} S:{T E} V: F!: N!: L!: V: R:{M0/0}'); end;
    [Test] procedure Same_AtOnce() begin Cell('f', 3, 1, 'SSVFWLVR', 'Same_AtOnce', '{O} S101{T E} S101{T E} V101 F101 N!101 L101 V101 R101{M101/0}'); end;
}

codeunit 94686 "PGWF SF Tree Agr Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGWF Cfg";
        Ws: TestPage "PGWF SF Tree Agr";
        Out: Text;

    local procedure Cell(Modes: Text; Second: Integer; UpdateMode: Integer; Ops: Text; Name: Text; Expected: Text)
    var
        Closing: Text;
        I: Integer;
    begin
        Clear(Ws);
        Cfg.Setup(Modes + 'a', 3, 1, UpdateMode);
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

    [Test] procedure More() begin Cell('f', 5, 1, 'SNSVFWLVR', 'More', '{O} S101{T E R101..103 R101} N!101 S101{T E R101..105 R101} V101 F101 N104 N!104 L104 V104 R104{R104 R104 M104/0 R104 R104 R105..101} x{R104}'); end;
    [Test] procedure Fewer() begin Cell('f', 2, 1, 'SNSVFWLVR', 'Fewer', '{O} S101{T E R101..103 R101} N!101 S101{T E R101 R102 R101} V101 F101 N!101 L101 V101 R101{R101 M101/0 R101 R101 R102 R101}'); end;
    [Test] procedure Other() begin Cell('fn', 3, 1, 'SNSVFWLVR', 'Other', '{O} S101{T E R101..103 R101} N!101 S201{T E R201..203 R201} V201 F201 N!201 L201 V201 R201{R201 M201/0 R201 R201..203 R201}'); end;
    [Test] procedure Empty() begin Cell('f', 0, 1, 'SNSVFWLVR', 'Empty', '{O} S101{T E R101..103 R101} N!101 S:{T E} V: F!: N!: L!: V: R:{M0/0}'); end;
    [Test] procedure Same() begin Cell('f', 3, 1, 'SNSVFWLVR', 'Same', '{O} S101{T E R101..103 R101} N!101 S101{T E R101..103 R101} V101 F101 N!101 L101 V101 R101{R101 M101/0 R101 R101..103 R101}'); end;
    [Test] procedure More_NoUpd() begin Cell('f', 5, 1, 'SNuSVFWLVR', 'More_NoUpd', '{O} S101{T E R101..103 R101} N!101 u101 S101{T E R101..105 R101} V101 F101 N104 N!104 L104 V104 R104{R104 R104 M104/0 R104 R104 R105..101} x{R104}'); end;
    [Test] procedure Fewer_NoUpd() begin Cell('f', 2, 1, 'SNuSVFWLVR', 'Fewer_NoUpd', '{O} S101{T E R101..103 R101} N!101 u101 S101{T E R101 R102 R101} V101 F101 N!101 L101 V101 R101{R101 M101/0 R101 R101 R102 R101}'); end;
    [Test] procedure Other_NoUpd() begin Cell('fn', 3, 1, 'SNuSVFWLVR', 'Other_NoUpd', '{O} S101{T E R101..103 R101} N!101 u101 S201{T E R201..203 R201} V201 F201 N!201 L201 V201 R201{R201 M201/0 R201 R201..203 R201}'); end;
    [Test] procedure Empty_NoUpd() begin Cell('f', 0, 1, 'SNuSVFWLVR', 'Empty_NoUpd', '{O} S101{T E R101..103 R101} N!101 u101 S:{T E} V: F!: N!: L!: V: R:{M0/0}'); end;
    [Test] procedure Same_NoUpd() begin Cell('f', 3, 1, 'SNuSVFWLVR', 'Same_NoUpd', '{O} S101{T E R101..103 R101} N!101 u101 S101{T E R101..103 R101} V101 F101 N!101 L101 V101 R101{R101 M101/0 R101 R101..103 R101}'); end;
    [Test] procedure More_AtOnce() begin Cell('f', 5, 1, 'SSVFWLVR', 'More_AtOnce', '{O} S101{T E R101..103 R101} S101{T E R101..105 R101} V101 F101 N104 N!104 L104 V104 R104{R104 R104 M104/0 R104 R104 R105..101} x{R104}'); end;
    [Test] procedure Fewer_AtOnce() begin Cell('f', 2, 1, 'SSVFWLVR', 'Fewer_AtOnce', '{O} S101{T E R101..103 R101} S101{T E R101 R102 R101} V101 F101 N!101 L101 V101 R101{R101 M101/0 R101 R101 R102 R101}'); end;
    [Test] procedure Other_AtOnce() begin Cell('fn', 3, 1, 'SSVFWLVR', 'Other_AtOnce', '{O} S101{T E R101..103 R101} S201{T E R201..203 R201} V201 F201 N!201 L201 V201 R201{R201 M201/0 R201 R201..203 R201}'); end;
    [Test] procedure Empty_AtOnce() begin Cell('f', 0, 1, 'SSVFWLVR', 'Empty_AtOnce', '{O} S101{T E R101..103 R101} S:{T E} V: F!: N!: L!: V: R:{M0/0}'); end;
    [Test] procedure Same_AtOnce() begin Cell('f', 3, 1, 'SSVFWLVR', 'Same_AtOnce', '{O} S101{T E R101..103 R101} S101{T E R101..103 R101} V101 F101 N!101 L101 V101 R101{R101 M101/0 R101 R101..103 R101}'); end;
}

codeunit 94687 "PGWF SF Ind Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGWF Cfg";
        Ws: TestPage "PGWF SF Ind None";
        Out: Text;

    local procedure Cell(Modes: Text; Second: Integer; UpdateMode: Integer; Ops: Text; Name: Text; Expected: Text)
    var
        Closing: Text;
        I: Integer;
    begin
        Clear(Ws);
        Cfg.Setup(Modes + 'a', 3, 1, UpdateMode);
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
    [Test] procedure Fewer() begin Cell('f', 2, 1, 'SNSVFWLVR', 'Fewer', '{O} S101{T E} N102 S102{T E} V102 F101 N102 N!102 L102 V102 R102{M102/1}'); end;
    [Test] procedure Other() begin Cell('fn', 3, 1, 'SNSVFWLVR', 'Other', '{O} S101{T E} N102 S201{T E} V201 F201 N202 N203 N!203 L203 V203 R203{M203/2}'); end;
    [Test] procedure Empty() begin Cell('f', 0, 1, 'SNSVFWLVR', 'Empty', '{O} S101{T E} N102 S:{T E} V: F!: N!: L!: V: R:{M0/0}'); end;
    [Test] procedure Same() begin Cell('f', 3, 1, 'SNSVFWLVR', 'Same', '{O} S101{T E} N102 S102{T E} V102 F101 N102 N103 N!103 L103 V103 R103{M103/2}'); end;
    [Test] procedure More_NoUpd() begin Cell('f', 5, 1, 'SNuSVFWLVR', 'More_NoUpd', '{O} S101{T E} N102 u102 S102{T E} V102 F101 N102 N103 N104 N105 N!105 L105 V105 R105{M105/1}'); end;
    [Test] procedure Fewer_NoUpd() begin Cell('f', 2, 1, 'SNuSVFWLVR', 'Fewer_NoUpd', '{O} S101{T E} N102 u102 S102{T E} V102 F101 N102 N!102 L102 V102 R102{M102/1}'); end;
    [Test] procedure Other_NoUpd() begin Cell('fn', 3, 1, 'SNuSVFWLVR', 'Other_NoUpd', '{O} S101{T E} N102 u102 S201{T E} V201 F201 N202 N203 N!203 L203 V203 R203{M203/2}'); end;
    [Test] procedure Empty_NoUpd() begin Cell('f', 0, 1, 'SNuSVFWLVR', 'Empty_NoUpd', '{O} S101{T E} N102 u102 S:{T E} V: F!: N!: L!: V: R:{M0/0}'); end;
    [Test] procedure Same_NoUpd() begin Cell('f', 3, 1, 'SNuSVFWLVR', 'Same_NoUpd', '{O} S101{T E} N102 u102 S102{T E} V102 F101 N102 N103 N!103 L103 V103 R103{M103/2}'); end;
    [Test] procedure More_AtOnce() begin Cell('f', 5, 1, 'SSVFWLVR', 'More_AtOnce', '{O} S101{T E} S101{T E} V101 F101 N102 N103 N104 N105 N!105 L105 V105 R105{M105/1}'); end;
    [Test] procedure Fewer_AtOnce() begin Cell('f', 2, 1, 'SSVFWLVR', 'Fewer_AtOnce', '{O} S101{T E} S101{T E} V101 F101 N102 N!102 L102 V102 R102{M102/1}'); end;
    [Test] procedure Other_AtOnce() begin Cell('fn', 3, 1, 'SSVFWLVR', 'Other_AtOnce', '{O} S101{T E} S201{T E} V201 F201 N202 N203 N!203 L203 V203 R203{M203/2}'); end;
    [Test] procedure Empty_AtOnce() begin Cell('f', 0, 1, 'SSVFWLVR', 'Empty_AtOnce', '{O} S101{T E} S:{T E} V: F!: N!: L!: V: R:{M0/0}'); end;
    [Test] procedure Same_AtOnce() begin Cell('f', 3, 1, 'SSVFWLVR', 'Same_AtOnce', '{O} S101{T E} S101{T E} V101 F101 N102 N103 N!103 L103 V103 R103{M103/2}'); end;
}
