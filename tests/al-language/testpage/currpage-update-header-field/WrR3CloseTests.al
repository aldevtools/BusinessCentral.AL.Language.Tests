// Which OnAfterGetRecord runs at Close after a GoToKey, on the list of TestPageSystemPartListWindowContracts.al and on
// page "LT WR3 AGR" (al-runner issue 6924). "close:" is the log of the Close alone. A GoToKey that loaded rows ends its
// load on a row; BC reads the current row again at Close when that was another one.

codeunit 64607 "LT WR3 H6 Close Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        WinLog: Codeunit "SH Trace";
        Log: Codeunit "LT WR2 Log";
        Out: Text;

    local procedure Seed(RowCount: Integer)
    var
        WinTable: Record "Probe Win Table";
        Index: Integer;
    begin
        Out := '';
        WinLog.Reset();
        WinTable.DeleteAll();
        for Index := 1 to RowCount do begin
            WinTable.Id := Index;
            WinTable.Txt := 'row' + Format(Index);
            WinTable.Insert();
        end;
        Commit();
        WinLog.Take();
    end;

    local procedure Win(Count: Integer; Target: Integer; Edit: Boolean)
    var
        List: TestPage "Probe Win List";
    begin
        Seed(Count);
        One(List, Target, Edit);
    end;

    local procedure One(var List: TestPage "Probe Win List"; Target: Integer; Edit: Boolean)
    begin
        if Edit then
            List.OpenEdit()
        else
            List.OpenView();
        Out += StrSubstNo('|t%1 open:%2', Target, WinLog.Take());
        Out += ' found=' + Format(List.GoToKey(Target));
        Out += ' go:' + WinLog.Take();
        List.Close();
        Out += ' close:' + WinLog.Take();
    end;

    local procedure Agr(Count: Integer; Target: Integer)
    var
        Line: Record "LT WR2 Line";
        P: TestPage "LT WR3 AGR";
        N: Integer;
    begin
        Line.DeleteAll();
        for N := 1 to Count do begin
            Line.Init();
            Line."Document No." := 'P1';
            Line."Line No." := N * 10000;
            Line.Tag := 'A' + Format(N);
            Line.Insert();
        end;
        Log.Take();
        P.OpenView();
        Log.Take();
        Out := ' found=' + Format(P.GoToKey('P1', Target * 10000));
        Out += ' go:' + Log.Take();
        P.Close();
        Out += ' close:' + Log.Take();
    end;

    local procedure Done(Expected: Text)
    begin
        if Out <> Expected then
            Error('is %1', Out);
    end;

    [Test]
    procedure Seq_25()
    var
        A: TestPage "Probe Win List";
        B: TestPage "Probe Win List";
        C: TestPage "Probe Win List";
    begin
        Win(25, 24, false);
        One(A, 25, false);
        One(B, 21, false);
        One(C, 21, false);
        Done('|t24 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25; close:24;|t25 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25; close:|t21 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25; close:21;|t21 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25; close:21;');
    end;

    [Test]
    procedure Seq_60()
    var
        A: TestPage "Probe Win List";
        B: TestPage "Probe Win List";
        C: TestPage "Probe Win List";
        D: TestPage "Probe Win List";
        E: TestPage "Probe Win List";
    begin
        Win(60, 45, false);
        One(A, 59, false);
        One(B, 100, false);
        One(C, 21, false);
        One(D, 22, false);
        One(E, 41, false);
        Done('|t45 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60; close:45;|t59 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60; close:59;|t100 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=No go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60;59;60; close:1;|t21 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40; close:21;|t22 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40; close:22;|t41 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60; close:41;');
    end;

    [Test]
    procedure W_view_25_1()
    begin
        Win(25, 1, false);
        Done('|t1 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go: close:');
    end;

    [Test]
    procedure W_edit_25_1()
    begin
        Win(25, 1, true);
        Done('|t1 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go: close:');
    end;

    [Test]
    procedure A_25_1()
    begin
        Agr(25, 1);
        Done(' found=Yes go: close:');
    end;

    [Test]
    procedure W_view_25_2()
    begin
        Win(25, 2, false);
        Done('|t2 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go: close:2;');
    end;

    [Test]
    procedure W_edit_25_2()
    begin
        Win(25, 2, true);
        Done('|t2 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go: close:2;');
    end;

    [Test]
    procedure A_25_2()
    begin
        Agr(25, 2);
        Done(' found=Yes go: close:A2');
    end;

    [Test]
    procedure W_view_25_20()
    begin
        Win(25, 20, false);
        Done('|t20 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25; close:20;');
    end;

    [Test]
    procedure W_edit_25_20()
    begin
        Win(25, 20, true);
        Done('|t20 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25; close:20;');
    end;

    [Test]
    procedure A_25_20()
    begin
        Agr(25, 20);
        Done(' found=Yes go:A19 A20 A21 A22 A23 A24 A25 close:A20');
    end;

    [Test]
    procedure W_view_25_21()
    begin
        Win(25, 21, false);
        Done('|t21 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25; close:21;');
    end;

    [Test]
    procedure W_edit_25_21()
    begin
        Win(25, 21, true);
        Done('|t21 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25; close:21;');
    end;

    [Test]
    procedure A_25_21()
    begin
        Agr(25, 21);
        Done(' found=Yes go:A19 A20 A21 A22 A23 A24 A25 close:A21');
    end;

    [Test]
    procedure W_view_25_24()
    begin
        Win(25, 24, false);
        Done('|t24 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25; close:24;');
    end;

    [Test]
    procedure W_edit_25_24()
    begin
        Win(25, 24, true);
        Done('|t24 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25; close:24;');
    end;

    [Test]
    procedure A_25_24()
    begin
        Agr(25, 24);
        Done(' found=Yes go:A19 A20 A21 A22 A23 A24 A25 close:A24');
    end;

    [Test]
    procedure W_view_25_25()
    begin
        Win(25, 25, false);
        Done('|t25 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25; close:');
    end;

    [Test]
    procedure W_edit_25_25()
    begin
        Win(25, 25, true);
        Done('|t25 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25; close:');
    end;

    [Test]
    procedure A_25_25()
    begin
        Agr(25, 25);
        Done(' found=Yes go:A19 A20 A21 A22 A23 A24 A25 close:');
    end;

    [Test]
    procedure W_view_60_2()
    begin
        Win(60, 2, false);
        Done('|t2 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go: close:2;');
    end;

    [Test]
    procedure W_edit_60_2()
    begin
        Win(60, 2, true);
        Done('|t2 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go: close:2;');
    end;

    [Test]
    procedure A_60_2()
    begin
        Agr(60, 2);
        Done(' found=Yes go: close:A2');
    end;

    [Test]
    procedure W_view_60_20()
    begin
        Win(60, 20, false);
        Done('|t20 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40; close:20;');
    end;

    [Test]
    procedure W_edit_60_20()
    begin
        Win(60, 20, true);
        Done('|t20 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40; close:20;');
    end;

    [Test]
    procedure A_60_20()
    begin
        Agr(60, 20);
        Done(' found=Yes go:A19 A20 A21 A22 A23 A24 A25 A26 A27 A28 A29 A30 A31 A32 A33 A34 A35 A36 A37 A38 A39 A40 close:A20');
    end;

    [Test]
    procedure W_view_60_21()
    begin
        Win(60, 21, false);
        Done('|t21 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40; close:21;');
    end;

    [Test]
    procedure W_edit_60_21()
    begin
        Win(60, 21, true);
        Done('|t21 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40; close:21;');
    end;

    [Test]
    procedure A_60_21()
    begin
        Agr(60, 21);
        Done(' found=Yes go:A19 A20 A21 A22 A23 A24 A25 A26 A27 A28 A29 A30 A31 A32 A33 A34 A35 A36 A37 A38 A39 A40 close:A21');
    end;

    [Test]
    procedure W_view_60_22()
    begin
        Win(60, 22, false);
        Done('|t22 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40; close:22;');
    end;

    [Test]
    procedure W_edit_60_22()
    begin
        Win(60, 22, true);
        Done('|t22 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40; close:22;');
    end;

    [Test]
    procedure A_60_22()
    begin
        Agr(60, 22);
        Done(' found=Yes go:A19 A20 A21 A22 A23 A24 A25 A26 A27 A28 A29 A30 A31 A32 A33 A34 A35 A36 A37 A38 A39 A40 close:A22');
    end;

    [Test]
    procedure W_view_60_41()
    begin
        Win(60, 41, false);
        Done('|t41 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60; close:41;');
    end;

    [Test]
    procedure W_edit_60_41()
    begin
        Win(60, 41, true);
        Done('|t41 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60; close:41;');
    end;

    [Test]
    procedure A_60_41()
    begin
        Agr(60, 41);
        Done(' found=Yes go:A19 A20 A21 A22 A23 A24 A25 A26 A27 A28 A29 A30 A31 A32 A33 A34 A35 A36 A37 A38 A39 A40 A39 A40 A41 A42 A43 A44 A45 A46 A47 A48 A49 A50 A51 A52 A53 A54 A55 A56 A57 A58 A59 A60 close:A41');
    end;

    [Test]
    procedure W_view_60_45()
    begin
        Win(60, 45, false);
        Done('|t45 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60; close:45;');
    end;

    [Test]
    procedure W_edit_60_45()
    begin
        Win(60, 45, true);
        Done('|t45 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60; close:45;');
    end;

    [Test]
    procedure A_60_45()
    begin
        Agr(60, 45);
        Done(' found=Yes go:A19 A20 A21 A22 A23 A24 A25 A26 A27 A28 A29 A30 A31 A32 A33 A34 A35 A36 A37 A38 A39 A40 A39 A40 A41 A42 A43 A44 A45 A46 A47 A48 A49 A50 A51 A52 A53 A54 A55 A56 A57 A58 A59 A60 close:A45');
    end;

    [Test]
    procedure W_view_60_59()
    begin
        Win(60, 59, false);
        Done('|t59 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60; close:59;');
    end;

    [Test]
    procedure W_edit_60_59()
    begin
        Win(60, 59, true);
        Done('|t59 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60; close:59;');
    end;

    [Test]
    procedure A_60_59()
    begin
        Agr(60, 59);
        Done(' found=Yes go:A19 A20 A21 A22 A23 A24 A25 A26 A27 A28 A29 A30 A31 A32 A33 A34 A35 A36 A37 A38 A39 A40 A39 A40 A41 A42 A43 A44 A45 A46 A47 A48 A49 A50 A51 A52 A53 A54 A55 A56 A57 A58 A59 A60 close:A59');
    end;

    [Test]
    procedure W_view_60_60()
    begin
        Win(60, 60, false);
        Done('|t60 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60;59;60; close:60;');
    end;

    [Test]
    procedure W_edit_60_60()
    begin
        Win(60, 60, true);
        Done('|t60 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=Yes go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60;59;60; close:60;');
    end;

    [Test]
    procedure A_60_60()
    begin
        Agr(60, 60);
        Done(' found=Yes go:A19 A20 A21 A22 A23 A24 A25 A26 A27 A28 A29 A30 A31 A32 A33 A34 A35 A36 A37 A38 A39 A40 A39 A40 A41 A42 A43 A44 A45 A46 A47 A48 A49 A50 A51 A52 A53 A54 A55 A56 A57 A58 A59 A60 A59 A60 close:A60');
    end;

    [Test]
    procedure W_view_60_100()
    begin
        Win(60, 100, false);
        Done('|t100 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=No go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60;59;60; close:1;');
    end;

    [Test]
    procedure W_edit_60_100()
    begin
        Win(60, 100, true);
        Done('|t100 open:1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;1; found=No go:19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60;59;60; close:1;');
    end;

    [Test]
    procedure A_60_100()
    begin
        Agr(60, 100);
        Done(' found=No go:A19 A20 A21 A22 A23 A24 A25 A26 A27 A28 A29 A30 A31 A32 A33 A34 A35 A36 A37 A38 A39 A40 A39 A40 A41 A42 A43 A44 A45 A46 A47 A48 A49 A50 A51 A52 A53 A54 A55 A56 A57 A58 A59 A60 A59 A60 close:A1');
    end;
}
