// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Assert; own objects in PgffSupport.al and PgffSecondFillPages.al
// local object: the page's triggers and properties are what the tests check
// BC versions: 27.5, 28.5, 29.0
// Probe: measured on BC 28.5; every literal is what the service tier produced.
// Facts: a Worksheet over a stored table opens without a row. A header field's OnValidate deletes and inserts the rows, finds
//   the first one and calls CurrPage.Update. Then the client moves, sets the field again and walks the rows.
// Text: {O} = OnOpenPage; T / E = start / end of the refill; R<line> = OnAfterGetRecord (R101..103 = R101 R102 R103);
//   M<line>/<indent>, A<line>, Y<line> = action notes; x{..} = notes at Close. Then one entry per step: S = header field set,
//   V = read the row, F N L = First, Next, Last, R T Y = actions, u = the next fill calls no CurrPage.Update. "!" = the move
//   returned false. The row is its line number; ":qty" follows when Qty differs from 11, 12, 13 (lines 101 to 103) and from 0.
// Names: rows of the second fill (More 5, Fewer 2, Other = keys 201.., Empty 0, Same 3); UpdT = both fills call
//   CurrPage.Update(true); NoUpd = the second fill calls no CurrPage.Update; AtOnce = no move between the fills; Third =
//   three fills with CurrPage.Update(false). Act = one fill with CurrPage.Update(true), then an action. E_ = OpenEdit,
//   V_ = OpenView.
codeunit 65318 "PGFF UpdT None Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGFF Cfg";
        Ws: TestPage "PGFF SF None";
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
            'T':
                Ws.Move.Invoke();
            'Y':
                Ws.Change.Invoke();
        end;
        Out += ' ' + Op;
        if (Op in ['F', 'N', 'L']) and not Moved then
            Out += '!';
        Out += Cfg.Row(Ws.LineNo.Value(), Ws.Qty.Value()) + Cfg.Take();
    end;

    [Test] procedure More_UpdT() begin Cell('f', 5, 2, 'SNSVFNNNNNLVR', 'More_UpdT', '{O} S101{T E} N102 S102{T E} V102 F101 N102 N103 N104 N105 N!105 L105 V105 R105{M105/1}'); end;
    [Test] procedure Fewer_UpdT() begin Cell('f', 2, 2, 'SNSVFNNLVR', 'Fewer_UpdT', '{O} S101{T E} N102 S102{T E} V102 F101 N102 N!102 L102 V102 R102{M102/0}'); end;
    [Test] procedure Other_UpdT() begin Cell('fn', 3, 2, 'SNSVFNNNLVR', 'Other_UpdT', '{O} S101{T E} N102 S201{T E} V201 F201 N202 N203 N!203 L203 V203 R203{M203/1}'); end;
    [Test] procedure Same_UpdT() begin Cell('f', 3, 2, 'SNSVFNNNLVR', 'Same_UpdT', '{O} S101{T E} N102 S102{T E} V102 F101 N102 N103 N!103 L103 V103 R103{M103/1}'); end;
    [Test] procedure Empty_UpdT() begin Cell('f', 0, 2, 'SNSVFNLVR', 'Empty_UpdT', '{O} S101{T E} N102 S:{T E} V: F!: N!: L!: V: R:{M0/0}'); end;
    [Test] procedure More_UpdT_AtOnce() begin Cell('f', 5, 2, 'SSVFNNNNNLVR', 'More_UpdT_AtOnce', '{O} S101{T E} S101{T E} V101 F101 N102 N103 N104 N105 N!105 L105 V105 R105{M105/1}'); end;
    [Test] procedure More_UpdT_NoUpd() begin Cell('f', 5, 2, 'SNuSVFNNNNNLVR', 'More_UpdT_NoUpd', '{O} S101{T E} N102 u102 S102{T E} V102 F101 N102 N103 N104 N105 N!105 L105 V105 R105{M105/1}'); end;
    [Test] procedure More_Third() begin Cell('f', 5, 1, 'SNSNSVFNNNLVR', 'More_Third', '{O} S101{T E} N102 S102{T E} N103 S103{T E} V103 F101 N102 N103 N!103 L103 V103 R103{M103/1}'); end;
    [Test] procedure Act_UpdT_Read() begin Cell('f', 3, 2, 'SNRVNVFVR', 'Act_UpdT_Read', '{O} S101{T E} N102 R102{M102/0} V102 N103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure Act_UpdT_Move() begin Cell('f', 3, 2, 'SNTVNVFVR', 'Act_UpdT_Move', '{O} S101{T E} N102 T103{A103} V103 N!103 V103 F101 V101 R101{M101/1}'); end;
    [Test] procedure Act_UpdT_Change() begin Cell('f', 3, 2, 'SNYVNVFVR', 'Act_UpdT_Change', '{O} S101{T E} N102 Y102{Y102} V102 N103 V103 F101 V101 R101{M101/1}'); end;
}

