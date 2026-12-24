// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Assert (own objects 90870 - 90914, declared in HeldOverlongObjects.al)
// Probe: al-runner issue 11383: what a TestPage does with an entry that is too long for its field and that nothing
//   validates at SetValue: on a new line, with the rows counted. Written against BC 28.5; 27 and 29 by the corpus CI.
// Each test asserts one string: the steps with their answers or errors, what the controls read, the rows, the trigger log.
codeunit 90879 "LT OVN Line Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Row: Record "LT OVH Row";
        Head: Record "LT OVH Head";
        Log: Codeunit "LT OVH Log";
        R: Text;
        Failed: Boolean;

    local procedure AddRow(No: Code[10]; Doc: Code[10])
    begin
        Clear(Row);
        Row."No." := No;
        Row.Doc := Doc;
        Row.Insert();
    end;

    local procedure AddHead(No: Code[10])
    begin
        Clear(Head);
        Head."No." := No;
        Head.Insert();
    end;

    local procedure Seed()
    var
        NumKey: Record "LT OVH Num Key";
        TextKey: Record "LT OVH Text Key";
        Small: Record "LT OVH Small";
    begin
        R := Log.TakePrev();
        Small.DeleteAll();
        Failed := false;
        Row.Reset();
        Row.DeleteAll();
        Head.DeleteAll();
        NumKey.DeleteAll();
        TextKey.DeleteAll();
        AddHead('H1');
        AddHead('H2');
        AddRow('B1', 'B');
        AddRow('B2', 'B');
        AddRow('K1', 'H1');
        AddRow('K2', 'H1');
        AddRow('K3', 'H1');
        AddRow('K4', 'H1');
        AddRow('K5', 'H2');
        NumKey."No." := '1';
        NumKey.Insert();
        TextKey."No." := 'T1';
        TextKey.Insert();
        Commit();
        Log.Clear();
    end;

    local procedure Db(K: Code[10]): Text
    var
        Rw: Record "LT OVH Row";
    begin
        if not Rw.Get(K) then
            exit('norow');
        exit(Rw.Plain + '|' + Rw.Other + '|' + Rw.Third + '|' + Rw.Trig + '|' + Rw.Shrt + '|' + Rw.Numr + '|' + Rw.NumrC + '|' + Rw.Sec);
    end;

    local procedure Counts(): Text
    var
        Rw: Record "LT OVH Row";
        Hd: Record "LT OVH Head";
        NumKey: Record "LT OVH Num Key";
        TextKey: Record "LT OVH Text Key";
        T: Text;
    begin
        Hd.Get('H1');
        NumKey.FindLast();
        TextKey.FindLast();
        T := 'rows=' + Format(Rw.Count()) + ' heads=' + Format(Hd.Count()) + ' h1=' + Hd.Note + '|' + Hd.NTrig;
        if NumKey."No." <> '1' then
            T += ' numkey=' + NumKey."No.";
        if TextKey."No." <> 'T1' then
            T += ' textkey=' + TextKey."No.";
        exit(T);
    end;

    local procedure Ended(Phase: Text)
    var
        T: Text;
    begin
        Failed := false;
        Log.Keep(R + ' ' + Phase + '? log=' + Log.Dump());
        T := GetLastErrorText();
        if T = 'NOERR' then
            exit;
        Failed := true;
        T := T.Replace('Validation error for Field: ', 'VE:').Replace(',  Message = ', ' M=');
        T := T.Replace('The length of the string is ', 'LEN:').Replace(', but it must be less than or equal to ', '<=');
        T := T.Replace(' characters. Value: ', ' v=').Replace(' (Select Refresh to discard errors)', ' (R)');
        R += ' ' + Phase + '!' + GetLastErrorCode() + '[' + T + ']';
        ClearLastError();
    end;

    local procedure Done(Expected: Text; Cell: Text)
    var
        Assert: Codeunit Assert;
        Got: Text;
    begin
        Log.Keep('');
        Got := R + ' log=' + Log.Dump();
        Assert.AreEqual(Expected, Got.Trim(), Cell);
    end;

    local procedure Small1()
    var
        Small: Record "LT OVH Small";
    begin
        Small."No." := '1';
        Small.Insert();
        Commit();
    end;

    local procedure SmallDb(): Text
    var
        Small: Record "LT OVH Small";
        T: Text;
    begin
        T := ' n=' + Format(Small.Count());
        if Small.FindSet() then
            repeat
                T += ' <' + Small."No." + ':' + Small.PT + '|' + Small.PC + '|' + Small.VT + '|' + Small.VC + '|' + Small.RT + '|' + Small.RC + '>';
            until Small.Next() = 0;
        exit(T);
    end;

    local procedure Few(N: Integer)
    var
        I: Integer;
    begin
        Row.Reset();
        if Row.FindSet() then
            repeat
                I += 1;
                if I > N then
                    Row.Delete();
            until Row.Next() = 0;
        Commit();
    end;

    local procedure FewBlank(K: Integer)
    var
        S: Record "LT OVH Row";
        I: Integer;
    begin
        S.DeleteAll();
        for I := 1 to K do begin
            S.Init();
            S."No." := 'B' + Format(I);
            S.Insert();
        end;
        Commit();
    end;

    local procedure Rows(): Text
    var
        S: Record "LT OVH Row";
        T: Text;
    begin
        if S.FindSet() then
            repeat
                T += '<' + S."No." + '|' + S.Other + '>';
            until S.Next() = 0;
        exit(T);
    end;

    local procedure N(): Text
    var
        S: Record "LT OVH Small";
    begin
        exit(Format(S.Count()));
    end;

    local procedure Er(): Text
    begin
        exit(' [' + CopyStr(GetLastErrorText(), 1, 70) + ']');
    end;

    [Test]
    procedure Z_New_PT_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.New();
  asserterror begin P.PT.SetValue('abc'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=2 after n=2 [The length of the string is 3, but it must be less than or equal to 2 ] after n=2 | c2 n=2 [X] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_New_PT_Long');
 end;

    [Test]
    procedure Z_New_PT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.New();
  asserterror begin P.PT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=2 after n=2 | c1 n=2 [X] after n=2 [The TestPage is not open.] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_New_PT_Ok');
 end;

    [Test]
    procedure Z_New_FT_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.New();
  asserterror begin P.FT.SetValue('abc'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=2 after n=2 | c1 n=2 [X] after n=2 [The TestPage is not open.] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_New_FT_Long');
 end;

    [Test]
    procedure Z_New_FT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.New();
  asserterror begin P.FT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=2 after n=2 | c1 n=2 [X] after n=2 [The TestPage is not open.] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_New_FT_Ok');
 end;

    [Test]
    procedure Z_New_VT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.New();
  asserterror begin P.VT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=2 after n=2 | c1 n=2 [X] after n=2 [The TestPage is not open.] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_New_VT_Ok');
 end;

    [Test]
    procedure Z_New_FTVT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.New();
  asserterror begin P.FT.SetValue('abc'); P.VT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=2 after n=2 | c1 n=2 [X] after n=2 [The TestPage is not open.] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_New_FTVT_Ok');
 end;

    [Test]
    procedure Z_New_No_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.New();
  asserterror begin P."No.".SetValue('123456789012345678901234567890'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 [The length of the string is 30, but it must be less than or equal to 2] after n=1 | c2 n=1 [X] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_New_No_Long');
 end;

    [Test]
    procedure Z_New0_PT_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit(); P.New();
  asserterror begin P.PT.SetValue('abc'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 [The length of the string is 3, but it must be less than or equal to 2 ] after n=1 | c2 n=1 [X] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_New0_PT_Long');
 end;

    [Test]
    procedure Z_New0_PT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit(); P.New();
  asserterror begin P.PT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_New0_PT_Ok');
 end;

    [Test]
    procedure Z_New0_FT_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit(); P.New();
  asserterror begin P.FT.SetValue('abc'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_New0_FT_Long');
 end;

    [Test]
    procedure Z_New0_FT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit(); P.New();
  asserterror begin P.FT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_New0_FT_Ok');
 end;

    [Test]
    procedure Z_New0_VT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit(); P.New();
  asserterror begin P.VT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_New0_VT_Ok');
 end;

    [Test]
    procedure Z_New0_FTVT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit(); P.New();
  asserterror begin P.FT.SetValue('abc'); P.VT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_New0_FTVT_Ok');
 end;

    [Test]
    procedure Z_New0_No_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit(); P.New();
  asserterror begin P."No.".SetValue('123456789012345678901234567890'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=0 after n=0 [The length of the string is 30, but it must be less than or equal to 2] after n=0 | c2 n=0 [X] after n=0', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_New0_No_Long');
 end;

    [Test]
    procedure Z_OpenNew_PT_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenNew();
  asserterror begin P.PT.SetValue('abc'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=2 after n=2 [The length of the string is 3, but it must be less than or equal to 2 ] after n=2 | c2 n=2 [X] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_OpenNew_PT_Long');
 end;

    [Test]
    procedure Z_OpenNew_PT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenNew();
  asserterror begin P.PT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=2 after n=2 | c1 n=2 [X] after n=2 [The TestPage is not open.] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_OpenNew_PT_Ok');
 end;

    [Test]
    procedure Z_OpenNew_FT_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenNew();
  asserterror begin P.FT.SetValue('abc'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=2 after n=2 | c1 n=2 [X] after n=2 [The TestPage is not open.] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_OpenNew_FT_Long');
 end;

    [Test]
    procedure Z_OpenNew_FT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenNew();
  asserterror begin P.FT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=2 after n=2 | c1 n=2 [X] after n=2 [The TestPage is not open.] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_OpenNew_FT_Ok');
 end;

    [Test]
    procedure Z_OpenNew_VT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenNew();
  asserterror begin P.VT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=2 after n=2 | c1 n=2 [X] after n=2 [The TestPage is not open.] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_OpenNew_VT_Ok');
 end;

    [Test]
    procedure Z_OpenNew_FTVT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenNew();
  asserterror begin P.FT.SetValue('abc'); P.VT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=2 after n=2 | c1 n=2 [X] after n=2 [The TestPage is not open.] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_OpenNew_FTVT_Ok');
 end;

    [Test]
    procedure Z_OpenNew_No_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenNew();
  asserterror begin P."No.".SetValue('123456789012345678901234567890'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 [The length of the string is 30, but it must be less than or equal to 2] after n=1 | c2 n=1 [X] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_OpenNew_No_Long');
 end;

    [Test]
    procedure Z_LEmpty_PT_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit();
  asserterror begin P.PT.SetValue('abc'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 [The length of the string is 3, but it must be less than or equal to 2 ] after n=1 | c2 n=1 [X] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LEmpty_PT_Long');
 end;

    [Test]
    procedure Z_LEmpty_PT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit();
  asserterror begin P.PT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LEmpty_PT_Ok');
 end;

    [Test]
    procedure Z_LEmpty_FT_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit();
  asserterror begin P.FT.SetValue('abc'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LEmpty_FT_Long');
 end;

    [Test]
    procedure Z_LEmpty_FT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit();
  asserterror begin P.FT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LEmpty_FT_Ok');
 end;

    [Test]
    procedure Z_LEmpty_VT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit();
  asserterror begin P.VT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LEmpty_VT_Ok');
 end;

    [Test]
    procedure Z_LEmpty_FTVT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit();
  asserterror begin P.FT.SetValue('abc'); P.VT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LEmpty_FTVT_Ok');
 end;

    [Test]
    procedure Z_LEmpty_No_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit();
  asserterror begin P."No.".SetValue('123456789012345678901234567890'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=0 after n=0 [The length of the string is 30, but it must be less than or equal to 2] after n=0 | c2 n=0 [X] after n=0', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LEmpty_No_Long');
 end;

    [Test]
    procedure Z_LEmptyNew_PT_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit(); P.New();
  asserterror begin P.PT.SetValue('abc'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=0 after n=0 [The length of the string is 3, but it must be less than or equal to 2 ] after n=0 | c2 n=0 [X] after n=0', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LEmptyNew_PT_Long');
 end;

    [Test]
    procedure Z_LEmptyNew_PT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit(); P.New();
  asserterror begin P.PT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=0 after n=0 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LEmptyNew_PT_Ok');
 end;

    [Test]
    procedure Z_LEmptyNew_FT_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit(); P.New();
  asserterror begin P.FT.SetValue('abc'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=0 after n=0 | c1 n=0 [X] after n=0 [The TestPage is not open.] after n=0', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LEmptyNew_FT_Long');
 end;

    [Test]
    procedure Z_LEmptyNew_FT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit(); P.New();
  asserterror begin P.FT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=0 after n=0 | c1 n=0 [X] after n=0 [The TestPage is not open.] after n=0', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LEmptyNew_FT_Ok');
 end;

    [Test]
    procedure Z_LEmptyNew_VT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit(); P.New();
  asserterror begin P.VT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=0 after n=0 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LEmptyNew_VT_Ok');
 end;

    [Test]
    procedure Z_LEmptyNew_FTVT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit(); P.New();
  asserterror begin P.FT.SetValue('abc'); P.VT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LEmptyNew_FTVT_Ok');
 end;

    [Test]
    procedure Z_LEmptyNew_No_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; P.OpenEdit(); P.New();
  asserterror begin P."No.".SetValue('123456789012345678901234567890'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=0 after n=0 [The length of the string is 30, but it must be less than or equal to 2] after n=0 | c2 n=0 [X] after n=0', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LEmptyNew_No_Long');
 end;

    [Test]
    procedure Z_LNext_PT_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.Last(); P.Next();
  asserterror begin P.PT.SetValue('abc'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 [The length of the string is 3, but it must be less than or equal to 2 ] after n=1 | c2 n=1 [X] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LNext_PT_Long');
 end;

    [Test]
    procedure Z_LNext_PT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.Last(); P.Next();
  asserterror begin P.PT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=2 [X] after n=2 [The TestPage is not open.] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LNext_PT_Ok');
 end;

    [Test]
    procedure Z_LNext_FT_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.Last(); P.Next();
  asserterror begin P.FT.SetValue('abc'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LNext_FT_Long');
 end;

    [Test]
    procedure Z_LNext_FT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.Last(); P.Next();
  asserterror begin P.FT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LNext_FT_Ok');
 end;

    [Test]
    procedure Z_LNext_VT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.Last(); P.Next();
  asserterror begin P.VT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=2 [X] after n=2 [The TestPage is not open.] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LNext_VT_Ok');
 end;

    [Test]
    procedure Z_LNext_FTVT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.Last(); P.Next();
  asserterror begin P.FT.SetValue('abc'); P.VT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=2 after n=2 | c1 n=2 [X] after n=2 [The TestPage is not open.] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LNext_FTVT_Ok');
 end;

    [Test]
    procedure Z_LNext_No_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.Last(); P.Next();
  asserterror begin P."No.".SetValue('123456789012345678901234567890'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 [The length of the string is 30, but it must be less than or equal to 2] after n=1 | c2 n=1 [X] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LNext_No_Long');
 end;

    [Test]
    procedure Z_LNew_PT_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.New();
  asserterror begin P.PT.SetValue('abc'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 [The length of the string is 3, but it must be less than or equal to 2 ] after n=1 | c2 n=1 [X] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LNew_PT_Long');
 end;

    [Test]
    procedure Z_LNew_PT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.New();
  asserterror begin P.PT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=2 [X] after n=2 [The TestPage is not open.] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LNew_PT_Ok');
 end;

    [Test]
    procedure Z_LNew_FT_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.New();
  asserterror begin P.FT.SetValue('abc'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LNew_FT_Long');
 end;

    [Test]
    procedure Z_LNew_FT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.New();
  asserterror begin P.FT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=1 [X] after n=1 [The TestPage is not open.] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LNew_FT_Ok');
 end;

    [Test]
    procedure Z_LNew_VT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.New();
  asserterror begin P.VT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 | c1 n=2 [X] after n=2 [The TestPage is not open.] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LNew_VT_Ok');
 end;

    [Test]
    procedure Z_LNew_FTVT_Ok()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.New();
  asserterror begin P.FT.SetValue('abc'); P.VT.SetValue('ab'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=2 after n=2 | c1 n=2 [X] after n=2 [The TestPage is not open.] after n=2', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LNew_FTVT_Ok');
 end;

    [Test]
    procedure Z_LNew_No_Long()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Small List"; S: Record "LT OVH Small";
 begin
  S.DeleteAll(); R := ''; Small1(); P.OpenEdit(); P.New();
  asserterror begin P."No.".SetValue('123456789012345678901234567890'); R += 'set n=' + N(); Commit(); Error('X'); end; R += ' after n=' + N();
  asserterror begin P.Close(); R += ' | c1 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  asserterror begin P.Close(); R += ' | c2 n=' + N(); Commit(); Error('X'); end; R += Er() + ' after n=' + N();
  Assert.AreEqual('set n=1 after n=1 [The length of the string is 30, but it must be less than or equal to 2] after n=1 | c2 n=1 [X] after n=1', DelChr(StrSubstNo('%1', R), '>', ' '), 'Z_LNew_No_Long');
 end;
}
