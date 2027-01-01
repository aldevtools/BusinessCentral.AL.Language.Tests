// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Assert (own objects 90900 - 90914, declared in HeldOverlongObjects.al)
// Probe: al-runner issue 11383: what a TestPage does with an entry that is too long for its field and that nothing
//   validates at SetValue (the entry is held until the row is saved): by field and page type. Written against BC 28.5; 27 and 29 by the corpus CI.
// Each test asserts one string: the steps with their answers or errors, what the controls read, the rows, the trigger log.
codeunit 90903 "LT OVH Shape Tests"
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
    procedure E_Key_Close()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok r=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Key_Close');
    end;

    [Test]
    procedure E_Key_Next()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok next=Yes r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Key_Next');
    end;

    [Test]
    procedure E_Key_New()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('abcdefghijkl'); R += ' long=ok';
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('long=ok r=ABCDEFGHIJKL|| c1!TestWrapped[LEN:12<=10 v=ABCDEFGHIJKL] c2=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'E_Key_New');
    end;

    [Test]
    procedure E_Key_New_Other()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok oth!TestValidation[VE: M=''LEN:12<=10 v=ABCDEFGHIJKL''] r=ABCDEFGHIJKL||oth c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'E_Key_New_Other');
    end;

    [Test]
    procedure E_Key_Delay()
    var
        P: TestPage "LT OVH Delay";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('abcdefghijkl'); R += ' long=ok';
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('long=ok r=ABCDEFGHIJKL|| c1!TestWrapped[LEN:12<=10 v=ABCDEFGHIJKL] c2=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'E_Key_Delay');
    end;

    [Test]
    procedure E_Key_List()
    var
        P: TestPage "LT OVH List";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok r=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Key_List');
    end;

    [Test]
    procedure E_SecKey()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Sec.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Sec.Value();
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
        Done('long=ok r=K2|ABCDEFGHIJKL c1!TestWrapped[LEN:12<=10 v=ABCDEFGHIJKL] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_SecKey');
    end;

    [Test]
    procedure E_NumKey_Letters()
    var
        P: TestPage "LT OVH Num Key";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Note.Value();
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
        R += ' ' + Counts();
        Done('long!TestValidation[VE:No. M=''Your entry of ''abcdefghijkl'' is not an acceptable value for ''No.''. Only numeric characters are allowed in field. (R)''] r=1| c1=ok rows=7 heads=2 h1=| log=', 'E_NumKey_Letters');
    end;

    [Test]
    procedure E_NumKey_Digits()
    var
        P: TestPage "LT OVH Num Key";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('123456789012'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Note.Value();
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
        R += ' ' + Counts();
        Done('long=ok r=1| c1=ok rows=7 heads=2 h1=| log=', 'E_NumKey_Digits');
    end;

    [Test]
    procedure E_NumKey_Mixed()
    var
        P: TestPage "LT OVH Num Key";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('1');
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('12-34-56-789'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Note.Value();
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
        R += ' ' + Counts();
        Done('long!TestValidation[VE:No. M=''Your entry of ''12-34-56-789'' is not an acceptable value for ''No.''. Only numeric characters are allowed in field. (R)''] r=1| c1=ok rows=7 heads=2 h1=| log=', 'E_NumKey_Mixed');
    end;

    [Test]
    procedure E_NumKey_New_Letters()
    var
        P: TestPage "LT OVH Num Key";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Note.Value();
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
        R += ' ' + Counts();
        Done('long!TestValidation[VE:No. M=''Your entry of ''abcdefghijkl'' is not an acceptable value for ''No.''. Only numeric characters are allowed in field.''] r=| c1=ok rows=7 heads=2 h1=| log=', 'E_NumKey_New_Letters');
    end;

    [Test]
    procedure E_TextKey()
    var
        P: TestPage "LT OVH Text Key";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('T1');
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Note.Value();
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
        R += ' ' + Counts();
        Done('long=ok r=T1| c1=ok rows=7 heads=2 h1=| log=', 'E_TextKey');
    end;

    [Test]
    procedure E_TextKey_New()
    var
        P: TestPage "LT OVH Text Key";
    begin
        Seed();
        P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            P."No.".SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Note.Value();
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
        R += ' ' + Counts();
        Done('long=ok r=abcdefghijkl| c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok rows=7 heads=2 h1=| log=', 'E_TextKey_New');
    end;

    [Test]
    procedure E_Numr_Letters()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Numr.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Numr.Value();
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
        Done('long!TestValidation[VE:Numr M=''Your entry of ''abcdefghijkl'' is not an acceptable value for ''Numr''. Only numeric characters are allowed in field. (R)''] r=K2| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Numr_Letters');
    end;

    [Test]
    procedure E_Numr_Dash()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Numr.SetValue('12-34-56-789'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Numr.Value();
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
        Done('long!TestValidation[VE:Numr M=''Your entry of ''12-34-56-789'' is not an acceptable value for ''Numr''. Only numeric characters are allowed in field. (R)''] r=K2| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Numr_Dash');
    end;

    [Test]
    procedure E_Numr_Space()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Numr.SetValue('123456 78901'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Numr.Value();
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
        Done('long=ok r=K2|123456 78901 c1!TestWrapped[LEN:12<=10 v=123456 78901] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Numr_Space');
    end;

    [Test]
    procedure E_Numr_Minus()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Numr.SetValue('-12345678901'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Numr.Value();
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
        Done('long!TestValidation[VE:Numr M=''Your entry of ''-12345678901'' is not an acceptable value for ''Numr''. Only numeric characters are allowed in field. (R)''] r=K2| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Numr_Minus');
    end;

    [Test]
    procedure E_Numr_Comma()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Numr.SetValue('12345,678901'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Numr.Value();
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
        Done('long!TestValidation[VE:Numr M=''Your entry of ''12345,678901'' is not an acceptable value for ''Numr''. Only numeric characters are allowed in field. (R)''] r=K2| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Numr_Comma');
    end;

    [Test]
    procedure E_Numr_Dot()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Numr.SetValue('123456.78901'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Numr.Value();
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
        Done('long!TestValidation[VE:Numr M=''Your entry of ''123456.78901'' is not an acceptable value for ''Numr''. Only numeric characters are allowed in field. (R)''] r=K2| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Numr_Dot');
    end;

    [Test]
    procedure E_Numr_DigitLetter()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Numr.SetValue('12345678901a'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Numr.Value();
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
        Done('long!TestValidation[VE:Numr M=''Your entry of ''12345678901a'' is not an acceptable value for ''Numr''. Only numeric characters are allowed in field. (R)''] r=K2| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Numr_DigitLetter');
    end;

    [Test]
    procedure E_Numr_Trail()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Numr.SetValue('1234567890  '); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Numr.Value();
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
        Done('long=ok r=K2|1234567890 c1=ok dbK2=|||||1234567890|| rows=7 heads=2 h1=| log=MOD', 'E_Numr_Trail');
    end;

    [Test]
    procedure E_NumrC_Letters()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.NumrC.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.NumrC.Value();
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
        Done('long!TestValidation[VE:NumrC M=''Your entry of ''abcdefghijkl'' is not an acceptable value for ''NumrC''. Only numeric characters are allowed in field. (R)''] r=K2| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_NumrC_Letters');
    end;

    [Test]
    procedure E_NumrC_Dash()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.NumrC.SetValue('12-34-56-789'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.NumrC.Value();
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
        Done('long!TestValidation[VE:NumrC M=''Your entry of ''12-34-56-789'' is not an acceptable value for ''NumrC''. Only numeric characters are allowed in field. (R)''] r=K2| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_NumrC_Dash');
    end;

    [Test]
    procedure E_NumrC_Space()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.NumrC.SetValue('123456 78901'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.NumrC.Value();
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
        Done('long=ok r=K2|123456 78901 c1!TestWrapped[LEN:12<=10 v=123456 78901] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_NumrC_Space');
    end;

    [Test]
    procedure E_NumrC_Minus()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.NumrC.SetValue('-12345678901'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.NumrC.Value();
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
        Done('long!TestValidation[VE:NumrC M=''Your entry of ''-12345678901'' is not an acceptable value for ''NumrC''. Only numeric characters are allowed in field. (R)''] r=K2| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_NumrC_Minus');
    end;

    [Test]
    procedure E_NumrC_Comma()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.NumrC.SetValue('12345,678901'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.NumrC.Value();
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
        Done('long!TestValidation[VE:NumrC M=''Your entry of ''12345,678901'' is not an acceptable value for ''NumrC''. Only numeric characters are allowed in field. (R)''] r=K2| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_NumrC_Comma');
    end;

    [Test]
    procedure E_NumrC_Dot()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.NumrC.SetValue('123456.78901'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.NumrC.Value();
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
        Done('long!TestValidation[VE:NumrC M=''Your entry of ''123456.78901'' is not an acceptable value for ''NumrC''. Only numeric characters are allowed in field. (R)''] r=K2| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_NumrC_Dot');
    end;

    [Test]
    procedure E_NumrC_DigitLetter()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.NumrC.SetValue('12345678901a'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.NumrC.Value();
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
        Done('long!TestValidation[VE:NumrC M=''Your entry of ''12345678901a'' is not an acceptable value for ''NumrC''. Only numeric characters are allowed in field. (R)''] r=K2| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_NumrC_DigitLetter');
    end;

    [Test]
    procedure E_NumrC_Trail()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.NumrC.SetValue('1234567890  '); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.NumrC.Value();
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
        Done('long=ok r=K2|1234567890 c1=ok dbK2=||||||1234567890| rows=7 heads=2 h1=| log=MOD', 'E_NumrC_Trail');
    end;

    [Test]
    procedure E_FlowFilter()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.FFlt.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.FFlt.Value();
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
        Done('long=ok r=K2|ABCDEFGHIJKL c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_FlowFilter');
    end;

    [Test]
    procedure E_FlowFilter_Range()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.FFlt.SetValue('K1..K3|K5..K7'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.FFlt.Value();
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
        Done('long=ok r=K2|K1..K3|K5..K7 c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_FlowFilter_Range');
    end;

    [Test]
    procedure E_FlowField()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Flow.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Flow.Value();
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
        Done('long!TestValidation[VE:Flow M=''LEN:12<=10 v=abcdefghijkl (R)''] r=K2| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_FlowField');
    end;

    [Test]
    procedure E_FlowFieldEditable()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.FlowE.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.FlowE.Value();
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
        Done('long!TestValidation[VE:FlowE M=''LEN:12<=10 v=abcdefghijkl (R)''] r=K2| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_FlowFieldEditable');
    end;

    [Test]
    procedure E_FlowFieldEditable_Short()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.FlowE.SetValue('sh'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.FlowE.Value();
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
        Done('long!NSValidationFailed:FlowFieldValidation[The type of the Flow FlowField in the LT OVH Row table must be Decimal.] r!TestPageNotOpened[The TestPage is not open.] c1!TestPageNotOpened[The TestPage is not open.] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_FlowFieldEditable_Short');
    end;

    [Test]
    procedure E_FlowFilter_Next()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.FFlt.SetValue('abcdefghijkl'); R += ' long=ok';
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
            R += ' r=' + P."No.".Value() + '|' + P.FFlt.Value();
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
        Done('long=ok next=Yes r=K3| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_FlowFilter_Next');
    end;

    [Test]
    procedure E_Plus_Close()
    var
        P: TestPage "LT OVH Plus";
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
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Plus_Close');
    end;

    [Test]
    procedure E_Plus_Next()
    var
        P: TestPage "LT OVH Plus";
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
        Done('long=ok next=No r=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Plus_Next');
    end;

    [Test]
    procedure E_Nav_Close()
    var
        P: TestPage "LT OVH Nav";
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
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Nav_Close');
    end;

    [Test]
    procedure E_Nav_Next()
    var
        P: TestPage "LT OVH Nav";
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
        Done('long=ok next=No r=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Nav_Next');
    end;

    [Test]
    procedure E_Std_Close()
    var
        P: TestPage "LT OVH Std";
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
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Std_Close');
    end;

    [Test]
    procedure E_Std_Next()
    var
        P: TestPage "LT OVH Std";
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
        Done('long=ok next=No r=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Std_Next');
    end;

    [Test]
    procedure E_Conf_Close()
    var
        P: TestPage "LT OVH Conf";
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
        Done('oth=ok long=ok c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Conf_Close');
    end;

    [Test]
    procedure E_Conf_Next()
    var
        P: TestPage "LT OVH Conf";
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
        Done('long=ok next=Yes r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Conf_Next');
    end;

    [Test]
    procedure E_Std_OK()
    var
        P: TestPage "LT OVH Std";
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
            P.OK().Invoke(); R += ' end=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('end');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok end=ok c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Std_OK');
    end;

    [Test]
    procedure E_Std_Cancel()
    var
        P: TestPage "LT OVH Std";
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
            P.Cancel().Invoke(); R += ' end=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('end');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok end=ok c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Std_Cancel');
    end;

    [Test]
    procedure E_Conf_Yes()
    var
        P: TestPage "LT OVH Conf";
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
            P.Yes().Invoke(); R += ' end=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('end');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok end=ok c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Conf_Yes');
    end;

    [Test]
    procedure E_Conf_No()
    var
        P: TestPage "LT OVH Conf";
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
            P.No().Invoke(); R += ' end=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('end');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok end!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c1!TestPageNotOpened[The TestPage is not open.] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'E_Conf_No');
    end;

    [Test]
    procedure F_Close()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Shrt.SetValue(12345); R += ' int=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('int');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Shrt.Value() + '|' + P.Other.Value();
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
        Done('int=ok r=K2|12345| c1!TestWrapped[LEN:5<=2 v=12345] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'F_Close');
    end;

    [Test]
    procedure F_ValidClose()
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
            P.Shrt.SetValue(12345); R += ' int=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('int');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Shrt.Value() + '|' + P.Other.Value();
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
        Done('oth=ok int=ok r=K2|12345|oth c1!TestWrapped[LEN:5<=2 v=12345] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'F_ValidClose');
    end;

    [Test]
    procedure F_Next()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Shrt.SetValue(12345); R += ' int=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('int');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Shrt.Value() + '|' + P.Other.Value();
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
        Done('int=ok next=No r=K2|12345| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'F_Next');
    end;

    [Test]
    procedure F_Trig()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Shrt.SetValue(12345); R += ' int=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('int');
        asserterror
        begin
            P.Trig.SetValue('ok'); R += ' trig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('trig');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Shrt.Value() + '|' + P.Other.Value();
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
        Done('int=ok trig!TestValidation[VE:Trig M=''LEN:5<=2 v=12345 (R)''] r=K2|12345| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'F_Trig');
    end;

    [Test]
    procedure F_Action()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Shrt.SetValue(12345); R += ' int=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('int');
        asserterror
        begin
            P.Act.Invoke(); R += ' act=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('act');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Shrt.Value() + '|' + P.Other.Value();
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
        Done('int=ok act=ok r=K2|12345| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'F_Action');
    end;

    [Test]
    procedure F_New()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Shrt.SetValue(12345); R += ' int=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('int');
        asserterror
        begin
            P.New(); R += ' new=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('new');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Shrt.Value() + '|' + P.Other.Value();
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
        Done('int=ok new=ok r=K2|12345| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'F_New');
    end;

    [Test]
    procedure F_Long()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Shrt.SetValue(12345); R += ' int=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('int');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Shrt.Value() + '|' + P.Other.Value();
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
        Done('int=ok long=ok r=K2|12345| c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'F_Long');
    end;

    [Test]
    procedure F_LongFirst()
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
            P.Shrt.SetValue(12345); R += ' int=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('int');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Shrt.Value() + '|' + P.Other.Value();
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
        Done('long=ok int=ok r=K2|12345| c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'F_LongFirst');
    end;

    [Test]
    procedure F_Boolean()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Shrt.SetValue(true); R += ' bool=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('bool');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Shrt.Value() + '|' + P.Other.Value();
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
        Done('bool=ok r=K2|Yes| c1!TestWrapped[LEN:3<=2 v=Yes] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'F_Boolean');
    end;

    [Test]
    procedure F_BigInt()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Plain.SetValue(123456789012L); R += ' big=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('big');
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
        Done('big=ok r=K2|123456789012| c1!TestWrapped[LEN:12<=10 v=123456789012] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'F_BigInt');
    end;

    [Test]
    procedure F_Part_HostSet()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Lines.Shrt.SetValue(12345); R += ' int=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('int');
        asserterror
        begin
            P.Note.SetValue('ok'); R += ' note=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('note');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('int=ok note!TestValidation[VE: M=''LEN:5<=2 v=12345''] hr=H1|ok c1=ok dbK2=||||||| rows=7 heads=2 h1=ok| log=', 'F_Part_HostSet');
    end;

    [Test]
    procedure F_Part_NextNext()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Lines.Shrt.SetValue(12345); R += ' int=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('int');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            R += ' pr=' + P.Lines."No.".Value() + '|' + P.Lines.Plain.Value() + '|' + P.Lines.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('pr');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('int=ok pnext=No pnext=No pr=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'F_Part_NextNext');
    end;

    [Test]
    procedure F_Part_Close()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Lines.Shrt.SetValue(12345); R += ' int=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('int');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('int=ok c1!TestWrapped[LEN:5<=2 v=12345] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'F_Part_Close');
    end;
}
