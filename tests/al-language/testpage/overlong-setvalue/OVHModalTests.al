// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: Assert (own objects 90900 - 90914, declared in HeldOverlongObjects.al)
// Probe: al-runner issue 11383: what a TestPage does with an entry that is too long for its field and that nothing
//   validates at SetValue (the entry is held until the row is saved): on modal and request pages. Written against BC 28.5; 27 and 29 by the corpus CI.
// Each test asserts one string: the steps with their answers or errors, what the controls read, the rows, the trigger log.
codeunit 90904 "LT OVH Modal Tests"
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
    [HandlerFunctions('H_G_Card_OK')]
    procedure G_Card_OK()
    var
        Pg: Page "LT OVH Card";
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
        Done('oth=ok long=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Card_OK');
    end;

    [ModalPageHandler]
    procedure H_G_Card_OK(var P: TestPage "LT OVH Card")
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
    [HandlerFunctions('H_G_Card_Close')]
    procedure G_Card_Close()
    var
        Pg: Page "LT OVH Card";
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
        Done('oth=ok long=ok end!TestWrapped[LEN:12<=10 v=abcdefghijkl] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Card_Close');
    end;

    [ModalPageHandler]
    procedure H_G_Card_Close(var P: TestPage "LT OVH Card")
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
    [HandlerFunctions('H_G_Card_Open')]
    procedure G_Card_Open()
    var
        Pg: Page "LT OVH Card";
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
        Done('oth=ok long=ok run!TestWrapped[LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Card_Open');
    end;

    [ModalPageHandler]
    procedure H_G_Card_Open(var P: TestPage "LT OVH Card")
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
    [HandlerFunctions('H_G_CardLookup_OK')]
    procedure G_CardLookup_OK()
    var
        Pg: Page "LT OVH Card";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        Pg.LookupMode(true);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_CardLookup_OK');
    end;

    [ModalPageHandler]
    procedure H_G_CardLookup_OK(var P: TestPage "LT OVH Card")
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
    [HandlerFunctions('H_G_CardLookup_Cancel')]
    procedure G_CardLookup_Cancel()
    var
        Pg: Page "LT OVH Card";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        Pg.LookupMode(true);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok end=ok run=LookupCancel dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_CardLookup_Cancel');
    end;

    [ModalPageHandler]
    procedure H_G_CardLookup_Cancel(var P: TestPage "LT OVH Card")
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
    [HandlerFunctions('H_G_CardLookup_Close')]
    procedure G_CardLookup_Close()
    var
        Pg: Page "LT OVH Card";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        Pg.LookupMode(true);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok end!TestWrapped[LEN:12<=10 v=abcdefghijkl] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_CardLookup_Close');
    end;

    [ModalPageHandler]
    procedure H_G_CardLookup_Close(var P: TestPage "LT OVH Card")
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
    [HandlerFunctions('H_G_CardLookup_Open')]
    procedure G_CardLookup_Open()
    var
        Pg: Page "LT OVH Card";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        Pg.LookupMode(true);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok run!TestWrapped[LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_CardLookup_Open');
    end;

    [ModalPageHandler]
    procedure H_G_CardLookup_Open(var P: TestPage "LT OVH Card")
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
    [HandlerFunctions('H_G_List_OK')]
    procedure G_List_OK()
    var
        Pg: Page "LT OVH List";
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
        Done('oth=ok long=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_List_OK');
    end;

    [ModalPageHandler]
    procedure H_G_List_OK(var P: TestPage "LT OVH List")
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
    [HandlerFunctions('H_G_List_Cancel')]
    procedure G_List_Cancel()
    var
        Pg: Page "LT OVH List";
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
        Done('oth=ok long=ok end!TestActionNotFound[The built-in action = Cancel is not found on the page.] run!TestWrapped[LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_List_Cancel');
    end;

    [ModalPageHandler]
    procedure H_G_List_Cancel(var P: TestPage "LT OVH List")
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
    [HandlerFunctions('H_G_List_Close')]
    procedure G_List_Close()
    var
        Pg: Page "LT OVH List";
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
        Done('oth=ok long=ok end!TestWrapped[LEN:12<=10 v=abcdefghijkl] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_List_Close');
    end;

    [ModalPageHandler]
    procedure H_G_List_Close(var P: TestPage "LT OVH List")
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
    [HandlerFunctions('H_G_List_Open')]
    procedure G_List_Open()
    var
        Pg: Page "LT OVH List";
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
        Done('oth=ok long=ok run!TestWrapped[LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_List_Open');
    end;

    [ModalPageHandler]
    procedure H_G_List_Open(var P: TestPage "LT OVH List")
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
    [HandlerFunctions('H_G_ListLookup_OK')]
    procedure G_ListLookup_OK()
    var
        Pg: Page "LT OVH List";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        Pg.LookupMode(true);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_ListLookup_OK');
    end;

    [ModalPageHandler]
    procedure H_G_ListLookup_OK(var P: TestPage "LT OVH List")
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
    [HandlerFunctions('H_G_ListLookup_Cancel')]
    procedure G_ListLookup_Cancel()
    var
        Pg: Page "LT OVH List";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        Pg.LookupMode(true);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok end=ok run=LookupCancel dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_ListLookup_Cancel');
    end;

    [ModalPageHandler]
    procedure H_G_ListLookup_Cancel(var P: TestPage "LT OVH List")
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
    [HandlerFunctions('H_G_ListLookup_Open')]
    procedure G_ListLookup_Open()
    var
        Pg: Page "LT OVH List";
        A: Action;
    begin
        Seed();
        Row.Get('K2');
        Pg.SetRecord(Row);
        Pg.LookupMode(true);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('oth=ok long=ok run!TestWrapped[LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_ListLookup_Open');
    end;

    [ModalPageHandler]
    procedure H_G_ListLookup_Open(var P: TestPage "LT OVH List")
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
    [HandlerFunctions('H_G_Std_OK')]
    procedure G_Std_OK()
    var
        Pg: Page "LT OVH Std";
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
        Done('oth=ok long=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Std_OK');
    end;

    [ModalPageHandler]
    procedure H_G_Std_OK(var P: TestPage "LT OVH Std")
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
    [HandlerFunctions('H_G_Std_Cancel')]
    procedure G_Std_Cancel()
    var
        Pg: Page "LT OVH Std";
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
        Done('oth=ok long=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Std_Cancel');
    end;

    [ModalPageHandler]
    procedure H_G_Std_Cancel(var P: TestPage "LT OVH Std")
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
    [HandlerFunctions('H_G_Std_Close')]
    procedure G_Std_Close()
    var
        Pg: Page "LT OVH Std";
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
        Done('oth=ok long=ok end!TestWrapped[LEN:12<=10 v=abcdefghijkl] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Std_Close');
    end;

    [ModalPageHandler]
    procedure H_G_Std_Close(var P: TestPage "LT OVH Std")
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
    [HandlerFunctions('H_G_Std_Open')]
    procedure G_Std_Open()
    var
        Pg: Page "LT OVH Std";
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
        Done('oth=ok long=ok run!TestWrapped[LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Std_Open');
    end;

    [ModalPageHandler]
    procedure H_G_Std_Open(var P: TestPage "LT OVH Std")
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
    [HandlerFunctions('H_G_Conf_Yes')]
    procedure G_Conf_Yes()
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
        Done('oth=ok long=ok end=ok run!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Conf_Yes');
    end;

    [ModalPageHandler]
    procedure H_G_Conf_Yes(var P: TestPage "LT OVH Conf")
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
    [HandlerFunctions('H_G_Conf_No')]
    procedure G_Conf_No()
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
        Done('oth=ok long=ok end!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] run=No dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Conf_No');
    end;

    [ModalPageHandler]
    procedure H_G_Conf_No(var P: TestPage "LT OVH Conf")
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
    [HandlerFunctions('H_G_Conf_Close')]
    procedure G_Conf_Close()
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
        Done('oth=ok long=ok end!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] run=Cancel dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Conf_Close');
    end;

    [ModalPageHandler]
    procedure H_G_Conf_Close(var P: TestPage "LT OVH Conf")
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
    [HandlerFunctions('H_G_Conf_Open')]
    procedure G_Conf_Open()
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
        Done('oth=ok long=ok run!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Conf_Open');
    end;

    [ModalPageHandler]
    procedure H_G_Conf_Open(var P: TestPage "LT OVH Conf")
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
    [HandlerFunctions('H_G_Card_LongValid_OK')]
    procedure G_Card_LongValid_OK()
    var
        Pg: Page "LT OVH Card";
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
        Done('long=ok oth=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Card_LongValid_OK');
    end;

    [ModalPageHandler]
    procedure H_G_Card_LongValid_OK(var P: TestPage "LT OVH Card")
    begin
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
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
    [HandlerFunctions('H_G_Card_ValidOnly_OK')]
    procedure G_Card_ValidOnly_OK()
    var
        Pg: Page "LT OVH Card";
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
        Done('oth=ok end=ok run=OK dbK2=||||||| rows=7 heads=2 h1=| log=MOD', 'G_Card_ValidOnly_OK');
    end;

    [ModalPageHandler]
    procedure H_G_Card_ValidOnly_OK(var P: TestPage "LT OVH Card")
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
    [HandlerFunctions('H_G_Card_ValidOnly_Open')]
    procedure G_Card_ValidOnly_Open()
    var
        Pg: Page "LT OVH Card";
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
        Done('oth=ok run=OK dbK2=|oth|||||| rows=7 heads=2 h1=| log=MOD', 'G_Card_ValidOnly_Open');
    end;

    [ModalPageHandler]
    procedure H_G_Card_ValidOnly_Open(var P: TestPage "LT OVH Card")
    begin
        asserterror
        begin
            P.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
    end;

    [Test]
    [HandlerFunctions('H_G_Std_ValidOnly_Cancel')]
    procedure G_Std_ValidOnly_Cancel()
    var
        Pg: Page "LT OVH Std";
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
        Done('oth=ok end=ok run=Cancel dbK2=||||||| rows=7 heads=2 h1=| log=MOD', 'G_Std_ValidOnly_Cancel');
    end;

    [ModalPageHandler]
    procedure H_G_Std_ValidOnly_Cancel(var P: TestPage "LT OVH Std")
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
    [HandlerFunctions('H_G_Card_Next_OK')]
    procedure G_Card_Next_OK()
    var
        Pg: Page "LT OVH Card";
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
        Done('long=ok next=No end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Card_Next_OK');
    end;

    [ModalPageHandler]
    procedure H_G_Card_Next_OK(var P: TestPage "LT OVH Card")
    begin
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
    [HandlerFunctions('H_G_Std_Int_Cancel')]
    procedure G_Std_Int_Cancel()
    var
        Pg: Page "LT OVH Std";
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
        Done('int=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Std_Int_Cancel');
    end;

    [ModalPageHandler]
    procedure H_G_Std_Int_Cancel(var P: TestPage "LT OVH Std")
    begin
        asserterror
        begin
            P.Shrt.SetValue(12345); R += ' int=ok';
            Error('NOERR');
        end;
        Ended('int');
        asserterror
        begin
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_G_Card_Two_OK')]
    procedure G_Card_Two_OK()
    var
        Pg: Page "LT OVH Card";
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
        Done('long=ok m=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Card_Two_OK');
    end;

    [ModalPageHandler]
    procedure H_G_Card_Two_OK(var P: TestPage "LT OVH Card")
    begin
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Error('NOERR');
        end;
        Ended('m');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_G_Card_Int_OK')]
    procedure G_Card_Int_OK()
    var
        Pg: Page "LT OVH Card";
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
        Done('int=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Card_Int_OK');
    end;

    [ModalPageHandler]
    procedure H_G_Card_Int_OK(var P: TestPage "LT OVH Card")
    begin
        asserterror
        begin
            P.Shrt.SetValue(12345); R += ' int=ok';
            Error('NOERR');
        end;
        Ended('int');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_G_Host_Part_OK')]
    procedure G_Host_Part_OK()
    var
        Pg: Page "LT OVH Host";
        A: Action;
    begin
        Seed();
        Head.Get('H1');
        Pg.SetRecord(Head);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('pgo=Yes oth=ok long=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Host_Part_OK');
    end;

    [ModalPageHandler]
    procedure H_G_Host_Part_OK(var P: TestPage "LT OVH Host")
    begin
        asserterror
        begin
            R += ' pgo=' + Format(P.Lines.GoToKey('K2'));
            Error('NOERR');
        end;
        Ended('pgo');
        asserterror
        begin
            P.Lines.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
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
    [HandlerFunctions('H_G_Card_Two_Open')]
    procedure G_Card_Two_Open()
    var
        Pg: Page "LT OVH Card";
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
        Done('long=ok m=ok run!TestWrapped[LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Card_Two_Open');
    end;

    [ModalPageHandler]
    procedure H_G_Card_Two_Open(var P: TestPage "LT OVH Card")
    begin
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Error('NOERR');
        end;
        Ended('m');
    end;

    [Test]
    [HandlerFunctions('H_G_Card_Int_Open')]
    procedure G_Card_Int_Open()
    var
        Pg: Page "LT OVH Card";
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
        Done('int=ok run!TestWrapped[LEN:5<=2 v=12345] dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Card_Int_Open');
    end;

    [ModalPageHandler]
    procedure H_G_Card_Int_Open(var P: TestPage "LT OVH Card")
    begin
        asserterror
        begin
            P.Shrt.SetValue(12345); R += ' int=ok';
            Error('NOERR');
        end;
        Ended('int');
    end;

    [Test]
    [HandlerFunctions('H_G_Host_Part_Open')]
    procedure G_Host_Part_Open()
    var
        Pg: Page "LT OVH Host";
        A: Action;
    begin
        Seed();
        Head.Get('H1');
        Pg.SetRecord(Head);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('pgo=Yes oth=ok long=ok run!TestWrapped[LEN:12<=10 v=abcdefghijkl] dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Host_Part_Open');
    end;

    [ModalPageHandler]
    procedure H_G_Host_Part_Open(var P: TestPage "LT OVH Host")
    begin
        asserterror
        begin
            R += ' pgo=' + Format(P.Lines.GoToKey('K2'));
            Error('NOERR');
        end;
        Ended('pgo');
        asserterror
        begin
            P.Lines.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
    end;

    [Test]
    [HandlerFunctions('H_G_Card_Two_Close')]
    procedure G_Card_Two_Close()
    var
        Pg: Page "LT OVH Card";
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
        Done('long=ok m=ok end!TestWrapped[LEN:12<=10 v=abcdefghijkl] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Card_Two_Close');
    end;

    [ModalPageHandler]
    procedure H_G_Card_Two_Close(var P: TestPage "LT OVH Card")
    begin
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Error('NOERR');
        end;
        Ended('m');
        asserterror
        begin
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_G_Card_Int_Close')]
    procedure G_Card_Int_Close()
    var
        Pg: Page "LT OVH Card";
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
        Done('int=ok end!TestWrapped[LEN:5<=2 v=12345] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Card_Int_Close');
    end;

    [ModalPageHandler]
    procedure H_G_Card_Int_Close(var P: TestPage "LT OVH Card")
    begin
        asserterror
        begin
            P.Shrt.SetValue(12345); R += ' int=ok';
            Error('NOERR');
        end;
        Ended('int');
        asserterror
        begin
            P.Close(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_G_Host_Part_Close')]
    procedure G_Host_Part_Close()
    var
        Pg: Page "LT OVH Host";
        A: Action;
    begin
        Seed();
        Head.Get('H1');
        Pg.SetRecord(Head);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('pgo=Yes oth=ok long=ok end!TestWrapped[LEN:12<=10 v=abcdefghijkl] run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Host_Part_Close');
    end;

    [ModalPageHandler]
    procedure H_G_Host_Part_Close(var P: TestPage "LT OVH Host")
    begin
        asserterror
        begin
            R += ' pgo=' + Format(P.Lines.GoToKey('K2'));
            Error('NOERR');
        end;
        Ended('pgo');
        asserterror
        begin
            P.Lines.Other.SetValue('oth'); R += ' oth=ok';
            Error('NOERR');
        end;
        Ended('oth');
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
    [HandlerFunctions('H_G_Host_HostPart_OK')]
    procedure G_Host_HostPart_OK()
    var
        Pg: Page "LT OVH Host";
        A: Action;
    begin
        Seed();
        Head.Get('H1');
        Pg.SetRecord(Head);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('pgo=Yes hlong=ok long=ok end=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Host_HostPart_OK');
    end;

    [ModalPageHandler]
    procedure H_G_Host_HostPart_OK(var P: TestPage "LT OVH Host")
    begin
        asserterror
        begin
            R += ' pgo=' + Format(P.Lines.GoToKey('K2'));
            Error('NOERR');
        end;
        Ended('pgo');
        asserterror
        begin
            P.Note.SetValue('mnopqrstuvwx'); R += ' hlong=ok';
            Error('NOERR');
        end;
        Ended('hlong');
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
    [HandlerFunctions('H_G_Host_HostPart_Open')]
    procedure G_Host_HostPart_Open()
    var
        Pg: Page "LT OVH Host";
        A: Action;
    begin
        Seed();
        Head.Get('H1');
        Pg.SetRecord(Head);
        asserterror
        begin
            A := Pg.RunModal(); R += ' run=' + Format(A);
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('pgo=Yes hlong=ok long=ok run=None dbK2=||||||| rows=7 heads=2 h1=| log=', 'G_Host_HostPart_Open');
    end;

    [ModalPageHandler]
    procedure H_G_Host_HostPart_Open(var P: TestPage "LT OVH Host")
    begin
        asserterror
        begin
            R += ' pgo=' + Format(P.Lines.GoToKey('K2'));
            Error('NOERR');
        end;
        Ended('pgo');
        asserterror
        begin
            P.Note.SetValue('mnopqrstuvwx'); R += ' hlong=ok';
            Error('NOERR');
        end;
        Ended('hlong');
        asserterror
        begin
            P.Lines.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
    end;

    [Test]
    [HandlerFunctions('H_Q_Rep_OK')]
    procedure Q_Rep_OK()
    begin
        Seed();
        asserterror
        begin
            Report.Run(Report::"LT OVH Rep", true); R += ' run=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok r=abcdefghijkl| end!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] run=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'Q_Rep_OK');
    end;

    [RequestPageHandler]
    procedure H_Q_Rep_OK(var P: TestRequestPage "LT OVH Rep")
    begin
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P.Plain.Value() + '|' + P.Other.Value();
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
    [HandlerFunctions('H_Q_Rep_Cancel')]
    procedure Q_Rep_Cancel()
    begin
        Seed();
        asserterror
        begin
            Report.Run(Report::"LT OVH Rep", true); R += ' run=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok r=abcdefghijkl| end=ok run=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'Q_Rep_Cancel');
    end;

    [RequestPageHandler]
    procedure H_Q_Rep_Cancel(var P: TestRequestPage "LT OVH Rep")
    begin
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            R += ' r=' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_Q_Rep_Trig')]
    procedure Q_Rep_Trig()
    begin
        Seed();
        asserterror
        begin
            Report.Run(Report::"LT OVH Rep", true); R += ' run=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok trig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] r=abcdefghijkl| end=ok run=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'Q_Rep_Trig');
    end;

    [RequestPageHandler]
    procedure H_Q_Rep_Trig(var P: TestRequestPage "LT OVH Rep")
    begin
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
            R += ' r=' + P.Plain.Value() + '|' + P.Other.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_Q_Rep_Two')]
    procedure Q_Rep_Two()
    begin
        Seed();
        asserterror
        begin
            Report.Run(Report::"LT OVH Rep", true); R += ' run=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('long=ok m=ok r=abcdefghijkl|mnopqrstuvwx end!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=abcdefghijkl] run=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'Q_Rep_Two');
    end;

    [RequestPageHandler]
    procedure H_Q_Rep_Two(var P: TestRequestPage "LT OVH Rep")
    begin
        asserterror
        begin
            P.Plain.SetValue('abcdefghijkl'); R += ' long=ok';
            Error('NOERR');
        end;
        Ended('long');
        asserterror
        begin
            P.Other.SetValue('mnopqrstuvwx'); R += ' m=ok';
            Error('NOERR');
        end;
        Ended('m');
        asserterror
        begin
            R += ' r=' + P.Plain.Value() + '|' + P.Other.Value();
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
    [HandlerFunctions('H_Q_Rep_Int')]
    procedure Q_Rep_Int()
    begin
        Seed();
        asserterror
        begin
            Report.Run(Report::"LT OVH Rep", true); R += ' run=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('int=ok end!TestWrapped[One or more errors occurred while closing the page.\\LEN:5<=2 v=12345] run=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'Q_Rep_Int');
    end;

    [RequestPageHandler]
    procedure H_Q_Rep_Int(var P: TestRequestPage "LT OVH Rep")
    begin
        asserterror
        begin
            P.Shrt.SetValue(12345); R += ' int=ok';
            Error('NOERR');
        end;
        Ended('int');
        asserterror
        begin
            P.OK().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_Q_Rep_LongTrig')]
    procedure Q_Rep_LongTrig()
    begin
        Seed();
        asserterror
        begin
            Report.Run(Report::"LT OVH Rep", true); R += ' run=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('ltrig!TestValidation[VE:Trig M=''LEN:12<=10 v=abcdefghijkl''] end=ok run=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'Q_Rep_LongTrig');
    end;

    [RequestPageHandler]
    procedure H_Q_Rep_LongTrig(var P: TestRequestPage "LT OVH Rep")
    begin
        asserterror
        begin
            P.Trig.SetValue('abcdefghijkl'); R += ' ltrig=ok';
            Error('NOERR');
        end;
        Ended('ltrig');
        asserterror
        begin
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_Q_Rep_Numr_Letters')]
    procedure Q_Rep_Numr_Letters()
    begin
        Seed();
        asserterror
        begin
            Report.Run(Report::"LT OVH Rep", true); R += ' run=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('num=ok r=abcdefghijkl end=ok run=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'Q_Rep_Numr_Letters');
    end;

    [RequestPageHandler]
    procedure H_Q_Rep_Numr_Letters(var P: TestRequestPage "LT OVH Rep")
    begin
        asserterror
        begin
            P.Numr.SetValue('abcdefghijkl'); R += ' num=ok';
            Error('NOERR');
        end;
        Ended('num');
        asserterror
        begin
            R += ' r=' + P.Numr.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_Q_Rep_NumrC_Letters')]
    procedure Q_Rep_NumrC_Letters()
    begin
        Seed();
        asserterror
        begin
            Report.Run(Report::"LT OVH Rep", true); R += ' run=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('num=ok r=ABCDEFGHIJKL end=ok run=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'Q_Rep_NumrC_Letters');
    end;

    [RequestPageHandler]
    procedure H_Q_Rep_NumrC_Letters(var P: TestRequestPage "LT OVH Rep")
    begin
        asserterror
        begin
            P.NumrC.SetValue('abcdefghijkl'); R += ' num=ok';
            Error('NOERR');
        end;
        Ended('num');
        asserterror
        begin
            R += ' r=' + P.NumrC.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;

    [Test]
    [HandlerFunctions('H_Q_Rep_Numr_Digits')]
    procedure Q_Rep_Numr_Digits()
    begin
        Seed();
        asserterror
        begin
            Report.Run(Report::"LT OVH Rep", true); R += ' run=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('num=ok r=123456789012 end!TestWrapped[One or more errors occurred while closing the page.\\LEN:12<=10 v=123456789012] run=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'Q_Rep_Numr_Digits');
    end;

    [RequestPageHandler]
    procedure H_Q_Rep_Numr_Digits(var P: TestRequestPage "LT OVH Rep")
    begin
        asserterror
        begin
            P.Numr.SetValue('123456789012'); R += ' num=ok';
            Error('NOERR');
        end;
        Ended('num');
        asserterror
        begin
            R += ' r=' + P.Numr.Value();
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
    [HandlerFunctions('H_Q_Rep_Numr_Dash')]
    procedure Q_Rep_Numr_Dash()
    begin
        Seed();
        asserterror
        begin
            Report.Run(Report::"LT OVH Rep", true); R += ' run=ok';
            Commit();
            Error('NOERR');
        end;
        Ended('run');
        R += ' dbK2=' + Db('K2'); R += ' ' + Counts();
        Done('num=ok r=12-34-56-789 end=ok run=ok dbK2=||||||| rows=7 heads=2 h1=| log=', 'Q_Rep_Numr_Dash');
    end;

    [RequestPageHandler]
    procedure H_Q_Rep_Numr_Dash(var P: TestRequestPage "LT OVH Rep")
    begin
        asserterror
        begin
            P.Numr.SetValue('12-34-56-789'); R += ' num=ok';
            Error('NOERR');
        end;
        Ended('num');
        asserterror
        begin
            R += ' r=' + P.Numr.Value();
            Error('NOERR');
        end;
        Ended('r');
        asserterror
        begin
            P.Cancel().Invoke(); R += ' end=ok';
            Error('NOERR');
        end;
        Ended('end');
    end;
}
