// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Assert (own objects 90900 - 90914, declared in HeldOverlongObjects.al)
// Probe: al-runner issue 11383: what a TestPage does with an entry that is too long for its field and that nothing
//   validates at SetValue (the entry is held until the row is saved): on a row. Written against BC 28.5; 27 and 29 by the corpus CI.
// Each test asserts one string: the steps with their answers or errors, what the controls read, the rows, the trigger log.
codeunit 90901 "LT OVH Row Tests"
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
    begin
        R := '';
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
        Got := R + ' log=' + Log.Dump();
        Assert.AreEqual(Expected, Got.Trim(), Cell);
    end;

    [Test]
    procedure A_Base()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok n=0 r=K2|abcdefghijkl| c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_Base');
    end;

    [Test]
    procedure A_ValidLong_Close()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_ValidLong_Close');
    end;

    [Test]
    procedure A_LongValid_Close()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok oth=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_LongValid_Close');
    end;

    [Test]
    procedure A_ValidLong_Next()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_ValidLong_Next');
    end;

    [Test]
    procedure A_ValidLong_NextNext()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok next=No next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_ValidLong_NextNext');
    end;

    [Test]
    procedure A_ValidLong_Trig()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Trig.SetValue('ok'); R += ' trig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('trig');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] r=K2|abcdefghijkl|oth n=1 c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_ValidLong_Trig');
    end;

    [Test]
    procedure A_LongValid_Trig()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Trig.SetValue('ok'); R += ' trig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('trig');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok oth=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_LongValid_Trig');
    end;

    [Test]
    procedure A_ValidLong_TrigTrig()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Trig.SetValue('ok'); R += ' trig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('trig');
        asserterror
        begin
            P.Trig.SetValue('ok'); R += ' trig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('trig');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_ValidLong_TrigTrig');
    end;

    [Test]
    procedure A_ValidLong_Trig_Next()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Trig.SetValue('ok'); R += ' trig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('trig');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_ValidLong_Trig_Next');
    end;

    [Test]
    procedure A_ValidLong_Action()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Act.Invoke(); R += ' act=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('act');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok act=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_ValidLong_Action');
    end;

    [Test]
    procedure A_ValidLong_ActionAction()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Act.Invoke(); R += ' act=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('act');
        asserterror
        begin
            P.Act.Invoke(); R += ' act=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('act');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok act=ok act=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_ValidLong_ActionAction');
    end;

    [Test]
    procedure A_ValidLong_New()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.New(); R += ' new=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('new');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok new=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_ValidLong_New');
    end;

    [Test]
    procedure A_ValidLong_First()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' first=' + Format(P.First());
            Commit();
            Error('NOERR');
        end;
        Ended('first');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok first=Yes r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_ValidLong_First');
    end;

    [Test]
    procedure A_ValidLong_Short()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Plain.SetValue('pl'); R += ' short=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('short');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok short=ok c1=ok dbK2=pl|oth|||||| rows=7 heads=2 h1=| log=MOD', 'A_ValidLong_Short');
    end;

    [Test]
    procedure A_Next_Valid()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok next=No oth=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_Next_Valid');
    end;

    [Test]
    procedure A_Next_Valid_Next()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok next=No oth=ok next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_Next_Valid_Next');
    end;

    [Test]
    procedure A_Next_Trig()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            P.Trig.SetValue('ok'); R += ' trig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('trig');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok next=No trig!TestValidation[VE:Trig M=''This field cannot be validated since the key fields are not valid. (R)''] r=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_Next_Trig');
    end;

    [Test]
    procedure A_List_ValidLong_Close()
    var
        P: TestPage "LT OVH List";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_List_ValidLong_Close');
    end;

    [Test]
    procedure A_List_ValidLong_NextNext()
    var
        P: TestPage "LT OVH List";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok next=No next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_List_ValidLong_NextNext');
    end;

    [Test]
    procedure A_ValidLong_OK()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.OK().Invoke(); R += ' okb=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('okb');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok okb=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_ValidLong_OK');
    end;

    [Test]
    procedure A_Temp_ValidLong_Trig()
    var
        P: TestPage "LT OVH Temp";
    begin
        Seed();
        P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Trig.SetValue('ok'); R += ' trig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('trig');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_Temp_ValidLong_Trig');
    end;

    [Test]
    procedure A_View_ValidLong_Close()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenView(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok r=K2|abcdefghijkl|oth c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_View_ValidLong_Close');
    end;

    [Test]
    procedure A_New_ValidLong_Close()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('N1'); R += ' no=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('no');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbN1=||||||| db=norow rows=8 heads=2 h1=| log=INS', 'A_New_ValidLong_Close');
    end;

    [Test]
    procedure A_New_LongValid_Close()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('N1'); R += ' no=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('no');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok oth=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbN1=||||||| db=norow rows=8 heads=2 h1=| log=INS', 'A_New_LongValid_Close');
    end;

    [Test]
    procedure A_New_ValidLong_Trig()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('N1'); R += ' no=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('no');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Trig.SetValue('ok'); R += ' trig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('trig');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] r=N1|abcdefghijkl|oth c1=ok dbN1=||||||| db=norow rows=8 heads=2 h1=| log=INS', 'A_New_ValidLong_Trig');
    end;

    [Test]
    procedure A_New_ValidLong_Next()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('N1'); R += ' no=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('no');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok long=ok next=No r=N1|abcdefghijkl|oth c1=ok dbN1=||||||| db=norow rows=8 heads=2 h1=| log=INS', 'A_New_ValidLong_Next');
    end;

    [Test]
    procedure A_New_ValidLong_Prev()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('N1'); R += ' no=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('no');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' prev=' + Format(P.Previous());
            Commit();
            Error('NOERR');
        end;
        Ended('prev');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok long=ok prev=No r=N1|abcdefghijkl|oth c1=ok dbN1=||||||| db=norow rows=8 heads=2 h1=| log=INS', 'A_New_ValidLong_Prev');
    end;

    [Test]
    procedure A_New_ValidLong_New()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('N1'); R += ' no=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('no');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.New(); R += ' new=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('new');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok long=ok new=ok r=N1|abcdefghijkl|oth c1=ok dbN1=||||||| db=norow rows=8 heads=2 h1=| log=INS', 'A_New_ValidLong_New');
    end;

    [Test]
    procedure A_Delay_ValidLong_Close()
    var
        P: TestPage "LT OVH Delay";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('N1'); R += ' no=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('no');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'A_Delay_ValidLong_Close');
    end;

    [Test]
    procedure A_Delay_LongValid_Close()
    var
        P: TestPage "LT OVH Delay";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('N1'); R += ' no=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('no');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok oth=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'A_Delay_LongValid_Close');
    end;

    [Test]
    procedure A_Delay_ValidLong_Trig()
    var
        P: TestPage "LT OVH Delay";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('N1'); R += ' no=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('no');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Trig.SetValue('ok'); R += ' trig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('trig');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] r=N1|abcdefghijkl|oth c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'A_Delay_ValidLong_Trig');
    end;

    [Test]
    procedure A_Delay_ValidLong_Next()
    var
        P: TestPage "LT OVH Delay";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('N1'); R += ' no=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('no');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok long=ok next=No r=N1|abcdefghijkl|oth c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'A_Delay_ValidLong_Next');
    end;

    [Test]
    procedure A_Delay_ValidLong_Prev()
    var
        P: TestPage "LT OVH Delay";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('N1'); R += ' no=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('no');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' prev=' + Format(P.Previous());
            Commit();
            Error('NOERR');
        end;
        Ended('prev');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok long=ok prev=No r=N1|abcdefghijkl|oth c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'A_Delay_ValidLong_Prev');
    end;

    [Test]
    procedure A_Delay_ValidLong_New()
    var
        P: TestPage "LT OVH Delay";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('N1'); R += ' no=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('no');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.New(); R += ' new=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('new');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok long=ok new=ok r=N1|abcdefghijkl|oth c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'A_Delay_ValidLong_New');
    end;

    [Test]
    procedure A_OpenNew_ValidLong_Close()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenNew();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('N1'); R += ' no=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('no');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbN1=||||||| db=norow rows=8 heads=2 h1=| log=INS', 'A_OpenNew_ValidLong_Close');
    end;

    [Test]
    procedure A_Close_Read()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
        asserterror
        begin
            P.Close(); R += ' c2=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c2');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] r=K2|abcdefghijkl|oth n=1 c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_Close_Read');
    end;

    [Test]
    procedure A_Close_Valid()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Close(); R += ' c2=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c2');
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] oth=ok c2=ok c1!TestPageNotOpened[The TestPage is not open.] c2!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_Close_Valid');
    end;

    [Test]
    procedure A_Close_Next()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.Close(); R += ' c2=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c2');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] next=No r=K2|abcdefghijkl|oth c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'A_Close_Next');
    end;

    [Test]
    procedure B_FindFirst()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' ff=' + Format(P.FindFirstField("No.", 'K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('ff');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok ff=No r=K2|abcdefghijkl| n=1 c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_FindFirst');
    end;

    [Test]
    procedure B_FindNext()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' fn=' + Format(P.FindNextField("No.", 'K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('fn');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok fn=No r=K2|abcdefghijkl| n=1 c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_FindNext');
    end;

    [Test]
    procedure B_FindPrev()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' fp=' + Format(P.FindPreviousField("No.", 'K1'));
            Commit();
            Error('NOERR');
        end;
        Ended('fp');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok fp=No r=K2|abcdefghijkl| n=1 c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_FindPrev');
    end;

    [Test]
    procedure B_SetFilter()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Filter.SetFilter("No.", 'K3'); R += ' flt=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('flt');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok flt=ok r=K2|abcdefghijkl| n=1 c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_SetFilter');
    end;

    [Test]
    procedure B_SetFilterKeep()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Filter.SetFilter("No.", 'K2|K3'); R += ' flt=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('flt');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok flt=ok r=K2|abcdefghijkl| n=1 c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_SetFilterKeep');
    end;

    [Test]
    procedure B_GetFilter()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' gf=' + Format(P.Filter.GetFilter("No."));
            Commit();
            Error('NOERR');
        end;
        Ended('gf');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok gf= r=K2|abcdefghijkl| n=0 c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_GetFilter');
    end;

    [Test]
    procedure B_SetCurrentKey()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Filter.SetCurrentKey(Sec); R += ' sk=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('sk');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok sk=ok r=K2|abcdefghijkl| n=1 c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_SetCurrentKey');
    end;

    [Test]
    procedure B_Ascending()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Filter.Ascending(false); R += ' asc=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('asc');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok asc=ok r=K2|abcdefghijkl| n=1 c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_Ascending');
    end;

    [Test]
    procedure B_Lookup()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Look.Lookup(); R += ' lk=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('lk');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok lk!TestWrapped:StringLengthExceeded[LEN:12<=10 v=abcdefghijkl] r=K2|abcdefghijkl| n=0 c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_Lookup');
    end;

    [Test]
    procedure B_DrillDown()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Drill.Drilldown(); R += ' dr=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('dr');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok dr!TestWrapped:StringLengthExceeded[LEN:12<=10 v=abcdefghijkl] r=K2|abcdefghijkl| n=0 c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_DrillDown');
    end;

    [Test]
    procedure B_AssistEdit()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Assist.AssistEdit(); R += ' as=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('as');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok as!TestWrapped:StringLengthExceeded[LEN:12<=10 v=abcdefghijkl] r=K2|abcdefghijkl| n=0 c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_AssistEdit');
    end;

    [Test]
    procedure B_Activate()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Other.Activate(); R += ' actv=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('actv');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok actv=ok r=K2|abcdefghijkl| n=0 c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_Activate');
    end;

    [Test]
    procedure B_View()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.View().Invoke(); R += ' view=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('view');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok view=ok r=K2|abcdefghijkl| n=1 c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_View');
    end;

    [Test]
    procedure B_Edit()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Edit().Invoke(); R += ' edit=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('edit');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok edit=ok r=K2|abcdefghijkl| n=0 c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_Edit');
    end;

    [Test]
    procedure B_List_FindFirst()
    var
        P: TestPage "LT OVH List";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' ff=' + Format(P.FindFirstField("No.", 'K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('ff');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok ff=No r=K2|abcdefghijkl| n=1 c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_List_FindFirst');
    end;

    [Test]
    procedure B_List_FindNext()
    var
        P: TestPage "LT OVH List";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' fn=' + Format(P.FindNextField("No.", 'K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('fn');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok fn=No r=K2|abcdefghijkl| n=1 c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_List_FindNext');
    end;

    [Test]
    procedure B_List_SetFilter()
    var
        P: TestPage "LT OVH List";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Filter.SetFilter("No.", 'K3'); R += ' flt=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('flt');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok flt=ok r=K2|abcdefghijkl| n=1 c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_List_SetFilter');
    end;

    [Test]
    procedure B_List_Ascending()
    var
        P: TestPage "LT OVH List";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Filter.Ascending(false); R += ' asc=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('asc');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            R += ' n=' + Format(P.ValidationErrorCount());
            Commit();
            Error('NOERR');
        end;
        Ended('n');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok asc=ok r=K2|abcdefghijkl| n=1 c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_List_Ascending');
    end;

    [Test]
    procedure B_ValidLong_SetFilter()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Filter.SetFilter("No.", 'K3'); R += ' flt=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('flt');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok flt=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_ValidLong_SetFilter');
    end;

    [Test]
    procedure B_ValidLong_FindFirst()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' ff=' + Format(P.FindFirstField("No.", 'K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('ff');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok ff=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_ValidLong_FindFirst');
    end;

    [Test]
    procedure B_ValidLong_Lookup()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Look.Lookup(); R += ' lk=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('lk');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok lk!TestWrapped:StringLengthExceeded[LEN:12<=10 v=abcdefghijkl] r=K2|abcdefghijkl|oth c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_ValidLong_Lookup');
    end;

    [Test]
    procedure B_SetFilterTwice()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Filter.SetFilter("No.", 'K3'); R += ' flt=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('flt');
        asserterror
        begin
            P.Filter.SetFilter("No.", 'K1'); R += ' flt2=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('flt2');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok flt=ok flt2=ok r=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_SetFilterTwice');
    end;

    [Test]
    procedure B_FindFirstTwice()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' ff=' + Format(P.FindFirstField("No.", 'K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('ff');
        asserterror
        begin
            R += ' ff2=' + Format(P.FindFirstField("No.", 'K1'));
            Commit();
            Error('NOERR');
        end;
        Ended('ff2');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok ff=No ff2=No r=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'B_FindFirstTwice');
    end;
}
