// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Assert (own objects 90870 - 90914, declared in HeldOverlongObjects.al)
// Probe: al-runner issue 11383: what a TestPage does with an entry that is too long for its field and that nothing
//   validates at SetValue: on the lines of a list. Written against BC 28.5; 27 and 29 by the corpus CI.
// Each test asserts one string: the steps with their answers or errors, what the controls read, the rows, the trigger log.
codeunit 90874 "LT OVN List Tests"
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

    [Test]
    procedure T1_LEmpty_No_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P."No.".Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=ABC c1!TestWrapped[LEN:3<=2 v=ABC] c2=ok n=0 log=', 'T1_LEmpty_No_Txt');
    end;

    [Test]
    procedure T1_LEmpty_No_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P."No.".Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=0 log=', 'T1_LEmpty_No_Int');
    end;

    [Test]
    procedure T1_LEmpty_PT_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=abc c1!TestWrapped[LEN:3<=2 v=abc] c2=ok n=1 <:|||||> log=', 'T1_LEmpty_PT_Txt');
    end;

    [Test]
    procedure T1_LEmpty_PT_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=1 <:|||||> log=', 'T1_LEmpty_PT_Int');
    end;

    [Test]
    procedure T1_LEmpty_PC_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=ABC c1!TestWrapped[LEN:3<=2 v=ABC] c2=ok n=1 <:|||||> log=', 'T1_LEmpty_PC_Txt');
    end;

    [Test]
    procedure T1_LEmpty_PC_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=1 <:|||||> log=', 'T1_LEmpty_PC_Int');
    end;

    [Test]
    procedure T1_LEmpty_VT_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.VT.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.VT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:VT M=''LEN:3<=2 v=abc''] v= c1=ok n=0 log=', 'T1_LEmpty_VT_Txt');
    end;

    [Test]
    procedure T1_LEmpty_VT_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.VT.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.VT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:VT M=''LEN:5<=2 v=12345''] v= c1=ok n=0 log=', 'T1_LEmpty_VT_Int');
    end;

    [Test]
    procedure T1_LEmpty_VC_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.VC.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.VC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:VC M=''LEN:3<=2 v=ABC''] v= c1=ok n=0 log=', 'T1_LEmpty_VC_Txt');
    end;

    [Test]
    procedure T1_LEmpty_VC_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.VC.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.VC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:VC M=''LEN:5<=2 v=12345''] v= c1=ok n=0 log=', 'T1_LEmpty_VC_Int');
    end;

    [Test]
    procedure T1_LEmpty_RT_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.RT.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.RT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:RT M=''LEN:3<=2 v=abc''] v= c1=ok n=0 log=', 'T1_LEmpty_RT_Txt');
    end;

    [Test]
    procedure T1_LEmpty_RT_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.RT.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.RT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:RT M=''LEN:5<=2 v=12345''] v= c1=ok n=0 log=', 'T1_LEmpty_RT_Int');
    end;

    [Test]
    procedure T1_LEmpty_RC_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.RC.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.RC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:RC M=''LEN:3<=2 v=ABC''] v= c1=ok n=0 log=', 'T1_LEmpty_RC_Txt');
    end;

    [Test]
    procedure T1_LEmpty_RC_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.RC.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.RC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:RC M=''LEN:5<=2 v=12345''] v= c1=ok n=0 log=', 'T1_LEmpty_RC_Int');
    end;

    [Test]
    procedure T1_LEmpty_FT_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.FT.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.FT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=abc c1=ok n=1 <:|||||> log=', 'T1_LEmpty_FT_Txt');
    end;

    [Test]
    procedure T1_LEmpty_FT_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.FT.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.FT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=12345 c1=ok n=1 <:|||||> log=', 'T1_LEmpty_FT_Int');
    end;

    [Test]
    procedure T1_LEmpty_FC_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.FC.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.FC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=ABC c1=ok n=1 <:|||||> log=', 'T1_LEmpty_FC_Txt');
    end;

    [Test]
    procedure T1_LEmpty_FC_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.FC.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.FC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=12345 c1=ok n=1 <:|||||> log=', 'T1_LEmpty_FC_Int');
    end;

    [Test]
    procedure T1_LNext_No_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P."No.".Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=ABC c1!TestWrapped[LEN:3<=2 v=ABC] c2=ok n=1 <1:|||||> log=', 'T1_LNext_No_Txt');
    end;

    [Test]
    procedure T1_LNext_No_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P."No.".Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=1 <1:|||||> log=', 'T1_LNext_No_Int');
    end;

    [Test]
    procedure T1_LNext_PT_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=abc c1!TestWrapped[LEN:3<=2 v=abc] c2=ok n=1 <1:|||||> log=', 'T1_LNext_PT_Txt');
    end;

    [Test]
    procedure T1_LNext_PT_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=1 <1:|||||> log=', 'T1_LNext_PT_Int');
    end;

    [Test]
    procedure T1_LNext_PC_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=ABC c1!TestWrapped[LEN:3<=2 v=ABC] c2=ok n=1 <1:|||||> log=', 'T1_LNext_PC_Txt');
    end;

    [Test]
    procedure T1_LNext_PC_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=1 <1:|||||> log=', 'T1_LNext_PC_Int');
    end;

    [Test]
    procedure T1_LNext_VT_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P.VT.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.VT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:VT M=''LEN:3<=2 v=abc''] v= c1=ok n=1 <1:|||||> log=', 'T1_LNext_VT_Txt');
    end;

    [Test]
    procedure T1_LNext_VT_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P.VT.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.VT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:VT M=''LEN:5<=2 v=12345''] v= c1=ok n=1 <1:|||||> log=', 'T1_LNext_VT_Int');
    end;

    [Test]
    procedure T1_LNext_VC_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P.VC.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.VC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:VC M=''LEN:3<=2 v=ABC''] v= c1=ok n=1 <1:|||||> log=', 'T1_LNext_VC_Txt');
    end;

    [Test]
    procedure T1_LNext_VC_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P.VC.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.VC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:VC M=''LEN:5<=2 v=12345''] v= c1=ok n=1 <1:|||||> log=', 'T1_LNext_VC_Int');
    end;

    [Test]
    procedure T1_LNext_RT_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P.RT.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.RT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:RT M=''LEN:3<=2 v=abc''] v= c1=ok n=1 <1:|||||> log=', 'T1_LNext_RT_Txt');
    end;

    [Test]
    procedure T1_LNext_RT_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P.RT.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.RT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:RT M=''LEN:5<=2 v=12345''] v= c1=ok n=1 <1:|||||> log=', 'T1_LNext_RT_Int');
    end;

    [Test]
    procedure T1_LNext_RC_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P.RC.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.RC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:RC M=''LEN:3<=2 v=ABC''] v= c1=ok n=1 <1:|||||> log=', 'T1_LNext_RC_Txt');
    end;

    [Test]
    procedure T1_LNext_RC_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P.RC.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.RC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:RC M=''LEN:5<=2 v=12345''] v= c1=ok n=1 <1:|||||> log=', 'T1_LNext_RC_Int');
    end;

    [Test]
    procedure T1_LNext_FT_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P.FT.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.FT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=abc c1=ok n=1 <1:|||||> log=', 'T1_LNext_FT_Txt');
    end;

    [Test]
    procedure T1_LNext_FT_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P.FT.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.FT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=12345 c1=ok n=1 <1:|||||> log=', 'T1_LNext_FT_Int');
    end;

    [Test]
    procedure T1_LNext_FC_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P.FC.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.FC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=ABC c1=ok n=1 <1:|||||> log=', 'T1_LNext_FC_Txt');
    end;

    [Test]
    procedure T1_LNext_FC_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.Last(); P.Next();
        Log.Clear();
        asserterror
        begin
            P.FC.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.FC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=12345 c1=ok n=1 <1:|||||> log=', 'T1_LNext_FC_Int');
    end;

    [Test]
    procedure T1_LNew_No_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P."No.".Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=ABC c1!TestWrapped[LEN:3<=2 v=ABC] c2=ok n=1 <1:|||||> log=', 'T1_LNew_No_Txt');
    end;

    [Test]
    procedure T1_LNew_No_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P."No.".Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=1 <1:|||||> log=', 'T1_LNew_No_Int');
    end;

    [Test]
    procedure T1_LNew_PT_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=abc c1!TestWrapped[LEN:3<=2 v=abc] c2=ok n=1 <1:|||||> log=', 'T1_LNew_PT_Txt');
    end;

    [Test]
    procedure T1_LNew_PT_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=1 <1:|||||> log=', 'T1_LNew_PT_Int');
    end;

    [Test]
    procedure T1_LNew_PC_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=ABC c1!TestWrapped[LEN:3<=2 v=ABC] c2=ok n=1 <1:|||||> log=', 'T1_LNew_PC_Txt');
    end;

    [Test]
    procedure T1_LNew_PC_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.PC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=1 <1:|||||> log=', 'T1_LNew_PC_Int');
    end;

    [Test]
    procedure T1_LNew_VT_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.VT.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.VT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:VT M=''LEN:3<=2 v=abc''] v= c1=ok n=1 <1:|||||> log=', 'T1_LNew_VT_Txt');
    end;

    [Test]
    procedure T1_LNew_VT_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.VT.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.VT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:VT M=''LEN:5<=2 v=12345''] v= c1=ok n=1 <1:|||||> log=', 'T1_LNew_VT_Int');
    end;

    [Test]
    procedure T1_LNew_VC_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.VC.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.VC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:VC M=''LEN:3<=2 v=ABC''] v= c1=ok n=1 <1:|||||> log=', 'T1_LNew_VC_Txt');
    end;

    [Test]
    procedure T1_LNew_VC_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.VC.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.VC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:VC M=''LEN:5<=2 v=12345''] v= c1=ok n=1 <1:|||||> log=', 'T1_LNew_VC_Int');
    end;

    [Test]
    procedure T1_LNew_RT_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.RT.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.RT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:RT M=''LEN:3<=2 v=abc''] v= c1=ok n=1 <1:|||||> log=', 'T1_LNew_RT_Txt');
    end;

    [Test]
    procedure T1_LNew_RT_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.RT.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.RT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:RT M=''LEN:5<=2 v=12345''] v= c1=ok n=1 <1:|||||> log=', 'T1_LNew_RT_Int');
    end;

    [Test]
    procedure T1_LNew_RC_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.RC.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.RC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:RC M=''LEN:3<=2 v=ABC''] v= c1=ok n=1 <1:|||||> log=', 'T1_LNew_RC_Txt');
    end;

    [Test]
    procedure T1_LNew_RC_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.RC.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.RC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set!TestValidation[VE:RC M=''LEN:5<=2 v=12345''] v= c1=ok n=1 <1:|||||> log=', 'T1_LNew_RC_Int');
    end;

    [Test]
    procedure T1_LNew_FT_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.FT.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.FT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=abc c1=ok n=1 <1:|||||> log=', 'T1_LNew_FT_Txt');
    end;

    [Test]
    procedure T1_LNew_FT_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.FT.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.FT.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=12345 c1=ok n=1 <1:|||||> log=', 'T1_LNew_FT_Int');
    end;

    [Test]
    procedure T1_LNew_FC_Txt()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.FC.SetValue('abc'); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.FC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=ABC c1=ok n=1 <1:|||||> log=', 'T1_LNew_FC_Txt');
    end;

    [Test]
    procedure T1_LNew_FC_Int()
    var
        P: TestPage "LT OVH Small List";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.FC.SetValue(12345); R += ' set=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('set');
        asserterror
        begin
            R += ' v=' + P.FC.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('v');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        R += SmallDb();
        Done('set=ok v=12345 c1=ok n=1 <1:|||||> log=', 'T1_LNew_FC_Int');
    end;
}
