// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Assert (own objects 90870 - 90914, declared in HeldOverlongObjects.al)
// Probe: al-runner issue 11383: what a TestPage does with an entry that is too long for its field and that nothing
//   validates at SetValue: on a row, a new row and an empty page. Written against BC 28.5; 27 and 29 by the corpus CI.
// Each test asserts one string: the steps with their answers or errors, what the controls read, the rows, the trigger log.
codeunit 90871 "LT OVN Row Tests"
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
    procedure T1_Row_No_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set=ok v=1 c1=ok n=1 <1:|||||> log=', 'T1_Row_No_Txt');
    end;

    [Test]
    procedure T1_Row_No_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set=ok v=1 c1=ok n=1 <1:|||||> log=', 'T1_Row_No_Int');
    end;

    [Test]
    procedure T1_Row_No_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue(1234.5); R += ' set=ok';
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
        Done('set=ok v=1 c1=ok n=1 <1:|||||> log=', 'T1_Row_No_Dec');
    end;

    [Test]
    procedure T1_Row_No_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue(true); R += ' set=ok';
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
        Done('set=ok v=1 c1=ok n=1 <1:|||||> log=', 'T1_Row_No_Bool');
    end;

    [Test]
    procedure T1_Row_No_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue(20261224D); R += ' set=ok';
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
        Done('set=ok v=1 c1=ok n=1 <1:|||||> log=', 'T1_Row_No_Date');
    end;

    [Test]
    procedure T1_Row_PT_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set=ok v=abc c1!TestWrapped[LEN:3<=2 v=abc] c2=ok n=1 <1:|||||> log=', 'T1_Row_PT_Txt');
    end;

    [Test]
    procedure T1_Row_PT_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=1 <1:|||||> log=', 'T1_Row_PT_Int');
    end;

    [Test]
    procedure T1_Row_PT_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue(1234.5); R += ' set=ok';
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
        Done('set=ok v=1,234.5 c1!TestWrapped[LEN:7<=2 v=1,234.5] c2=ok n=1 <1:|||||> log=', 'T1_Row_PT_Dec');
    end;

    [Test]
    procedure T1_Row_PT_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue(true); R += ' set=ok';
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
        Done('set=ok v=Yes c1!TestWrapped[LEN:3<=2 v=Yes] c2=ok n=1 <1:|||||> log=', 'T1_Row_PT_Bool');
    end;

    [Test]
    procedure T1_Row_PT_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue(20261224D); R += ' set=ok';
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
        Done('set=ok v=12/24/26 c1!TestWrapped[LEN:8<=2 v=12/24/26] c2=ok n=1 <1:|||||> log=', 'T1_Row_PT_Date');
    end;

    [Test]
    procedure T1_Row_PC_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set=ok v=ABC c1!TestWrapped[LEN:3<=2 v=ABC] c2=ok n=1 <1:|||||> log=', 'T1_Row_PC_Txt');
    end;

    [Test]
    procedure T1_Row_PC_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=1 <1:|||||> log=', 'T1_Row_PC_Int');
    end;

    [Test]
    procedure T1_Row_PC_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue(1234.5); R += ' set=ok';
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
        Done('set=ok v=1,234.5 c1!TestWrapped[LEN:7<=2 v=1,234.5] c2=ok n=1 <1:|||||> log=', 'T1_Row_PC_Dec');
    end;

    [Test]
    procedure T1_Row_PC_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue(true); R += ' set=ok';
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
        Done('set=ok v=YES c1!TestWrapped[LEN:3<=2 v=YES] c2=ok n=1 <1:|||||> log=', 'T1_Row_PC_Bool');
    end;

    [Test]
    procedure T1_Row_PC_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue(20261224D); R += ' set=ok';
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
        Done('set=ok v=12/24/26 c1!TestWrapped[LEN:8<=2 v=12/24/26] c2=ok n=1 <1:|||||> log=', 'T1_Row_PC_Date');
    end;

    [Test]
    procedure T1_Row_VT_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set!TestValidation[VE:VT M=''LEN:3<=2 v=abc (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_VT_Txt');
    end;

    [Test]
    procedure T1_Row_VT_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set!TestValidation[VE:VT M=''LEN:5<=2 v=12345 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_VT_Int');
    end;

    [Test]
    procedure T1_Row_VT_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.VT.SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestValidation[VE:VT M=''LEN:7<=2 v=1,234.5 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_VT_Dec');
    end;

    [Test]
    procedure T1_Row_VT_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.VT.SetValue(true); R += ' set=ok';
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
        Done('set!TestValidation[VE:VT M=''LEN:3<=2 v=Yes (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_VT_Bool');
    end;

    [Test]
    procedure T1_Row_VT_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.VT.SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestValidation[VE:VT M=''LEN:8<=2 v=12/24/26 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_VT_Date');
    end;

    [Test]
    procedure T1_Row_VC_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set!TestValidation[VE:VC M=''LEN:3<=2 v=ABC (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_VC_Txt');
    end;

    [Test]
    procedure T1_Row_VC_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set!TestValidation[VE:VC M=''LEN:5<=2 v=12345 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_VC_Int');
    end;

    [Test]
    procedure T1_Row_VC_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.VC.SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestValidation[VE:VC M=''LEN:7<=2 v=1,234.5 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_VC_Dec');
    end;

    [Test]
    procedure T1_Row_VC_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.VC.SetValue(true); R += ' set=ok';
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
        Done('set!TestValidation[VE:VC M=''LEN:3<=2 v=YES (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_VC_Bool');
    end;

    [Test]
    procedure T1_Row_VC_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.VC.SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestValidation[VE:VC M=''LEN:8<=2 v=12/24/26 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_VC_Date');
    end;

    [Test]
    procedure T1_Row_RT_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set!TestValidation[VE:RT M=''LEN:3<=2 v=abc (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_RT_Txt');
    end;

    [Test]
    procedure T1_Row_RT_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set!TestValidation[VE:RT M=''LEN:5<=2 v=12345 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_RT_Int');
    end;

    [Test]
    procedure T1_Row_RT_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.RT.SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestValidation[VE:RT M=''LEN:7<=2 v=1,234.5 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_RT_Dec');
    end;

    [Test]
    procedure T1_Row_RT_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.RT.SetValue(true); R += ' set=ok';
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
        Done('set!TestValidation[VE:RT M=''LEN:3<=2 v=Yes (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_RT_Bool');
    end;

    [Test]
    procedure T1_Row_RT_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.RT.SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestValidation[VE:RT M=''LEN:8<=2 v=12/24/26 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_RT_Date');
    end;

    [Test]
    procedure T1_Row_RC_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set!TestValidation[VE:RC M=''LEN:3<=2 v=ABC (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_RC_Txt');
    end;

    [Test]
    procedure T1_Row_RC_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set!TestValidation[VE:RC M=''LEN:5<=2 v=12345 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_RC_Int');
    end;

    [Test]
    procedure T1_Row_RC_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.RC.SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestValidation[VE:RC M=''LEN:7<=2 v=1,234.5 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_RC_Dec');
    end;

    [Test]
    procedure T1_Row_RC_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.RC.SetValue(true); R += ' set=ok';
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
        Done('set!TestValidation[VE:RC M=''LEN:3<=2 v=YES (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_RC_Bool');
    end;

    [Test]
    procedure T1_Row_RC_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.RC.SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestValidation[VE:RC M=''LEN:8<=2 v=12/24/26 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_Row_RC_Date');
    end;

    [Test]
    procedure T1_Row_FT_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set=ok v=abc c1=ok n=1 <1:|||||> log=', 'T1_Row_FT_Txt');
    end;

    [Test]
    procedure T1_Row_FT_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set=ok v=12345 c1=ok n=1 <1:|||||> log=', 'T1_Row_FT_Int');
    end;

    [Test]
    procedure T1_Row_FT_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.FT.SetValue(1234.5); R += ' set=ok';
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
        Done('set=ok v=1,234.5 c1=ok n=1 <1:|||||> log=', 'T1_Row_FT_Dec');
    end;

    [Test]
    procedure T1_Row_FT_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.FT.SetValue(true); R += ' set=ok';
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
        Done('set=ok v=Yes c1=ok n=1 <1:|||||> log=', 'T1_Row_FT_Bool');
    end;

    [Test]
    procedure T1_Row_FT_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.FT.SetValue(20261224D); R += ' set=ok';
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
        Done('set=ok v=12/24/26 c1=ok n=1 <1:|||||> log=', 'T1_Row_FT_Date');
    end;

    [Test]
    procedure T1_Row_FC_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set=ok v=ABC c1=ok n=1 <1:|||||> log=', 'T1_Row_FC_Txt');
    end;

    [Test]
    procedure T1_Row_FC_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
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
        Done('set=ok v=12345 c1=ok n=1 <1:|||||> log=', 'T1_Row_FC_Int');
    end;

    [Test]
    procedure T1_Row_FC_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.FC.SetValue(1234.5); R += ' set=ok';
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
        Done('set=ok v=1,234.5 c1=ok n=1 <1:|||||> log=', 'T1_Row_FC_Dec');
    end;

    [Test]
    procedure T1_Row_FC_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.FC.SetValue(true); R += ' set=ok';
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
        Done('set=ok v=YES c1=ok n=1 <1:|||||> log=', 'T1_Row_FC_Bool');
    end;

    [Test]
    procedure T1_Row_FC_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P.FC.SetValue(20261224D); R += ' set=ok';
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
        Done('set=ok v=12/24/26 c1=ok n=1 <1:|||||> log=', 'T1_Row_FC_Date');
    end;

    [Test]
    procedure T1_New_No_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set=ok v=ABC c1!TestWrapped[LEN:3<=2 v=ABC] c2=ok n=1 <1:|||||> log=', 'T1_New_No_Txt');
    end;

    [Test]
    procedure T1_New_No_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=1 <1:|||||> log=', 'T1_New_No_Int');
    end;

    [Test]
    procedure T1_New_No_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue(1234.5); R += ' set=ok';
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
        Done('set=ok v=1,234.5 c1!TestWrapped[LEN:7<=2 v=1,234.5] c2=ok n=1 <1:|||||> log=', 'T1_New_No_Dec');
    end;

    [Test]
    procedure T1_New_No_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue(true); R += ' set=ok';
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
        Done('set=ok v=YES c1!TestWrapped[LEN:3<=2 v=YES] c2=ok n=1 <1:|||||> log=', 'T1_New_No_Bool');
    end;

    [Test]
    procedure T1_New_No_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue(20261224D); R += ' set=ok';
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
        Done('set=ok v=12/24/26 c1!TestWrapped[LEN:8<=2 v=12/24/26] c2=ok n=1 <1:|||||> log=', 'T1_New_No_Date');
    end;

    [Test]
    procedure T1_New_PT_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set=ok v=abc c1!TestWrapped[LEN:3<=2 v=abc] c2=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_PT_Txt');
    end;

    [Test]
    procedure T1_New_PT_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_PT_Int');
    end;

    [Test]
    procedure T1_New_PT_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue(1234.5); R += ' set=ok';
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
        Done('set=ok v=1,234.5 c1!TestWrapped[LEN:7<=2 v=1,234.5] c2=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_PT_Dec');
    end;

    [Test]
    procedure T1_New_PT_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue(true); R += ' set=ok';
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
        Done('set=ok v=Yes c1!TestWrapped[LEN:3<=2 v=Yes] c2=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_PT_Bool');
    end;

    [Test]
    procedure T1_New_PT_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue(20261224D); R += ' set=ok';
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
        Done('set=ok v=12/24/26 c1!TestWrapped[LEN:8<=2 v=12/24/26] c2=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_PT_Date');
    end;

    [Test]
    procedure T1_New_PC_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set=ok v=ABC c1!TestWrapped[LEN:3<=2 v=ABC] c2=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_PC_Txt');
    end;

    [Test]
    procedure T1_New_PC_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_PC_Int');
    end;

    [Test]
    procedure T1_New_PC_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue(1234.5); R += ' set=ok';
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
        Done('set=ok v=1,234.5 c1!TestWrapped[LEN:7<=2 v=1,234.5] c2=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_PC_Dec');
    end;

    [Test]
    procedure T1_New_PC_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue(true); R += ' set=ok';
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
        Done('set=ok v=YES c1!TestWrapped[LEN:3<=2 v=YES] c2=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_PC_Bool');
    end;

    [Test]
    procedure T1_New_PC_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue(20261224D); R += ' set=ok';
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
        Done('set=ok v=12/24/26 c1!TestWrapped[LEN:8<=2 v=12/24/26] c2=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_PC_Date');
    end;

    [Test]
    procedure T1_New_VT_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestValidation[VE:VT M=''LEN:3<=2 v=abc (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_VT_Txt');
    end;

    [Test]
    procedure T1_New_VT_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestValidation[VE:VT M=''LEN:5<=2 v=12345 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_VT_Int');
    end;

    [Test]
    procedure T1_New_VT_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.VT.SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestValidation[VE:VT M=''LEN:7<=2 v=1,234.5 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_VT_Dec');
    end;

    [Test]
    procedure T1_New_VT_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.VT.SetValue(true); R += ' set=ok';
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
        Done('set!TestValidation[VE:VT M=''LEN:3<=2 v=Yes (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_VT_Bool');
    end;

    [Test]
    procedure T1_New_VT_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.VT.SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestValidation[VE:VT M=''LEN:8<=2 v=12/24/26 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_VT_Date');
    end;

    [Test]
    procedure T1_New_VC_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestValidation[VE:VC M=''LEN:3<=2 v=ABC (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_VC_Txt');
    end;

    [Test]
    procedure T1_New_VC_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestValidation[VE:VC M=''LEN:5<=2 v=12345 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_VC_Int');
    end;

    [Test]
    procedure T1_New_VC_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.VC.SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestValidation[VE:VC M=''LEN:7<=2 v=1,234.5 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_VC_Dec');
    end;

    [Test]
    procedure T1_New_VC_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.VC.SetValue(true); R += ' set=ok';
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
        Done('set!TestValidation[VE:VC M=''LEN:3<=2 v=YES (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_VC_Bool');
    end;

    [Test]
    procedure T1_New_VC_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.VC.SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestValidation[VE:VC M=''LEN:8<=2 v=12/24/26 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_VC_Date');
    end;

    [Test]
    procedure T1_New_RT_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestValidation[VE:RT M=''LEN:3<=2 v=abc (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_RT_Txt');
    end;

    [Test]
    procedure T1_New_RT_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestValidation[VE:RT M=''LEN:5<=2 v=12345 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_RT_Int');
    end;

    [Test]
    procedure T1_New_RT_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.RT.SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestValidation[VE:RT M=''LEN:7<=2 v=1,234.5 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_RT_Dec');
    end;

    [Test]
    procedure T1_New_RT_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.RT.SetValue(true); R += ' set=ok';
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
        Done('set!TestValidation[VE:RT M=''LEN:3<=2 v=Yes (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_RT_Bool');
    end;

    [Test]
    procedure T1_New_RT_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.RT.SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestValidation[VE:RT M=''LEN:8<=2 v=12/24/26 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_RT_Date');
    end;

    [Test]
    procedure T1_New_RC_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestValidation[VE:RC M=''LEN:3<=2 v=ABC (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_RC_Txt');
    end;

    [Test]
    procedure T1_New_RC_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestValidation[VE:RC M=''LEN:5<=2 v=12345 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_RC_Int');
    end;

    [Test]
    procedure T1_New_RC_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.RC.SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestValidation[VE:RC M=''LEN:7<=2 v=1,234.5 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_RC_Dec');
    end;

    [Test]
    procedure T1_New_RC_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.RC.SetValue(true); R += ' set=ok';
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
        Done('set!TestValidation[VE:RC M=''LEN:3<=2 v=YES (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_RC_Bool');
    end;

    [Test]
    procedure T1_New_RC_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.RC.SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestValidation[VE:RC M=''LEN:8<=2 v=12/24/26 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_New_RC_Date');
    end;

    [Test]
    procedure T1_New_FT_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set=ok v=abc c1=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_FT_Txt');
    end;

    [Test]
    procedure T1_New_FT_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set=ok v=12345 c1=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_FT_Int');
    end;

    [Test]
    procedure T1_New_FT_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.FT.SetValue(1234.5); R += ' set=ok';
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
        Done('set=ok v=1,234.5 c1=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_FT_Dec');
    end;

    [Test]
    procedure T1_New_FT_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.FT.SetValue(true); R += ' set=ok';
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
        Done('set=ok v=Yes c1=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_FT_Bool');
    end;

    [Test]
    procedure T1_New_FT_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.FT.SetValue(20261224D); R += ' set=ok';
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
        Done('set=ok v=12/24/26 c1=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_FT_Date');
    end;

    [Test]
    procedure T1_New_FC_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set=ok v=ABC c1=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_FC_Txt');
    end;

    [Test]
    procedure T1_New_FC_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set=ok v=12345 c1=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_FC_Int');
    end;

    [Test]
    procedure T1_New_FC_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.FC.SetValue(1234.5); R += ' set=ok';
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
        Done('set=ok v=1,234.5 c1=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_FC_Dec');
    end;

    [Test]
    procedure T1_New_FC_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.FC.SetValue(true); R += ' set=ok';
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
        Done('set=ok v=YES c1=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_FC_Bool');
    end;

    [Test]
    procedure T1_New_FC_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P.FC.SetValue(20261224D); R += ' set=ok';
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
        Done('set=ok v=12/24/26 c1=ok n=2 <:|||||> <1:|||||> log=', 'T1_New_FC_Date');
    end;

    [Test]
    procedure T1_Empty_No_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_No_Txt');
    end;

    [Test]
    procedure T1_Empty_No_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_No_Int');
    end;

    [Test]
    procedure T1_Empty_No_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_No_Dec');
    end;

    [Test]
    procedure T1_Empty_No_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue(true); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_No_Bool');
    end;

    [Test]
    procedure T1_Empty_No_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_No_Date');
    end;

    [Test]
    procedure T1_Empty_PT_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_PT_Txt');
    end;

    [Test]
    procedure T1_Empty_PT_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_PT_Int');
    end;

    [Test]
    procedure T1_Empty_PT_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_PT_Dec');
    end;

    [Test]
    procedure T1_Empty_PT_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue(true); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_PT_Bool');
    end;

    [Test]
    procedure T1_Empty_PT_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.PT.SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_PT_Date');
    end;

    [Test]
    procedure T1_Empty_PC_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_PC_Txt');
    end;

    [Test]
    procedure T1_Empty_PC_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_PC_Int');
    end;

    [Test]
    procedure T1_Empty_PC_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_PC_Dec');
    end;

    [Test]
    procedure T1_Empty_PC_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue(true); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_PC_Bool');
    end;

    [Test]
    procedure T1_Empty_PC_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.PC.SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_PC_Date');
    end;

    [Test]
    procedure T1_Empty_VT_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_VT_Txt');
    end;

    [Test]
    procedure T1_Empty_VT_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_VT_Int');
    end;

    [Test]
    procedure T1_Empty_VT_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.VT.SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_VT_Dec');
    end;

    [Test]
    procedure T1_Empty_VT_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.VT.SetValue(true); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_VT_Bool');
    end;

    [Test]
    procedure T1_Empty_VT_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.VT.SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_VT_Date');
    end;

    [Test]
    procedure T1_Empty_VC_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_VC_Txt');
    end;

    [Test]
    procedure T1_Empty_VC_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_VC_Int');
    end;

    [Test]
    procedure T1_Empty_VC_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.VC.SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_VC_Dec');
    end;

    [Test]
    procedure T1_Empty_VC_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.VC.SetValue(true); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_VC_Bool');
    end;

    [Test]
    procedure T1_Empty_VC_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.VC.SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_VC_Date');
    end;

    [Test]
    procedure T1_Empty_RT_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_RT_Txt');
    end;

    [Test]
    procedure T1_Empty_RT_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_RT_Int');
    end;

    [Test]
    procedure T1_Empty_RT_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.RT.SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_RT_Dec');
    end;

    [Test]
    procedure T1_Empty_RT_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.RT.SetValue(true); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_RT_Bool');
    end;

    [Test]
    procedure T1_Empty_RT_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.RT.SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_RT_Date');
    end;

    [Test]
    procedure T1_Empty_RC_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_RC_Txt');
    end;

    [Test]
    procedure T1_Empty_RC_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_RC_Int');
    end;

    [Test]
    procedure T1_Empty_RC_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.RC.SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_RC_Dec');
    end;

    [Test]
    procedure T1_Empty_RC_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.RC.SetValue(true); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_RC_Bool');
    end;

    [Test]
    procedure T1_Empty_RC_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.RC.SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_RC_Date');
    end;

    [Test]
    procedure T1_Empty_FT_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_FT_Txt');
    end;

    [Test]
    procedure T1_Empty_FT_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_FT_Int');
    end;

    [Test]
    procedure T1_Empty_FT_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.FT.SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_FT_Dec');
    end;

    [Test]
    procedure T1_Empty_FT_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.FT.SetValue(true); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_FT_Bool');
    end;

    [Test]
    procedure T1_Empty_FT_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.FT.SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_FT_Date');
    end;

    [Test]
    procedure T1_Empty_FC_Txt()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_FC_Txt');
    end;

    [Test]
    procedure T1_Empty_FC_Int()
    var
        P: TestPage "LT OVH Small";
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_FC_Int');
    end;

    [Test]
    procedure T1_Empty_FC_Dec()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.FC.SetValue(1234.5); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_FC_Dec');
    end;

    [Test]
    procedure T1_Empty_FC_Bool()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.FC.SetValue(true); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_FC_Bool');
    end;

    [Test]
    procedure T1_Empty_FC_Date()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.FC.SetValue(20261224D); R += ' set=ok';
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
        Done('set!TestRowNotFound[The row does not exist on the TestPage.] v= c1=ok n=0 log=', 'T1_Empty_FC_Date');
    end;

    [Test]
    procedure T1_OpenNew_No_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set=ok v=ABC c1!TestWrapped[LEN:3<=2 v=ABC] c2=ok n=1 <1:|||||> log=', 'T1_OpenNew_No_Txt');
    end;

    [Test]
    procedure T1_OpenNew_No_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=1 <1:|||||> log=', 'T1_OpenNew_No_Int');
    end;

    [Test]
    procedure T1_OpenNew_PT_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set=ok v=abc c1!TestWrapped[LEN:3<=2 v=abc] c2=ok n=2 <:|||||> <1:|||||> log=', 'T1_OpenNew_PT_Txt');
    end;

    [Test]
    procedure T1_OpenNew_PT_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=2 <:|||||> <1:|||||> log=', 'T1_OpenNew_PT_Int');
    end;

    [Test]
    procedure T1_OpenNew_PC_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set=ok v=ABC c1!TestWrapped[LEN:3<=2 v=ABC] c2=ok n=2 <:|||||> <1:|||||> log=', 'T1_OpenNew_PC_Txt');
    end;

    [Test]
    procedure T1_OpenNew_PC_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set=ok v=12345 c1!TestWrapped[LEN:5<=2 v=12345] c2=ok n=2 <:|||||> <1:|||||> log=', 'T1_OpenNew_PC_Int');
    end;

    [Test]
    procedure T1_OpenNew_VT_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set!TestValidation[VE:VT M=''LEN:3<=2 v=abc (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_OpenNew_VT_Txt');
    end;

    [Test]
    procedure T1_OpenNew_VT_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set!TestValidation[VE:VT M=''LEN:5<=2 v=12345 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_OpenNew_VT_Int');
    end;

    [Test]
    procedure T1_OpenNew_VC_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set!TestValidation[VE:VC M=''LEN:3<=2 v=ABC (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_OpenNew_VC_Txt');
    end;

    [Test]
    procedure T1_OpenNew_VC_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set!TestValidation[VE:VC M=''LEN:5<=2 v=12345 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_OpenNew_VC_Int');
    end;

    [Test]
    procedure T1_OpenNew_RT_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set!TestValidation[VE:RT M=''LEN:3<=2 v=abc (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_OpenNew_RT_Txt');
    end;

    [Test]
    procedure T1_OpenNew_RT_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set!TestValidation[VE:RT M=''LEN:5<=2 v=12345 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_OpenNew_RT_Int');
    end;

    [Test]
    procedure T1_OpenNew_RC_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set!TestValidation[VE:RC M=''LEN:3<=2 v=ABC (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_OpenNew_RC_Txt');
    end;

    [Test]
    procedure T1_OpenNew_RC_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set!TestValidation[VE:RC M=''LEN:5<=2 v=12345 (R)''] v= c1=ok n=1 <1:|||||> log=', 'T1_OpenNew_RC_Int');
    end;

    [Test]
    procedure T1_OpenNew_FT_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set=ok v=abc c1=ok n=2 <:|||||> <1:|||||> log=', 'T1_OpenNew_FT_Txt');
    end;

    [Test]
    procedure T1_OpenNew_FT_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set=ok v=12345 c1=ok n=2 <:|||||> <1:|||||> log=', 'T1_OpenNew_FT_Int');
    end;

    [Test]
    procedure T1_OpenNew_FC_Txt()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set=ok v=ABC c1=ok n=2 <:|||||> <1:|||||> log=', 'T1_OpenNew_FC_Txt');
    end;

    [Test]
    procedure T1_OpenNew_FC_Int()
    var
        P: TestPage "LT OVH Small";
    begin
        Seed();
        Small1(); P.OpenNew();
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
        Done('set=ok v=12345 c1=ok n=2 <:|||||> <1:|||||> log=', 'T1_OpenNew_FC_Int');
    end;

    [Test]
    procedure T1_Glob_PT_Txt()
    var
        P: TestPage "LT OVH Small Glob";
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
        Done('set!TestValidation[VE:PT M=''LEN:3<=2 v=abc''] v= c1=ok n=0 log=', 'T1_Glob_PT_Txt');
    end;

    [Test]
    procedure T1_Glob_PT_Int()
    var
        P: TestPage "LT OVH Small Glob";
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
        Done('set!TestValidation[VE:PT M=''LEN:5<=2 v=12345''] v= c1=ok n=0 log=', 'T1_Glob_PT_Int');
    end;

    [Test]
    procedure T1_Glob_PC_Txt()
    var
        P: TestPage "LT OVH Small Glob";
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
        Done('set!TestValidation[VE:PC M=''LEN:3<=2 v=ABC''] v= c1=ok n=0 log=', 'T1_Glob_PC_Txt');
    end;

    [Test]
    procedure T1_Glob_PC_Int()
    var
        P: TestPage "LT OVH Small Glob";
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
        Done('set!TestValidation[VE:PC M=''LEN:5<=2 v=12345''] v= c1=ok n=0 log=', 'T1_Glob_PC_Int');
    end;

    [Test]
    procedure T1_Glob_VT_Txt()
    var
        P: TestPage "LT OVH Small Glob";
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
        Done('set!TestValidation[VE:VT M=''LEN:3<=2 v=abc''] v= c1=ok n=0 log=', 'T1_Glob_VT_Txt');
    end;

    [Test]
    procedure T1_Glob_VT_Int()
    var
        P: TestPage "LT OVH Small Glob";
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
        Done('set!TestValidation[VE:VT M=''LEN:5<=2 v=12345''] v= c1=ok n=0 log=', 'T1_Glob_VT_Int');
    end;

    [Test]
    procedure T1_Glob_VC_Txt()
    var
        P: TestPage "LT OVH Small Glob";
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
        Done('set!TestValidation[VE:VC M=''LEN:3<=2 v=ABC''] v= c1=ok n=0 log=', 'T1_Glob_VC_Txt');
    end;

    [Test]
    procedure T1_Glob_VC_Int()
    var
        P: TestPage "LT OVH Small Glob";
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
        Done('set!TestValidation[VE:VC M=''LEN:5<=2 v=12345''] v= c1=ok n=0 log=', 'T1_Glob_VC_Int');
    end;

    [Test]
    procedure T1_Glob_RT_Txt()
    var
        P: TestPage "LT OVH Small Glob";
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
        Done('set!TestValidation[VE:RT M=''LEN:3<=2 v=abc''] v= c1=ok n=0 log=', 'T1_Glob_RT_Txt');
    end;

    [Test]
    procedure T1_Glob_RT_Int()
    var
        P: TestPage "LT OVH Small Glob";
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
        Done('set!TestValidation[VE:RT M=''LEN:5<=2 v=12345''] v= c1=ok n=0 log=', 'T1_Glob_RT_Int');
    end;

    [Test]
    procedure T1_Glob_RC_Txt()
    var
        P: TestPage "LT OVH Small Glob";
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
        Done('set!TestValidation[VE:RC M=''LEN:3<=2 v=ABC''] v= c1=ok n=0 log=', 'T1_Glob_RC_Txt');
    end;

    [Test]
    procedure T1_Glob_RC_Int()
    var
        P: TestPage "LT OVH Small Glob";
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
        Done('set!TestValidation[VE:RC M=''LEN:5<=2 v=12345''] v= c1=ok n=0 log=', 'T1_Glob_RC_Int');
    end;
}
