// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Assert (own objects 90870 - 90914, declared in HeldOverlongObjects.al)
// Probe: al-runner issue 11383: what a TestPage does with an entry that is too long for its field and that nothing
//   validates at SetValue: on the rows of a ConfirmationDialog. Written against BC 28.5; 27 and 29 by the corpus CI.
// Each test asserts one string: the steps with their answers or errors, what the controls read, the rows, the trigger log.
codeunit 90878 "LT OVN Dialog Tests"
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
    procedure T3_New0_U_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit(); P.New();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_New0_U_Next');
    end;

    [Test]
    procedure T3_New0_U_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit(); P.New();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_New0_U_Prev');
    end;

    [Test]
    procedure T3_New0_U_NextNext()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit(); P.New();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=No next=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_New0_U_NextNext');
    end;

    [Test]
    procedure T3_New0_U_PrevPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            R += ' prev=' + Format(P.Previous());
            Commit();
            Error('NOERR');
        end;
        Ended('prev');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No prev=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_New0_U_PrevPrev');
    end;

    [Test]
    procedure T3_New0_U_NextPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=No prev=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_New0_U_NextPrev');
    end;

    [Test]
    procedure T3_New0_V_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit(); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok next=No r=N1||oth c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_New0_V_Next');
    end;

    [Test]
    procedure T3_New0_V_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit(); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok prev=No r=N1||oth c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_New0_V_Prev');
    end;

    [Test]
    procedure T3_New0_K_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit(); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok next=No r=N1|abcdefghijkl| c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_New0_K_Next');
    end;

    [Test]
    procedure T3_New0_K_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit(); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok prev=No r=N1|abcdefghijkl| c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_New0_K_Prev');
    end;

    [Test]
    procedure T3_OpenNew0_U_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenNew();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_OpenNew0_U_Next');
    end;

    [Test]
    procedure T3_OpenNew0_U_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenNew();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_OpenNew0_U_Prev');
    end;

    [Test]
    procedure T3_OpenNew0_U_NextNext()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenNew();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=No next=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_OpenNew0_U_NextNext');
    end;

    [Test]
    procedure T3_OpenNew0_U_PrevPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenNew();
        Log.Clear();
        asserterror
        begin
            R += ' prev=' + Format(P.Previous());
            Commit();
            Error('NOERR');
        end;
        Ended('prev');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No prev=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_OpenNew0_U_PrevPrev');
    end;

    [Test]
    procedure T3_OpenNew0_U_NextPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenNew();
        Log.Clear();
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=No prev=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_OpenNew0_U_NextPrev');
    end;

    [Test]
    procedure T3_OpenNew0_V_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenNew();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no!TestRowNotFound[The row does not exist on the TestPage.] oth!TestRowNotFound[The row does not exist on the TestPage.] next=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_OpenNew0_V_Next');
    end;

    [Test]
    procedure T3_OpenNew0_V_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenNew();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no!TestRowNotFound[The row does not exist on the TestPage.] oth!TestRowNotFound[The row does not exist on the TestPage.] prev=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_OpenNew0_V_Prev');
    end;

    [Test]
    procedure T3_OpenNew0_K_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenNew();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no!TestRowNotFound[The row does not exist on the TestPage.] long!TestRowNotFound[The row does not exist on the TestPage.] next=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_OpenNew0_K_Next');
    end;

    [Test]
    procedure T3_OpenNew0_K_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenNew();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no!TestRowNotFound[The row does not exist on the TestPage.] long!TestRowNotFound[The row does not exist on the TestPage.] prev=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_OpenNew0_K_Prev');
    end;

    [Test]
    procedure T3_Open0_U_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_Open0_U_Next');
    end;

    [Test]
    procedure T3_Open0_U_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_Open0_U_Prev');
    end;

    [Test]
    procedure T3_Open0_U_NextNext()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=No next=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_Open0_U_NextNext');
    end;

    [Test]
    procedure T3_Open0_U_PrevPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            R += ' prev=' + Format(P.Previous());
            Commit();
            Error('NOERR');
        end;
        Ended('prev');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No prev=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_Open0_U_PrevPrev');
    end;

    [Test]
    procedure T3_Open0_U_NextPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit();
        Log.Clear();
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=No prev=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_Open0_U_NextPrev');
    end;

    [Test]
    procedure T3_Open0_V_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no!TestRowNotFound[The row does not exist on the TestPage.] oth!TestRowNotFound[The row does not exist on the TestPage.] next=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_Open0_V_Next');
    end;

    [Test]
    procedure T3_Open0_V_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no!TestRowNotFound[The row does not exist on the TestPage.] oth!TestRowNotFound[The row does not exist on the TestPage.] prev=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_Open0_V_Prev');
    end;

    [Test]
    procedure T3_Open0_K_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no!TestRowNotFound[The row does not exist on the TestPage.] long!TestRowNotFound[The row does not exist on the TestPage.] next=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_Open0_K_Next');
    end;

    [Test]
    procedure T3_Open0_K_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(0); P.OpenEdit();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no!TestRowNotFound[The row does not exist on the TestPage.] long!TestRowNotFound[The row does not exist on the TestPage.] prev=No r=|| c1=ok dbN1=norow db=norow rows=0 heads=2 h1=| log=', 'T3_Open0_K_Prev');
    end;

    [Test]
    procedure T3_New1_U_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenEdit(); P.New();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=Yes r=B1|| c1=ok dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_New1_U_Next');
    end;

    [Test]
    procedure T3_New1_U_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenEdit(); P.New();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No r=|| c1=ok dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_New1_U_Prev');
    end;

    [Test]
    procedure T3_New1_U_NextNext()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenEdit(); P.New();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=Yes next=No r=B1|| c1=ok dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_New1_U_NextNext');
    end;

    [Test]
    procedure T3_New1_U_PrevPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            R += ' prev=' + Format(P.Previous());
            Commit();
            Error('NOERR');
        end;
        Ended('prev');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No prev=No r=|| c1=ok dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_New1_U_PrevPrev');
    end;

    [Test]
    procedure T3_New1_U_NextPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=Yes prev=No r=B1|| c1=ok dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_New1_U_NextPrev');
    end;

    [Test]
    procedure T3_New1_V_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenEdit(); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok next=Yes r=B1|| c1=ok dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_New1_V_Next');
    end;

    [Test]
    procedure T3_New1_V_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenEdit(); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok prev=No r=N1||oth c1=ok dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_New1_V_Prev');
    end;

    [Test]
    procedure T3_New1_K_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenEdit(); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok next=Yes r=B1|| c1=ok dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_New1_K_Next');
    end;

    [Test]
    procedure T3_New1_K_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenEdit(); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok prev=No r=N1|abcdefghijkl| c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_New1_K_Prev');
    end;

    [Test]
    procedure T3_OpenNew1_U_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenNew();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=No r=B1|| c1=ok dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_OpenNew1_U_Next');
    end;

    [Test]
    procedure T3_OpenNew1_U_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenNew();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No r=B1|| c1=ok dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_OpenNew1_U_Prev');
    end;

    [Test]
    procedure T3_OpenNew1_U_NextNext()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenNew();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=No next=No r=B1|| c1=ok dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_OpenNew1_U_NextNext');
    end;

    [Test]
    procedure T3_OpenNew1_U_PrevPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenNew();
        Log.Clear();
        asserterror
        begin
            R += ' prev=' + Format(P.Previous());
            Commit();
            Error('NOERR');
        end;
        Ended('prev');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No prev=No r=B1|| c1=ok dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_OpenNew1_U_PrevPrev');
    end;

    [Test]
    procedure T3_OpenNew1_U_NextPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenNew();
        Log.Clear();
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=No prev=No r=B1|| c1=ok dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_OpenNew1_U_NextPrev');
    end;

    [Test]
    procedure T3_OpenNew1_V_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenNew();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok next=No r=N1||oth c1=ok dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_OpenNew1_V_Next');
    end;

    [Test]
    procedure T3_OpenNew1_V_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenNew();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok prev=No r=N1||oth c1=ok dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_OpenNew1_V_Prev');
    end;

    [Test]
    procedure T3_OpenNew1_K_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenNew();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok next=No r=N1|abcdefghijkl| c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_OpenNew1_K_Next');
    end;

    [Test]
    procedure T3_OpenNew1_K_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(1); P.OpenNew();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok prev=No r=N1|abcdefghijkl| c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] dbN1=norow db=norow rows=1 heads=2 h1=| log=', 'T3_OpenNew1_K_Prev');
    end;

    [Test]
    procedure T3_New2_U_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenEdit(); P.New();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=Yes r=B1|| c1=ok dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_New2_U_Next');
    end;

    [Test]
    procedure T3_New2_U_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenEdit(); P.New();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No r=|| c1=ok dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_New2_U_Prev');
    end;

    [Test]
    procedure T3_New2_U_NextNext()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenEdit(); P.New();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=Yes next=Yes r=B2|| c1=ok dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_New2_U_NextNext');
    end;

    [Test]
    procedure T3_New2_U_PrevPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            R += ' prev=' + Format(P.Previous());
            Commit();
            Error('NOERR');
        end;
        Ended('prev');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No prev=No r=|| c1=ok dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_New2_U_PrevPrev');
    end;

    [Test]
    procedure T3_New2_U_NextPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=Yes prev=No r=B1|| c1=ok dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_New2_U_NextPrev');
    end;

    [Test]
    procedure T3_New2_V_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenEdit(); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok next=Yes r=B1|| c1=ok dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_New2_V_Next');
    end;

    [Test]
    procedure T3_New2_V_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenEdit(); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok prev=No r=N1||oth c1=ok dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_New2_V_Prev');
    end;

    [Test]
    procedure T3_New2_K_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenEdit(); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok next=Yes r=B1|| c1=ok dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_New2_K_Next');
    end;

    [Test]
    procedure T3_New2_K_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenEdit(); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok prev=No r=N1|abcdefghijkl| c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_New2_K_Prev');
    end;

    [Test]
    procedure T3_OpenNew2_U_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenNew();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=Yes r=B2|| c1=ok dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_OpenNew2_U_Next');
    end;

    [Test]
    procedure T3_OpenNew2_U_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenNew();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No r=B1|| c1=ok dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_OpenNew2_U_Prev');
    end;

    [Test]
    procedure T3_OpenNew2_U_NextNext()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenNew();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=Yes next=No r=B2|| c1=ok dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_OpenNew2_U_NextNext');
    end;

    [Test]
    procedure T3_OpenNew2_U_PrevPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenNew();
        Log.Clear();
        asserterror
        begin
            R += ' prev=' + Format(P.Previous());
            Commit();
            Error('NOERR');
        end;
        Ended('prev');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No prev=No r=B1|| c1=ok dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_OpenNew2_U_PrevPrev');
    end;

    [Test]
    procedure T3_OpenNew2_U_NextPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenNew();
        Log.Clear();
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=Yes prev=Yes r=B1|| c1=ok dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_OpenNew2_U_NextPrev');
    end;

    [Test]
    procedure T3_OpenNew2_V_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenNew();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok next=Yes r=B2|| c1=ok dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_OpenNew2_V_Next');
    end;

    [Test]
    procedure T3_OpenNew2_V_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenNew();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok prev=No r=N1||oth c1=ok dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_OpenNew2_V_Prev');
    end;

    [Test]
    procedure T3_OpenNew2_K_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenNew();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok next=Yes r=B2|| c1=ok dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_OpenNew2_K_Next');
    end;

    [Test]
    procedure T3_OpenNew2_K_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(2); P.OpenNew();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok prev=No r=N1|abcdefghijkl| c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] dbN1=norow db=norow rows=2 heads=2 h1=| log=', 'T3_OpenNew2_K_Prev');
    end;

    [Test]
    procedure T3_New7_U_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenEdit(); P.New();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=Yes r=B1|| c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_New7_U_Next');
    end;

    [Test]
    procedure T3_New7_U_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenEdit(); P.New();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No r=|| c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_New7_U_Prev');
    end;

    [Test]
    procedure T3_New7_U_NextNext()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenEdit(); P.New();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=Yes next=Yes r=B2|| c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_New7_U_NextNext');
    end;

    [Test]
    procedure T3_New7_U_PrevPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            R += ' prev=' + Format(P.Previous());
            Commit();
            Error('NOERR');
        end;
        Ended('prev');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No prev=No r=|| c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_New7_U_PrevPrev');
    end;

    [Test]
    procedure T3_New7_U_NextPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenEdit(); P.New();
        Log.Clear();
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=Yes prev=No r=B1|| c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_New7_U_NextPrev');
    end;

    [Test]
    procedure T3_New7_V_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenEdit(); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok next=Yes r=B1|| c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_New7_V_Next');
    end;

    [Test]
    procedure T3_New7_V_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenEdit(); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok prev=No r=N1||oth c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_New7_V_Prev');
    end;

    [Test]
    procedure T3_New7_K_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenEdit(); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok next=Yes r=B1|| c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_New7_K_Next');
    end;

    [Test]
    procedure T3_New7_K_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenEdit(); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok prev=No r=N1|abcdefghijkl| c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_New7_K_Prev');
    end;

    [Test]
    procedure T3_OpenNew7_U_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenNew();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=Yes r=B2|| c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_OpenNew7_U_Next');
    end;

    [Test]
    procedure T3_OpenNew7_U_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenNew();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No r=B1|| c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_OpenNew7_U_Prev');
    end;

    [Test]
    procedure T3_OpenNew7_U_NextNext()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenNew();
        Log.Clear();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=Yes next=Yes r=K1|| c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_OpenNew7_U_NextNext');
    end;

    [Test]
    procedure T3_OpenNew7_U_PrevPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenNew();
        Log.Clear();
        asserterror
        begin
            R += ' prev=' + Format(P.Previous());
            Commit();
            Error('NOERR');
        end;
        Ended('prev');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('prev=No prev=No r=B1|| c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_OpenNew7_U_PrevPrev');
    end;

    [Test]
    procedure T3_OpenNew7_U_NextPrev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenNew();
        Log.Clear();
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('next=Yes prev=Yes r=B1|| c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_OpenNew7_U_NextPrev');
    end;

    [Test]
    procedure T3_OpenNew7_V_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenNew();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok next=Yes r=B2|| c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_OpenNew7_V_Next');
    end;

    [Test]
    procedure T3_OpenNew7_V_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenNew();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok oth=ok prev=No r=N1||oth c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_OpenNew7_V_Prev');
    end;

    [Test]
    procedure T3_OpenNew7_K_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenNew();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok next=Yes r=B2|| c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_OpenNew7_K_Next');
    end;

    [Test]
    procedure T3_OpenNew7_K_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        Few(7); P.OpenNew();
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok prev=No r=N1|abcdefghijkl| c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'T3_OpenNew7_K_Prev');
    end;

    [Test]
    procedure D_V_First()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); P.Other.SetValue('oth'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' st=' + Format(P.First()); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> st=Yes | st <B1|><B2|> r=B1|| | c1 <B1|><B2|> end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_V_First');
 end;

    [Test]
    procedure D_V_Last()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); P.Other.SetValue('oth'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' st=' + Format(P.Last()); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> st=Yes | st <B1|><B2|> r=B2|| | c1 <B1|><B2|> end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_V_Last');
 end;

    [Test]
    procedure D_V_Key()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); P.Other.SetValue('oth'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' st=' + Format(P.GoToKey('B2')); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> st=Yes | st <B1|><B2|> r=B2|| | c1 <B1|><B2|> end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_V_Key');
 end;

    [Test]
    procedure D_V_New()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); P.Other.SetValue('oth'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.New(); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> | st <B1|><B2|> r=|| | c1 <B1|><B2|> end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_V_New');
 end;

    [Test]
    procedure D_V_Yes()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); P.Other.SetValue('oth'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Yes().Invoke(); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> | st <B2|><N1|oth> [The TestPage is not open.] [The TestPage is not open.] end <B2|><N1|oth>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_V_Yes');
 end;

    [Test]
    procedure D_V_No()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); P.Other.SetValue('oth'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.No().Invoke(); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> | st <B2|><N1|oth> [The TestPage is not open.] [The TestPage is not open.] end <B2|><N1|oth>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_V_No');
 end;

    [Test]
    procedure D_V_Close()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); P.Other.SetValue('oth'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> | st <B1|><B2|> [The TestPage is not open.] [The TestPage is not open.] end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_V_Close');
 end;

    [Test]
    procedure D_V_Next()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); P.Other.SetValue('oth'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' st=' + Format(P.Next()); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> st=Yes | st <B1|><B2|> r=B2|| | c1 <B1|><B2|> end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_V_Next');
 end;

    [Test]
    procedure D_K_First()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); P.Plain.SetValue('abcdefghijkl'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' st=' + Format(P.First()); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> st=Yes | st <B1|><B2|> r=B1|| | c1 <B1|><B2|> end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_K_First');
 end;

    [Test]
    procedure D_K_Last()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); P.Plain.SetValue('abcdefghijkl'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' st=' + Format(P.Last()); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> st=Yes | st <B1|><B2|> r=B2|| | c1 <B1|><B2|> end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_K_Last');
 end;

    [Test]
    procedure D_K_Key()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); P.Plain.SetValue('abcdefghijkl'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' st=' + Format(P.GoToKey('B2')); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> st=Yes | st <B1|><B2|> r=B2|| | c1 <B1|><B2|> end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_K_Key');
 end;

    [Test]
    procedure D_K_New()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); P.Plain.SetValue('abcdefghijkl'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.New(); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> [The length of the string is 12, but it must be less than or equal to 1] [The TestPage is not open.] [The TestPage is not open.] end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_K_New');
 end;

    [Test]
    procedure D_K_Yes()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); P.Plain.SetValue('abcdefghijkl'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Yes().Invoke(); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> | st <B1|><B2|> r=N1|abcdefghijkl| [One or more errors occurred while closing the page.\\The length of the] end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_K_Yes');
 end;

    [Test]
    procedure D_K_No()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); P.Plain.SetValue('abcdefghijkl'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.No().Invoke(); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> [One or more errors occurred while closing the page.\\The length of the] [The TestPage is not open.] [The TestPage is not open.] end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_K_No');
 end;

    [Test]
    procedure D_K_Close()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); P.Plain.SetValue('abcdefghijkl'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> [One or more errors occurred while closing the page.\\The length of the] [The TestPage is not open.] [The TestPage is not open.] end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_K_Close');
 end;

    [Test]
    procedure D_K_Next()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); P.Plain.SetValue('abcdefghijkl'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' st=' + Format(P.Next()); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> st=Yes | st <B1|><B2|> r=B2|| | c1 <B1|><B2|> end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_K_Next');
 end;

    [Test]
    procedure D_O_First()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P.Other.SetValue('oth'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' st=' + Format(P.First()); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> st=Yes | st <B1|><B2|> r=B1|| | c1 <B1|><B2|> end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_O_First');
 end;

    [Test]
    procedure D_O_Yes()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P.Other.SetValue('oth'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Yes().Invoke(); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> | st <B1|oth><B2|> [The TestPage is not open.] [The TestPage is not open.] end <B1|oth><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_O_Yes');
 end;

    [Test]
    procedure D_O_Close()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P.Other.SetValue('oth'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> | st <B1|><B2|> [The TestPage is not open.] [The TestPage is not open.] end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_O_Close');
 end;

    [Test]
    procedure D_O_Next()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P.Other.SetValue('oth'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' st=' + Format(P.Next()); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> st=Yes | st <B1|><B2|> r=B2|| | c1 <B1|><B2|> end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_O_Next');
 end;

    [Test]
    procedure D_N_First()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' st=' + Format(P.First()); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> st=Yes | st <B1|><B2|> r=B1|| | c1 <B1|><B2|> end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_N_First');
 end;

    [Test]
    procedure D_N_Yes()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Yes().Invoke(); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> | st <B2|><N1|> [The TestPage is not open.] [The TestPage is not open.] end <B2|><N1|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_N_Yes');
 end;

    [Test]
    procedure D_N_Close()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> | st <B1|><B2|> [The TestPage is not open.] [The TestPage is not open.] end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_N_Close');
 end;

    [Test]
    procedure D_N_Next()
 var Assert: Codeunit Assert; P: TestPage "LT OVH Conf";
 begin
  FewBlank(2); R := ''; P.OpenNew();
  asserterror begin P."No.".SetValue('N1'); R += 'set ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' st=' + Format(P.Next()); R += ' | st ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  asserterror begin P.Close(); R += ' | c1 ' + Rows(); Commit(); Error('X'); end; if GetLastErrorText() <> 'X' then R += Er();
  Assert.AreEqual('set <B1|><B2|> st=Yes | st <B1|><B2|> r=B2|| | c1 <B1|><B2|> end <B1|><B2|>', DelChr(StrSubstNo('%1 end %2', R, Rows()), '>', ' '), 'D_N_Next');
 end;
}
