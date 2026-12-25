// al-runner issue 6924: which xRec a table procedure reads when operations nest on one record variable.
// Log: <tag> <reader>=xKey,xName,xInfo/RecKey. NEW = Rec before the outer operation, SET<d> = Rec at the nested
// call of depth d+1, NOW/AFT/HOP = Rec at the read. Readers: T trigger, P Rec.LogXRec(), C codeunit, E event,
// U Codeunit.Run, S table event subscriber, D SingleInstance, N static and M manual subscriber.
codeunit 89025 "LT XMX Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        S: Codeunit "LT XMX State";
        Assert: Codeunit Assert;

    [Test]
    procedure Nest_Val_Val_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VV', false, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Val_Own');
    end;

    [Test]
    procedure Nest_Val_Val_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VV', true, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=K1,SET1,41/K1 P=K1,SET1,41/K1 C=K1,SET1,41/K1 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Val_Cu');
    end;

    [Test]
    procedure Nest_Val_Ins_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VI', false, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=N1,SET1,41/N1 P=N1,SET1,41/N1 C=N1,SET1,41/N1 | ret1 T=K1,NEW,2/N1 P=K1,NEW,2/N1 C=K1,NEW,2/N1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Ins_Own');
    end;

    [Test]
    procedure Nest_Val_Ins_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VI', true, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=N1,SET1,41/N1 P=N1,SET1,41/N1 C=N1,SET1,41/N1 | ret1 T=K1,NEW,2/N1 P=K1,NEW,2/N1 C=K1,NEW,2/N1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Ins_Cu');
    end;

    [Test]
    procedure Nest_Val_Mod_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VM', false, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=M1,SET1,41/M1 P=M1,SET1,41/M1 C=M1,SET1,41/M1 | ret1 T=K1,NEW,2/M1 P=K1,NEW,2/M1 C=K1,NEW,2/M1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Mod_Own');
    end;

    [Test]
    procedure Nest_Val_Mod_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VM', true, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=M1,SET1,41/M1 P=M1,SET1,41/M1 C=M1,SET1,41/M1 | ret1 T=K1,NEW,2/M1 P=K1,NEW,2/M1 C=K1,NEW,2/M1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Mod_Cu');
    end;

    [Test]
    procedure Nest_Val_Del_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VD', false, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=D1,SET1,41/D1 P=D1,SET1,41/D1 C=D1,SET1,41/D1 | ret1 T=K1,NEW,2/D1 P=K1,NEW,2/D1 C=K1,NEW,2/D1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Del_Own');
    end;

    [Test]
    procedure Nest_Val_Del_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VD', true, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=D1,SET1,41/D1 P=D1,SET1,41/D1 C=D1,SET1,41/D1 | ret1 T=K1,NEW,2/D1 P=K1,NEW,2/D1 C=K1,NEW,2/D1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Del_Cu');
    end;

    [Test]
    procedure Nest_Val_Ren_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VN', false, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1 | ret1 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Ren_Own');
    end;

    [Test]
    procedure Nest_Val_Ren_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VN', true, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1 | ret1 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Ren_Cu');
    end;

    [Test]
    procedure Nest_Ins_Val_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9'; S.Setup('nest', 'IV', false, '', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in2 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ins_Val_Own');
    end;

    [Test]
    procedure Nest_Ins_Val_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9'; S.Setup('nest', 'IV', true, '', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in2 T=K9,SET1,41/K9 P=K9,SET1,41/K9 C=K9,SET1,41/K9 | ret1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ins_Val_Cu');
    end;

    [Test]
    procedure Nest_Ins_Ins_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9'; S.Setup('nest', 'II', false, '', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in2 T=N1,SET1,41/N1 P=N1,SET1,41/N1 C=N1,SET1,41/N1 | ret1 T=K9,NEW,2/N1 P=K9,NEW,2/N1 C=K9,NEW,2/N1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ins_Ins_Own');
    end;

    [Test]
    procedure Nest_Ins_Ins_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9'; S.Setup('nest', 'II', true, '', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in2 T=N1,SET1,41/N1 P=N1,SET1,41/N1 C=N1,SET1,41/N1 | ret1 T=K9,NEW,2/N1 P=K9,NEW,2/N1 C=K9,NEW,2/N1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ins_Ins_Cu');
    end;

    [Test]
    procedure Nest_Ins_Mod_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9'; S.Setup('nest', 'IM', false, '', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in2 T=M1,SET1,41/M1 P=M1,SET1,41/M1 C=M1,SET1,41/M1 | ret1 T=K9,NEW,2/M1 P=K9,NEW,2/M1 C=K9,NEW,2/M1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ins_Mod_Own');
    end;

    [Test]
    procedure Nest_Ins_Mod_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9'; S.Setup('nest', 'IM', true, '', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in2 T=M1,SET1,41/M1 P=M1,SET1,41/M1 C=M1,SET1,41/M1 | ret1 T=K9,NEW,2/M1 P=K9,NEW,2/M1 C=K9,NEW,2/M1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ins_Mod_Cu');
    end;

    [Test]
    procedure Nest_Ins_Del_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9'; S.Setup('nest', 'ID', false, '', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in2 T=D1,SET1,41/D1 P=D1,SET1,41/D1 C=D1,SET1,41/D1 | ret1 T=K9,NEW,2/D1 P=K9,NEW,2/D1 C=K9,NEW,2/D1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ins_Del_Own');
    end;

    [Test]
    procedure Nest_Ins_Del_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9'; S.Setup('nest', 'ID', true, '', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in2 T=D1,SET1,41/D1 P=D1,SET1,41/D1 C=D1,SET1,41/D1 | ret1 T=K9,NEW,2/D1 P=K9,NEW,2/D1 C=K9,NEW,2/D1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ins_Del_Cu');
    end;

    [Test]
    procedure Nest_Ins_Ren_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9'; S.Setup('nest', 'IN', false, '', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in2 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1 | ret1 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ins_Ren_Own');
    end;

    [Test]
    procedure Nest_Ins_Ren_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9'; S.Setup('nest', 'IN', true, '', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in2 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1 | ret1 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ins_Ren_Cu');
    end;

    [Test]
    procedure Nest_Mod_Val_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'MV', false, '', '');
        ClearLastError();
        asserterror begin
            R.Modify(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Mod_Val_Own');
    end;

    [Test]
    procedure Nest_Mod_Val_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'MV', true, '', '');
        ClearLastError();
        asserterror begin
            R.Modify(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=K1,SET1,41/K1 P=K1,SET1,41/K1 C=K1,SET1,41/K1 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Mod_Val_Cu');
    end;

    [Test]
    procedure Nest_Mod_Ins_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'MI', false, '', '');
        ClearLastError();
        asserterror begin
            R.Modify(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=N1,SET1,41/N1 P=N1,SET1,41/N1 C=N1,SET1,41/N1 | ret1 T=K1,NEW,2/N1 P=K1,NEW,2/N1 C=K1,NEW,2/N1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Mod_Ins_Own');
    end;

    [Test]
    procedure Nest_Mod_Ins_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'MI', true, '', '');
        ClearLastError();
        asserterror begin
            R.Modify(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=N1,SET1,41/N1 P=N1,SET1,41/N1 C=N1,SET1,41/N1 | ret1 T=K1,NEW,2/N1 P=K1,NEW,2/N1 C=K1,NEW,2/N1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Mod_Ins_Cu');
    end;

    [Test]
    procedure Nest_Mod_Mod_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'MM', false, '', '');
        ClearLastError();
        asserterror begin
            R.Modify(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=M1,SET1,41/M1 P=M1,SET1,41/M1 C=M1,SET1,41/M1 | ret1 T=K1,NEW,2/M1 P=K1,NEW,2/M1 C=K1,NEW,2/M1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Mod_Mod_Own');
    end;

    [Test]
    procedure Nest_Mod_Mod_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'MM', true, '', '');
        ClearLastError();
        asserterror begin
            R.Modify(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=M1,SET1,41/M1 P=M1,SET1,41/M1 C=M1,SET1,41/M1 | ret1 T=K1,NEW,2/M1 P=K1,NEW,2/M1 C=K1,NEW,2/M1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Mod_Mod_Cu');
    end;

    [Test]
    procedure Nest_Mod_Del_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'MD', false, '', '');
        ClearLastError();
        asserterror begin
            R.Modify(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=D1,SET1,41/D1 P=D1,SET1,41/D1 C=D1,SET1,41/D1 | ret1 T=K1,NEW,2/D1 P=K1,NEW,2/D1 C=K1,NEW,2/D1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Mod_Del_Own');
    end;

    [Test]
    procedure Nest_Mod_Del_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'MD', true, '', '');
        ClearLastError();
        asserterror begin
            R.Modify(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=D1,SET1,41/D1 P=D1,SET1,41/D1 C=D1,SET1,41/D1 | ret1 T=K1,NEW,2/D1 P=K1,NEW,2/D1 C=K1,NEW,2/D1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Mod_Del_Cu');
    end;

    [Test]
    procedure Nest_Mod_Ren_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'MN', false, '', '');
        ClearLastError();
        asserterror begin
            R.Modify(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1 | ret1 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Mod_Ren_Own');
    end;

    [Test]
    procedure Nest_Mod_Ren_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'MN', true, '', '');
        ClearLastError();
        asserterror begin
            R.Modify(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1 | ret1 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Mod_Ren_Cu');
    end;

    [Test]
    procedure Nest_Del_Val_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'DV', false, '', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Del_Val_Own');
    end;

    [Test]
    procedure Nest_Del_Val_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'DV', true, '', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=K1,SET1,41/K1 P=K1,SET1,41/K1 C=K1,SET1,41/K1 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Del_Val_Cu');
    end;

    [Test]
    procedure Nest_Del_Ins_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'DI', false, '', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=N1,SET1,41/N1 P=N1,SET1,41/N1 C=N1,SET1,41/N1 | ret1 T=K1,NEW,2/N1 P=K1,NEW,2/N1 C=K1,NEW,2/N1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Del_Ins_Own');
    end;

    [Test]
    procedure Nest_Del_Ins_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'DI', true, '', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=N1,SET1,41/N1 P=N1,SET1,41/N1 C=N1,SET1,41/N1 | ret1 T=K1,NEW,2/N1 P=K1,NEW,2/N1 C=K1,NEW,2/N1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Del_Ins_Cu');
    end;

    [Test]
    procedure Nest_Del_Mod_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'DM', false, '', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=M1,SET1,41/M1 P=M1,SET1,41/M1 C=M1,SET1,41/M1 | ret1 T=K1,NEW,2/M1 P=K1,NEW,2/M1 C=K1,NEW,2/M1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Del_Mod_Own');
    end;

    [Test]
    procedure Nest_Del_Mod_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'DM', true, '', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=M1,SET1,41/M1 P=M1,SET1,41/M1 C=M1,SET1,41/M1 | ret1 T=K1,NEW,2/M1 P=K1,NEW,2/M1 C=K1,NEW,2/M1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Del_Mod_Cu');
    end;

    [Test]
    procedure Nest_Del_Del_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'DD', false, '', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=D1,SET1,41/D1 P=D1,SET1,41/D1 C=D1,SET1,41/D1 | ret1 T=K1,NEW,2/D1 P=K1,NEW,2/D1 C=K1,NEW,2/D1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Del_Del_Own');
    end;

    [Test]
    procedure Nest_Del_Del_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'DD', true, '', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=D1,SET1,41/D1 P=D1,SET1,41/D1 C=D1,SET1,41/D1 | ret1 T=K1,NEW,2/D1 P=K1,NEW,2/D1 C=K1,NEW,2/D1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Del_Del_Cu');
    end;

    [Test]
    procedure Nest_Del_Ren_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'DN', false, '', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1 | ret1 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Del_Ren_Own');
    end;

    [Test]
    procedure Nest_Del_Ren_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'DN', true, '', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1 | ret1 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Del_Ren_Cu');
    end;

    [Test]
    procedure Nest_Ren_Val_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'NV', false, '', '');
        ClearLastError();
        asserterror begin
            R.Rename('K2');
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K2 P=K1,NEW,2/K2 C=K1,NEW,2/K2 | in2 T=K1,NEW,2/K2 P=K1,NEW,2/K2 C=K1,NEW,2/K2 | ret1 T=K1,NEW,2/K2 P=K1,NEW,2/K2 C=K1,NEW,2/K2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ren_Val_Own');
    end;

    [Test]
    procedure Nest_Ren_Val_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'NV', true, '', '');
        ClearLastError();
        asserterror begin
            R.Rename('K2');
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K2 P=K1,NEW,2/K2 C=K1,NEW,2/K2 | in2 T=K2,SET1,41/K2 P=K2,SET1,41/K2 C=K2,SET1,41/K2 | ret1 T=K1,NEW,2/K2 P=K1,NEW,2/K2 C=K1,NEW,2/K2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ren_Val_Cu');
    end;

    [Test]
    procedure Nest_Ren_Ins_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'NI', false, '', '');
        ClearLastError();
        asserterror begin
            R.Rename('K2');
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K2 P=K1,NEW,2/K2 C=K1,NEW,2/K2 | in2 T=N1,SET1,41/N1 P=N1,SET1,41/N1 C=N1,SET1,41/N1 | ret1 T=K1,NEW,2/N1 P=K1,NEW,2/N1 C=K1,NEW,2/N1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ren_Ins_Own');
    end;

    [Test]
    procedure Nest_Ren_Ins_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'NI', true, '', '');
        ClearLastError();
        asserterror begin
            R.Rename('K2');
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K2 P=K1,NEW,2/K2 C=K1,NEW,2/K2 | in2 T=N1,SET1,41/N1 P=N1,SET1,41/N1 C=N1,SET1,41/N1 | ret1 T=K1,NEW,2/N1 P=K1,NEW,2/N1 C=K1,NEW,2/N1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ren_Ins_Cu');
    end;

    [Test]
    procedure Nest_Ren_Mod_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'NM', false, '', '');
        ClearLastError();
        asserterror begin
            R.Rename('K2');
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K2 P=K1,NEW,2/K2 C=K1,NEW,2/K2 | in2 T=M1,SET1,41/M1 P=M1,SET1,41/M1 C=M1,SET1,41/M1 | ret1 T=K1,NEW,2/M1 P=K1,NEW,2/M1 C=K1,NEW,2/M1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ren_Mod_Own');
    end;

    [Test]
    procedure Nest_Ren_Mod_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'NM', true, '', '');
        ClearLastError();
        asserterror begin
            R.Rename('K2');
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K2 P=K1,NEW,2/K2 C=K1,NEW,2/K2 | in2 T=M1,SET1,41/M1 P=M1,SET1,41/M1 C=M1,SET1,41/M1 | ret1 T=K1,NEW,2/M1 P=K1,NEW,2/M1 C=K1,NEW,2/M1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ren_Mod_Cu');
    end;

    [Test]
    procedure Nest_Ren_Del_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'ND', false, '', '');
        ClearLastError();
        asserterror begin
            R.Rename('K2');
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K2 P=K1,NEW,2/K2 C=K1,NEW,2/K2 | in2 T=D1,SET1,41/D1 P=D1,SET1,41/D1 C=D1,SET1,41/D1 | ret1 T=K1,NEW,2/D1 P=K1,NEW,2/D1 C=K1,NEW,2/D1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ren_Del_Own');
    end;

    [Test]
    procedure Nest_Ren_Del_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'ND', true, '', '');
        ClearLastError();
        asserterror begin
            R.Rename('K2');
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K2 P=K1,NEW,2/K2 C=K1,NEW,2/K2 | in2 T=D1,SET1,41/D1 P=D1,SET1,41/D1 C=D1,SET1,41/D1 | ret1 T=K1,NEW,2/D1 P=K1,NEW,2/D1 C=K1,NEW,2/D1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ren_Del_Cu');
    end;

    [Test]
    procedure Nest_Ren_Ren_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'NN', false, '', '');
        ClearLastError();
        asserterror begin
            R.Rename('K2');
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K2 P=K1,NEW,2/K2 C=K1,NEW,2/K2 | in2 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1 | ret1 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ren_Ren_Own');
    end;

    [Test]
    procedure Nest_Ren_Ren_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'NN', true, '', '');
        ClearLastError();
        asserterror begin
            R.Rename('K2');
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K2 P=K1,NEW,2/K2 C=K1,NEW,2/K2 | in2 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1 | ret1 T=R1,SET1,41/Q1 P=R1,SET1,41/Q1 C=R1,SET1,41/Q1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ren_Ren_Cu');
    end;

    [Test]
    procedure Nest_Val_Val_Val_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VVV', false, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | pre2 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in3 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret2 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Val_Val_Own');
    end;

    [Test]
    procedure Nest_Val_Val_Val_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VVV', true, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | pre2 T=K1,SET1,41/K1 P=K1,SET1,41/K1 C=K1,SET1,41/K1 | in3 T=K1,SET2,42/K1 P=K1,SET2,42/K1 C=K1,SET2,42/K1 | ret2 T=K1,SET1,41/K1 P=K1,SET1,41/K1 C=K1,SET1,41/K1 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Val_Val_Cu');
    end;

    [Test]
    procedure Nest_Ins_Val_Val_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9'; S.Setup('nest', 'IVV', false, '', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | pre2 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in3 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret2 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ins_Val_Val_Own');
    end;

    [Test]
    procedure Nest_Ins_Val_Val_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9'; S.Setup('nest', 'IVV', true, '', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | pre2 T=K9,SET1,41/K9 P=K9,SET1,41/K9 C=K9,SET1,41/K9 | in3 T=K9,SET2,42/K9 P=K9,SET2,42/K9 C=K9,SET2,42/K9 | ret2 T=K9,SET1,41/K9 P=K9,SET1,41/K9 C=K9,SET1,41/K9 | ret1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ins_Val_Val_Cu');
    end;

    [Test]
    procedure Nest_Mod_Val_Del_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'MVD', false, '', '');
        ClearLastError();
        asserterror begin
            R.Modify(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | pre2 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in3 T=D2,SET2,42/D2 P=D2,SET2,42/D2 C=D2,SET2,42/D2 | ret2 T=K1,NEW,2/D2 P=K1,NEW,2/D2 C=K1,NEW,2/D2 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Mod_Val_Del_Own');
    end;

    [Test]
    procedure Nest_Mod_Val_Del_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'MVD', true, '', '');
        ClearLastError();
        asserterror begin
            R.Modify(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | pre2 T=K1,SET1,41/K1 P=K1,SET1,41/K1 C=K1,SET1,41/K1 | in3 T=D2,SET2,42/D2 P=D2,SET2,42/D2 C=D2,SET2,42/D2 | ret2 T=K1,SET1,41/D2 P=K1,SET1,41/D2 C=K1,SET1,41/D2 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Mod_Val_Del_Cu');
    end;

    [Test]
    procedure Nest_Val_Val_Val_Val_Val_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VVVVV', false, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | pre2 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | pre3 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | pre4 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in5 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret4 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret3 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret2 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Val_Val_Val_Val_Own');
    end;

    [Test]
    procedure Nest_Val_Val_Val_Val_Val_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VVVVV', true, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | pre2 T=K1,SET1,41/K1 P=K1,SET1,41/K1 C=K1,SET1,41/K1 | pre3 T=K1,SET2,42/K1 P=K1,SET2,42/K1 C=K1,SET2,42/K1 | pre4 T=K1,SET3,43/K1 P=K1,SET3,43/K1 C=K1,SET3,43/K1 | in5 T=K1,SET4,44/K1 P=K1,SET4,44/K1 C=K1,SET4,44/K1 | ret4 T=K1,SET3,43/K1 P=K1,SET3,43/K1 C=K1,SET3,43/K1 | ret3 T=K1,SET2,42/K1 P=K1,SET2,42/K1 C=K1,SET2,42/K1 | ret2 T=K1,SET1,41/K1 P=K1,SET1,41/K1 C=K1,SET1,41/K1 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Val_Val_Val_Val_Cu');
    end;

    [Test]
    procedure Nest_Ins_Val_Val_Val_Val_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9'; S.Setup('nest', 'IVVVV', false, '', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | pre2 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | pre3 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | pre4 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in5 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret4 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret3 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret2 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ins_Val_Val_Val_Val_Own');
    end;

    [Test]
    procedure Nest_Ins_Val_Val_Val_Val_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9'; S.Setup('nest', 'IVVVV', true, '', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | pre2 T=K9,SET1,41/K9 P=K9,SET1,41/K9 C=K9,SET1,41/K9 | pre3 T=K9,SET2,42/K9 P=K9,SET2,42/K9 C=K9,SET2,42/K9 | pre4 T=K9,SET3,43/K9 P=K9,SET3,43/K9 C=K9,SET3,43/K9 | in5 T=K9,SET4,44/K9 P=K9,SET4,44/K9 C=K9,SET4,44/K9 | ret4 T=K9,SET3,43/K9 P=K9,SET3,43/K9 C=K9,SET3,43/K9 | ret3 T=K9,SET2,42/K9 P=K9,SET2,42/K9 C=K9,SET2,42/K9 | ret2 T=K9,SET1,41/K9 P=K9,SET1,41/K9 C=K9,SET1,41/K9 | ret1 T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Ins_Val_Val_Val_Val_Cu');
    end;

    [Test]
    procedure Nest_Mod_Val_Del_Val_Val_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'MVDVV', false, '', '');
        ClearLastError();
        asserterror begin
            R.Modify(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | pre2 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | pre3 T=D2,SET2,42/D2 P=D2,SET2,42/D2 C=D2,SET2,42/D2 | pre4 T=D2,SET2,42/D2 P=D2,SET2,42/D2 C=D2,SET2,42/D2 | in5 T=D2,SET2,42/D2 P=D2,SET2,42/D2 C=D2,SET2,42/D2 | ret4 T=D2,SET2,42/D2 P=D2,SET2,42/D2 C=D2,SET2,42/D2 | ret3 T=D2,SET2,42/D2 P=D2,SET2,42/D2 C=D2,SET2,42/D2 | ret2 T=K1,NEW,2/D2 P=K1,NEW,2/D2 C=K1,NEW,2/D2 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Mod_Val_Del_Val_Val_Own');
    end;

    [Test]
    procedure Nest_Mod_Val_Del_Val_Val_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'MVDVV', true, '', '');
        ClearLastError();
        asserterror begin
            R.Modify(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | pre2 T=K1,SET1,41/K1 P=K1,SET1,41/K1 C=K1,SET1,41/K1 | pre3 T=D2,SET2,42/D2 P=D2,SET2,42/D2 C=D2,SET2,42/D2 | pre4 T=D2,SET3,43/D2 P=D2,SET3,43/D2 C=D2,SET3,43/D2 | in5 T=D2,SET4,44/D2 P=D2,SET4,44/D2 C=D2,SET4,44/D2 | ret4 T=D2,SET3,43/D2 P=D2,SET3,43/D2 C=D2,SET3,43/D2 | ret3 T=D2,SET2,42/D2 P=D2,SET2,42/D2 C=D2,SET2,42/D2 | ret2 T=K1,SET1,41/D2 P=K1,SET1,41/D2 C=K1,SET1,41/D2 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Mod_Val_Del_Val_Val_Cu');
    end;

    [Test]
    procedure Nest_Val_ModOwn_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VO', false, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=K1,SET1,41/K1 P=K1,SET1,41/K1 C=K1,SET1,41/K1 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_ModOwn_Own');
    end;

    [Test]
    procedure Nest_Val_ModOwn_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VO', true, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=K1,SET1,41/K1 P=K1,SET1,41/K1 C=K1,SET1,41/K1 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_ModOwn_Cu');
    end;

    [Test]
    procedure Nest_Val_DelOwn_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VZ', false, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=K1,SET1,41/K1 P=K1,SET1,41/K1 C=K1,SET1,41/K1 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_DelOwn_Own');
    end;

    [Test]
    procedure Nest_Val_DelOwn_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VZ', true, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=K1,SET1,41/K1 P=K1,SET1,41/K1 C=K1,SET1,41/K1 | ret1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_DelOwn_Cu');
    end;

    [Test]
    procedure Nest_Val_RenOwn_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VX', false, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=K1,SET1,41/X1 P=K1,SET1,41/X1 C=K1,SET1,41/X1 | ret1 T=K1,SET1,41/X1 P=K1,SET1,41/X1 C=K1,SET1,41/X1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_RenOwn_Own');
    end;

    [Test]
    procedure Nest_Val_RenOwn_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VX', true, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=K1,SET1,41/X1 P=K1,SET1,41/X1 C=K1,SET1,41/X1 | ret1 T=K1,SET1,41/X1 P=K1,SET1,41/X1 C=K1,SET1,41/X1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_RenOwn_Cu');
    end;

    [Test]
    procedure Nest_Val_Val_RenOwn_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VVX', false, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | pre2 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in3 T=K1,SET2,42/X2 P=K1,SET2,42/X2 C=K1,SET2,42/X2 | ret2 T=K1,SET2,42/X2 P=K1,SET2,42/X2 C=K1,SET2,42/X2 | ret1 T=K1,SET2,42/X2 P=K1,SET2,42/X2 C=K1,SET2,42/X2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Val_RenOwn_Own');
    end;

    [Test]
    procedure Nest_Val_Val_RenOwn_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VVX', true, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | pre2 T=K1,SET1,41/K1 P=K1,SET1,41/K1 C=K1,SET1,41/K1 | in3 T=K1,SET2,42/X2 P=K1,SET2,42/X2 C=K1,SET2,42/X2 | ret2 T=K1,SET2,42/X2 P=K1,SET2,42/X2 C=K1,SET2,42/X2 | ret1 T=K1,NEW,2/X2 P=K1,NEW,2/X2 C=K1,NEW,2/X2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Val_RenOwn_Cu');
    end;

    [Test]
    procedure Nest_Val_Val_Val_RenOwn_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VVVX', false, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | pre2 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | pre3 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in4 T=K1,SET3,43/X3 P=K1,SET3,43/X3 C=K1,SET3,43/X3 | ret3 T=K1,SET3,43/X3 P=K1,SET3,43/X3 C=K1,SET3,43/X3 | ret2 T=K1,SET3,43/X3 P=K1,SET3,43/X3 C=K1,SET3,43/X3 | ret1 T=K1,SET3,43/X3 P=K1,SET3,43/X3 C=K1,SET3,43/X3  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Val_Val_RenOwn_Own');
    end;

    [Test]
    procedure Nest_Val_Val_Val_RenOwn_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'VVVX', true, '', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 0);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | pre2 T=K1,SET1,41/K1 P=K1,SET1,41/K1 C=K1,SET1,41/K1 | pre3 T=K1,SET2,42/K1 P=K1,SET2,42/K1 C=K1,SET2,42/K1 | in4 T=K1,SET3,43/X3 P=K1,SET3,43/X3 C=K1,SET3,43/X3 | ret3 T=K1,SET3,43/X3 P=K1,SET3,43/X3 C=K1,SET3,43/X3 | ret2 T=K1,SET1,41/X3 P=K1,SET1,41/X3 C=K1,SET1,41/X3 | ret1 T=K1,NEW,2/X3 P=K1,NEW,2/X3 C=K1,NEW,2/X3  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Val_Val_Val_RenOwn_Cu');
    end;

    [Test]
    procedure Nest_Mod_RenOwn_Own()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'MX', false, '', '');
        ClearLastError();
        asserterror begin
            R.Modify(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=K1,SET1,41/X1 P=K1,SET1,41/X1 C=K1,SET1,41/X1 | ret1 T=K1,SET1,41/X1 P=K1,SET1,41/X1 C=K1,SET1,41/X1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Mod_RenOwn_Own');
    end;

    [Test]
    procedure Nest_Mod_RenOwn_Cu()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        S.Setup('nest', 'MX', true, '', '');
        ClearLastError();
        asserterror begin
            R.Modify(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre1 T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in2 T=K1,SET1,41/X1 P=K1,SET1,41/X1 C=K1,SET1,41/X1 | ret1 T=K1,SET1,41/X1 P=K1,SET1,41/X1 C=K1,SET1,41/X1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Nest_Mod_RenOwn_Cu');
    end;

    [Test]
    procedure Ext_BI_Direct()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9';
        S.Setup('ext', '', false, 'BI', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_BI_Direct');
    end;

    [Test]
    procedure Ext_BI_Direct_Key()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R.SetCurrentKey(Info);
        R."No." := 'K9';
        S.Setup('ext', '', false, 'BI', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_BI_Direct_Key');
    end;

    [Test]
    procedure Ext_BI_Proc()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9';
        S.Setup('ext', '', true, 'BI', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_BI_Proc');
    end;

    [Test]
    procedure Ext_BI_Proc_Key()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R.SetCurrentKey(Info);
        R."No." := 'K9';
        S.Setup('ext', '', true, 'BI', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_BI_Proc_Key');
    end;

    [Test]
    procedure Ext_AI_Direct()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9';
        S.Setup('ext', '', false, 'AI', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_AI_Direct');
    end;

    [Test]
    procedure Ext_AI_Direct_Key()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R.SetCurrentKey(Info);
        R."No." := 'K9';
        S.Setup('ext', '', false, 'AI', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_AI_Direct_Key');
    end;

    [Test]
    procedure Ext_AI_Proc()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9';
        S.Setup('ext', '', true, 'AI', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_AI_Proc');
    end;

    [Test]
    procedure Ext_AI_Proc_Key()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R.SetCurrentKey(Info);
        R."No." := 'K9';
        S.Setup('ext', '', true, 'AI', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_AI_Proc_Key');
    end;

    [Test]
    procedure Ext_OI_Direct()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9';
        S.Setup('ext', '', false, 'OI', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_OI_Direct');
    end;

    [Test]
    procedure Ext_OI_Direct_Key()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R.SetCurrentKey(Info);
        R."No." := 'K9';
        S.Setup('ext', '', false, 'OI', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_OI_Direct_Key');
    end;

    [Test]
    procedure Ext_OI_Proc()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R."No." := 'K9';
        S.Setup('ext', '', true, 'OI', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_OI_Proc');
    end;

    [Test]
    procedure Ext_OI_Proc_Key()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R.SetCurrentKey(Info);
        R."No." := 'K9';
        S.Setup('ext', '', true, 'OI', '');
        ClearLastError();
        asserterror begin
            R.Insert(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | in T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9 | ret T=K9,NEW,2/K9 P=K9,NEW,2/K9 C=K9,NEW,2/K9  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_OI_Proc_Key');
    end;

    [Test]
    procedure Ext_BD_Direct()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        
        S.Setup('ext', '', false, 'BD', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_BD_Direct');
    end;

    [Test]
    procedure Ext_BD_Direct_Key()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R.SetCurrentKey(Info);
        
        S.Setup('ext', '', false, 'BD', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_BD_Direct_Key');
    end;

    [Test]
    procedure Ext_BD_Proc()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        
        S.Setup('ext', '', true, 'BD', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_BD_Proc');
    end;

    [Test]
    procedure Ext_BD_Proc_Key()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R.SetCurrentKey(Info);
        
        S.Setup('ext', '', true, 'BD', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_BD_Proc_Key');
    end;

    [Test]
    procedure Ext_AD_Direct()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        
        S.Setup('ext', '', false, 'AD', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_AD_Direct');
    end;

    [Test]
    procedure Ext_AD_Direct_Key()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R.SetCurrentKey(Info);
        
        S.Setup('ext', '', false, 'AD', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_AD_Direct_Key');
    end;

    [Test]
    procedure Ext_AD_Proc()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        
        S.Setup('ext', '', true, 'AD', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_AD_Proc');
    end;

    [Test]
    procedure Ext_AD_Proc_Key()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R.SetCurrentKey(Info);
        
        S.Setup('ext', '', true, 'AD', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_AD_Proc_Key');
    end;

    [Test]
    procedure Ext_OD_Direct()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        
        S.Setup('ext', '', false, 'OD', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_OD_Direct');
    end;

    [Test]
    procedure Ext_OD_Direct_Key()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R.SetCurrentKey(Info);
        
        S.Setup('ext', '', false, 'OD', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_OD_Direct_Key');
    end;

    [Test]
    procedure Ext_OD_Proc()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        
        S.Setup('ext', '', true, 'OD', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_OD_Proc');
    end;

    [Test]
    procedure Ext_OD_Proc_Key()
    var
        R: Record "LT XMX Row";
    begin
        Seed(R);
        R.SetCurrentKey(Info);
        
        S.Setup('ext', '', true, 'OD', '');
        ClearLastError();
        asserterror begin
            R.Delete(true);
            Error('DONE');
        end;
        Assert.AreEqual('| pre T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | in T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1 | ret T=K1,NEW,2/K1 P=K1,NEW,2/K1 C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Ext_OD_Proc_Key');
    end;

    [Test]
    procedure All_OD_CU_1()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_CU_1');
    end;

    [Test]
    procedure All_OD_CU_1_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_CU_1_Temp');
    end;

    [Test]
    procedure All_OD_CU_2()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_CU_2');
    end;

    [Test]
    procedure All_OD_CU_2_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_CU_2_Temp');
    end;

    [Test]
    procedure All_OD_CU_4()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_CU_4');
    end;

    [Test]
    procedure All_OD_CU_4_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_CU_4_Temp');
    end;

    [Test]
    procedure All_OD_EV_1()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_EV_1');
    end;

    [Test]
    procedure All_OD_EV_1_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_EV_1_Temp');
    end;

    [Test]
    procedure All_OD_EV_2()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 E=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_EV_2');
    end;

    [Test]
    procedure All_OD_EV_2_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 E=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_EV_2_Temp');
    end;

    [Test]
    procedure All_OD_EV_4()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 E=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 E=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4 E=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_EV_4');
    end;

    [Test]
    procedure All_OD_EV_4_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 E=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 E=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4 E=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_EV_4_Temp');
    end;

    [Test]
    procedure All_OD_RUN_1()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_RUN_1');
    end;

    [Test]
    procedure All_OD_RUN_1_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_RUN_1_Temp');
    end;

    [Test]
    procedure All_OD_RUN_2()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 U=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_RUN_2');
    end;

    [Test]
    procedure All_OD_RUN_2_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 U=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_RUN_2_Temp');
    end;

    [Test]
    procedure All_OD_RUN_4()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 U=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 U=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4 U=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_RUN_4');
    end;

    [Test]
    procedure All_OD_RUN_4_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'OD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 U=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 U=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4 U=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_OD_RUN_4_Temp');
    end;

    [Test]
    procedure All_BD_CU_1()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_CU_1');
    end;

    [Test]
    procedure All_BD_CU_1_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_CU_1_Temp');
    end;

    [Test]
    procedure All_BD_CU_2()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_CU_2');
    end;

    [Test]
    procedure All_BD_CU_2_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_CU_2_Temp');
    end;

    [Test]
    procedure All_BD_CU_4()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_CU_4');
    end;

    [Test]
    procedure All_BD_CU_4_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_CU_4_Temp');
    end;

    [Test]
    procedure All_BD_EV_1()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_EV_1');
    end;

    [Test]
    procedure All_BD_EV_1_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_EV_1_Temp');
    end;

    [Test]
    procedure All_BD_EV_2()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 E=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_EV_2');
    end;

    [Test]
    procedure All_BD_EV_2_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 E=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_EV_2_Temp');
    end;

    [Test]
    procedure All_BD_EV_4()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 E=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 E=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4 E=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_EV_4');
    end;

    [Test]
    procedure All_BD_EV_4_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 E=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 E=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4 E=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_EV_4_Temp');
    end;

    [Test]
    procedure All_BD_RUN_1()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_RUN_1');
    end;

    [Test]
    procedure All_BD_RUN_1_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_RUN_1_Temp');
    end;

    [Test]
    procedure All_BD_RUN_2()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 U=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_RUN_2');
    end;

    [Test]
    procedure All_BD_RUN_2_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 U=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_RUN_2_Temp');
    end;

    [Test]
    procedure All_BD_RUN_4()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 U=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 U=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4 U=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_RUN_4');
    end;

    [Test]
    procedure All_BD_RUN_4_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'BD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 U=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 U=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4 U=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_BD_RUN_4_Temp');
    end;

    [Test]
    procedure All_AD_CU_1()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_CU_1');
    end;

    [Test]
    procedure All_AD_CU_1_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_CU_1_Temp');
    end;

    [Test]
    procedure All_AD_CU_2()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_CU_2');
    end;

    [Test]
    procedure All_AD_CU_2_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_CU_2_Temp');
    end;

    [Test]
    procedure All_AD_CU_4()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_CU_4');
    end;

    [Test]
    procedure All_AD_CU_4_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'CU');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_CU_4_Temp');
    end;

    [Test]
    procedure All_AD_EV_1()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_EV_1');
    end;

    [Test]
    procedure All_AD_EV_1_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_EV_1_Temp');
    end;

    [Test]
    procedure All_AD_EV_2()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 E=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_EV_2');
    end;

    [Test]
    procedure All_AD_EV_2_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 E=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_EV_2_Temp');
    end;

    [Test]
    procedure All_AD_EV_4()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 E=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 E=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4 E=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_EV_4');
    end;

    [Test]
    procedure All_AD_EV_4_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'EV');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 E=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 E=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 E=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4 E=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_EV_4_Temp');
    end;

    [Test]
    procedure All_AD_RUN_1()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_RUN_1');
    end;

    [Test]
    procedure All_AD_RUN_1_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_RUN_1_Temp');
    end;

    [Test]
    procedure All_AD_RUN_2()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 U=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_RUN_2');
    end;

    [Test]
    procedure All_AD_RUN_2_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 U=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_RUN_2_Temp');
    end;

    [Test]
    procedure All_AD_RUN_4()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 U=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 U=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4 U=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_RUN_4');
    end;

    [Test]
    procedure All_AD_RUN_4_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, 'AD', 'RUN');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 T=A1,ROW1,101/A1 P=A1,ROW1,101/A1 C=A1,ROW1,101/A1 U=A1,ROW1,101/A1 | rA2 T=A2,ROW2,102/A2 P=A2,ROW2,102/A2 C=A2,ROW2,102/A2 U=A2,ROW2,102/A2 | rA3 T=A3,ROW3,103/A3 P=A3,ROW3,103/A3 C=A3,ROW3,103/A3 U=A3,ROW3,103/A3 | rA4 T=A4,ROW4,104/A4 P=A4,ROW4,104/A4 C=A4,ROW4,104/A4 U=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_AD_RUN_4_Temp');
    end;

    [Test]
    procedure All_TB_1()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, '', 'TB');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 S=A1,ROW1,101/A1 C=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_TB_1');
    end;

    [Test]
    procedure All_TB_1_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, '', 'TB');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 S=A1,ROW1,101/A1 C=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_TB_1_Temp');
    end;

    [Test]
    procedure All_TB_2()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, '', 'TB');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 S=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 S=A2,ROW2,102/A2 C=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_TB_2');
    end;

    [Test]
    procedure All_TB_2_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, '', 'TB');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 S=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 S=A2,ROW2,102/A2 C=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_TB_2_Temp');
    end;

    [Test]
    procedure All_TB_4()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, '', 'TB');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 S=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 S=A2,ROW2,102/A2 C=A2,ROW2,102/A2 | rA3 S=A3,ROW3,103/A3 C=A3,ROW3,103/A3 | rA4 S=A4,ROW4,104/A4 C=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_TB_4');
    end;

    [Test]
    procedure All_TB_4_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, '', 'TB');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 S=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 S=A2,ROW2,102/A2 C=A2,ROW2,102/A2 | rA3 S=A3,ROW3,103/A3 C=A3,ROW3,103/A3 | rA4 S=A4,ROW4,104/A4 C=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_TB_4_Temp');
    end;

    [Test]
    procedure All_TA_1()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, '', 'TA');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 S=A1,ROW1,101/A1 C=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_TA_1');
    end;

    [Test]
    procedure All_TA_1_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 1);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, '', 'TA');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 S=A1,ROW1,101/A1 C=A1,ROW1,101/A1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_TA_1_Temp');
    end;

    [Test]
    procedure All_TA_2()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, '', 'TA');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 S=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 S=A2,ROW2,102/A2 C=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_TA_2');
    end;

    [Test]
    procedure All_TA_2_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 2);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, '', 'TA');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 S=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 S=A2,ROW2,102/A2 C=A2,ROW2,102/A2  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_TA_2_Temp');
    end;

    [Test]
    procedure All_TA_4()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        Rows(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, '', 'TA');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 S=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 S=A2,ROW2,102/A2 C=A2,ROW2,102/A2 | rA3 S=A3,ROW3,103/A3 C=A3,ROW3,103/A3 | rA4 S=A4,ROW4,104/A4 C=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_TA_4');
    end;

    [Test]
    procedure All_TA_4_Temp()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        RowsTemp(R, 4);
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('all', '', false, '', 'TA');
        ClearLastError();
        asserterror begin
            R.DeleteAll(true);
            Error('DONE');
        end;
        Assert.AreEqual('| rA1 S=A1,ROW1,101/A1 C=A1,ROW1,101/A1 | rA2 S=A2,ROW2,102/A2 C=A2,ROW2,102/A2 | rA3 S=A3,ROW3,103/A3 C=A3,ROW3,103/A3 | rA4 S=A4,ROW4,104/A4 C=A4,ROW4,104/A4  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'All_TA_4_Temp');
    end;

    [Test]
    procedure Hop_TP_Get()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Get('K1'); R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'TP', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_TP_Get');
    end;

    [Test]
    procedure Hop_TP_TempGet()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Get('K1'); R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'TP', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_TP_TempGet');
    end;

    [Test]
    procedure Hop_TP_TempNew()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'TP', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_TP_TempNew');
    end;

    [Test]
    procedure Hop_TP_New()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'TP', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_TP_New');
    end;

    [Test]
    procedure Hop_TPTP_Get()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Get('K1'); R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'TPTP', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_TPTP_Get');
    end;

    [Test]
    procedure Hop_TPTP_TempGet()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Get('K1'); R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'TPTP', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_TPTP_TempGet');
    end;

    [Test]
    procedure Hop_TPTP_TempNew()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'TPTP', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_TPTP_TempNew');
    end;

    [Test]
    procedure Hop_TPTP_New()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'TPTP', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop C=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_TPTP_New');
    end;

    [Test]
    procedure Hop_EVT_Get()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Get('K1'); R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'EVT', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop D=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_EVT_Get');
    end;

    [Test]
    procedure Hop_EVT_TempGet()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Get('K1'); R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'EVT', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop D=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_EVT_TempGet');
    end;

    [Test]
    procedure Hop_EVT_TempNew()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'EVT', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop D=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_EVT_TempNew');
    end;

    [Test]
    procedure Hop_EVT_New()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'EVT', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop D=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_EVT_New');
    end;

    [Test]
    procedure Hop_EVP_Get()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Get('K1'); R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'EVP', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop D=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_EVP_Get');
    end;

    [Test]
    procedure Hop_EVP_TempGet()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Get('K1'); R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'EVP', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop D=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_EVP_TempGet');
    end;

    [Test]
    procedure Hop_EVP_TempNew()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'EVP', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop D=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_EVP_TempNew');
    end;

    [Test]
    procedure Hop_EVP_New()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'EVP', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop D=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_EVP_New');
    end;

    [Test]
    procedure Hop_NS_Get()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Get('K1'); R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'NS', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop N=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_NS_Get');
    end;

    [Test]
    procedure Hop_NS_TempGet()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Get('K1'); R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'NS', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop N=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_NS_TempGet');
    end;

    [Test]
    procedure Hop_NS_TempNew()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'NS', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop N=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_NS_TempNew');
    end;

    [Test]
    procedure Hop_NS_New()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'NS', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop N=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_NS_New');
    end;

    [Test]
    procedure Hop_MAN_Get()
    var
        R: Record "LT XMX Row";
        Man: Codeunit "LT XMX Man Sub";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Get('K1'); R.Name := 'NEW'; R.Info := 2;
        BindSubscription(Man);
        S.Setup('hop', '', false, 'MAN', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        UnbindSubscription(Man);
        Assert.AreEqual('| hop M=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_MAN_Get');
    end;

    [Test]
    procedure Hop_MAN_TempGet()
    var
        R: Record "LT XMX Row" temporary;
        Man: Codeunit "LT XMX Man Sub";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Get('K1'); R.Name := 'NEW'; R.Info := 2;
        BindSubscription(Man);
        S.Setup('hop', '', false, 'MAN', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        UnbindSubscription(Man);
        Assert.AreEqual('| hop M=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_MAN_TempGet');
    end;

    [Test]
    procedure Hop_MAN_TempNew()
    var
        R: Record "LT XMX Row" temporary;
        Man: Codeunit "LT XMX Man Sub";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Name := 'NEW'; R.Info := 2;
        BindSubscription(Man);
        S.Setup('hop', '', false, 'MAN', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        UnbindSubscription(Man);
        Assert.AreEqual('| hop M=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_MAN_TempNew');
    end;

    [Test]
    procedure Hop_MAN_New()
    var
        R: Record "LT XMX Row";
        Man: Codeunit "LT XMX Man Sub";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Name := 'NEW'; R.Info := 2;
        BindSubscription(Man);
        S.Setup('hop', '', false, 'MAN', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        UnbindSubscription(Man);
        Assert.AreEqual('| hop M=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_MAN_New');
    end;

    [Test]
    procedure Hop_TWO_Get()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Get('K1'); R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'TWO', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop D=K1,NEW,2/K1 N=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_TWO_Get');
    end;

    [Test]
    procedure Hop_TWO_TempGet()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Get('K1'); R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'TWO', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop D=K1,NEW,2/K1 N=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_TWO_TempGet');
    end;

    [Test]
    procedure Hop_TWO_TempNew()
    var
        R: Record "LT XMX Row" temporary;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'TWO', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop D=K1,NEW,2/K1 N=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_TWO_TempNew');
    end;

    [Test]
    procedure Hop_TWO_New()
    var
        R: Record "LT XMX Row";
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        R.Init(); R."No." := 'K1'; R.Name := 'STORED'; R.Info := 1; R.Insert();
        R.Name := 'NEW'; R.Info := 2;
        S.Setup('hop', '', false, 'TWO', '');
        ClearLastError();
        asserterror begin
            R.Validate(Go, 1);
            Error('DONE');
        end;
        Assert.AreEqual('| hop D=K1,NEW,2/K1 N=K1,NEW,2/K1  END=DONE', S.Take() + ' END=' + GetLastErrorText(), 'Hop_TWO_New');
    end;

    local procedure Seed(var R: Record "LT XMX Row")
    var
        D: Integer;
    begin
        S.Setup('', '', false, '', '');
        R.DeleteAll();
        for D := 1 to 5 do begin
            Row(R, 'M' + Format(D), 'SPARE', 7);
            Row(R, 'D' + Format(D), 'SPARE', 7);
            Row(R, 'R' + Format(D), 'SPARE', 7);
        end;
        Row(R, 'K1', 'STORED', 1);
        R.Get('K1');
        R.Name := 'NEW'; R.Info := 2;
    end;

    local procedure Row(var R: Record "LT XMX Row"; No: Code[20]; NewName: Text; NewInfo: Integer)
    begin
        R.Init();
        R."No." := No;
        R.Name := NewName;
        R.Info := NewInfo;
        R.Insert();
    end;

    local procedure Rows(var R: Record "LT XMX Row"; N: Integer)
    var
        I: Integer;
    begin
        for I := 1 to N do begin
            R.Init();
            R."No." := 'A' + Format(I);
            R.Name := 'ROW' + Format(I);
            R.Info := 100 + I;
            R.Insert();
        end;
    end;

    local procedure RowsTemp(var R: Record "LT XMX Row" temporary; N: Integer)
    var
        I: Integer;
    begin
        for I := 1 to N do begin
            R.Init();
            R."No." := 'A' + Format(I);
            R.Name := 'ROW' + Format(I);
            R.Info := 100 + I;
            R.Insert();
        end;
    end;
}