codeunit 65319 "PGFF UpdT Agr Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGFF Cfg";
        Ws: TestPage "PGFF SF Agr";
        Out: Text;

    local procedure Cell(View: Boolean; Modes: Text; Second: Integer; UpdateMode: Integer; Ops: Text; Name: Text; Expected: Text)
    var
        Closing: Text;
        I: Integer;
    begin
        Clear(Ws);
        Cfg.Setup(Modes, 3, 1, UpdateMode);
        Cfg.Second(Second);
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
                Ws.Zone.SetValue('X' + Format(StrLen(Out)));
            'u':
                Cfg.NoUpdate();
            'F':
                Moved := Ws.First();
            'N':
                Moved := Ws.Next();
            'L':
                Moved := Ws.Last();
        end;
        Out += ' ' + Op;
        if (Op in ['F', 'N', 'L']) and not Moved then
            Out += '!';
        Out += Cfg.Row(Ws.LineNo.Value(), Ws.Qty.Value()) + Cfg.Take();
    end;

    [Test] procedure E_More_UpdT() begin Cell(false, 'f', 5, 2, 'SNSVFNNNNNLV', 'E_More_UpdT', '{O} S101{T E R101..103 R101} N102 S102{R102 T E R102..105 R102 R101} V102 F101 N102 N103 N104 N105 N!105 L105 V105 x{R105}'); end;
    [Test] procedure E_Fewer_UpdT() begin Cell(false, 'f', 2, 2, 'SNSVFNNLV', 'E_Fewer_UpdT', '{O} S101{T E R101..103 R101} N102 S102{R102 T E R102 R101} V102 F101 N102 N!102 L102 V102 x{R102}'); end;
    [Test] procedure E_Other_UpdT() begin Cell(false, 'fn', 3, 2, 'SNSVFNNNLV', 'E_Other_UpdT', '{O} S101{T E R101..103 R101} N102 S201{R102 T E R201..203 R201} V201 F201 N202 N203 N!203 L203 V203 x{R203}'); end;
    [Test] procedure E_Same_UpdT() begin Cell(false, 'f', 3, 2, 'SNSVFNNNLV', 'E_Same_UpdT', '{O} S101{T E R101..103 R101} N102 S102{R102 T E R102 R103..101} V102 F101 N102 N103 N!103 L103 V103 x{R103}'); end;
    [Test] procedure E_More_UpdT_NoUpd() begin Cell(false, 'f', 5, 2, 'SNuSVFNNNNNLV', 'E_More_UpdT_NoUpd', '{O} S101{T E R101..103 R101} N102 u102 S102{R102 T E R102 R102..105 R102 R101} V102 F101 N102 N103 N104 N105 N!105 L105 V105 x{R105}'); end;
    [Test] procedure E_More_Third() begin Cell(false, 'f', 5, 1, 'SNSNSVFNNNLV', 'E_More_Third', '{O} S101{T E R101..103 R101} N102 S102{R102 T E R102 R102..105 R102 R101} N103 S103{R103 T E R103 R103..101} V103 F101 N102 N103 N!103 L103 V103 x{R103}'); end;
    [Test] procedure E_Other_Third() begin Cell(false, 'fn', 3, 1, 'SNSNSVFNNNLV', 'E_Other_Third', '{O} S101{T E R101..103 R101} N102 S201{R102 T E R201..203 R201} N202 S101{R202 T E R101..103 R101} V101 F101 N102 N103 N!103 L103 V103 x{R103}'); end;
    [Test] procedure E_Same_Third() begin Cell(false, 'f', 3, 1, 'SSSVFNNNLV', 'E_Same_Third', '{O} S101{T E R101..103 R101} S101{T E R101..103 R101} S101{T E R101..103 R101} V101 F101 N102 N103 N!103 L103 V103 x{R103}'); end;
    [Test] procedure V_More_Third() begin Cell(true, 'f', 5, 1, 'SNSNSVFNNNLV', 'V_More_Third', '{O} S101{T E R101..103 R101} N102 S102{R102 T E R102 R102..105 R102 R101} N103 S103{R103 T E R103 R103..101} V103 F101 N102 N103 N!103 L103 V103 x{R103}'); end;
}

codeunit 65320 "PGFF UpdT Tree Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cfg: Codeunit "PGFF Cfg";
        Ws: TestPage "PGFF SF Tree None";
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
    begin
        case Op of
            'S':
                Ws.Zone.SetValue('X' + Format(StrLen(Out)));
            'F':
                Moved := Ws.First();
            'N':
                Moved := Ws.Next();
            'L':
                Moved := Ws.Last();
        end;
        Out += ' ' + Op;
        if (Op in ['F', 'N', 'L']) and not Moved then
            Out += '!';
        Out += Cfg.Row(Ws.LineNo.Value(), Ws.Qty.Value()) + Cfg.Take();
    end;

    [Test] procedure More_UpdT() begin Cell('f', 5, 2, 'SNSVFNNNLV', 'More_UpdT', '{O} S101{T E} N102 S102{T E} V102 F101 N102 N104 N!104 L104 V104'); end;
    [Test] procedure Same_UpdT() begin Cell('f', 3, 2, 'SNSVFNNLV', 'Same_UpdT', '{O} S101{T E} N102 S102{T E} V102 F101 N102 N!102 L102 V102'); end;
    [Test] procedure More_Third() begin Cell('f', 5, 1, 'SNSNSVFNNLV', 'More_Third', '{O} S101{T E} N102 S102{T E} N104 S101{T E} V101 F101 N102 N!102 L102 V102'); end;
    [Test] procedure Other_Third() begin Cell('fn', 3, 1, 'SNSNSVFNNLV', 'Other_Third', '{O} S101{T E} N102 S201{T E} N202 S101{T E} V101 F101 N102 N!102 L102 V102'); end;
}
