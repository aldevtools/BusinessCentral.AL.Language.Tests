// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Assert (own objects 90870 - 90914, declared in HeldOverlongObjects.al)
// Probe: al-runner issue 11383: what a TestPage does with an entry that is too long for its field and that nothing
//   validates at SetValue: by page type and by the step that follows. Written against BC 28.5; 27 and 29 by the corpus CI.
// Each test asserts one string: the steps with their answers or errors, what the controls read, the rows, the trigger log.
codeunit 90875 "LT OVN Step Tests"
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
    procedure T2_Card_h_First()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok first=Yes r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_First');
    end;

    [Test]
    procedure T2_Card_h_Next()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_Next');
    end;

    [Test]
    procedure T2_Card_h_Prev()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok prev=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_Prev');
    end;

    [Test]
    procedure T2_Card_h_Last()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok last=Yes r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_Last');
    end;

    [Test]
    procedure T2_Card_h_GoToKey()
    var
        P: TestPage "LT OVH TCard";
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
            R += ' gok=' + Format(P.GoToKey('K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('gok');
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
        Done('oth=ok long=ok gok=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_GoToKey');
    end;

    [Test]
    procedure T2_Card_h_GoToRec()
    var
        P: TestPage "LT OVH TCard";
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
            Row.Get('K3'); R += ' gor=' + Format(P.GoToRecord(Row));
            Commit();
            Error('NOERR');
        end;
        Ended('gor');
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
        Done('oth=ok long=ok gor=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_GoToRec');
    end;

    [Test]
    procedure T2_Card_h_New()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok new=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_New');
    end;

    [Test]
    procedure T2_Card_h_OK()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok okb=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_OK');
    end;

    [Test]
    procedure T2_Card_h_Cancel()
    var
        P: TestPage "LT OVH TCard";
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
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        Done('oth=ok long=ok can!TestActionNotFound[The built-in action = Cancel is not found on the page.] r=K2|abcdefghijkl|oth c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_Cancel');
    end;

    [Test]
    procedure T2_Card_h_Edit()
    var
        P: TestPage "LT OVH TCard";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok edit=ok r=K2|abcdefghijkl|oth c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_Edit');
    end;

    [Test]
    procedure T2_Card_h_View()
    var
        P: TestPage "LT OVH TCard";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok view=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_View');
    end;

    [Test]
    procedure T2_Card_h_Act()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok act=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_Act');
    end;

    [Test]
    procedure T2_Card_h_ActUpd()
    var
        P: TestPage "LT OVH TCard";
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
            P.ActUpd.Invoke(); R += ' aupd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('aupd');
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
        Done('oth=ok long=ok aupd=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_ActUpd');
    end;

    [Test]
    procedure T2_Card_h_Upd()
    var
        P: TestPage "LT OVH TCard";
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
            P.Upd.SetValue(5); R += ' upd=ok';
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
        Done('oth=ok long=ok upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_Upd');
    end;

    [Test]
    procedure T2_Card_h_UpdS()
    var
        P: TestPage "LT OVH TCard";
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
            P.UpdS.SetValue(5); R += ' upds=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upds');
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
        Done('oth=ok long=ok upds!TestValidation[VE:UpdS M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_UpdS');
    end;

    [Test]
    procedure T2_Card_h_Trig()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_Trig');
    end;

    [Test]
    procedure T2_Card_h_Close()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok r=K2|abcdefghijkl|oth c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_h_Close');
    end;

    [Test]
    procedure T2_Card_s_First()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok next=No first=Yes r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_First');
    end;

    [Test]
    procedure T2_Card_s_Next()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok next=No next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_Next');
    end;

    [Test]
    procedure T2_Card_s_Prev()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok next=No prev=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_Prev');
    end;

    [Test]
    procedure T2_Card_s_Last()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok next=No last=Yes r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_Last');
    end;

    [Test]
    procedure T2_Card_s_GoToKey()
    var
        P: TestPage "LT OVH TCard";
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
            R += ' gok=' + Format(P.GoToKey('K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('gok');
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
        Done('oth=ok long=ok next=No gok=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_GoToKey');
    end;

    [Test]
    procedure T2_Card_s_GoToRec()
    var
        P: TestPage "LT OVH TCard";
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
            Row.Get('K3'); R += ' gor=' + Format(P.GoToRecord(Row));
            Commit();
            Error('NOERR');
        end;
        Ended('gor');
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
        Done('oth=ok long=ok next=No gor=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_GoToRec');
    end;

    [Test]
    procedure T2_Card_s_New()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok next=No new=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_New');
    end;

    [Test]
    procedure T2_Card_s_OK()
    var
        P: TestPage "LT OVH TCard";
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
            P.OK().Invoke(); R += ' okb=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('okb');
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
        Done('oth=ok long=ok next=No okb=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_OK');
    end;

    [Test]
    procedure T2_Card_s_Cancel()
    var
        P: TestPage "LT OVH TCard";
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
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        Done('oth=ok long=ok next=No can!TestActionNotFound[The built-in action = Cancel is not found on the page.] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_Cancel');
    end;

    [Test]
    procedure T2_Card_s_Edit()
    var
        P: TestPage "LT OVH TCard";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok next=No edit=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_Edit');
    end;

    [Test]
    procedure T2_Card_s_View()
    var
        P: TestPage "LT OVH TCard";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok next=No view=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_View');
    end;

    [Test]
    procedure T2_Card_s_Act()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok next=No act=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_Act');
    end;

    [Test]
    procedure T2_Card_s_ActUpd()
    var
        P: TestPage "LT OVH TCard";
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
            P.ActUpd.Invoke(); R += ' aupd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('aupd');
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
        Done('oth=ok long=ok next=No aupd=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_ActUpd');
    end;

    [Test]
    procedure T2_Card_s_Upd()
    var
        P: TestPage "LT OVH TCard";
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
            P.Upd.SetValue(5); R += ' upd=ok';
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
        Done('oth=ok long=ok next=No upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_Upd');
    end;

    [Test]
    procedure T2_Card_s_UpdS()
    var
        P: TestPage "LT OVH TCard";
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
            P.UpdS.SetValue(5); R += ' upds=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upds');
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
        Done('oth=ok long=ok next=No upds!TestValidation[VE:UpdS M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_UpdS');
    end;

    [Test]
    procedure T2_Card_s_Trig()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok next=No trig!TestValidation[VE:Trig M=''This field cannot be validated since the key fields are not valid. (R)''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_Trig');
    end;

    [Test]
    procedure T2_Card_s_Close()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_s_Close');
    end;

    [Test]
    procedure T2_Card_v_First()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] first=Yes r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_First');
    end;

    [Test]
    procedure T2_Card_v_Next()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_Next');
    end;

    [Test]
    procedure T2_Card_v_Prev()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] prev=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_Prev');
    end;

    [Test]
    procedure T2_Card_v_Last()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] last=Yes r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_Last');
    end;

    [Test]
    procedure T2_Card_v_GoToKey()
    var
        P: TestPage "LT OVH TCard";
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
            R += ' gok=' + Format(P.GoToKey('K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('gok');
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] gok=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_GoToKey');
    end;

    [Test]
    procedure T2_Card_v_GoToRec()
    var
        P: TestPage "LT OVH TCard";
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
            Row.Get('K3'); R += ' gor=' + Format(P.GoToRecord(Row));
            Commit();
            Error('NOERR');
        end;
        Ended('gor');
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] gor=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_GoToRec');
    end;

    [Test]
    procedure T2_Card_v_New()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] new=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_New');
    end;

    [Test]
    procedure T2_Card_v_OK()
    var
        P: TestPage "LT OVH TCard";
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
            P.OK().Invoke(); R += ' okb=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('okb');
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] okb=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_OK');
    end;

    [Test]
    procedure T2_Card_v_Cancel()
    var
        P: TestPage "LT OVH TCard";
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
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] can!TestActionNotFound[The built-in action = Cancel is not found on the page.] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_Cancel');
    end;

    [Test]
    procedure T2_Card_v_Edit()
    var
        P: TestPage "LT OVH TCard";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] edit=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_Edit');
    end;

    [Test]
    procedure T2_Card_v_View()
    var
        P: TestPage "LT OVH TCard";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] view=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_View');
    end;

    [Test]
    procedure T2_Card_v_Act()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] act=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_Act');
    end;

    [Test]
    procedure T2_Card_v_ActUpd()
    var
        P: TestPage "LT OVH TCard";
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
            P.ActUpd.Invoke(); R += ' aupd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('aupd');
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] aupd=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_ActUpd');
    end;

    [Test]
    procedure T2_Card_v_Upd()
    var
        P: TestPage "LT OVH TCard";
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
            P.Upd.SetValue(5); R += ' upd=ok';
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_Upd');
    end;

    [Test]
    procedure T2_Card_v_UpdS()
    var
        P: TestPage "LT OVH TCard";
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
            P.UpdS.SetValue(5); R += ' upds=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upds');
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] upds!TestValidation[VE:UpdS M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_UpdS');
    end;

    [Test]
    procedure T2_Card_v_Trig()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_Trig');
    end;

    [Test]
    procedure T2_Card_v_Close()
    var
        P: TestPage "LT OVH TCard";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_v_Close');
    end;

    [Test]
    procedure T2_Card_c_First()
    var
        P: TestPage "LT OVH TCard";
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] first=Yes r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_c_First');
    end;

    [Test]
    procedure T2_Card_c_Next()
    var
        P: TestPage "LT OVH TCard";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_c_Next');
    end;

    [Test]
    procedure T2_Card_c_Prev()
    var
        P: TestPage "LT OVH TCard";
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] prev=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_c_Prev');
    end;

    [Test]
    procedure T2_Card_c_Last()
    var
        P: TestPage "LT OVH TCard";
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] last=Yes r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_c_Last');
    end;

    [Test]
    procedure T2_Card_c_GoToKey()
    var
        P: TestPage "LT OVH TCard";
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
            R += ' gok=' + Format(P.GoToKey('K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('gok');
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] gok=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_c_GoToKey');
    end;

    [Test]
    procedure T2_Card_c_GoToRec()
    var
        P: TestPage "LT OVH TCard";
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
            Row.Get('K3'); R += ' gor=' + Format(P.GoToRecord(Row));
            Commit();
            Error('NOERR');
        end;
        Ended('gor');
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] gor=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_c_GoToRec');
    end;

    [Test]
    procedure T2_Card_c_New()
    var
        P: TestPage "LT OVH TCard";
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] new=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_c_New');
    end;

    [Test]
    procedure T2_Card_c_OK()
    var
        P: TestPage "LT OVH TCard";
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
            P.OK().Invoke(); R += ' okb=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('okb');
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] okb=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_c_OK');
    end;

    [Test]
    procedure T2_Card_c_Cancel()
    var
        P: TestPage "LT OVH TCard";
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
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] can!TestActionNotFound[The built-in action = Cancel is not found on the page.] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_c_Cancel');
    end;

    [Test]
    procedure T2_Card_c_Edit()
    var
        P: TestPage "LT OVH TCard";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] edit=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_c_Edit');
    end;

    [Test]
    procedure T2_Card_c_View()
    var
        P: TestPage "LT OVH TCard";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] view=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_c_View');
    end;

    [Test]
    procedure T2_Card_c_Act()
    var
        P: TestPage "LT OVH TCard";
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] act=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_c_Act');
    end;

    [Test]
    procedure T2_Card_c_ActUpd()
    var
        P: TestPage "LT OVH TCard";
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
            P.ActUpd.Invoke(); R += ' aupd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('aupd');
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] aupd=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_c_ActUpd');
    end;

    [Test]
    procedure T2_Card_c_Upd()
    var
        P: TestPage "LT OVH TCard";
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
            P.Upd.SetValue(5); R += ' upd=ok';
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_c_Upd');
    end;

    [Test]
    procedure T2_Card_c_UpdS()
    var
        P: TestPage "LT OVH TCard";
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
            P.UpdS.SetValue(5); R += ' upds=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upds');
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] upds!TestValidation[VE:UpdS M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_c_UpdS');
    end;

    [Test]
    procedure T2_Card_c_Trig()
    var
        P: TestPage "LT OVH TCard";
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] trig!TestValidation[VE:Trig M=''This field cannot be validated since the key fields are not valid. (R)''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Card_c_Trig');
    end;

    [Test]
    procedure T2_Card_ref_OK()
    var
        P: TestPage "LT OVH TCard";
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok end=ok c1!TestPageNotOpened[The TestPage is not open.] dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD QOK C', 'T2_Card_ref_OK');
    end;

    [Test]
    procedure T2_Card_ref_Cancel()
    var
        P: TestPage "LT OVH TCard";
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok end!TestActionNotFound[The built-in action = Cancel is not found on the page.] c1=ok dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD QOK C', 'T2_Card_ref_Cancel');
    end;

    [Test]
    procedure T2_Card_ref_Close()
    var
        P: TestPage "LT OVH TCard";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok c1=ok dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD QOK C', 'T2_Card_ref_Close');
    end;

    [Test]
    procedure T2_List_h_First()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok first=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_First');
    end;

    [Test]
    procedure T2_List_h_Next()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_Next');
    end;

    [Test]
    procedure T2_List_h_Prev()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok prev=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_Prev');
    end;

    [Test]
    procedure T2_List_h_Last()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok last=Yes r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_Last');
    end;

    [Test]
    procedure T2_List_h_GoToKey()
    var
        P: TestPage "LT OVH TList";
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
            R += ' gok=' + Format(P.GoToKey('K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('gok');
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
        Done('oth=ok long=ok gok=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_GoToKey');
    end;

    [Test]
    procedure T2_List_h_GoToRec()
    var
        P: TestPage "LT OVH TList";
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
            Row.Get('K3'); R += ' gor=' + Format(P.GoToRecord(Row));
            Commit();
            Error('NOERR');
        end;
        Ended('gor');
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
        Done('oth=ok long=ok gor=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_GoToRec');
    end;

    [Test]
    procedure T2_List_h_New()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok new=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_New');
    end;

    [Test]
    procedure T2_List_h_OK()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok okb=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_OK');
    end;

    [Test]
    procedure T2_List_h_Cancel()
    var
        P: TestPage "LT OVH TList";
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
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        Done('oth=ok long=ok can!TestActionNotFound[The built-in action = Cancel is not found on the page.] r=K2|abcdefghijkl|oth c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_Cancel');
    end;

    [Test]
    procedure T2_List_h_Edit()
    var
        P: TestPage "LT OVH TList";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok edit=ok r=K2|abcdefghijkl|oth c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_Edit');
    end;

    [Test]
    procedure T2_List_h_View()
    var
        P: TestPage "LT OVH TList";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok view=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_View');
    end;

    [Test]
    procedure T2_List_h_Act()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok act=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_Act');
    end;

    [Test]
    procedure T2_List_h_ActUpd()
    var
        P: TestPage "LT OVH TList";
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
            P.ActUpd.Invoke(); R += ' aupd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('aupd');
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
        Done('oth=ok long=ok aupd=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_ActUpd');
    end;

    [Test]
    procedure T2_List_h_Upd()
    var
        P: TestPage "LT OVH TList";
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
            P.Upd.SetValue(5); R += ' upd=ok';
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
        Done('oth=ok long=ok upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_Upd');
    end;

    [Test]
    procedure T2_List_h_UpdS()
    var
        P: TestPage "LT OVH TList";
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
            P.UpdS.SetValue(5); R += ' upds=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upds');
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
        Done('oth=ok long=ok upds!TestValidation[VE:UpdS M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_UpdS');
    end;

    [Test]
    procedure T2_List_h_Trig()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_Trig');
    end;

    [Test]
    procedure T2_List_h_Close()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok r=K2|abcdefghijkl|oth c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_h_Close');
    end;

    [Test]
    procedure T2_List_s_First()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok next=No first=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_First');
    end;

    [Test]
    procedure T2_List_s_Next()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok next=No next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_Next');
    end;

    [Test]
    procedure T2_List_s_Prev()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok next=No prev=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_Prev');
    end;

    [Test]
    procedure T2_List_s_Last()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok next=No last=Yes r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_Last');
    end;

    [Test]
    procedure T2_List_s_GoToKey()
    var
        P: TestPage "LT OVH TList";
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
            R += ' gok=' + Format(P.GoToKey('K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('gok');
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
        Done('oth=ok long=ok next=No gok=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_GoToKey');
    end;

    [Test]
    procedure T2_List_s_GoToRec()
    var
        P: TestPage "LT OVH TList";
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
            Row.Get('K3'); R += ' gor=' + Format(P.GoToRecord(Row));
            Commit();
            Error('NOERR');
        end;
        Ended('gor');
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
        Done('oth=ok long=ok next=No gor=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_GoToRec');
    end;

    [Test]
    procedure T2_List_s_New()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok next=No new=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_New');
    end;

    [Test]
    procedure T2_List_s_OK()
    var
        P: TestPage "LT OVH TList";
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
            P.OK().Invoke(); R += ' okb=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('okb');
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
        Done('oth=ok long=ok next=No okb=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_OK');
    end;

    [Test]
    procedure T2_List_s_Cancel()
    var
        P: TestPage "LT OVH TList";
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
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        Done('oth=ok long=ok next=No can!TestActionNotFound[The built-in action = Cancel is not found on the page.] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_Cancel');
    end;

    [Test]
    procedure T2_List_s_Edit()
    var
        P: TestPage "LT OVH TList";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok next=No edit=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_Edit');
    end;

    [Test]
    procedure T2_List_s_View()
    var
        P: TestPage "LT OVH TList";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok next=No view=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_View');
    end;

    [Test]
    procedure T2_List_s_Act()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok next=No act=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_Act');
    end;

    [Test]
    procedure T2_List_s_ActUpd()
    var
        P: TestPage "LT OVH TList";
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
            P.ActUpd.Invoke(); R += ' aupd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('aupd');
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
        Done('oth=ok long=ok next=No aupd=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_ActUpd');
    end;

    [Test]
    procedure T2_List_s_Upd()
    var
        P: TestPage "LT OVH TList";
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
            P.Upd.SetValue(5); R += ' upd=ok';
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
        Done('oth=ok long=ok next=No upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_Upd');
    end;

    [Test]
    procedure T2_List_s_UpdS()
    var
        P: TestPage "LT OVH TList";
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
            P.UpdS.SetValue(5); R += ' upds=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upds');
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
        Done('oth=ok long=ok next=No upds!TestValidation[VE:UpdS M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_UpdS');
    end;

    [Test]
    procedure T2_List_s_Trig()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok next=No trig!TestValidation[VE:Trig M=''This field cannot be validated since the key fields are not valid.''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_Trig');
    end;

    [Test]
    procedure T2_List_s_Close()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_s_Close');
    end;

    [Test]
    procedure T2_List_v_Next()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_v_Next');
    end;

    [Test]
    procedure T2_List_v_OK()
    var
        P: TestPage "LT OVH TList";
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
            P.OK().Invoke(); R += ' okb=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('okb');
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] okb=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_v_OK');
    end;

    [Test]
    procedure T2_List_v_Cancel()
    var
        P: TestPage "LT OVH TList";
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
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] can!TestActionNotFound[The built-in action = Cancel is not found on the page.] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_v_Cancel');
    end;

    [Test]
    procedure T2_List_v_Upd()
    var
        P: TestPage "LT OVH TList";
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
            P.Upd.SetValue(5); R += ' upd=ok';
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_v_Upd');
    end;

    [Test]
    procedure T2_List_v_Close()
    var
        P: TestPage "LT OVH TList";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_v_Close');
    end;

    [Test]
    procedure T2_List_c_Next()
    var
        P: TestPage "LT OVH TList";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_c_Next');
    end;

    [Test]
    procedure T2_List_c_OK()
    var
        P: TestPage "LT OVH TList";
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
            P.OK().Invoke(); R += ' okb=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('okb');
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] okb=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_c_OK');
    end;

    [Test]
    procedure T2_List_c_Cancel()
    var
        P: TestPage "LT OVH TList";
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
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] can!TestActionNotFound[The built-in action = Cancel is not found on the page.] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_c_Cancel');
    end;

    [Test]
    procedure T2_List_c_Upd()
    var
        P: TestPage "LT OVH TList";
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
            P.Upd.SetValue(5); R += ' upd=ok';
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_List_c_Upd');
    end;

    [Test]
    procedure T2_List_ref_OK()
    var
        P: TestPage "LT OVH TList";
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok end=ok c1!TestPageNotOpened[The TestPage is not open.] dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD QOK C', 'T2_List_ref_OK');
    end;

    [Test]
    procedure T2_List_ref_Cancel()
    var
        P: TestPage "LT OVH TList";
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok end!TestActionNotFound[The built-in action = Cancel is not found on the page.] c1=ok dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD QOK C', 'T2_List_ref_Cancel');
    end;

    [Test]
    procedure T2_List_ref_Close()
    var
        P: TestPage "LT OVH TList";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok c1=ok dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD QOK C', 'T2_List_ref_Close');
    end;

    [Test]
    procedure T2_Std_h_First()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok first=Yes r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_h_First');
    end;

    [Test]
    procedure T2_Std_h_Next()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_h_Next');
    end;

    [Test]
    procedure T2_Std_h_Prev()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok prev=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_h_Prev');
    end;

    [Test]
    procedure T2_Std_h_Last()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok last=Yes r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_h_Last');
    end;

    [Test]
    procedure T2_Std_h_GoToKey()
    var
        P: TestPage "LT OVH TStd";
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
            R += ' gok=' + Format(P.GoToKey('K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('gok');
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
        Done('oth=ok long=ok gok=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_h_GoToKey');
    end;

    [Test]
    procedure T2_Std_h_GoToRec()
    var
        P: TestPage "LT OVH TStd";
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
            Row.Get('K3'); R += ' gor=' + Format(P.GoToRecord(Row));
            Commit();
            Error('NOERR');
        end;
        Ended('gor');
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
        Done('oth=ok long=ok gor=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_h_GoToRec');
    end;

    [Test]
    procedure T2_Std_h_New()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok new=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_h_New');
    end;

    [Test]
    procedure T2_Std_h_OK()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok okb=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_h_OK');
    end;

    [Test]
    procedure T2_Std_h_Cancel()
    var
        P: TestPage "LT OVH TStd";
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
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        Done('oth=ok long=ok can=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_h_Cancel');
    end;

    [Test]
    procedure T2_Std_h_Upd()
    var
        P: TestPage "LT OVH TStd";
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
            P.Upd.SetValue(5); R += ' upd=ok';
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
        Done('oth=ok long=ok upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_h_Upd');
    end;

    [Test]
    procedure T2_Std_h_UpdS()
    var
        P: TestPage "LT OVH TStd";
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
            P.UpdS.SetValue(5); R += ' upds=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upds');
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
        Done('oth=ok long=ok upds!TestValidation[VE:UpdS M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_h_UpdS');
    end;

    [Test]
    procedure T2_Std_h_Trig()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_h_Trig');
    end;

    [Test]
    procedure T2_Std_h_Close()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok r=K2|abcdefghijkl|oth c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_h_Close');
    end;

    [Test]
    procedure T2_Std_s_First()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok next=No first=Yes r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_s_First');
    end;

    [Test]
    procedure T2_Std_s_Next()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok next=No next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_s_Next');
    end;

    [Test]
    procedure T2_Std_s_Prev()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok next=No prev=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_s_Prev');
    end;

    [Test]
    procedure T2_Std_s_Last()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok next=No last=Yes r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_s_Last');
    end;

    [Test]
    procedure T2_Std_s_GoToKey()
    var
        P: TestPage "LT OVH TStd";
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
            R += ' gok=' + Format(P.GoToKey('K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('gok');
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
        Done('oth=ok long=ok next=No gok=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_s_GoToKey');
    end;

    [Test]
    procedure T2_Std_s_GoToRec()
    var
        P: TestPage "LT OVH TStd";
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
            Row.Get('K3'); R += ' gor=' + Format(P.GoToRecord(Row));
            Commit();
            Error('NOERR');
        end;
        Ended('gor');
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
        Done('oth=ok long=ok next=No gor=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_s_GoToRec');
    end;

    [Test]
    procedure T2_Std_s_New()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok next=No new=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_s_New');
    end;

    [Test]
    procedure T2_Std_s_OK()
    var
        P: TestPage "LT OVH TStd";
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
            P.OK().Invoke(); R += ' okb=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('okb');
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
        Done('oth=ok long=ok next=No okb=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_s_OK');
    end;

    [Test]
    procedure T2_Std_s_Cancel()
    var
        P: TestPage "LT OVH TStd";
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
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        Done('oth=ok long=ok next=No can=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_s_Cancel');
    end;

    [Test]
    procedure T2_Std_s_Upd()
    var
        P: TestPage "LT OVH TStd";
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
            P.Upd.SetValue(5); R += ' upd=ok';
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
        Done('oth=ok long=ok next=No upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_s_Upd');
    end;

    [Test]
    procedure T2_Std_s_UpdS()
    var
        P: TestPage "LT OVH TStd";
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
            P.UpdS.SetValue(5); R += ' upds=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upds');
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
        Done('oth=ok long=ok next=No upds!TestValidation[VE:UpdS M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_s_UpdS');
    end;

    [Test]
    procedure T2_Std_s_Trig()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok next=No trig!TestValidation[VE:Trig M=''This field cannot be validated since the key fields are not valid.''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_s_Trig');
    end;

    [Test]
    procedure T2_Std_s_Close()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_s_Close');
    end;

    [Test]
    procedure T2_Std_v_Next()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_v_Next');
    end;

    [Test]
    procedure T2_Std_v_OK()
    var
        P: TestPage "LT OVH TStd";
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
            P.OK().Invoke(); R += ' okb=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('okb');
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] okb=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_v_OK');
    end;

    [Test]
    procedure T2_Std_v_Cancel()
    var
        P: TestPage "LT OVH TStd";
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
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] can=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_v_Cancel');
    end;

    [Test]
    procedure T2_Std_v_Upd()
    var
        P: TestPage "LT OVH TStd";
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
            P.Upd.SetValue(5); R += ' upd=ok';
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_v_Upd');
    end;

    [Test]
    procedure T2_Std_v_Close()
    var
        P: TestPage "LT OVH TStd";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_v_Close');
    end;

    [Test]
    procedure T2_Std_c_Next()
    var
        P: TestPage "LT OVH TStd";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] next=No r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_c_Next');
    end;

    [Test]
    procedure T2_Std_c_OK()
    var
        P: TestPage "LT OVH TStd";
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
            P.OK().Invoke(); R += ' okb=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('okb');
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] okb=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_c_OK');
    end;

    [Test]
    procedure T2_Std_c_Cancel()
    var
        P: TestPage "LT OVH TStd";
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
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] can=ok r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_c_Cancel');
    end;

    [Test]
    procedure T2_Std_c_Upd()
    var
        P: TestPage "LT OVH TStd";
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
            P.Upd.SetValue(5); R += ' upd=ok';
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Std_c_Upd');
    end;

    [Test]
    procedure T2_Std_ref_OK()
    var
        P: TestPage "LT OVH TStd";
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok end=ok c1!TestPageNotOpened[The TestPage is not open.] dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD QOK C', 'T2_Std_ref_OK');
    end;

    [Test]
    procedure T2_Std_ref_Cancel()
    var
        P: TestPage "LT OVH TStd";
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok end=ok c1!TestPageNotOpened[The TestPage is not open.] dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD QCancel C', 'T2_Std_ref_Cancel');
    end;

    [Test]
    procedure T2_Std_ref_Close()
    var
        P: TestPage "LT OVH TStd";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok c1=ok dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD QCancel C', 'T2_Std_ref_Close');
    end;

    [Test]
    procedure T2_Conf_h_First()
    var
        P: TestPage "LT OVH TConf";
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
        Done('oth=ok long=ok first=Yes r=B1|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=QCancel C', 'T2_Conf_h_First');
    end;

    [Test]
    procedure T2_Conf_h_Next()
    var
        P: TestPage "LT OVH TConf";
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
        Done('oth=ok long=ok next=Yes r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=QCancel C', 'T2_Conf_h_Next');
    end;

    [Test]
    procedure T2_Conf_h_Prev()
    var
        P: TestPage "LT OVH TConf";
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
        Done('oth=ok long=ok prev=Yes r=K1|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=QCancel C', 'T2_Conf_h_Prev');
    end;

    [Test]
    procedure T2_Conf_h_Last()
    var
        P: TestPage "LT OVH TConf";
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
        Done('oth=ok long=ok last=Yes r=K5|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=QCancel C', 'T2_Conf_h_Last');
    end;

    [Test]
    procedure T2_Conf_h_GoToKey()
    var
        P: TestPage "LT OVH TConf";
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
            R += ' gok=' + Format(P.GoToKey('K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('gok');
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
        Done('oth=ok long=ok gok=Yes r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=QCancel C', 'T2_Conf_h_GoToKey');
    end;

    [Test]
    procedure T2_Conf_h_GoToRec()
    var
        P: TestPage "LT OVH TConf";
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
            Row.Get('K3'); R += ' gor=' + Format(P.GoToRecord(Row));
            Commit();
            Error('NOERR');
        end;
        Ended('gor');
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
        Done('oth=ok long=ok gor=Yes r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=QCancel C', 'T2_Conf_h_GoToRec');
    end;

    [Test]
    procedure T2_Conf_h_New()
    var
        P: TestPage "LT OVH TConf";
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
        Done('oth=ok long=ok new!StringLengthExceeded[LEN:12<=10 v=abcdefghijkl] r!TestPageNotOpened[The TestPage is not open.] c1!TestPageNotOpened[The TestPage is not open.] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_h_New');
    end;

    [Test]
    procedure T2_Conf_h_OK()
    var
        P: TestPage "LT OVH TConf";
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
        Done('oth=ok long=ok okb!TestActionNotFound[The built-in action = OK is not found on the page.] r=K2|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_h_OK');
    end;

    [Test]
    procedure T2_Conf_h_Cancel()
    var
        P: TestPage "LT OVH TConf";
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
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        Done('oth=ok long=ok can!TestActionNotFound[The built-in action = Cancel is not found on the page.] r=K2|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_h_Cancel');
    end;

    [Test]
    procedure T2_Conf_h_Upd()
    var
        P: TestPage "LT OVH TConf";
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
            P.Upd.SetValue(5); R += ' upd=ok';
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
        Done('oth=ok long=ok upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_h_Upd');
    end;

    [Test]
    procedure T2_Conf_h_UpdS()
    var
        P: TestPage "LT OVH TConf";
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
            P.UpdS.SetValue(5); R += ' upds=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upds');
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
        Done('oth=ok long=ok upds!TestValidation[VE:UpdS M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_h_UpdS');
    end;

    [Test]
    procedure T2_Conf_h_Trig()
    var
        P: TestPage "LT OVH TConf";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_h_Trig');
    end;

    [Test]
    procedure T2_Conf_h_Close()
    var
        P: TestPage "LT OVH TConf";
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
        Done('oth=ok long=ok r=K2|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_h_Close');
    end;

    [Test]
    procedure T2_Conf_v_Next()
    var
        P: TestPage "LT OVH TConf";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] next=Yes r=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=QCancel C', 'T2_Conf_v_Next');
    end;

    [Test]
    procedure T2_Conf_v_OK()
    var
        P: TestPage "LT OVH TConf";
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
            P.OK().Invoke(); R += ' okb=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('okb');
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] okb!TestActionNotFound[The built-in action = OK is not found on the page.] r=K2|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_v_OK');
    end;

    [Test]
    procedure T2_Conf_v_Cancel()
    var
        P: TestPage "LT OVH TConf";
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
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] can!TestActionNotFound[The built-in action = Cancel is not found on the page.] r=K2|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_v_Cancel');
    end;

    [Test]
    procedure T2_Conf_v_Upd()
    var
        P: TestPage "LT OVH TConf";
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
            P.Upd.SetValue(5); R += ' upd=ok';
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_v_Upd');
    end;

    [Test]
    procedure T2_Conf_v_Close()
    var
        P: TestPage "LT OVH TConf";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] c3!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_v_Close');
    end;

    [Test]
    procedure T2_Conf_c_Next()
    var
        P: TestPage "LT OVH TConf";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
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
        Done('oth=ok long=ok c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] next!TestPageNotOpened[The TestPage is not open.] r!TestPageNotOpened[The TestPage is not open.] c1!TestPageNotOpened[The TestPage is not open.] c2!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_c_Next');
    end;

    [Test]
    procedure T2_Conf_c_OK()
    var
        P: TestPage "LT OVH TConf";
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
            P.OK().Invoke(); R += ' okb=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('okb');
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] okb!TestPageNotOpened[The TestPage is not open.] r!TestPageNotOpened[The TestPage is not open.] c1!TestPageNotOpened[The TestPage is not open.] c2!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_c_OK');
    end;

    [Test]
    procedure T2_Conf_c_Cancel()
    var
        P: TestPage "LT OVH TConf";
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
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] can!TestPageNotOpened[The TestPage is not open.] r!TestPageNotOpened[The TestPage is not open.] c1!TestPageNotOpened[The TestPage is not open.] c2!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_c_Cancel');
    end;

    [Test]
    procedure T2_Conf_c_Upd()
    var
        P: TestPage "LT OVH TConf";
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
            P.Upd.SetValue(5); R += ' upd=ok';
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] upd!TestPageNotOpened[The TestPage is not open.] r!TestPageNotOpened[The TestPage is not open.] c1!TestPageNotOpened[The TestPage is not open.] c2!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_c_Upd');
    end;

    [Test]
    procedure T2_Conf_h_Yes()
    var
        P: TestPage "LT OVH TConf";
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok end=ok r=K2|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_h_Yes');
    end;

    [Test]
    procedure T2_Conf_v_Yes()
    var
        P: TestPage "LT OVH TConf";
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
            P.Yes().Invoke(); R += ' end=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('end');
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] end=ok r=K2|abcdefghijkl|oth c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] c2!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_v_Yes');
    end;

    [Test]
    procedure T2_Conf_h_No()
    var
        P: TestPage "LT OVH TConf";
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok end!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] r!TestPageNotOpened[The TestPage is not open.] c1!TestPageNotOpened[The TestPage is not open.] c2!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_h_No');
    end;

    [Test]
    procedure T2_Conf_v_No()
    var
        P: TestPage "LT OVH TConf";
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
            P.No().Invoke(); R += ' end=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('end');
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] end!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] r!TestPageNotOpened[The TestPage is not open.] c1!TestPageNotOpened[The TestPage is not open.] c2!TestPageNotOpened[The TestPage is not open.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'T2_Conf_v_No');
    end;

    [Test]
    procedure T2_Conf_ref_Yes()
    var
        P: TestPage "LT OVH TConf";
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok end=ok c1!TestPageNotOpened[The TestPage is not open.] dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD QYes C', 'T2_Conf_ref_Yes');
    end;

    [Test]
    procedure T2_Conf_ref_No()
    var
        P: TestPage "LT OVH TConf";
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
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok end=ok c1!TestPageNotOpened[The TestPage is not open.] dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD QNo C', 'T2_Conf_ref_No');
    end;

    [Test]
    procedure T2_Conf_ref_Close()
    var
        P: TestPage "LT OVH TConf";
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
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=QCancel C', 'T2_Conf_ref_Close');
    end;
}
