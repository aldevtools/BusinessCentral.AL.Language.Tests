// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Assert (own objects 90900 - 90914, declared in HeldOverlongObjects.al)
// Probe: al-runner issue 11383: what a TestPage does with an entry that is too long for its field and that nothing
//   validates at SetValue (the entry is held until the row is saved): on pages with parts. Written against BC 28.5; 27 and 29 by the corpus CI.
// Each test asserts one string: the steps with their answers or errors, what the controls read, the rows, the trigger log.
codeunit 90902 "LT OVH Part Tests"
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
    procedure C_NextNext()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
        Done('long=ok pnext=No pnext=No pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_NextNext');
    end;

    [Test]
    procedure C_NextNextNext()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
        Done('long=ok pnext=No pnext=No pnext=No pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_NextNextNext');
    end;

    [Test]
    procedure C_Next_Valid()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            P.Lines.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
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
        Done('long=ok pnext=No oth=ok pr=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Next_Valid');
    end;

    [Test]
    procedure C_Next_Trig()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            P.Lines.Trig.SetValue('ok'); R += ' trig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('trig');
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
        Done('long=ok pnext=No trig!TestValidation[VE:Trig M=''This field cannot be validated since the key fields are not valid.''] pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Next_Trig');
    end;

    [Test]
    procedure C_NextNext_Trig()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            P.Lines.Trig.SetValue('ok'); R += ' trig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('trig');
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
        R += ' dbK2=' + Db('K2'); R += ' dbK3=' + Db('K3'); R += ' ' + Counts();
        Done('long=ok pnext=No pnext=No trig!TestValidation[VE:Trig M=''This field cannot be validated since the key fields are not valid.''] pr=K2|abcdefghijkl| c1=ok dbK2=||||||| dbK3=||||||| rows=7 heads=2 h1=| log=', 'C_NextNext_Trig');
    end;

    [Test]
    procedure C_NextNext_Long()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            P.Lines.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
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
        R += ' dbK2=' + Db('K2'); R += ' dbK3=' + Db('K3'); R += ' ' + Counts();
        Done('long=ok pnext=No pnext=No m=ok pr=K2|abcdefghijkl|mnopqrstuvwx c1=ok dbK2=||||||| dbK3=||||||| rows=7 heads=2 h1=| log=', 'C_NextNext_Long');
    end;

    [Test]
    procedure C_Next_HostSet()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('long=ok pnext=No note=ok hr=H1|ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=ok| log=', 'C_Next_HostSet');
    end;

    [Test]
    procedure C_Part_Prev()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
        Done('long=ok pprev=No pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Part_Prev');
    end;

    [Test]
    procedure C_Part_First()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            R += ' pfirst=' + Format(P.Lines.First());
            Commit();
            Error('NOERR');
        end;
        Ended('pfirst');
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
        Done('long=ok pfirst=No pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Part_First');
    end;

    [Test]
    procedure C_Part_Last()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            R += ' plast=' + Format(P.Lines.Last());
            Commit();
            Error('NOERR');
        end;
        Ended('plast');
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
        Done('long=ok plast=Yes pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Part_Last');
    end;

    [Test]
    procedure C_Part_GoToKey()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
        Done('long=ok pgo=No pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Part_GoToKey');
    end;

    [Test]
    procedure C_Part_New()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
        Done('long=ok pnew=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Part_New');
    end;

    [Test]
    procedure C_Part_FindFirst()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            R += ' pff=' + Format(P.Lines.FindFirstField("No.", 'K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('pff');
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
        Done('long=ok pff=No pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Part_FindFirst');
    end;

    [Test]
    procedure C_Part_SetFilter()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            P.Lines.Filter.SetFilter("No.", 'K3'); R += ' pflt=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('pflt');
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
        Done('long=ok pflt=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Part_SetFilter');
    end;

    [Test]
    procedure C_Part_Action()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
        Done('long=ok pact=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Part_Action');
    end;

    [Test]
    procedure C_Part_Trig()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            P.Lines.Trig.SetValue('ok'); R += ' trig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('trig');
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
        Done('long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Part_Trig');
    end;

    [Test]
    procedure C_Part_NewNew()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
        Done('long=ok pnew=ok pnew=ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Part_NewNew');
    end;

    [Test]
    procedure C_Valid_PartTrig()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Lines.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Lines.Trig.SetValue('ok'); R += ' trig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('trig');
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] pr=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Valid_PartTrig');
    end;

    [Test]
    procedure C_Valid_NextNext()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Lines.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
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
        Done('oth=ok long=ok pnext=No pnext=No pr=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Valid_NextNext');
    end;

    [Test]
    procedure C_Valid_Close()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Lines.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Valid_Close');
    end;

    [Test]
    procedure C_Host_Next()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            R += ' hnext=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('hnext');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('long=ok hnext=Yes hr=H2| pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Host_Next');
    end;

    [Test]
    procedure C_Host_GoToKey()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            R += ' hgo=' + Format(P.GoToKey('H2'));
            Commit();
            Error('NOERR');
        end;
        Ended('hgo');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('long=ok hgo=Yes hr=H2| pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Host_GoToKey');
    end;

    [Test]
    procedure C_Host_Prev()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            R += ' hprev=' + Format(P.Previous());
            Commit();
            Error('NOERR');
        end;
        Ended('hprev');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('long=ok hprev=No hr=H1| pr=K2|abcdefghijkl| c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Host_Prev');
    end;

    [Test]
    procedure C_Host_First()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            R += ' hfirst=' + Format(P.First());
            Commit();
            Error('NOERR');
        end;
        Ended('hfirst');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('long=ok hfirst=Yes hr=H1| pr=K2|abcdefghijkl| c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Host_First');
    end;

    [Test]
    procedure C_Host_Last()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            R += ' hlast=' + Format(P.Last());
            Commit();
            Error('NOERR');
        end;
        Ended('hlast');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('long=ok hlast=Yes hr=H2| pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Host_Last');
    end;

    [Test]
    procedure C_Host_New()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            P.New(); R += ' hnew=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('hnew');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('long=ok hnew=ok hr=| pr=K2|abcdefghijkl| c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Host_New');
    end;

    [Test]
    procedure C_Host_Action()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            P.Act.Invoke(); R += ' hact=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('hact');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('long=ok hact=ok hr=H1| pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Host_Action');
    end;

    [Test]
    procedure C_Host_FindFirst()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            R += ' hff=' + Format(P.FindFirstField("No.", 'H2'));
            Commit();
            Error('NOERR');
        end;
        Ended('hff');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('long=ok hff=Yes hr=H2| pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Host_FindFirst');
    end;

    [Test]
    procedure C_Host_SetFilter()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            P.Filter.SetFilter("No.", 'H2'); R += ' hflt=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('hflt');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('long=ok hflt=ok hr=H2| pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Host_SetFilter');
    end;

    [Test]
    procedure C_Host_Set()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('long=ok note!TestValidation[VE: M=''LEN:12<=10 v=abcdefghijkl''] hr=H1|ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=ok| log=', 'C_Host_Set');
    end;

    [Test]
    procedure C_Host_SetTrig()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            P.NTrig.SetValue('ok'); R += ' ntrig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('ntrig');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('long=ok ntrig!TestValidation[VE: M=''LEN:12<=10 v=abcdefghijkl''] hr=H1| pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=|ok log=NT', 'C_Host_SetTrig');
    end;

    [Test]
    procedure C_Host_NextNext()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            R += ' hnext=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('hnext');
        asserterror
        begin
            R += ' hnext=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('hnext');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('long=ok hnext=Yes hnext=No hr=H2| pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Host_NextNext');
    end;

    [Test]
    procedure C_Host_ActionAction()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            P.Act.Invoke(); R += ' hact=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('hact');
        asserterror
        begin
            P.Act.Invoke(); R += ' hact=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('hact');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('long=ok hact=ok hact=ok hr=H1| pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Host_ActionAction');
    end;

    [Test]
    procedure C_Host_SetSet()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
        Done('long=ok note!TestValidation[VE: M=''LEN:12<=10 v=abcdefghijkl''] note=ok hr=H1|ok pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=ok| log=', 'C_Host_SetSet');
    end;

    [Test]
    procedure C_Valid_HostSet()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Lines.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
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
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('oth=ok long=ok note!TestValidation[VE: M=''LEN:12<=10 v=abcdefghijkl''] hr=H1|ok pr=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=ok| log=', 'C_Valid_HostSet');
    end;

    [Test]
    procedure C_Valid_HostNext()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Lines.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' hnext=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('hnext');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('oth=ok long=ok hnext=Yes hr=H2| pr=K2|abcdefghijkl|oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Valid_HostNext');
    end;

    [Test]
    procedure C_HostValid_HostNext()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Note.SetValue('ok'); R += ' note=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('note');
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' hnext=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('hnext');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('note=ok long=ok hnext=Yes hr=H2| pr=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=ok| log=', 'C_HostValid_HostNext');
    end;

    [Test]
    procedure C_Host_OK()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Lines.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.OK().Invoke(); R += ' hok=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('hok');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok hok=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_Host_OK');
    end;

    [Test]
    procedure C_HostHeld_PartNext()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Note.SetValue('mnopqrstuvwx'); R += ' hlong=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('hlong');
        asserterror
        begin
            R += ' pnext=' + Format(P.Lines.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('pnext');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('hlong=ok pnext=Yes hr=H1|mnopqrstuvwx pr=K3|| c1!TestWrapped[LEN:12<=10 v=mnopqrstuvwx] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_HostHeld_PartNext');
    end;

    [Test]
    procedure C_HostHeld_PartSet()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Note.SetValue('mnopqrstuvwx'); R += ' hlong=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('hlong');
        asserterror
        begin
            P.Lines.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('hlong=ok oth=ok hr=H1|mnopqrstuvwx pr=K2||oth c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_HostHeld_PartSet');
    end;

    [Test]
    procedure C_HostHeld_PartTrig()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Note.SetValue('mnopqrstuvwx'); R += ' hlong=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('hlong');
        asserterror
        begin
            P.Lines.Trig.SetValue('ok'); R += ' trig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('trig');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('hlong=ok trig=ok hr=H1|mnopqrstuvwx pr=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=T', 'C_HostHeld_PartTrig');
    end;

    [Test]
    procedure C_HostHeld_PartNew()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Note.SetValue('mnopqrstuvwx'); R += ' hlong=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('hlong');
        asserterror
        begin
            P.Lines.New(); R += ' pnew=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('pnew');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('hlong=ok pnew=ok hr=H1|mnopqrstuvwx pr=|| c1!TestWrapped[LEN:12<=10 v=mnopqrstuvwx] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_HostHeld_PartNew');
    end;

    [Test]
    procedure C_HostHeld_PartGoToKey()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Note.SetValue('mnopqrstuvwx'); R += ' hlong=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('hlong');
        asserterror
        begin
            R += ' pgo=' + Format(P.Lines.GoToKey('K3'));
            Commit();
            Error('NOERR');
        end;
        Ended('pgo');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('hlong=ok pgo=Yes hr=H1|mnopqrstuvwx pr=K3|| c1!TestWrapped[LEN:12<=10 v=mnopqrstuvwx] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'C_HostHeld_PartGoToKey');
    end;

    [Test]
    procedure C_HostHeld_PartAction()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Note.SetValue('mnopqrstuvwx'); R += ' hlong=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('hlong');
        asserterror
        begin
            P.Lines.Act.Invoke(); R += ' pact=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('pact');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        Done('hlong=ok pact=ok hr=H1|mnopqrstuvwx pr=K2|| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=ACT', 'C_HostHeld_PartAction');
    end;

    [Test]
    procedure C_PartNew_Close()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Lines.New(); R += ' pnew=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('pnew');
        asserterror
        begin
            P.Lines.Other.SetValue('oth'); R += ' oth=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        Done('pnew=ok oth=ok long!TestValidation[VE: M=''The view is filtered, and the entry is outside the filter. Some actions may not work.''] c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=INS', 'C_PartNew_Close');
    end;

    [Test]
    procedure C_PartNew_HostSet()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Lines.New(); R += ' pnew=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('pnew');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('pnew=ok long=ok note!TestValidation[VE: M=''LEN:12<=10 v=abcdefghijkl''] hr=H1|ok c1=ok dbN1=norow db=norow rows=7 heads=2 h1=ok| log=', 'C_PartNew_HostSet');
    end;

    [Test]
    procedure C_PartNew_HostNext()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.Lines.New(); R += ' pnew=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('pnew');
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' hnext=' + Format(P.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('hnext');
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
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('pnew=ok long=ok hnext=Yes hr=H2| c1=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'C_PartNew_HostNext');
    end;

    [Test]
    procedure D_Two_Close()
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
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok m=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'D_Two_Close');
    end;

    [Test]
    procedure D_Two_Rev_Close()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('m=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'D_Two_Rev_Close');
    end;

    [Test]
    procedure D_Two_Next()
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
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok m=ok next=No r=K2|abcdefghijkl|mnopqrstuvwx n=1 c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'D_Two_Next');
    end;

    [Test]
    procedure D_Two_NextNext()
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
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok m=ok next=No next=No r=K2|abcdefghijkl|mnopqrstuvwx c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'D_Two_NextNext');
    end;

    [Test]
    procedure D_Two_Trig()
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
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok m=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] r=K2|abcdefghijkl|mnopqrstuvwx c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'D_Two_Trig');
    end;

    [Test]
    procedure D_Two_TrigTrig()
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
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok m=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] r=K2|abcdefghijkl|mnopqrstuvwx c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'D_Two_TrigTrig');
    end;

    [Test]
    procedure D_Two_Action()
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
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok m=ok act=ok r=K2|abcdefghijkl|mnopqrstuvwx c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'D_Two_Action');
    end;

    [Test]
    procedure D_Two_ShortFirst()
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
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok m=ok short=ok c1!TestWrapped[LEN:12<=10 v=mnopqrstuvwx] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'D_Two_ShortFirst');
    end;

    [Test]
    procedure D_Two_ShortSecond()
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
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
        asserterror
        begin
            P.Other.SetValue('ot'); R += ' short=ok';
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok m=ok short=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'D_Two_ShortSecond');
    end;

    [Test]
    procedure D_Two_LongAgain()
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
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
        asserterror
        begin
            P.Plain.SetValue('nopqrstuvwxyz'); R += ' again=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('again');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok m=ok again=ok c1!TestWrapped[LEN:13<=10 v=nopqrstuvwxyz] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'D_Two_LongAgain');
    end;

    [Test]
    procedure D_Three_Close()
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
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
        asserterror
        begin
            P.Third.SetValue('nopqrstuvwxyz'); R += ' th=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('th');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c5=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c5');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok m=ok th=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'D_Three_Close');
    end;

    [Test]
    procedure D_ThreeRev_Close()
    var
        P: TestPage "LT OVH Card";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('K2');
        Log.Clear();
        asserterror
        begin
            P.Third.SetValue('nopqrstuvwxyz'); R += ' th=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('th');
        asserterror
        begin
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c5=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c5');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('th=ok m=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'D_ThreeRev_Close');
    end;

    [Test]
    procedure D_Two_List()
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
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok m=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'D_Two_List');
    end;

    [Test]
    procedure D_Two_New()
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
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok m=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbN1=||||||| db=norow rows=8 heads=2 h1=| log=INS', 'D_Two_New');
    end;

    [Test]
    procedure D_Two_Delay()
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
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbN1=' + Db('N1'); R += ' db=' + Db(''); R += ' ' + Counts();
        Done('no=ok long=ok m=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbN1=norow db=norow rows=7 heads=2 h1=| log=', 'D_Two_Delay');
    end;

    [Test]
    procedure D_Long_LongTrig()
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
            P.Trig.SetValue('mnopqrstuvwx'); R += ' ltrig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('ltrig');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok ltrig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] r=K2|abcdefghijkl| c1=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'D_Long_LongTrig');
    end;

    [Test]
    procedure D_PartHost()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            P.Note.SetValue('mnopqrstuvwx'); R += ' hlong=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('hlong');
        asserterror
        begin
            R += ' hr=' + P."No.".Value() + '|' + P.Note.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('hr');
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' dbB1=' + Db('B1'); R += ' ' + Counts();
        Done('long=ok hlong!TestValidation[VE: M=''LEN:12<=10 v=abcdefghijkl''] hr=H1|mnopqrstuvwx pr=K2|abcdefghijkl| c1=ok dbK2=||||||| dbB1=||||||| rows=7 heads=2 h1=| log=', 'D_PartHost');
    end;

    [Test]
    procedure D_TwoPartsRev_Close()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
        Log.Clear();
        asserterror
        begin
            P.LinB.Plain.SetValue('mnopqrstuvwx'); R += ' blong=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('blong');
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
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
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' dbB1=' + Db('B1'); R += ' ' + Counts();
        Done('blong=ok long=ok c1=ok dbK2=||||||| dbB1=||||||| rows=7 heads=2 h1=| log=', 'D_TwoPartsRev_Close');
    end;

    [Test]
    procedure D_TwoParts_HostSet()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            P.LinB.Plain.SetValue('mnopqrstuvwx'); R += ' blong=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('blong');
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
            R += ' br=' + P.LinB."No.".Value() + '|' + P.LinB.Plain.Value() + '|' + P.LinB.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('br');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' dbB1=' + Db('B1'); R += ' ' + Counts();
        Done('long=ok blong=ok note!TestValidation[VE: M=''LEN:12<=10 v=abcdefghijkl\LEN:12<=10 v=mnopqrstuvwx''] pr=K2|abcdefghijkl| br=B1|mnopqrstuvwx| c1=ok dbK2=||||||| dbB1=||||||| rows=7 heads=2 h1=ok| log=', 'D_TwoParts_HostSet');
    end;

    [Test]
    procedure D_PartB_Valid()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            P.LinB.Other.SetValue('oth'); R += ' both=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('both');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' dbB1=' + Db('B1'); R += ' ' + Counts();
        Done('long=ok both=ok c1=ok dbK2=||||||| dbB1=||||||| rows=7 heads=2 h1=| log=', 'D_PartB_Valid');
    end;

    [Test]
    procedure D_PartB_Next()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            R += ' bnext=' + Format(P.LinB.Next());
            Commit();
            Error('NOERR');
        end;
        Ended('bnext');
        asserterror
        begin
            R += ' pr=' + P.Lines."No.".Value() + '|' + P.Lines.Plain.Value() + '|' + P.Lines.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('pr');
        asserterror
        begin
            R += ' br=' + P.LinB."No.".Value() + '|' + P.LinB.Plain.Value() + '|' + P.LinB.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('br');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' dbB1=' + Db('B1'); R += ' ' + Counts();
        Done('long=ok bnext=Yes pr=K2|abcdefghijkl| br=B2|| c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| dbB1=||||||| rows=7 heads=2 h1=| log=', 'D_PartB_Next');
    end;

    [Test]
    procedure D_PartB_Trig()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            P.LinB.Trig.SetValue('ok'); R += ' btrig=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('btrig');
        asserterror
        begin
            R += ' pr=' + P.Lines."No.".Value() + '|' + P.Lines.Plain.Value() + '|' + P.Lines.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('pr');
        asserterror
        begin
            R += ' br=' + P.LinB."No.".Value() + '|' + P.LinB.Plain.Value() + '|' + P.LinB.Other.Value();
            Commit();
            Error('NOERR');
        end;
        Ended('br');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' dbB1=' + Db('B1'); R += ' ' + Counts();
        Done('long=ok btrig=ok pr=K2|abcdefghijkl| br=B1|| c1=ok dbK2=||||||| dbB1=||||||| rows=7 heads=2 h1=| log=T', 'D_PartB_Trig');
    end;

    [Test]
    procedure D_PartTwo_Close()
    var
        P: TestPage "LT OVH Host";
    begin
        Seed();
        P.OpenEdit(); P.GoToKey('H1'); P.Lines.GoToKey('K2'); P.LinB.GoToKey('B1');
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
            P.Lines.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('m');
        asserterror
        begin
            P.Close(); R += ' c1=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('c1');
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c2=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c2');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c3=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c3');
        end;
        if Failed then begin
            asserterror
            begin
                P.Close(); R += ' c4=ok';
                Commit();
                Error('NOERR');
            end;
            Ended('c4');
        end;
        R += ' dbK2=' + Db('K2'); R += ' dbB1=' + Db('B1'); R += ' ' + Counts();
        Done('long=ok m=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] c2=ok dbK2=||||||| dbB1=||||||| rows=7 heads=2 h1=| log=', 'D_PartTwo_Close');
    end;
}
