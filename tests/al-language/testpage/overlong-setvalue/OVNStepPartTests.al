// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Assert (own objects 90870 - 90914, declared in HeldOverlongObjects.al)
// Probe: al-runner issue 11383: what a TestPage does with an entry that is too long for its field and that nothing
//   validates at SetValue: on a part, by the step of the part or the host that follows. Written against BC 28.5; 27 and 29 by the corpus CI.
// Each test asserts one string: the steps with their answers or errors, what the controls read, the rows, the trigger log.
codeunit 90876 "LT OVN StepPart Tests"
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
    procedure NS_h_PNext()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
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
        Done('long=ok pnext=No pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_h_PNext');
    end;

    [Test]
    procedure NS_h_PPrev()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pprev=' + Format(P.Lines.Previous());
            Commit();
            Error('NOERR');
        end;
        Ended('pprev');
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
        Done('long=ok pprev=No pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_h_PPrev');
    end;

    [Test]
    procedure NS_h_PNew()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Lines.New(); R += ' pnew=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('pnew');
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
        Done('long=ok pnew=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_h_PNew');
    end;

    [Test]
    procedure NS_h_PTrig()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Lines.Trig.SetValue('ok'); R += ' ptrig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('ptrig');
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
        Done('long=ok ptrig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_h_PTrig');
    end;

    [Test]
    procedure NS_h_PGoTo()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pgo=' + Format(P.Lines.GoToKey('K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('pgo');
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
        Done('long=ok pgo=No pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_h_PGoTo');
    end;

    [Test]
    procedure NS_h_PAct()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Lines.Act.Invoke(); R += ' pact=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('pact');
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
        Done('long=ok pact=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_h_PAct');
    end;

    [Test]
    procedure NS_h_HSet()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Txt.SetValue('t'); R += ' txt=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('txt');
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
        Done('long=ok txt!TestValidation[VE: M=''LEN:12<=10 v=abcdefghijkl''] pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_h_HSet');
    end;

    [Test]
    procedure NS_h_HUpd()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok upd=ok pr=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=U QOK C', 'NS_h_HUpd');
    end;

    [Test]
    procedure NS_h_HUpdS()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok upds=ok pr=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=U QOK C', 'NS_h_HUpdS');
    end;

    [Test]
    procedure NS_h_HAct()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok act=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_h_HAct');
    end;

    [Test]
    procedure NS_h_HActUpd()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok aupd=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_h_HActUpd');
    end;

    [Test]
    procedure NS_h_HOK()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok okb=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_h_HOK');
    end;

    [Test]
    procedure NS_h_HCancel()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok can!TestActionNotFound[The built-in action = Cancel is not found on the page.] pr=K2|abcdefghijkl| c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_h_HCancel');
    end;

    [Test]
    procedure NS_h_HView()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok view=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_h_HView');
    end;

    [Test]
    procedure NS_h_Close()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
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
        Done('long=ok pr=K2|abcdefghijkl| c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_h_Close');
    end;

    [Test]
    procedure NS_s_PNext()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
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
        Done('long=ok pnext=No pnext=No pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_s_PNext');
    end;

    [Test]
    procedure NS_s_PPrev()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            R += ' pprev=' + Format(P.Lines.Previous());
            Commit();
            Error('NOERR');
        end;
        Ended('pprev');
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
        Done('long=ok pnext=No pprev=No pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_s_PPrev');
    end;

    [Test]
    procedure NS_s_PNew()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.Lines.New(); R += ' pnew=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('pnew');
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
        Done('long=ok pnext=No pnew=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_s_PNew');
    end;

    [Test]
    procedure NS_s_PTrig()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.Lines.Trig.SetValue('ok'); R += ' ptrig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('ptrig');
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
        Done('long=ok pnext=No ptrig!TestValidation[VE:Trig M=''This field cannot be validated since the key fields are not valid.''] pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_s_PTrig');
    end;

    [Test]
    procedure NS_s_PGoTo()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            R += ' pgo=' + Format(P.Lines.GoToKey('K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('pgo');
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
        Done('long=ok pnext=No pgo=No pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_s_PGoTo');
    end;

    [Test]
    procedure NS_s_PAct()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.Lines.Act.Invoke(); R += ' pact=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('pact');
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
        Done('long=ok pnext=No pact=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_s_PAct');
    end;

    [Test]
    procedure NS_s_HSet()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.Txt.SetValue('t'); R += ' txt=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('txt');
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
        Done('long=ok pnext=No txt=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_s_HSet');
    end;

    [Test]
    procedure NS_s_HUpd()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.Upd.SetValue(5); R += ' upd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upd');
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
        Done('long=ok pnext=No upd=ok pr=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=U QOK C', 'NS_s_HUpd');
    end;

    [Test]
    procedure NS_s_HUpdS()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.UpdS.SetValue(5); R += ' upds=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upds');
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
        Done('long=ok pnext=No upds=ok pr=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=U QOK C', 'NS_s_HUpdS');
    end;

    [Test]
    procedure NS_s_HAct()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.Act.Invoke(); R += ' act=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('act');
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
        Done('long=ok pnext=No act=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_s_HAct');
    end;

    [Test]
    procedure NS_s_HActUpd()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.ActUpd.Invoke(); R += ' aupd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('aupd');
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
        Done('long=ok pnext=No aupd=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_s_HActUpd');
    end;

    [Test]
    procedure NS_s_HOK()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.OK().Invoke(); R += ' okb=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('okb');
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
        Done('long=ok pnext=No okb=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_s_HOK');
    end;

    [Test]
    procedure NS_s_HCancel()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        Done('long=ok pnext=No can!TestActionNotFound[The built-in action = Cancel is not found on the page.] pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_s_HCancel');
    end;

    [Test]
    procedure NS_s_HView()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.View().Invoke(); R += ' view=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('view');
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
        Done('long=ok pnext=No view=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_s_HView');
    end;

    [Test]
    procedure NS_s_Close()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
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
        Done('long=ok pnext=No pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'NS_s_Close');
    end;

    [Test]
    procedure NS_h_HUpdHUpd()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
            P.Upd.SetValue(5); R += ' upd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upd');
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
        Done('long=ok upd=ok upd=ok pr=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=U U QOK C', 'NS_h_HUpdHUpd');
    end;

    [Test]
    procedure NS_h_HUpdPNext()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok upd=ok pnext=Yes pr=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=U QOK C', 'NS_h_HUpdPNext');
    end;

    [Test]
    procedure NS_ref_HUpd()
    var
        P: TestPage "LT OVH NoSrc";
    begin
        Seed();
        P.OpenEdit(); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('pl'); R += ' pl=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('pl');
        asserterror
        begin
            P.Upd.SetValue(5); R += ' upd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upd');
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
        Done('pl=ok upd=ok pr=K2|pl| c1=ok dbK2=pl||||||| rows=7 heads=2 h1=| log=MOD U QOK C', 'NS_ref_HUpd');
    end;

    [Test]
    procedure SH_h_HSet()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Note.SetValue('ok'); R += ' note=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('note');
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
        Done('long=ok note!TestValidation[VE: M=''LEN:12<=10 v=abcdefghijkl''] pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=ok| log=', 'SH_h_HSet');
    end;

    [Test]
    procedure SH_h_HUpd()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok upd=ok pr=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=U QOK C', 'SH_h_HUpd');
    end;

    [Test]
    procedure SH_h_HUpdS()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok upds=ok pr=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=U QOK C', 'SH_h_HUpdS');
    end;

    [Test]
    procedure SH_h_HAct()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok act=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'SH_h_HAct');
    end;

    [Test]
    procedure SH_h_HActUpd()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok aupd=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'SH_h_HActUpd');
    end;

    [Test]
    procedure SH_h_HOK()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok okb=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'SH_h_HOK');
    end;

    [Test]
    procedure SH_h_HCancel()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok can!TestActionNotFound[The built-in action = Cancel is not found on the page.] pr=K2|abcdefghijkl| c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'SH_h_HCancel');
    end;

    [Test]
    procedure SH_h_HEdit()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok edit=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'SH_h_HEdit');
    end;

    [Test]
    procedure SH_h_HView()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok view=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'SH_h_HView');
    end;

    [Test]
    procedure SH_h_Close()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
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
        Done('long=ok pr=K2|abcdefghijkl| c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'SH_h_Close');
    end;

    [Test]
    procedure SH_s_HSet()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.Note.SetValue('ok'); R += ' note=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('note');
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
        Done('long=ok pnext=No note=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=ok| log=', 'SH_s_HSet');
    end;

    [Test]
    procedure SH_s_HUpd()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.Upd.SetValue(5); R += ' upd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upd');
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
        Done('long=ok pnext=No upd=ok pr=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=U QOK C', 'SH_s_HUpd');
    end;

    [Test]
    procedure SH_s_HUpdS()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.UpdS.SetValue(5); R += ' upds=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upds');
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
        Done('long=ok pnext=No upds=ok pr=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=U QOK C', 'SH_s_HUpdS');
    end;

    [Test]
    procedure SH_s_HAct()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.Act.Invoke(); R += ' act=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('act');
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
        Done('long=ok pnext=No act=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'SH_s_HAct');
    end;

    [Test]
    procedure SH_s_HActUpd()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.ActUpd.Invoke(); R += ' aupd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('aupd');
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
        Done('long=ok pnext=No aupd=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'SH_s_HActUpd');
    end;

    [Test]
    procedure SH_s_HOK()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.OK().Invoke(); R += ' okb=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('okb');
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
        Done('long=ok pnext=No okb=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'SH_s_HOK');
    end;

    [Test]
    procedure SH_s_HCancel()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.Cancel().Invoke(); R += ' can=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('can');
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
        Done('long=ok pnext=No can!TestActionNotFound[The built-in action = Cancel is not found on the page.] pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'SH_s_HCancel');
    end;

    [Test]
    procedure SH_s_HEdit()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.Edit().Invoke(); R += ' edit=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('edit');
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
        Done('long=ok pnext=No edit=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'SH_s_HEdit');
    end;

    [Test]
    procedure SH_s_HView()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            P.View().Invoke(); R += ' view=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('view');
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
        Done('long=ok pnext=No view=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'SH_s_HView');
    end;

    [Test]
    procedure SH_s_Close()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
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
        Done('long=ok pnext=No pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'SH_s_Close');
    end;

    [Test]
    procedure SH_h_HUpdHUpd()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
            P.Upd.SetValue(5); R += ' upd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upd');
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
        Done('long=ok upd=ok upd=ok pr=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=U U QOK C', 'SH_h_HUpdHUpd');
    end;

    [Test]
    procedure SH_h_HUpdPNext()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('long=ok upd=ok pnext=Yes pr=K3|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=U QOK C', 'SH_h_HUpdPNext');
    end;

    [Test]
    procedure SH_ref_HUpd()
    var
        P: TestPage "LT OVH THost";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Lines.Plain.SetValue('pl'); R += ' pl=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('pl');
        asserterror
        begin
            P.Upd.SetValue(5); R += ' upd=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('upd');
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
        Done('pl=ok upd=ok pr=K2|pl| c1=ok dbK2=pl||||||| rows=7 heads=2 h1=| log=MOD U QOK C', 'SH_ref_HUpd');
    end;
}
