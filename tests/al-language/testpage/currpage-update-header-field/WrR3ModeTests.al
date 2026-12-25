// More header changes and actions over the modal temporary Card and ListPlus of WrR3Fixtures.al (al-runner issue 6924):
// a filter that hides the current row, another row, every row or the first row; the same from an action; a page whose
// OnOpenPage moved to the last row. Each cell records its own reads and rows.

codeunit 64604 "LT WR3 H6 Card Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT WR2 Log";
        Expected: Text;
        Out: Text;
        Phase: Integer;
        Walk: Integer;
        Act: Boolean;
        Twice: Boolean;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_hidex()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:[A1 ]A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A1 A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'hidex');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_noupd_hidex()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:[A1 ]A1|all=A2:A1 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'noupd-hidex');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_hidex()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:A1 [A1 ]A1 A2 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A1 A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-hidex');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_noupd_hidex()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:A1 [A1 ]A1 A2 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A1 A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-noupd-hidex');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_hideother()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:[A1 ]A1 A1 A2 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'hideother');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_noupd_hideother()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:[A1 ]A1|all=A1:A1 S(A1,A2,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'noupd-hideother');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_hideother()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:A1 [A1 ]A1 A1 A1 A2 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-hideother');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_noupd_hideother()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:A1 [A1 ]A1 A1 A1 A2 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-noupd-hideother');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_hideall()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok::[A1 ]A1 A1 A1|all=:A1 S() A1 A1|ok=ok|res=OK:A1 || first=No::|rows=|ok=ok|res=OK:A1 || next=No::|sel=TestRowNotFound::A1 v:A1|ok=ok|res=OK:';
        Cell(10, 0, '', 'hideall');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_noupd_hideall()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:[A1 ]A1|all=:S() A1 A1 A1|ok=ok|res=OK:A1 || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'noupd-hideall');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_hideall()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok::A1 [A1 ]A1 A1 A1 A1|all=:A1 S() A1 A1|ok=ok|res=OK:A1 || first=No::|rows=|ok=ok|res=OK:A1 || next=No::|sel=TestRowNotFound::A1 v:A1|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-hideall');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_noupd_hideall()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok::A1 [A1 ]A1 A1 A1 A1|all=:A1 S() A1 A1|ok=ok|res=OK:A1 || first=No::|rows=|ok=ok|res=OK:A1 || next=No::|sel=TestRowNotFound::A1 v:A1|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-noupd-hideall');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_twostep()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok::[A1 ]A1 A1 A1|val2=ok:A1:A1 [A1 ]A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'twostep');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_noupd_twostep()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:[A1 ]A1|val2=ok:A1:[A1 ]A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'noupd-twostep');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_twostep()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok::A1 [A1 ]A1 A1 A1 A1|val2=ok:A1:A1 [A1 ]A1 A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-twostep');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_noupd_twostep()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok::A1 [A1 ]A1 A1 A1 A1|val2=ok:A1:A1 [A1 ]A1 A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-noupd-twostep');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_delhidetop()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:[A1 ]A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'delhidetop');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_noupd_delhidetop()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:[A1 ]A1|all=A2:A1 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'noupd-delhidetop');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_delhidetop()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:A1 [A1 ]A1 A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-delhidetop');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_noupd_delhidetop()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:A1 [A1 ]A1 A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-noupd-delhidetop');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_hidex()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:[B1 ]B1 A1 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'hidex');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_noupd_hidex()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:[B1 ]B1|all=B2:B1 S(B2,B3,B4,B5,) B2 A1 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'noupd-hidex');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_hidex()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:B1 [B1 ]B1 B2 A1 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-hidex');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_noupd_hidex()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:B1 [B1 ]B1 B2 A1 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-noupd-hidex');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_hideother()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:[B1 ]B1 A1 B1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'hideother');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_noupd_hideother()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:[B1 ]B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'noupd-hideother');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_hideother()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:B1 [B1 ]B1 B1 A1 B1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-hideother');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_noupd_hideother()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:B1 [B1 ]B1 B1 A1 B1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-noupd-hideother');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_hideall()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok::[B1 ]B1 A1 A1 A1|all=:A1 S() A1 A1|ok=ok|res=OK:A1 || first=No::|rows=|ok=ok|res=OK:A1 || next=No::|sel=TestRowNotFound::A1 v:A1|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'hideall');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_noupd_hideall()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:[B1 ]B1|all=:S() A1 A1 A1|ok=ok|res=OK:A1 || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'noupd-hideall');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_hideall()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok::B1 [B1 ]B1 A1 A1 A1|all=:A1 S() A1 A1|ok=ok|res=OK:A1 || first=No::|rows=|ok=ok|res=OK:A1 || next=No::|sel=TestRowNotFound::A1 v:A1|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-hideall');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_noupd_hideall()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok::B1 [B1 ]B1 A1 A1 A1|all=:A1 S() A1 A1|ok=ok|res=OK:A1 || first=No::|rows=|ok=ok|res=OK:A1 || next=No::|sel=TestRowNotFound::A1 v:A1|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-noupd-hideall');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_twostep()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok::[B1 ]B1 A1 A1 A1|val2=ok:B1:A1 [A1 ]A1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'twostep');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_noupd_twostep()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:[B1 ]B1|val2=ok:B1:[B1 ]B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'noupd-twostep');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_twostep()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok::B1 [B1 ]B1 A1 A1 A1|val2=ok:B1:A1 [A1 ]A1 B1 A1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-twostep');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_noupd_twostep()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok::B1 [B1 ]B1 A1 A1 A1|val2=ok:B1:A1 [A1 ]A1 B1 A1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-noupd-twostep');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_delhidetop()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:[B1 ]B1 A1 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'delhidetop');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_noupd_delhidetop()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:[B1 ]B1|all=B2:B1 S(B2,B3,B4,B5,) A1 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'noupd-delhidetop');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_delhidetop()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:B1 [B1 ]B1 A1 B2 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-delhidetop');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_noupd_delhidetop()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:B1 [B1 ]B1 A1 B2 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-noupd-delhidetop');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_last_nochg()
    begin
        Expected := 'open=A1:A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:[A1 ]A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'last-nochg');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_last_clear()
    begin
        Expected := 'open=A1:A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:[A1 ]A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'last-clear');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_last_nochg()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:A1 [A1 ]A1 A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-last-nochg');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_last_delcur()
    begin
        Expected := 'open=A1:A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:[A1 ]A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'last-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_nochg()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:A1 [A1 ]A1 A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-nochg');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_delcur()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:A1 [A1 ]A1 A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_noupd_delcur()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:A1 [A1 ]A1 A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-noupd-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_last_nochg()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:[B1 ]B1 A1 B1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'last-nochg');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_last_clear()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:[B1 ]B1 A1 B1 B1 B2 B3 B4 B5 B1 A5 A4 A3 A2 A1|all=B1:B1 B1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1 A5 A4 A3 A2 A1|ok=ok|res=OK:B1 || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'last-clear');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_last_nochg()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:B1 [B1 ]B1 B1 A1 B1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-last-nochg');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_last_delcur()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:[B1 ]B1 A1 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'last-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_nochg()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:B1 [B1 ]B1 B1 A1 B1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-nochg');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_delcur()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:B1 [B1 ]B1 A1 B2 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_noupd_delcur()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:B1 [B1 ]B1 A1 B2 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-noupd-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_all_delcur()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|val=ok:A2:[A1 ]A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A21 A2|all=A2:A2 S(A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) A2 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A21 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(45, 0, '', 'delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_P2_delcur()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B1|val=ok:B2:[B1 ]B1 A1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B21 B2|all=B2:B2 S(B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) B2 A1 B2 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B21 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(45, 0, 'P2', 'delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_all_noupd_delcur()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|val=ok:A1:[A1 ]A1|all=A2:A1 S(A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A21 A2|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(45, 0, '', 'noupd-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_P2_noupd_delcur()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B1|val=ok:B1:[B1 ]B1|all=B2:B1 S(B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) A1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B21 B2|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(45, 0, 'P2', 'noupd-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_all_act_delcur()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|val=ok:A2:A1 [A1 ]A1 A2 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A21 A2|all=A2:A2 S(A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) A2 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A21 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(45, 0, '', 'act-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_P2_act_delcur()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B1|val=ok:B2:B1 [B1 ]B1 A1 B2 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B21 B2|all=B2:B2 S(B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) B2 A1 B2 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B21 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(45, 0, 'P2', 'act-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_all_act_noupd_delcur()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|val=ok:A2:A1 [A1 ]A1 A2 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A21 A2|all=A2:A2 S(A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) A2 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A21 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(45, 0, '', 'act-noupd-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_P2_act_noupd_delcur()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B1|val=ok:B2:B1 [B1 ]B1 A1 B2 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B21 B2|all=B2:B2 S(B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) B2 A1 B2 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B21 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(45, 0, 'P2', 'act-noupd-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_all_nochg()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|val=ok:A1:[A1 ]A1 A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|all=A1:A1 S(A1,A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) A1 A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(45, 0, '', 'nochg');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_P2_nochg()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B1|val=ok:B1:[B1 ]B1 A1 B1 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B1|all=B1:B1 S(B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) B1 A1 B1 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(45, 0, 'P2', 'nochg');
    end;

    local procedure Cell(Count: Integer; NewWalk: Integer; OpenFilter: Code[20]; Mode: Text)
    var
        TempLine: Record "LT WR2 Line" temporary;
        Lines: Page "LT WR3 Card";
        Result: Action;
    begin
        Out := '';
        Walk := NewWalk;
        Act := Mode.StartsWith('act-');
        Twice := Mode.EndsWith('twostep');
        for Phase := 1 to 3 do begin
            if Phase > 1 then
                Out += ' || ';
            Log.Take();
            TempLine.Reset();
            TempLine.DeleteAll();
            Fill(TempLine, Count);
            if TempLine.FindSet() then;
            Clear(Lines);
            Lines.SetMode(Mode, OpenFilter);
            Lines.SetLinesToDisplay(TempLine);
            Lines.Editable(true);
            Result := Lines.RunModal();
            Out += '|res=' + Format(Result) + ':' + Log.Take();
        end;
        if DelChr(Out, '>', ' ') <> Expected then
            Error('is %1', Out);
    end;

    local procedure Fill(var TempLine: Record "LT WR2 Line" temporary; Count: Integer)
    var
        N: Integer;
        Half: Integer;
        Doc: Integer;
        Nr: Integer;
    begin
        Half := (Count + 1) div 2;
        for N := 1 to Count do begin
            if N <= Half then begin Doc := 1; Nr := N; end else begin Doc := 2; Nr := N - Half; end;
            TempLine.Init();
            TempLine."Document No." := 'P' + Format(Doc);
            TempLine."Line No." := Nr * 10000;
            TempLine.Tag := CopyStr('AB', Doc, 1) + Format(Nr);
            TempLine.Insert();
        end;
    end;

    [TryFunction]
    local procedure TryValidate(var P: TestPage "LT WR3 Card")
    begin
        if Act then
            P.BodyAction.Invoke()
        else
            P.OrderNoFld.SetValue('X');
    end;

    [TryFunction]
    local procedure TrySelect(var P: TestPage "LT WR3 Card")
    begin
        P.SelFld.SetValue(true);
    end;

    [TryFunction]
    local procedure TryOk(var P: TestPage "LT WR3 Card")
    begin
        P.OK().Invoke();
    end;

    local procedure Result(Ok: Boolean) Outcome: Text
    begin
        Outcome := 'ok';
        if not Ok then
            Outcome := GetLastErrorCode();
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "LT WR3 Card")
    var
        Rows: Text;
        Outcome: Text;
        I: Integer;
    begin
        if Phase = 1 then
            Out += 'open=' + P.Tag.Value() + ':' + Log.Take();
        for I := 1 to Walk do
            P.Next();
        if (Phase = 1) and (Walk > 0) then
            Out += '|walk=' + P.Tag.Value() + ':' + Log.Take();
        Outcome := Result(TryValidate(P));
        if Phase = 1 then
            Out += '|val=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
        if Twice then begin
            Outcome := Result(TryValidate(P));
            if Phase = 1 then
                Out += '|val2=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
        end;
        Log.Take();
        case Phase of
            1:
                begin
                    P.SelectAllAction.Invoke();
                    Out += '|all=' + P.Tag.Value() + ':' + Log.Take();
                end;
            2:
                begin
                    Out += 'first=' + Format(P.First()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    if P.Tag.Value() <> '' then
                        repeat
                            Rows += P.Tag.Value() + ',';
                        until not P.Next();
                    Out += '|rows=' + Rows;
                    Log.Take();
                end;
            3:
                begin
                    Out += 'next=' + Format(P.Next()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    Outcome := Result(TrySelect(P));
                    Out += '|sel=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
                end;
        end;
        Outcome := Result(TryOk(P));
        Out += '|ok=' + Outcome;
    end;
}

codeunit 64606 "LT WR3 H6 ListPlus Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT WR2 Log";
        Expected: Text;
        Out: Text;
        Phase: Integer;
        Walk: Integer;
        Act: Boolean;
        Twice: Boolean;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_hidex()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:[A1 ]A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A1 A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'hidex');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_noupd_hidex()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:[A1 ]A1|all=A2:A1 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'noupd-hidex');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_hidex()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:A1 [A1 ]A1 A2 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A1 A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-hidex');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_noupd_hidex()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:A1 [A1 ]A1 A2 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A1 A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-noupd-hidex');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_hideother()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:[A1 ]A1 A1 A2 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'hideother');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_noupd_hideother()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:[A1 ]A1|all=A1:A1 S(A1,A2,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'noupd-hideother');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_hideother()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:A1 [A1 ]A1 A1 A1 A2 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-hideother');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_noupd_hideother()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:A1 [A1 ]A1 A1 A1 A2 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-noupd-hideother');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_hideall()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok::[A1 ]A1 A1 A1|all=:A1 S() A1 A1|ok=ok|res=OK:A1 || first=No::|rows=|ok=ok|res=OK:A1 || next=No::|sel=TestRowNotFound::A1 v:A1|ok=ok|res=OK:';
        Cell(10, 0, '', 'hideall');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_noupd_hideall()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:[A1 ]A1|all=:S() A1 A1 A1|ok=ok|res=OK:A1 || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'noupd-hideall');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_hideall()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok::A1 [A1 ]A1 A1 A1 A1|all=:A1 S() A1 A1|ok=ok|res=OK:A1 || first=No::|rows=|ok=ok|res=OK:A1 || next=No::|sel=TestRowNotFound::A1 v:A1|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-hideall');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_noupd_hideall()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok::A1 [A1 ]A1 A1 A1 A1|all=:A1 S() A1 A1|ok=ok|res=OK:A1 || first=No::|rows=|ok=ok|res=OK:A1 || next=No::|sel=TestRowNotFound::A1 v:A1|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-noupd-hideall');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_twostep()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok::[A1 ]A1 A1 A1|val2=ok:A1:A1 [A1 ]A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'twostep');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_noupd_twostep()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:[A1 ]A1|val2=ok:A1:[A1 ]A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'noupd-twostep');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_twostep()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok::A1 [A1 ]A1 A1 A1 A1|val2=ok:A1:A1 [A1 ]A1 A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-twostep');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_noupd_twostep()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok::A1 [A1 ]A1 A1 A1 A1|val2=ok:A1:A1 [A1 ]A1 A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-noupd-twostep');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_delhidetop()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:[A1 ]A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'delhidetop');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_noupd_delhidetop()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:[A1 ]A1|all=A2:A1 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'noupd-delhidetop');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_delhidetop()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:A1 [A1 ]A1 A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-delhidetop');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_noupd_delhidetop()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:A1 [A1 ]A1 A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-noupd-delhidetop');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_hidex()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:[B1 ]B1 A1 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'hidex');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_noupd_hidex()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:[B1 ]B1|all=B2:B1 S(B2,B3,B4,B5,) B2 A1 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'noupd-hidex');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_hidex()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:B1 [B1 ]B1 B2 A1 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-hidex');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_noupd_hidex()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:B1 [B1 ]B1 B2 A1 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-noupd-hidex');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_hideother()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:[B1 ]B1 A1 B1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'hideother');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_noupd_hideother()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:[B1 ]B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'noupd-hideother');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_hideother()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:B1 [B1 ]B1 B1 A1 B1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-hideother');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_noupd_hideother()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:B1 [B1 ]B1 B1 A1 B1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-noupd-hideother');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_hideall()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok::[B1 ]B1 A1 A1 A1|all=:A1 S() A1 A1|ok=ok|res=OK:A1 || first=No::|rows=|ok=ok|res=OK:A1 || next=No::|sel=TestRowNotFound::A1 v:A1|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'hideall');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_noupd_hideall()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:[B1 ]B1|all=:S() A1 A1 A1|ok=ok|res=OK:A1 || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'noupd-hideall');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_hideall()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok::B1 [B1 ]B1 A1 A1 A1|all=:A1 S() A1 A1|ok=ok|res=OK:A1 || first=No::|rows=|ok=ok|res=OK:A1 || next=No::|sel=TestRowNotFound::A1 v:A1|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-hideall');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_noupd_hideall()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok::B1 [B1 ]B1 A1 A1 A1|all=:A1 S() A1 A1|ok=ok|res=OK:A1 || first=No::|rows=|ok=ok|res=OK:A1 || next=No::|sel=TestRowNotFound::A1 v:A1|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-noupd-hideall');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_twostep()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok::[B1 ]B1 A1 A1 A1|val2=ok:B1:A1 [A1 ]A1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'twostep');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_noupd_twostep()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:[B1 ]B1|val2=ok:B1:[B1 ]B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'noupd-twostep');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_twostep()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok::B1 [B1 ]B1 A1 A1 A1|val2=ok:B1:A1 [A1 ]A1 B1 A1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-twostep');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_noupd_twostep()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok::B1 [B1 ]B1 A1 A1 A1|val2=ok:B1:A1 [A1 ]A1 B1 A1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-noupd-twostep');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_delhidetop()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:[B1 ]B1 A1 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'delhidetop');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_noupd_delhidetop()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:[B1 ]B1|all=B2:B1 S(B2,B3,B4,B5,) A1 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'noupd-delhidetop');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_delhidetop()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:B1 [B1 ]B1 A1 B2 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-delhidetop');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_noupd_delhidetop()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:B1 [B1 ]B1 A1 B2 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-noupd-delhidetop');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_last_nochg()
    begin
        Expected := 'open=A1:A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:[A1 ]A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'last-nochg');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_last_clear()
    begin
        Expected := 'open=A1:A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:[A1 ]A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'last-clear');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_last_nochg()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:A1 [A1 ]A1 A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-last-nochg');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_last_delcur()
    begin
        Expected := 'open=A1:A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:[A1 ]A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'last-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_nochg()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A1:A1 [A1 ]A1 A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-nochg');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_delcur()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:A1 [A1 ]A1 A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_all_act_noupd_delcur()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|val=ok:A2:A1 [A1 ]A1 A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|all=A2:A2 S(A2,A3,A4,A5,B1,B2,B3,B4,B5,) A2 A2 A3 A4 A5 B1 B2 B3 B4 B5 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, 0, '', 'act-noupd-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_last_nochg()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:[B1 ]B1 A1 B1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'last-nochg');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_last_clear()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:[B1 ]B1 A1 B1 B1 B2 B3 B4 B5 B1 A5 A4 A3 A2 A1|all=B1:B1 B1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1 A5 A4 A3 A2 A1|ok=ok|res=OK:B1 || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'last-clear');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_last_nochg()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:B1 [B1 ]B1 B1 A1 B1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-last-nochg');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_last_delcur()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:[B1 ]B1 A1 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'last-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_nochg()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B1:B1 [B1 ]B1 B1 A1 B1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 A1 B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-nochg');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_delcur()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:B1 [B1 ]B1 A1 B2 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_10_P2_act_noupd_delcur()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B1|val=ok:B2:B1 [B1 ]B1 A1 B2 B2 B3 B4 B5 B2|all=B2:B2 S(B2,B3,B4,B5,) B2 A1 B2 B2 B3 B4 B5 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 0, 'P2', 'act-noupd-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_all_delcur()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|val=ok:A2:[A1 ]A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A21 A2|all=A2:A2 S(A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) A2 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A21 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(45, 0, '', 'delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_P2_delcur()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B1|val=ok:B2:[B1 ]B1 A1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B21 B2|all=B2:B2 S(B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) B2 A1 B2 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B21 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(45, 0, 'P2', 'delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_all_noupd_delcur()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|val=ok:A1:[A1 ]A1|all=A2:A1 S(A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A21 A2|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(45, 0, '', 'noupd-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_P2_noupd_delcur()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B1|val=ok:B1:[B1 ]B1|all=B2:B1 S(B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) A1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B21 B2|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(45, 0, 'P2', 'noupd-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_all_act_delcur()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|val=ok:A2:A1 [A1 ]A1 A2 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A21 A2|all=A2:A2 S(A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) A2 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A21 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(45, 0, '', 'act-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_P2_act_delcur()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B1|val=ok:B2:B1 [B1 ]B1 A1 B2 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B21 B2|all=B2:B2 S(B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) B2 A1 B2 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B21 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(45, 0, 'P2', 'act-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_all_act_noupd_delcur()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|val=ok:A2:A1 [A1 ]A1 A2 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A21 A2|all=A2:A2 S(A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) A2 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A21 A2|ok=ok|res=OK: || first=Yes:A2:|rows=A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(45, 0, '', 'act-noupd-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_P2_act_noupd_delcur()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B1|val=ok:B2:B1 [B1 ]B1 A1 B2 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B21 B2|all=B2:B2 S(B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) B2 A1 B2 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B21 B2|ok=ok|res=OK: || first=Yes:B2:|rows=B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(45, 0, 'P2', 'act-noupd-delcur');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_all_nochg()
    begin
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|val=ok:A1:[A1 ]A1 A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|all=A1:A1 S(A1,A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) A1 A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:A2:|sel=ok:A2:A2 v:A2|ok=ok|res=OK:';
        Cell(45, 0, '', 'nochg');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure S_45_P2_nochg()
    begin
        Expected := 'open=B1:A1 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B1|val=ok:B1:[B1 ]B1 A1 B1 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B1|all=B1:B1 S(B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) B1 A1 B1 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B12 B13 B14 B15 B16 B17 B18 B19 B20 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK: || next=Yes:B2:|sel=ok:B2:B2 v:B2|ok=ok|res=OK:';
        Cell(45, 0, 'P2', 'nochg');
    end;

    local procedure Cell(Count: Integer; NewWalk: Integer; OpenFilter: Code[20]; Mode: Text)
    var
        TempLine: Record "LT WR2 Line" temporary;
        Lines: Page "LT WR3 ListPlus";
        Result: Action;
    begin
        Out := '';
        Walk := NewWalk;
        Act := Mode.StartsWith('act-');
        Twice := Mode.EndsWith('twostep');
        for Phase := 1 to 3 do begin
            if Phase > 1 then
                Out += ' || ';
            Log.Take();
            TempLine.Reset();
            TempLine.DeleteAll();
            Fill(TempLine, Count);
            if TempLine.FindSet() then;
            Clear(Lines);
            Lines.SetMode(Mode, OpenFilter);
            Lines.SetLinesToDisplay(TempLine);
            Lines.Editable(true);
            Result := Lines.RunModal();
            Out += '|res=' + Format(Result) + ':' + Log.Take();
        end;
        if DelChr(Out, '>', ' ') <> Expected then
            Error('is %1', Out);
    end;

    local procedure Fill(var TempLine: Record "LT WR2 Line" temporary; Count: Integer)
    var
        N: Integer;
        Half: Integer;
        Doc: Integer;
        Nr: Integer;
    begin
        Half := (Count + 1) div 2;
        for N := 1 to Count do begin
            if N <= Half then begin Doc := 1; Nr := N; end else begin Doc := 2; Nr := N - Half; end;
            TempLine.Init();
            TempLine."Document No." := 'P' + Format(Doc);
            TempLine."Line No." := Nr * 10000;
            TempLine.Tag := CopyStr('AB', Doc, 1) + Format(Nr);
            TempLine.Insert();
        end;
    end;

    [TryFunction]
    local procedure TryValidate(var P: TestPage "LT WR3 ListPlus")
    begin
        if Act then
            P.BodyAction.Invoke()
        else
            P.OrderNoFld.SetValue('X');
    end;

    [TryFunction]
    local procedure TrySelect(var P: TestPage "LT WR3 ListPlus")
    begin
        P.SelFld.SetValue(true);
    end;

    [TryFunction]
    local procedure TryOk(var P: TestPage "LT WR3 ListPlus")
    begin
        P.OK().Invoke();
    end;

    local procedure Result(Ok: Boolean) Outcome: Text
    begin
        Outcome := 'ok';
        if not Ok then
            Outcome := GetLastErrorCode();
        ClearLastError();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "LT WR3 ListPlus")
    var
        Rows: Text;
        Outcome: Text;
        I: Integer;
    begin
        if Phase = 1 then
            Out += 'open=' + P.Tag.Value() + ':' + Log.Take();
        for I := 1 to Walk do
            P.Next();
        if (Phase = 1) and (Walk > 0) then
            Out += '|walk=' + P.Tag.Value() + ':' + Log.Take();
        Outcome := Result(TryValidate(P));
        if Phase = 1 then
            Out += '|val=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
        if Twice then begin
            Outcome := Result(TryValidate(P));
            if Phase = 1 then
                Out += '|val2=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
        end;
        Log.Take();
        case Phase of
            1:
                begin
                    P.SelectAllAction.Invoke();
                    Out += '|all=' + P.Tag.Value() + ':' + Log.Take();
                end;
            2:
                begin
                    Out += 'first=' + Format(P.First()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    if P.Tag.Value() <> '' then
                        repeat
                            Rows += P.Tag.Value() + ',';
                        until not P.Next();
                    Out += '|rows=' + Rows;
                    Log.Take();
                end;
            3:
                begin
                    Out += 'next=' + Format(P.Next()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    Outcome := Result(TrySelect(P));
                    Out += '|sel=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
                end;
        end;
        Outcome := Result(TryOk(P));
        Out += '|ok=' + Outcome;
    end;
}
