// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Assert (own objects 90900 - 90914, declared in HeldOverlongObjects.al)
// Probe: al-runner issue 11383: what a TestPage does with an entry that is too long for its field and that nothing
//   validates at SetValue (the entry is held until the row is saved): on a new line of a ConfirmationDialog. Written against BC 28.5; 27 and 29 by the corpus CI.
// Each test asserts one string: the steps with their answers or errors, what the controls read, the rows, the trigger log.
codeunit 90906 "LT OVH Conf New Tests"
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
    procedure V_B1_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('B1'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok oth=ok next=Yes r=B1|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_B1_Next');
    end;

    [Test]
    procedure K_B1_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('B1'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok long=ok next=Yes r=B1|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'K_B1_Next');
    end;

    [Test]
    procedure V_U_B1_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('B1'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('next=Yes r=B1|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_U_B1_Next');
    end;

    [Test]
    procedure V_B1_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('B1'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok oth=ok prev=No r=N1||oth c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_B1_Prev');
    end;

    [Test]
    procedure K_B1_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('B1'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok long=ok prev=No r=N1|abcdefghijkl| c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbN1=norow rows=7 heads=2 h1=| log=', 'K_B1_Prev');
    end;

    [Test]
    procedure V_U_B1_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('B1'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('prev=No r=|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_U_B1_Prev');
    end;

    [Test]
    procedure V_K2_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok oth=ok next=Yes r=B1|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_K2_Next');
    end;

    [Test]
    procedure K_K2_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok long=ok next=Yes r=B1|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'K_K2_Next');
    end;

    [Test]
    procedure V_U_K2_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('next=Yes r=B1|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_U_K2_Next');
    end;

    [Test]
    procedure V_K2_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok oth=ok prev=No r=N1||oth c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_K2_Prev');
    end;

    [Test]
    procedure K_K2_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok long=ok prev=No r=N1|abcdefghijkl| c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbN1=norow rows=7 heads=2 h1=| log=', 'K_K2_Prev');
    end;

    [Test]
    procedure V_U_K2_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('prev=No r=|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_U_K2_Prev');
    end;

    [Test]
    procedure V_K5_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K5'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok oth=ok next=Yes r=B1|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_K5_Next');
    end;

    [Test]
    procedure K_K5_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K5'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok long=ok next=Yes r=B1|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'K_K5_Next');
    end;

    [Test]
    procedure V_U_K5_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K5'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('next=Yes r=B1|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_U_K5_Next');
    end;

    [Test]
    procedure V_K5_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K5'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok oth=ok prev=No r=N1||oth c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_K5_Prev');
    end;

    [Test]
    procedure K_K5_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K5'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok long=ok prev=No r=N1|abcdefghijkl| c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbN1=norow rows=7 heads=2 h1=| log=', 'K_K5_Prev');
    end;

    [Test]
    procedure V_U_K5_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K5'); P.New();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('prev=No r=|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_U_K5_Prev');
    end;

    [Test]
    procedure V_Open_Next()
    var
        P: TestPage "LT OVH Conf";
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
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok oth=ok next=Yes r=B2|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_Open_Next');
    end;

    [Test]
    procedure K_Open_Next()
    var
        P: TestPage "LT OVH Conf";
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
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok long=ok next=Yes r=B2|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'K_Open_Next');
    end;

    [Test]
    procedure V_U_Open_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenNew();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('next=Yes r=B2|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_U_Open_Next');
    end;

    [Test]
    procedure V_Open_Prev()
    var
        P: TestPage "LT OVH Conf";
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
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok oth=ok prev=No r=N1||oth c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_Open_Prev');
    end;

    [Test]
    procedure K_Open_Prev()
    var
        P: TestPage "LT OVH Conf";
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
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok long=ok prev=No r=N1|abcdefghijkl| c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbN1=norow rows=7 heads=2 h1=| log=', 'K_Open_Prev');
    end;

    [Test]
    procedure V_U_Open_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenNew();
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('prev=No r=B1|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_U_Open_Prev');
    end;

    [Test]
    procedure V_K2_Prev_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2'); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok oth=ok prev=No next=Yes r=B1|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_K2_Prev_Next');
    end;

    [Test]
    procedure V_K2_Next_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2'); P.New();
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
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok oth=ok next=Yes prev=No r=B1|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_K2_Next_Prev');
    end;
}
