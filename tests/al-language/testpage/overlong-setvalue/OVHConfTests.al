// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Assert (own objects 90900 - 90914, declared in HeldOverlongObjects.al)
// Probe: al-runner issue 11383: what a TestPage does with an entry that is too long for its field and that nothing
//   validates at SetValue (the entry is held until the row is saved): on a ConfirmationDialog. Written against BC 28.5; 27 and 29 by the corpus CI.
// Each test asserts one string: the steps with their answers or errors, what the controls read, the rows, the trigger log.
codeunit 90905 "LT OVH Conf Tests"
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
    procedure K_Next()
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
        Done('oth=ok long=ok next=Yes r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_Next');
    end;

    [Test]
    procedure V_Next()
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
        Done('oth=ok next=Yes r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_Next');
    end;

    [Test]
    procedure K_Prev()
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok prev=Yes r=K1|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_Prev');
    end;

    [Test]
    procedure V_Prev()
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok prev=Yes r=K1|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_Prev');
    end;

    [Test]
    procedure K_First()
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
        Done('oth=ok long=ok first=Yes r=B1|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_First');
    end;

    [Test]
    procedure V_First()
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
        Done('oth=ok first=Yes r=B1|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_First');
    end;

    [Test]
    procedure K_Last()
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
            R += ' last=' + Format(P.Last());
            Commit();
            Error('NOERR');
        end;
        Ended('last');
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
        Done('oth=ok long=ok last=Yes r=K5|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_Last');
    end;

    [Test]
    procedure V_Last()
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
            R += ' last=' + Format(P.Last());
            Commit();
            Error('NOERR');
        end;
        Ended('last');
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
        Done('oth=ok last=Yes r=K5|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_Last');
    end;

    [Test]
    procedure K_GoToKey()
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
            R += ' gk=' + Format(P.GoToKey('K4'));
            Commit();
            Error('NOERR');
        end;
        Ended('gk');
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
        Done('oth=ok long=ok gk=Yes r=K4|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_GoToKey');
    end;

    [Test]
    procedure V_GoToKey()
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
            R += ' gk=' + Format(P.GoToKey('K4'));
            Commit();
            Error('NOERR');
        end;
        Ended('gk');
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
        Done('oth=ok gk=Yes r=K4|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_GoToKey');
    end;

    [Test]
    procedure K_GoToSame()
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
            R += ' gk=' + Format(P.GoToKey('K2'));
            Commit();
            Error('NOERR');
        end;
        Ended('gk');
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
        Done('oth=ok long=ok gk=Yes r=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_GoToSame');
    end;

    [Test]
    procedure V_GoToSame()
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
            R += ' gk=' + Format(P.GoToKey('K2'));
            Commit();
            Error('NOERR');
        end;
        Ended('gk');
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
        Done('oth=ok gk=Yes r=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_GoToSame');
    end;

    [Test]
    procedure K_GoToMiss()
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
            R += ' gk=' + Format(P.GoToKey('ZZ'));
            Commit();
            Error('NOERR');
        end;
        Ended('gk');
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
        Done('oth=ok long=ok gk=No r=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_GoToMiss');
    end;

    [Test]
    procedure V_GoToMiss()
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
            R += ' gk=' + Format(P.GoToKey('ZZ'));
            Commit();
            Error('NOERR');
        end;
        Ended('gk');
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
        Done('oth=ok gk=No r=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_GoToMiss');
    end;

    [Test]
    procedure K_New()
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
        Done('oth=ok long=ok new!StringLengthExceeded[LEN:12<=10 v=abcdefghijkl] r!TestPageNotOpened[The TestPage is not open.] c1!TestPageNotOpened[The TestPage is not open.] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_New');
    end;

    [Test]
    procedure V_New()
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
        Done('oth=ok new=ok r=|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_New');
    end;

    [Test]
    procedure K_FindFirst()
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
        Done('oth=ok long=ok ff=Yes r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_FindFirst');
    end;

    [Test]
    procedure V_FindFirst()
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
        Done('oth=ok ff=Yes r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_FindFirst');
    end;

    [Test]
    procedure K_FindNext()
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok fn=Yes r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_FindNext');
    end;

    [Test]
    procedure V_FindNext()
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok fn=Yes r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_FindNext');
    end;

    [Test]
    procedure K_SetFilter()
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
        Done('oth=ok long=ok flt=ok r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_SetFilter');
    end;

    [Test]
    procedure V_SetFilter()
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
        Done('oth=ok flt=ok r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_SetFilter');
    end;

    [Test]
    procedure K_Trig()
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_Trig');
    end;

    [Test]
    procedure V_Trig()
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
        Done('oth=ok trig=ok r=K2||oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=T', 'V_Trig');
    end;

    [Test]
    procedure K_NextNext()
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
        Done('long=ok next=Yes next=Yes r=K4|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_NextNext');
    end;

    [Test]
    procedure K_Next_Valid()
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
        R += ' dbK2=' + Db('K2'); R += ' dbK3=' + Db('K3'); R += ' ' + Counts();
        Done('long=ok next=Yes oth=ok r=K3||oth c1=ok dbK2=||||||| dbK3=||||||| rows=7 heads=2 h1=| log=', 'K_Next_Valid');
    end;

    [Test]
    procedure K_Last_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K5');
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
        R += ' dbK5=' + Db('K5'); R += ' ' + Counts();
        Done('oth=ok long=ok next=No r=K5|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK5=||||||| rows=7 heads=2 h1=| log=', 'K_Last_Next');
    end;

    [Test]
    procedure K_First_First()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('B1');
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
        R += ' dbB1=' + Db('B1'); R += ' ' + Counts();
        Done('oth=ok long=ok first=Yes r=B1|| c1=ok dbB1=||||||| rows=7 heads=2 h1=| log=', 'K_First_First');
    end;

    [Test]
    procedure K_First_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('B1');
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
        R += ' dbB1=' + Db('B1'); R += ' ' + Counts();
        Done('oth=ok long=ok prev=No r=B1|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbB1=||||||| rows=7 heads=2 h1=| log=', 'K_First_Prev');
    end;

    [Test]
    procedure K_Last_Last()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K5');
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
            R += ' last=' + Format(P.Last());
            Commit();
            Error('NOERR');
        end;
        Ended('last');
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
        R += ' dbK5=' + Db('K5'); R += ' ' + Counts();
        Done('oth=ok long=ok last=Yes r=K5|| c1=ok dbK5=||||||| rows=7 heads=2 h1=| log=', 'K_Last_Last');
    end;

    [Test]
    procedure K_TrigTrig()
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
        Done('long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl| c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_TrigTrig');
    end;

    [Test]
    procedure K_New_Valid()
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
            P.New(); R += ' new=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('new');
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
        R += ' dbK2=' + Db('K2'); R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('long=ok new!StringLengthExceeded[LEN:12<=10 v=abcdefghijkl] no!TestPageNotOpened[The TestPage is not open.] oth!TestPageNotOpened[The TestPage is not open.] r!TestPageNotOpened[The TestPage is not open.] c1!TestPageNotOpened[The TestPage is not open.] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| dbN1=norow rows=7 heads=2 h1=| log=', 'K_New_Valid');
    end;

    [Test]
    procedure K_Key()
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
            P.Filter.SetCurrentKey(Sec); R += ' key=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('key');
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
        Done('oth=ok long=ok key=ok r=B1|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_Key');
    end;

    [Test]
    procedure V_Key()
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
            P.Filter.SetCurrentKey(Sec); R += ' key=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('key');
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
        Done('oth=ok key=ok r=B1|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_Key');
    end;

    [Test]
    procedure K_Asc()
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok asc=ok r=K5|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_Asc');
    end;

    [Test]
    procedure V_Asc()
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok asc=ok r=K5|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_Asc');
    end;

    [Test]
    procedure K_FindFirstMiss()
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
            R += ' ffm=' + Format(P.FindFirstField("No.", 'ZZ'));
            Commit();
            Error('NOERR');
        end;
        Ended('ffm');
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
        Done('oth=ok long=ok ffm=No r=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_FindFirstMiss');
    end;

    [Test]
    procedure V_FindFirstMiss()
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
            R += ' ffm=' + Format(P.FindFirstField("No.", 'ZZ'));
            Commit();
            Error('NOERR');
        end;
        Ended('ffm');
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
        Done('oth=ok ffm=No r=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_FindFirstMiss');
    end;

    [Test]
    procedure K_FindNextMiss()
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
            R += ' fnm=' + Format(P.FindNextField("No.", 'ZZ'));
            Commit();
            Error('NOERR');
        end;
        Ended('fnm');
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
        Done('oth=ok long=ok fnm=No r=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_FindNextMiss');
    end;

    [Test]
    procedure V_FindNextMiss()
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
            R += ' fnm=' + Format(P.FindNextField("No.", 'ZZ'));
            Commit();
            Error('NOERR');
        end;
        Ended('fnm');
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
        Done('oth=ok fnm=No r=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_FindNextMiss');
    end;

    [Test]
    procedure K_FindPrev()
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok fp=Yes r=K1|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_FindPrev');
    end;

    [Test]
    procedure V_FindPrev()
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok fp=Yes r=K1|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_FindPrev');
    end;

    [Test]
    procedure V_Last_Next()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K5');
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
        R += ' dbK5=' + Db('K5'); R += ' ' + Counts();
        Done('oth=ok next=No r=K5||oth c1=ok dbK5=||||||| rows=7 heads=2 h1=| log=', 'V_Last_Next');
    end;

    [Test]
    procedure V_First_Prev()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('B1');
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
        R += ' dbB1=' + Db('B1'); R += ' ' + Counts();
        Done('oth=ok prev=No r=B1||oth c1=ok dbB1=||||||| rows=7 heads=2 h1=| log=', 'V_First_Prev');
    end;

    [Test]
    procedure V_Last_Next_Yes()
    var
        P: TestPage "LT OVH Conf";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K5');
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
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            P.Yes().Invoke(); R += ' yes=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('yes');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        R += ' dbK5=' + Db('K5'); R += ' ' + Counts();
        Done('oth=ok next=No yes=ok c1!TestPageNotOpened[The TestPage is not open.] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK5=|oth|||||| rows=7 heads=2 h1=| log=MOD', 'V_Last_Next_Yes');
    end;

    [Test]
    procedure V_Next_Yes()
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
            R += ' next=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            P.Yes().Invoke(); R += ' yes=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('yes');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok next=Yes yes=ok c1!TestPageNotOpened[The TestPage is not open.] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_Next_Yes');
    end;

    [Test]
    procedure V_Yes()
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
            P.Yes().Invoke(); R += ' yes=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('yes');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok yes=ok c1!TestPageNotOpened[The TestPage is not open.] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD', 'V_Yes');
    end;

    [Test]
    procedure V_No()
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
            P.No().Invoke(); R += ' nob=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('nob');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok nob=ok dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD', 'V_No');
    end;

    [Test]
    procedure V_View_Next()
    var
        P: TestPage "LT OVH Conf";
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
        Done('oth=ok next=Yes r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_View_Next');
    end;

    [Test]
    procedure K_View_Next()
    var
        P: TestPage "LT OVH Conf";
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
        Done('oth=ok long=ok next=Yes r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_View_Next');
    end;

    [Test]
    procedure V_New_Prev()
    var
        P: TestPage "LT OVH Conf";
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
        Done('no=ok oth=ok prev=No r=N1||oth c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_New_Prev');
    end;

    [Test]
    procedure V_New_First()
    var
        P: TestPage "LT OVH Conf";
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
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok oth=ok first=Yes r=B1|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_New_First');
    end;

    [Test]
    procedure V_New_New()
    var
        P: TestPage "LT OVH Conf";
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
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok oth=ok new=ok r=|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_New_New');
    end;

    [Test]
    procedure V_New_Next()
    var
        P: TestPage "LT OVH Conf";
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
        Done('no=ok oth=ok next=Yes r=B1|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_New_Next');
    end;

    [Test]
    procedure V_New_Flt()
    var
        P: TestPage "LT OVH Conf";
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
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok oth=ok flt=ok r=K3|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'V_New_Flt');
    end;

    [Test]
    procedure V_New_Yes()
    var
        P: TestPage "LT OVH Conf";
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
            P.Yes().Invoke(); R += ' yes=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('yes');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('no=ok oth=ok yes=ok c1!TestPageNotOpened[The TestPage is not open.] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbN1=|oth|||||| rows=8 heads=2 h1=| log=INS', 'V_New_Yes');
    end;

    [Test]
    procedure K_New_Next()
    var
        P: TestPage "LT OVH Conf";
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
        Done('no=ok long=ok next=Yes r=B1|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'K_New_Next');
    end;

    [Test]
    procedure K_New_New()
    var
        P: TestPage "LT OVH Conf";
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
        R += ' dbN1=' + Db('N1'); R += ' ' + Counts();
        Done('no=ok long=ok new=ok r=|| c1=ok dbN1=norow rows=7 heads=2 h1=| log=', 'K_New_New');
    end;

    [Test]
    procedure V_Act()
    var
        P: TestPage "LT OVH ConfAct";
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
        Done('oth=ok act!TestActionNotFound[The action with ID = 56641034 is not found on the page.] r=K2||oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_Act');
    end;

    [Test]
    procedure K_Act()
    var
        P: TestPage "LT OVH ConfAct";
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
        Done('oth=ok long=ok act!TestActionNotFound[The action with ID = 56641034 is not found on the page.] r=K2|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_Act');
    end;

    [Test]
    procedure V_Upd()
    var
        P: TestPage "LT OVH ConfAct";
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
            P.Upd.Invoke(); R += ' upd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upd');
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
        Done('oth=ok upd!TestActionNotFound[The action with ID = 116978161 is not found on the page.] r=K2||oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_Upd');
    end;

    [Test]
    procedure K_Upd()
    var
        P: TestPage "LT OVH ConfAct";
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
            P.Upd.Invoke(); R += ' upd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upd');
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
        Done('oth=ok long=ok upd!TestActionNotFound[The action with ID = 116978161 is not found on the page.] r=K2|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_Upd');
    end;

    [Test]
    procedure V_Sav()
    var
        P: TestPage "LT OVH ConfAct";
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
            P.Sav.Invoke(); R += ' sav=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('sav');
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
        Done('oth=ok sav!TestActionNotFound[The action with ID = 1525380196 is not found on the page.] r=K2||oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_Sav');
    end;

    [Test]
    procedure K_Sav()
    var
        P: TestPage "LT OVH ConfAct";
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
            P.Sav.Invoke(); R += ' sav=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('sav');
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
        Done('oth=ok long=ok sav!TestActionNotFound[The action with ID = 1525380196 is not found on the page.] r=K2|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'K_Sav');
    end;

    [Test]
    procedure V_Upd_Next()
    var
        P: TestPage "LT OVH ConfAct";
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
            P.Upd.Invoke(); R += ' upd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upd');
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
        Done('oth=ok upd!TestActionNotFound[The action with ID = 116978161 is not found on the page.] next=Yes r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_Upd_Next');
    end;

    [Test]
    procedure V_Sav_Next()
    var
        P: TestPage "LT OVH ConfAct";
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
            P.Sav.Invoke(); R += ' sav=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('sav');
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
        Done('oth=ok sav!TestActionNotFound[The action with ID = 1525380196 is not found on the page.] next=Yes r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'V_Sav_Next');
    end;

    [Test]
    [HandlerFunctions('H_M_V_Next_Yes')]
    procedure M_V_Next_Yes()
    var
        Pg: Page "LT OVH Conf";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok next=Yes r=K3|| end=ok run=Yes dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_V_Next_Yes');
    end;

    [ModalPageHandler]
    procedure H_M_V_Next_Yes(var P: TestPage "LT OVH Conf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.Yes().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_K_Next_Yes')]
    procedure M_K_Next_Yes()
    var
        Pg: Page "LT OVH Conf";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok next=Yes r=K3|| end=ok run=Yes dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_K_Next_Yes');
    end;

    [ModalPageHandler]
    procedure H_M_K_Next_Yes(var P: TestPage "LT OVH Conf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.Yes().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_V_Next_No')]
    procedure M_V_Next_No()
    var
        Pg: Page "LT OVH Conf";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok next=Yes r=K3|| end=ok run=No dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_V_Next_No');
    end;

    [ModalPageHandler]
    procedure H_M_V_Next_No(var P: TestPage "LT OVH Conf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.No().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_K_Next_No')]
    procedure M_K_Next_No()
    var
        Pg: Page "LT OVH Conf";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok next=Yes r=K3|| end=ok run=No dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_K_Next_No');
    end;

    [ModalPageHandler]
    procedure H_M_K_Next_No(var P: TestPage "LT OVH Conf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.No().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_V_Next_Close')]
    procedure M_V_Next_Close()
    var
        Pg: Page "LT OVH Conf";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok next=Yes r=K3|| end=ok run!TestCodeUnit[The RunModal procedure could not close the page 90903 as it has already been closed.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_V_Next_Close');
    end;

    [ModalPageHandler]
    procedure H_M_V_Next_Close(var P: TestPage "LT OVH Conf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_K_Next_Close')]
    procedure M_K_Next_Close()
    var
        Pg: Page "LT OVH Conf";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok next=Yes r=K3|| end=ok run!TestCodeUnit[The RunModal procedure could not close the page 90903 as it has already been closed.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_K_Next_Close');
    end;

    [ModalPageHandler]
    procedure H_M_K_Next_Close(var P: TestPage "LT OVH Conf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_V_Next_Open')]
    procedure M_V_Next_Open()
    var
        Pg: Page "LT OVH Conf";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok next=Yes r=K3|| run=Cancel dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_V_Next_Open');
    end;

    [ModalPageHandler]
    procedure H_M_V_Next_Open(var P: TestPage "LT OVH Conf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
    end;

    [Test]
    [HandlerFunctions('H_M_K_Next_Open')]
    procedure M_K_Next_Open()
    var
        Pg: Page "LT OVH Conf";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok next=Yes r=K3|| run=Cancel dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_K_Next_Open');
    end;

    [ModalPageHandler]
    procedure H_M_K_Next_Open(var P: TestPage "LT OVH Conf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' next=' + Format(P.Next());
            Error('NOERR');
        end;
        Ended('next');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
    end;

    [Test]
    [HandlerFunctions('H_M_V_First_Yes')]
    procedure M_V_First_Yes()
    var
        Pg: Page "LT OVH Conf";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok first=Yes r=B1|| end=ok run=Yes dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_V_First_Yes');
    end;

    [ModalPageHandler]
    procedure H_M_V_First_Yes(var P: TestPage "LT OVH Conf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            R += ' first=' + Format(P.First());
            Error('NOERR');
        end;
        Ended('first');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.Yes().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_V_Flt_Yes')]
    procedure M_V_Flt_Yes()
    var
        Pg: Page "LT OVH Conf";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok flt=ok r=K3|| end=ok run=Yes dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_V_Flt_Yes');
    end;

    [ModalPageHandler]
    procedure H_M_V_Flt_Yes(var P: TestPage "LT OVH Conf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Filter.SetFilter("No.", 'K3'); R += ' flt=ok';
            Error('NOERR');
        end;
        Ended('flt');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.Yes().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_V_GoTo_Yes')]
    procedure M_V_GoTo_Yes()
    var
        Pg: Page "LT OVH Conf";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok gk=Yes r=K4|| end=ok run=Yes dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_V_GoTo_Yes');
    end;

    [ModalPageHandler]
    procedure H_M_V_GoTo_Yes(var P: TestPage "LT OVH Conf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            R += ' gk=' + Format(P.GoToKey('K4'));
            Error('NOERR');
        end;
        Ended('gk');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.Yes().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_K_New_Yes')]
    procedure M_K_New_Yes()
    var
        Pg: Page "LT OVH Conf";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok new!StringLengthExceeded[LEN:12<=10 v=abcdefghijkl] r!TestPageNotOpened[The TestPage is not open.] end!TestPageNotOpened[The TestPage is not open.] run=Cancel dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_K_New_Yes');
    end;

    [ModalPageHandler]
    procedure H_M_K_New_Yes(var P: TestPage "LT OVH Conf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.New(); R += ' new=ok';
            Error('NOERR');
        end;
        Ended('new');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.Yes().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_K_Trig_Yes')]
    procedure M_K_Trig_Yes()
    var
        Pg: Page "LT OVH Conf";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth end=ok run!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_K_Trig_Yes');
    end;

    [ModalPageHandler]
    procedure H_M_K_Trig_Yes(var P: TestPage "LT OVH Conf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Trig.SetValue('ok'); R += ' trig=ok';
            Error('NOERR');
        end;
        Ended('trig');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.Yes().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_V_Yes')]
    procedure M_V_Yes()
    var
        Pg: Page "LT OVH Conf";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok end=ok run=Yes dbK2=||||||| rows=7 heads=2 h1=| log=MOD', 'M_V_Yes');
    end;

    [ModalPageHandler]
    procedure H_M_V_Yes(var P: TestPage "LT OVH Conf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Yes().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_V_Close')]
    procedure M_V_Close()
    var
        Pg: Page "LT OVH Conf";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok end=ok run!TestCodeUnit[The RunModal procedure could not close the page 90903 as it has already been closed.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_V_Close');
    end;

    [ModalPageHandler]
    procedure H_M_V_Close(var P: TestPage "LT OVH Conf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;
}
