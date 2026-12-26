// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Assert (own objects 90870 - 90914, declared in HeldOverlongObjects.al)
// Probe: al-runner issue 11383: what a TestPage does with an entry that is too long for its field and that nothing
//   validates at SetValue: on a modal page. Written against BC 28.5; 27 and 29 by the corpus CI.
// Each test asserts one string: the steps with their answers or errors, what the controls read, the rows, the trigger log.
codeunit 90877 "LT OVN Modal Tests"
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
    [HandlerFunctions('H_M_Card_ref_OK')]
    procedure M_Card_ref_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok end=ok run=OK dbK2=||||||| rows=7 heads=2 h1=| log=MOD QOK C', 'M_Card_ref_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_ref_OK(var P: TestPage "LT OVH TCard")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_h_OK')]
    procedure M_Card_h_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_h_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_h_OK(var P: TestPage "LT OVH TCard")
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
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_v_OK')]
    procedure M_Card_v_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_v_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_v_OK(var P: TestPage "LT OVH TCard")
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
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_s_OK')]
    procedure M_Card_s_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok next=No end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_s_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_s_OK(var P: TestPage "LT OVH TCard")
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
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_c_OK')]
    procedure M_Card_c_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_c_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_c_OK(var P: TestPage "LT OVH TCard")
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
            P.Close(); R += ' c1=ok';
            Error('NOERR');
        end;
        Ended('c1');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_ref_Cancel')]
    procedure M_Card_ref_Cancel()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok end!TestActionNotFound[The built-in action = Cancel is not found on the page.] run=OK dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD QOK C', 'M_Card_ref_Cancel');
    end;

    [ModalPageHandler]
    procedure H_M_Card_ref_Cancel(var P: TestPage "LT OVH TCard")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_h_Cancel')]
    procedure M_Card_h_Cancel()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok end!TestActionNotFound[The built-in action = Cancel is not found on the page.] run!TestWrapped[LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_h_Cancel');
    end;

    [ModalPageHandler]
    procedure H_M_Card_h_Cancel(var P: TestPage "LT OVH TCard")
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
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_v_Cancel')]
    procedure M_Card_v_Cancel()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] end!TestActionNotFound[The built-in action = Cancel is not found on the page.] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_v_Cancel');
    end;

    [ModalPageHandler]
    procedure H_M_Card_v_Cancel(var P: TestPage "LT OVH TCard")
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
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_s_Cancel')]
    procedure M_Card_s_Cancel()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok next=No end!TestActionNotFound[The built-in action = Cancel is not found on the page.] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_s_Cancel');
    end;

    [ModalPageHandler]
    procedure H_M_Card_s_Cancel(var P: TestPage "LT OVH TCard")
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
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_ref_Close')]
    procedure M_Card_ref_Close()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok end=ok run!TestCodeUnit[The RunModal procedure could not close the page 90920 as it has already been closed.] dbK2=||||||| rows=7 heads=2 h1=| log=MOD QOK C', 'M_Card_ref_Close');
    end;

    [ModalPageHandler]
    procedure H_M_Card_ref_Close(var P: TestPage "LT OVH TCard")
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

    [Test]
    [HandlerFunctions('H_M_Card_h_Close')]
    procedure M_Card_h_Close()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok end!TestWrapped[LEN:12<=10 v=abcdefghijkl] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_h_Close');
    end;

    [ModalPageHandler]
    procedure H_M_Card_h_Close(var P: TestPage "LT OVH TCard")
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
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_v_Close')]
    procedure M_Card_v_Close()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] end=ok run!TestCodeUnit[The RunModal procedure could not close the page 90920 as it has already been closed.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_v_Close');
    end;

    [ModalPageHandler]
    procedure H_M_Card_v_Close(var P: TestPage "LT OVH TCard")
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
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_s_Close')]
    procedure M_Card_s_Close()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok next=No end=ok run!TestCodeUnit[The RunModal procedure could not close the page 90920 as it has already been closed.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_s_Close');
    end;

    [ModalPageHandler]
    procedure H_M_Card_s_Close(var P: TestPage "LT OVH TCard")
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
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_ref_Open')]
    procedure M_Card_ref_Open()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok run=OK dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD QOK C', 'M_Card_ref_Open');
    end;

    [ModalPageHandler]
    procedure H_M_Card_ref_Open(var P: TestPage "LT OVH TCard")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_h_Open')]
    procedure M_Card_h_Open()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok run!TestWrapped[LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_h_Open');
    end;

    [ModalPageHandler]
    procedure H_M_Card_h_Open(var P: TestPage "LT OVH TCard")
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
    end;

    [Test]
    [HandlerFunctions('H_M_Card_v_Open')]
    procedure M_Card_v_Open()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl (R)''] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_v_Open');
    end;

    [ModalPageHandler]
    procedure H_M_Card_v_Open(var P: TestPage "LT OVH TCard")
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
    end;

    [Test]
    [HandlerFunctions('H_M_Card_s_Open')]
    procedure M_Card_s_Open()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok next=No run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_s_Open');
    end;

    [ModalPageHandler]
    procedure H_M_Card_s_Open(var P: TestPage "LT OVH TCard")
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
    end;

    [Test]
    [HandlerFunctions('H_M_Card_c_Open')]
    procedure M_Card_c_Open()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_c_Open');
    end;

    [ModalPageHandler]
    procedure H_M_Card_c_Open(var P: TestPage "LT OVH TCard")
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
            P.Close(); R += ' c1=ok';
            Error('NOERR');
        end;
        Ended('c1');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_First_OK')]
    procedure M_Card_First_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok first=Yes r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_First_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_First_OK(var P: TestPage "LT OVH TCard")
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
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_Prev_OK')]
    procedure M_Card_Prev_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok prev=No r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_Prev_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_Prev_OK(var P: TestPage "LT OVH TCard")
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
            R += ' prev=' + Format(P.Previous());
            Error('NOERR');
        end;
        Ended('prev');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_Last_OK')]
    procedure M_Card_Last_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok last=Yes r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_Last_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_Last_OK(var P: TestPage "LT OVH TCard")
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
            R += ' last=' + Format(P.Last());
            Error('NOERR');
        end;
        Ended('last');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_GoToKey_OK')]
    procedure M_Card_GoToKey_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok gok=No r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_GoToKey_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_GoToKey_OK(var P: TestPage "LT OVH TCard")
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
            R += ' gok=' + Format(P.GoToKey('K3'));
            Error('NOERR');
        end;
        Ended('gok');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_GoToRec_OK')]
    procedure M_Card_GoToRec_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok gor=No r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_GoToRec_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_GoToRec_OK(var P: TestPage "LT OVH TCard")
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
            Row.Get('K3'); R += ' gor=' + Format(P.GoToRecord(Row));
            Error('NOERR');
        end;
        Ended('gor');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_New_OK')]
    procedure M_Card_New_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok new=ok r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_New_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_New_OK(var P: TestPage "LT OVH TCard")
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
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_Upd_OK')]
    procedure M_Card_Upd_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_Upd_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_Upd_OK(var P: TestPage "LT OVH TCard")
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
            P.Upd.SetValue(5); R += ' upd=ok';
            Error('NOERR');
        end;
        Ended('upd');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_UpdS_OK')]
    procedure M_Card_UpdS_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok upds!TestValidation[VE:UpdS M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_UpdS_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_UpdS_OK(var P: TestPage "LT OVH TCard")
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
            P.UpdS.SetValue(5); R += ' upds=ok';
            Error('NOERR');
        end;
        Ended('upds');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_Act_OK')]
    procedure M_Card_Act_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok act=ok r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_Act_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_Act_OK(var P: TestPage "LT OVH TCard")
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
            P.Act.Invoke(); R += ' act=ok';
            Error('NOERR');
        end;
        Ended('act');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_ActUpd_OK')]
    procedure M_Card_ActUpd_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok aupd=ok r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_ActUpd_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_ActUpd_OK(var P: TestPage "LT OVH TCard")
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
            P.ActUpd.Invoke(); R += ' aupd=ok';
            Error('NOERR');
        end;
        Ended('aupd');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_Edit_OK')]
    procedure M_Card_Edit_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok edit=ok r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_Edit_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_Edit_OK(var P: TestPage "LT OVH TCard")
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
            P.Edit().Invoke(); R += ' edit=ok';
            Error('NOERR');
        end;
        Ended('edit');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Card_View_OK')]
    procedure M_Card_View_OK()
    var
        Pg: Page "LT OVH TCard";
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
        Done('oth=ok long=ok view=ok r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Card_View_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Card_View_OK(var P: TestPage "LT OVH TCard")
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
            P.View().Invoke(); R += ' view=ok';
            Error('NOERR');
        end;
        Ended('view');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_ref_OK')]
    procedure M_List_ref_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok end=ok run=OK dbK2=||||||| rows=7 heads=2 h1=| log=MOD QOK C', 'M_List_ref_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_ref_OK(var P: TestPage "LT OVH TList")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_h_OK')]
    procedure M_List_h_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_h_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_h_OK(var P: TestPage "LT OVH TList")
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
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_v_OK')]
    procedure M_List_v_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_v_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_v_OK(var P: TestPage "LT OVH TList")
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
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_s_OK')]
    procedure M_List_s_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok next=No end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_s_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_s_OK(var P: TestPage "LT OVH TList")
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
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_c_OK')]
    procedure M_List_c_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_c_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_c_OK(var P: TestPage "LT OVH TList")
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
            P.Close(); R += ' c1=ok';
            Error('NOERR');
        end;
        Ended('c1');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_ref_Cancel')]
    procedure M_List_ref_Cancel()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok end!TestActionNotFound[The built-in action = Cancel is not found on the page.] run=OK dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD QOK C', 'M_List_ref_Cancel');
    end;

    [ModalPageHandler]
    procedure H_M_List_ref_Cancel(var P: TestPage "LT OVH TList")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_h_Cancel')]
    procedure M_List_h_Cancel()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok end!TestActionNotFound[The built-in action = Cancel is not found on the page.] run!TestWrapped[LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_h_Cancel');
    end;

    [ModalPageHandler]
    procedure H_M_List_h_Cancel(var P: TestPage "LT OVH TList")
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
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_v_Cancel')]
    procedure M_List_v_Cancel()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] end!TestActionNotFound[The built-in action = Cancel is not found on the page.] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_v_Cancel');
    end;

    [ModalPageHandler]
    procedure H_M_List_v_Cancel(var P: TestPage "LT OVH TList")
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
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_s_Cancel')]
    procedure M_List_s_Cancel()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok next=No end!TestActionNotFound[The built-in action = Cancel is not found on the page.] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_s_Cancel');
    end;

    [ModalPageHandler]
    procedure H_M_List_s_Cancel(var P: TestPage "LT OVH TList")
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
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_ref_Close')]
    procedure M_List_ref_Close()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok end=ok run!TestCodeUnit[The RunModal procedure could not close the page 90921 as it has already been closed.] dbK2=||||||| rows=7 heads=2 h1=| log=MOD QOK C', 'M_List_ref_Close');
    end;

    [ModalPageHandler]
    procedure H_M_List_ref_Close(var P: TestPage "LT OVH TList")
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

    [Test]
    [HandlerFunctions('H_M_List_h_Close')]
    procedure M_List_h_Close()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok end!TestWrapped[LEN:12<=10 v=abcdefghijkl] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_h_Close');
    end;

    [ModalPageHandler]
    procedure H_M_List_h_Close(var P: TestPage "LT OVH TList")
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
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_v_Close')]
    procedure M_List_v_Close()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] end=ok run!TestCodeUnit[The RunModal procedure could not close the page 90921 as it has already been closed.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_v_Close');
    end;

    [ModalPageHandler]
    procedure H_M_List_v_Close(var P: TestPage "LT OVH TList")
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
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_s_Close')]
    procedure M_List_s_Close()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok next=No end=ok run!TestCodeUnit[The RunModal procedure could not close the page 90921 as it has already been closed.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_s_Close');
    end;

    [ModalPageHandler]
    procedure H_M_List_s_Close(var P: TestPage "LT OVH TList")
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
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_ref_Open')]
    procedure M_List_ref_Open()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok run=OK dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD QOK C', 'M_List_ref_Open');
    end;

    [ModalPageHandler]
    procedure H_M_List_ref_Open(var P: TestPage "LT OVH TList")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
    end;

    [Test]
    [HandlerFunctions('H_M_List_h_Open')]
    procedure M_List_h_Open()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok run!TestWrapped[LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_h_Open');
    end;

    [ModalPageHandler]
    procedure H_M_List_h_Open(var P: TestPage "LT OVH TList")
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
    end;

    [Test]
    [HandlerFunctions('H_M_List_v_Open')]
    procedure M_List_v_Open()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_v_Open');
    end;

    [ModalPageHandler]
    procedure H_M_List_v_Open(var P: TestPage "LT OVH TList")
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
    end;

    [Test]
    [HandlerFunctions('H_M_List_s_Open')]
    procedure M_List_s_Open()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok next=No run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_s_Open');
    end;

    [ModalPageHandler]
    procedure H_M_List_s_Open(var P: TestPage "LT OVH TList")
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
    end;

    [Test]
    [HandlerFunctions('H_M_List_c_Open')]
    procedure M_List_c_Open()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_c_Open');
    end;

    [ModalPageHandler]
    procedure H_M_List_c_Open(var P: TestPage "LT OVH TList")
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
            P.Close(); R += ' c1=ok';
            Error('NOERR');
        end;
        Ended('c1');
    end;

    [Test]
    [HandlerFunctions('H_M_List_First_OK')]
    procedure M_List_First_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok first=No r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_First_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_First_OK(var P: TestPage "LT OVH TList")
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
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_Prev_OK')]
    procedure M_List_Prev_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok prev=No r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_Prev_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_Prev_OK(var P: TestPage "LT OVH TList")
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
            R += ' prev=' + Format(P.Previous());
            Error('NOERR');
        end;
        Ended('prev');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_Last_OK')]
    procedure M_List_Last_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok last=Yes r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_Last_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_Last_OK(var P: TestPage "LT OVH TList")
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
            R += ' last=' + Format(P.Last());
            Error('NOERR');
        end;
        Ended('last');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_GoToKey_OK')]
    procedure M_List_GoToKey_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok gok=No r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_GoToKey_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_GoToKey_OK(var P: TestPage "LT OVH TList")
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
            R += ' gok=' + Format(P.GoToKey('K3'));
            Error('NOERR');
        end;
        Ended('gok');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_GoToRec_OK')]
    procedure M_List_GoToRec_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok gor=No r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_GoToRec_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_GoToRec_OK(var P: TestPage "LT OVH TList")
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
            Row.Get('K3'); R += ' gor=' + Format(P.GoToRecord(Row));
            Error('NOERR');
        end;
        Ended('gor');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_New_OK')]
    procedure M_List_New_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok new=ok r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_New_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_New_OK(var P: TestPage "LT OVH TList")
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
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_Upd_OK')]
    procedure M_List_Upd_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_Upd_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_Upd_OK(var P: TestPage "LT OVH TList")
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
            P.Upd.SetValue(5); R += ' upd=ok';
            Error('NOERR');
        end;
        Ended('upd');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_UpdS_OK')]
    procedure M_List_UpdS_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok upds!TestValidation[VE:UpdS M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_UpdS_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_UpdS_OK(var P: TestPage "LT OVH TList")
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
            P.UpdS.SetValue(5); R += ' upds=ok';
            Error('NOERR');
        end;
        Ended('upds');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_Act_OK')]
    procedure M_List_Act_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok act=ok r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_Act_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_Act_OK(var P: TestPage "LT OVH TList")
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
            P.Act.Invoke(); R += ' act=ok';
            Error('NOERR');
        end;
        Ended('act');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_ActUpd_OK')]
    procedure M_List_ActUpd_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok aupd=ok r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_ActUpd_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_ActUpd_OK(var P: TestPage "LT OVH TList")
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
            P.ActUpd.Invoke(); R += ' aupd=ok';
            Error('NOERR');
        end;
        Ended('aupd');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_Edit_OK')]
    procedure M_List_Edit_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok edit=ok r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_Edit_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_Edit_OK(var P: TestPage "LT OVH TList")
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
            P.Edit().Invoke(); R += ' edit=ok';
            Error('NOERR');
        end;
        Ended('edit');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_List_View_OK')]
    procedure M_List_View_OK()
    var
        Pg: Page "LT OVH TList";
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
        Done('oth=ok long=ok view=ok r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_List_View_OK');
    end;

    [ModalPageHandler]
    procedure H_M_List_View_OK(var P: TestPage "LT OVH TList")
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
            P.View().Invoke(); R += ' view=ok';
            Error('NOERR');
        end;
        Ended('view');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_ref_OK')]
    procedure M_Std_ref_OK()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok end=ok run=OK dbK2=||||||| rows=7 heads=2 h1=| log=MOD QOK C', 'M_Std_ref_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Std_ref_OK(var P: TestPage "LT OVH TStd")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_h_OK')]
    procedure M_Std_h_OK()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_h_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Std_h_OK(var P: TestPage "LT OVH TStd")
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
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_v_OK')]
    procedure M_Std_v_OK()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_v_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Std_v_OK(var P: TestPage "LT OVH TStd")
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
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_s_OK')]
    procedure M_Std_s_OK()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok next=No end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_s_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Std_s_OK(var P: TestPage "LT OVH TStd")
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
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_c_OK')]
    procedure M_Std_c_OK()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_c_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Std_c_OK(var P: TestPage "LT OVH TStd")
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
            P.Close(); R += ' c1=ok';
            Error('NOERR');
        end;
        Ended('c1');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_ref_Cancel')]
    procedure M_Std_ref_Cancel()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok end=ok run=Cancel dbK2=||||||| rows=7 heads=2 h1=| log=MOD QCancel C', 'M_Std_ref_Cancel');
    end;

    [ModalPageHandler]
    procedure H_M_Std_ref_Cancel(var P: TestPage "LT OVH TStd")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_h_Cancel')]
    procedure M_Std_h_Cancel()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_h_Cancel');
    end;

    [ModalPageHandler]
    procedure H_M_Std_h_Cancel(var P: TestPage "LT OVH TStd")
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
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_v_Cancel')]
    procedure M_Std_v_Cancel()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_v_Cancel');
    end;

    [ModalPageHandler]
    procedure H_M_Std_v_Cancel(var P: TestPage "LT OVH TStd")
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
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_s_Cancel')]
    procedure M_Std_s_Cancel()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok next=No end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_s_Cancel');
    end;

    [ModalPageHandler]
    procedure H_M_Std_s_Cancel(var P: TestPage "LT OVH TStd")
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
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_ref_Close')]
    procedure M_Std_ref_Close()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok end=ok run!TestCodeUnit[The RunModal procedure could not close the page 90922 as it has already been closed.] dbK2=||||||| rows=7 heads=2 h1=| log=MOD QCancel C', 'M_Std_ref_Close');
    end;

    [ModalPageHandler]
    procedure H_M_Std_ref_Close(var P: TestPage "LT OVH TStd")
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

    [Test]
    [HandlerFunctions('H_M_Std_h_Close')]
    procedure M_Std_h_Close()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok end!TestWrapped[LEN:12<=10 v=abcdefghijkl] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_h_Close');
    end;

    [ModalPageHandler]
    procedure H_M_Std_h_Close(var P: TestPage "LT OVH TStd")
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
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_v_Close')]
    procedure M_Std_v_Close()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] end=ok run!TestCodeUnit[The RunModal procedure could not close the page 90922 as it has already been closed.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_v_Close');
    end;

    [ModalPageHandler]
    procedure H_M_Std_v_Close(var P: TestPage "LT OVH TStd")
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
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_s_Close')]
    procedure M_Std_s_Close()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok next=No end=ok run!TestCodeUnit[The RunModal procedure could not close the page 90922 as it has already been closed.] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_s_Close');
    end;

    [ModalPageHandler]
    procedure H_M_Std_s_Close(var P: TestPage "LT OVH TStd")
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
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_ref_Open')]
    procedure M_Std_ref_Open()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok run=Cancel dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD QCancel C', 'M_Std_ref_Open');
    end;

    [ModalPageHandler]
    procedure H_M_Std_ref_Open(var P: TestPage "LT OVH TStd")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_h_Open')]
    procedure M_Std_h_Open()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok run!TestWrapped[LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_h_Open');
    end;

    [ModalPageHandler]
    procedure H_M_Std_h_Open(var P: TestPage "LT OVH TStd")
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
    end;

    [Test]
    [HandlerFunctions('H_M_Std_v_Open')]
    procedure M_Std_v_Open()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_v_Open');
    end;

    [ModalPageHandler]
    procedure H_M_Std_v_Open(var P: TestPage "LT OVH TStd")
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
    end;

    [Test]
    [HandlerFunctions('H_M_Std_s_Open')]
    procedure M_Std_s_Open()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok next=No run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_s_Open');
    end;

    [ModalPageHandler]
    procedure H_M_Std_s_Open(var P: TestPage "LT OVH TStd")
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
    end;

    [Test]
    [HandlerFunctions('H_M_Std_c_Open')]
    procedure M_Std_c_Open()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok c1!TestWrapped[LEN:12<=10 v=abcdefghijkl] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_c_Open');
    end;

    [ModalPageHandler]
    procedure H_M_Std_c_Open(var P: TestPage "LT OVH TStd")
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
            P.Close(); R += ' c1=ok';
            Error('NOERR');
        end;
        Ended('c1');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_First_OK')]
    procedure M_Std_First_OK()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok first=Yes r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_First_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Std_First_OK(var P: TestPage "LT OVH TStd")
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
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_Prev_OK')]
    procedure M_Std_Prev_OK()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok prev=No r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_Prev_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Std_Prev_OK(var P: TestPage "LT OVH TStd")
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
            R += ' prev=' + Format(P.Previous());
            Error('NOERR');
        end;
        Ended('prev');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_Last_OK')]
    procedure M_Std_Last_OK()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok last=Yes r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_Last_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Std_Last_OK(var P: TestPage "LT OVH TStd")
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
            R += ' last=' + Format(P.Last());
            Error('NOERR');
        end;
        Ended('last');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_GoToKey_OK')]
    procedure M_Std_GoToKey_OK()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok gok=No r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_GoToKey_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Std_GoToKey_OK(var P: TestPage "LT OVH TStd")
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
            R += ' gok=' + Format(P.GoToKey('K3'));
            Error('NOERR');
        end;
        Ended('gok');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_GoToRec_OK')]
    procedure M_Std_GoToRec_OK()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok gor=No r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_GoToRec_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Std_GoToRec_OK(var P: TestPage "LT OVH TStd")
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
            Row.Get('K3'); R += ' gor=' + Format(P.GoToRecord(Row));
            Error('NOERR');
        end;
        Ended('gor');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_New_OK')]
    procedure M_Std_New_OK()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok new=ok r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_New_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Std_New_OK(var P: TestPage "LT OVH TStd")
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
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_Upd_OK')]
    procedure M_Std_Upd_OK()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok upd!TestValidation[VE:Upd M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_Upd_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Std_Upd_OK(var P: TestPage "LT OVH TStd")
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
            P.Upd.SetValue(5); R += ' upd=ok';
            Error('NOERR');
        end;
        Ended('upd');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Std_UpdS_OK')]
    procedure M_Std_UpdS_OK()
    var
        Pg: Page "LT OVH TStd";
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
        Done('oth=ok long=ok upds!TestValidation[VE:UpdS M=''LEN:12<=10 v=abcdefghijkl''] r=K2|abcdefghijkl|oth end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Std_UpdS_OK');
    end;

    [ModalPageHandler]
    procedure H_M_Std_UpdS_OK(var P: TestPage "LT OVH TStd")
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
            P.UpdS.SetValue(5); R += ' upds=ok';
            Error('NOERR');
        end;
        Ended('upds');
        asserterror
        begin
            R += ' r=' + P."No.".Value() + '|' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Conf_ref_Yes')]
    procedure M_Conf_ref_Yes()
    var
        Pg: Page "LT OVH TConf";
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
        Done('oth=ok end=ok run=Yes dbK2=||||||| rows=7 heads=2 h1=| log=MOD QYes C', 'M_Conf_ref_Yes');
    end;

    [ModalPageHandler]
    procedure H_M_Conf_ref_Yes(var P: TestPage "LT OVH TConf")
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
    [HandlerFunctions('H_M_Conf_h_Yes')]
    procedure M_Conf_h_Yes()
    var
        Pg: Page "LT OVH TConf";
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
        Done('oth=ok long=ok end=ok run!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Conf_h_Yes');
    end;

    [ModalPageHandler]
    procedure H_M_Conf_h_Yes(var P: TestPage "LT OVH TConf")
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
            P.Yes().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Conf_v_Yes')]
    procedure M_Conf_v_Yes()
    var
        Pg: Page "LT OVH TConf";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] end=ok run!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Conf_v_Yes');
    end;

    [ModalPageHandler]
    procedure H_M_Conf_v_Yes(var P: TestPage "LT OVH TConf")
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
            P.Yes().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Conf_c_Yes')]
    procedure M_Conf_c_Yes()
    var
        Pg: Page "LT OVH TConf";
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
        Done('oth=ok long=ok c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] end!TestPageNotOpened[The TestPage is not open.] run=Cancel dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Conf_c_Yes');
    end;

    [ModalPageHandler]
    procedure H_M_Conf_c_Yes(var P: TestPage "LT OVH TConf")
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
            P.Close(); R += ' c1=ok';
            Error('NOERR');
        end;
        Ended('c1');
        asserterror
        begin
            P.Yes().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Conf_ref_No')]
    procedure M_Conf_ref_No()
    var
        Pg: Page "LT OVH TConf";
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
        Done('oth=ok end=ok run=No dbK2=||||||| rows=7 heads=2 h1=| log=MOD QNo C', 'M_Conf_ref_No');
    end;

    [ModalPageHandler]
    procedure H_M_Conf_ref_No(var P: TestPage "LT OVH TConf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.No().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Conf_h_No')]
    procedure M_Conf_h_No()
    var
        Pg: Page "LT OVH TConf";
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
        Done('oth=ok long=ok end!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] run=No dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Conf_h_No');
    end;

    [ModalPageHandler]
    procedure H_M_Conf_h_No(var P: TestPage "LT OVH TConf")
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
            P.No().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Conf_v_No')]
    procedure M_Conf_v_No()
    var
        Pg: Page "LT OVH TConf";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] end!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] run=No dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Conf_v_No');
    end;

    [ModalPageHandler]
    procedure H_M_Conf_v_No(var P: TestPage "LT OVH TConf")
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
            P.No().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Conf_ref_Close')]
    procedure M_Conf_ref_Close()
    var
        Pg: Page "LT OVH TConf";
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
        Done('oth=ok end=ok run!TestCodeUnit[The RunModal procedure could not close the page 90923 as it has already been closed.] dbK2=||||||| rows=7 heads=2 h1=| log=QCancel C', 'M_Conf_ref_Close');
    end;

    [ModalPageHandler]
    procedure H_M_Conf_ref_Close(var P: TestPage "LT OVH TConf")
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

    [Test]
    [HandlerFunctions('H_M_Conf_h_Close')]
    procedure M_Conf_h_Close()
    var
        Pg: Page "LT OVH TConf";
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
        Done('oth=ok long=ok end!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] run=Cancel dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Conf_h_Close');
    end;

    [ModalPageHandler]
    procedure H_M_Conf_h_Close(var P: TestPage "LT OVH TConf")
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
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Conf_v_Close')]
    procedure M_Conf_v_Close()
    var
        Pg: Page "LT OVH TConf";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] end!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] run=Cancel dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Conf_v_Close');
    end;

    [ModalPageHandler]
    procedure H_M_Conf_v_Close(var P: TestPage "LT OVH TConf")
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
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_Conf_ref_Open')]
    procedure M_Conf_ref_Open()
    var
        Pg: Page "LT OVH TConf";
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
        Done('oth=ok run=Cancel dbK2=||||||| rows=7 heads=2 h1=| log=QCancel C', 'M_Conf_ref_Open');
    end;

    [ModalPageHandler]
    procedure H_M_Conf_ref_Open(var P: TestPage "LT OVH TConf")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
    end;

    [Test]
    [HandlerFunctions('H_M_Conf_h_Open')]
    procedure M_Conf_h_Open()
    var
        Pg: Page "LT OVH TConf";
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
        Done('oth=ok long=ok run!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Conf_h_Open');
    end;

    [ModalPageHandler]
    procedure H_M_Conf_h_Open(var P: TestPage "LT OVH TConf")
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
    end;

    [Test]
    [HandlerFunctions('H_M_Conf_v_Open')]
    procedure M_Conf_v_Open()
    var
        Pg: Page "LT OVH TConf";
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
        Done('oth=ok long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] run!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Conf_v_Open');
    end;

    [ModalPageHandler]
    procedure H_M_Conf_v_Open(var P: TestPage "LT OVH TConf")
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
    end;

    [Test]
    [HandlerFunctions('H_M_Conf_c_Open')]
    procedure M_Conf_c_Open()
    var
        Pg: Page "LT OVH TConf";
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
        Done('oth=ok long=ok c1!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] run=Cancel dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_Conf_c_Open');
    end;

    [ModalPageHandler]
    procedure H_M_Conf_c_Open(var P: TestPage "LT OVH TConf")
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
            P.Close(); R += ' c1=ok';
            Error('NOERR');
        end;
        Ended('c1');
    end;

    [Test]
    [HandlerFunctions('H_M_NS_h_OK')]
    procedure M_NS_h_OK()
    var
        Pg: Page "LT OVH NoSrc";
        A: Action;
    begin
        Seed();
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('pgo=Yes long=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_NS_h_OK');
    end;

    [ModalPageHandler]
    procedure H_M_NS_h_OK(var P: TestPage "LT OVH NoSrc")
    begin
        asserterror
        begin
            R += ' pgo=' + Format(P.Lines.GoToKey('K2'));
            Error('NOERR');
        end;
        Ended('pgo');
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_NS_h_Cancel')]
    procedure M_NS_h_Cancel()
    var
        Pg: Page "LT OVH NoSrc";
        A: Action;
    begin
        Seed();
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('pgo=Yes long=ok end!TestActionNotFound[The built-in action = Cancel is not found on the page.] run!TestWrapped[LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_NS_h_Cancel');
    end;

    [ModalPageHandler]
    procedure H_M_NS_h_Cancel(var P: TestPage "LT OVH NoSrc")
    begin
        asserterror
        begin
            R += ' pgo=' + Format(P.Lines.GoToKey('K2'));
            Error('NOERR');
        end;
        Ended('pgo');
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_NS_h_Close')]
    procedure M_NS_h_Close()
    var
        Pg: Page "LT OVH NoSrc";
        A: Action;
    begin
        Seed();
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('pgo=Yes long=ok end!TestWrapped[LEN:12<=10 v=abcdefghijkl] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_NS_h_Close');
    end;

    [ModalPageHandler]
    procedure H_M_NS_h_Close(var P: TestPage "LT OVH NoSrc")
    begin
        asserterror
        begin
            R += ' pgo=' + Format(P.Lines.GoToKey('K2'));
            Error('NOERR');
        end;
        Ended('pgo');
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_M_NS_h_Open')]
    procedure M_NS_h_Open()
    var
        Pg: Page "LT OVH NoSrc";
        A: Action;
    begin
        Seed();
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('pgo=Yes long=ok run!TestWrapped[LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'M_NS_h_Open');
    end;

    [ModalPageHandler]
    procedure H_M_NS_h_Open(var P: TestPage "LT OVH NoSrc")
    begin
        asserterror
        begin
            R += ' pgo=' + Format(P.Lines.GoToKey('K2'));
            Error('NOERR');
        end;
        Ended('pgo');
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
    end;
}
