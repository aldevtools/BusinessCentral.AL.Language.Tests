// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/sessioninformation/sessioninformation-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables and codeunits 78040-78091 (al-runner issue 10193)
// Probe: the change of SessionInformation.SqlStatementsExecuted() and SqlRowsRead() around a read that BC may answer from its
// cache, when an earlier read of the same table came before it. Every value is "statements/rows read" of one window between two
// counter reads. Each cell starts from the same state: tables emptied, rows 1, 2, 3 in "LT SCR Row" and row 1 in "LT SCR Other",
// Commit. A cell has a prior part, a part between and a measured part.
// - Codeunits "LT SCR A W" (default test permissions) and "LT SCR A H" (TestPermissions = Disabled): the counters are read before
//   the prior part, after it, after the part between and after the measured part ("prior,between,measured"); each cell three times.
// - Codeunits "LT SCR B <cell>": the counters are first read after the prior part and the part between, so the earlier read
//   happened before the codeunit's first counter read (al-runner issue 10193). Three tests each: the first test of the codeunit and
//   two later tests.
// - Codeunits "LT SCR X ..": test A_Read reads row 1 and every row (X..C: then commits); test B_Measure of the same codeunit measures
//   Get(1) and Count. Routes: W default, H TestPermissions = Disabled, F TestPermissions = Disabled with RequiredTestIsolation =
//   Function. "LT SCR Y W1" reads, the next codeunit "LT SCR Y W2" measures.
// Facts (BC 27.5, 28.5 and 29.0 gave the same values except route F, see below; 29.0 measured in two runs; the three repeats of a
// cell never differed):
// - A read that repeats an earlier read of the same table sends no statement and reads no row: Get of the same row (also through a
//   second record variable), Count, IsEmpty and FindFirst after a FindSet loop, a second FindSet loop, a second Count, IsEmpty or
//   FindFirst, a Get of a missing row after the same Get. Count with the same filter as the FindSet loop is free too.
// - A read that is not such a repeat costs as on its own: Get of another row (1/1, also after a FindSet loop that read that row),
//   Count, IsEmpty or FindFirst after a Get (1/1), a FindSet loop after a Get (1/4), Count with a filter the loop did not have (1/1).
// - The place of the first counter read does not matter: every "B" value equals the measured window of the same "A" cell, in the
//   first test of a codeunit and in later ones.
// - A Commit between the two reads (before or inside the measured window) does not make the repeated read cost again. A write to
//   another table (Insert, Modify) or a read of another table does not either.
// - A write to the same table does: after a Modify (of the row read or of another row) or a Delete, the read costs as on its
//   own (1/1); after an Insert that is still buffered, the read also sends the Insert (2/1).
// - Across tests: in the same codeunit on routes W and H the cache survives (Get 0/0, Count 0/0), with or without a Commit. With
//   Function isolation (route F) on BC 28.5 and 29.0 the rows of the earlier test are rolled back: Get(1) finds nothing and gives
//   1/0, Count 1/1. On BC 27.5 route F behaves like routes W and H (rows kept, Get 0/0, Count 0/0): guarded with BC28PLUS.
//   In the next codeunit ("LT SCR Y W2") the rows are rolled back too: Get(1) finds nothing and gives 1/0, Count 1/1.
// - The first Get and the first Count after a rollback also carry 2 statements and 1 row of BC's own (a Get that finds nothing
//   then reads 3/1, a Count 3/2). That extra is not fixed: BC 29.0 sometimes left it out of the Get and put it into the Count
//   (corpus issue 1920). The measured cells of routes F and "Y W2" therefore first call Cells.Settle() (reads of the other table
//   and a Count with another filter, not asserted) and assert the cost of the measured reads after it.
// - A Get of a missing row on its own gives 1/0 (cell N1); the same Get again gives 0/0 (cell N2).
// BC versions: 27+

table 78040 "LT SCR Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 78041 "LT SCR Other"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 78042 "LT SCR Cells"
{
    // Empties both tables, inserts rows 1, 2, 3 into the first and row 1 into the other one, and commits.
    procedure Reset()
    var
        Row: Record "LT SCR Row";
        U: Record "LT SCR Other";
        I: Integer;
    begin
        Row.DeleteAll();
        U.DeleteAll();
        for I := 1 to 3 do begin
            Row.Id := I;
            Row.Name := 'row ' + Format(I);
            Row.Insert();
        end;
        U.Id := 1;
        U.Name := 'other';
        U.Insert();
        Commit();
    end;

    // Absorbs the reads that BC adds to the first reads after a rollback (Function isolation, end of a codeunit), so that the next
    // window starts from a steady state. The first Get and the first Count after a rollback cost 2 statements and 1 row more than
    // on their own, and BC does not do so every time (corpus issue 1920: 3/1 or 1/0 for the same Get, 1/1 or 3/2 for the same
    // Count). The reads touch other rows and another filter, not what a measured window reads. The cost of this call is not
    // asserted.
    procedure Settle()
    var
        Row: Record "LT SCR Row";
        U: Record "LT SCR Other";
        I: Integer;
        N: Integer;
        Found: Boolean;
    begin
        for I := 1 to 3 do
            Found := U.Get(I);
        Row.SetRange(Id, 1000);
        N := Row.Count();
    end;

    procedure D(S0: BigInteger; R0: BigInteger; S1: BigInteger; R1: BigInteger): Text
    begin
        exit(Format(S1 - S0) + '/' + Format(R1 - R0));
    end;

    // Reset, then the prior part, the part between and the measured part of the cell. Full: the counters are read before the
    // prior part, after it, after the part between and after the measured part; the result is the three windows
    // "prior,between,measured". Not Full: the counters are read only after the part between and after the measured part; the
    // result is the measured window.
    procedure Run(Cell: Text; Full: Boolean): Text
    var
        Row: Record "LT SCR Row";
        Row2: Record "LT SCR Row";
        U: Record "LT SCR Other";
        N: Integer;
        B: Boolean;
        S0: BigInteger;
        R0: BigInteger;
        S1: BigInteger;
        R1: BigInteger;
        S2: BigInteger;
        R2: BigInteger;
        S3: BigInteger;
        R3: BigInteger;
    begin
        Reset();
        if Full then begin
            S0 := SessionInformation.SqlStatementsExecuted();
            R0 := SessionInformation.SqlRowsRead();
        end;
        case Cell of
            'N2':
                begin
                    B := Row.Get(99);
                end;
            'G1':
                begin
                    Row.Get(1);
                end;
            'G2':
                begin
                    Row.Get(1);
                end;
            'G3':
                begin
                    Row.Get(1);
                end;
            'G4':
                begin
                    Row.Get(1);
                end;
            'G5':
                begin
                    Row.Get(1);
                end;
            'G6':
                begin
                    Row.Get(1);
                end;
            'G7':
                begin
                    Row.Get(1);
                end;
            'F1':
                begin
                    Row.FindSet();
                    repeat
                    until Row.Next() = 0;
                end;
            'F2':
                begin
                    Row.FindSet();
                    repeat
                    until Row.Next() = 0;
                end;
            'F3':
                begin
                    Row.FindSet();
                    repeat
                    until Row.Next() = 0;
                end;
            'F4':
                begin
                    Row.FindSet();
                    repeat
                    until Row.Next() = 0;
                end;
            'F5':
                begin
                    Row.FindSet();
                    repeat
                    until Row.Next() = 0;
                end;
            'F6':
                begin
                    Row.Get(2);
                    Row.FindSet();
                    repeat
                    until Row.Next() = 0;
                end;
            'F7':
                begin
                    Row.SetRange(Id, 1, 2);
                    Row.FindSet();
                    repeat
                    until Row.Next() = 0;
                end;
            'F8':
                begin
                    Row.FindSet();
                    repeat
                    until Row.Next() = 0;
                end;
            'C1':
                begin
                    N := Row.Count();
                end;
            'C2':
                begin
                    B := Row.IsEmpty();
                end;
            'C3':
                begin
                    B := Row.FindFirst();
                end;
            'C4':
                begin
                    N := Row.Count();
                end;
            'K1':
                begin
                    Row.Get(1);
                end;
            'K2':
                begin
                    Row.Get(1);
                end;
            'K3':
                begin
                    Row.FindSet();
                    repeat
                    until Row.Next() = 0;
                end;
            'K4':
                begin
                    Row.FindSet();
                    repeat
                    until Row.Next() = 0;
                end;
            'W1':
                begin
                    Row.Get(1);
                end;
            'W2':
                begin
                    Row.Get(1);
                end;
            'W3':
                begin
                    Row.Get(1);
                end;
            'W4':
                begin
                    Row.Get(1);
                end;
            'W5':
                begin
                    Row.FindSet();
                    repeat
                    until Row.Next() = 0;
                end;
            'W6':
                begin
                    Row.FindSet();
                    repeat
                    until Row.Next() = 0;
                end;
            'W7':
                begin
                    Row.Get(1);
                end;
            'O1':
                begin
                    Row.Get(1);
                end;
            'O2':
                begin
                    Row.Get(1);
                end;
            'O3':
                begin
                    Row.FindSet();
                    repeat
                    until Row.Next() = 0;
                end;
            'O4':
                begin
                    Row.Get(1);
                end;
        end;
        if Full then begin
            S1 := SessionInformation.SqlStatementsExecuted();
            R1 := SessionInformation.SqlRowsRead();
        end;
        case Cell of
            'K1':
                begin
                    Commit();
                end;
            'K3':
                begin
                    Commit();
                end;
            'K4':
                begin
                    Commit();
                end;
            'W1':
                begin
                    Row2.Get(3);
                    Row2.Name := 'changed';
                    Row2.Modify();
                end;
            'W2':
                begin
                    Row.Name := 'changed';
                    Row.Modify();
                end;
            'W3':
                begin
                    Row2.Init();
                    Row2.Id := 10;
                    Row2.Name := 'ten';
                    Row2.Insert();
                end;
            'W4':
                begin
                    Row2.Get(3);
                    Row2.Delete();
                end;
            'W5':
                begin
                    Row2.Get(3);
                    Row2.Name := 'changed';
                    Row2.Modify();
                end;
            'W6':
                begin
                    Row2.Init();
                    Row2.Id := 10;
                    Row2.Name := 'ten';
                    Row2.Insert();
                end;
            'O1':
                begin
                    U.Init();
                    U.Id := 10;
                    U.Name := 'ten';
                    U.Insert();
                end;
            'O2':
                begin
                    U.Get(1);
                    U.Name := 'changed';
                    U.Modify();
                end;
            'O3':
                begin
                    U.Init();
                    U.Id := 10;
                    U.Name := 'ten';
                    U.Insert();
                end;
            'O4':
                begin
                    U.Get(1);
                end;
        end;
        S2 := SessionInformation.SqlStatementsExecuted();
        R2 := SessionInformation.SqlRowsRead();
        case Cell of
            'Z1':
                begin
                    Row.Get(1);
                end;
            'Z2':
                begin
                    N := Row.Count();
                end;
            'Z3':
                begin
                    Row.FindSet();
                    repeat
                    until Row.Next() = 0;
                end;
            'N1':
                begin
                    B := Row.Get(99);
                end;
            'N2':
                begin
                    B := Row.Get(99);
                end;
            'G1':
                begin
                    Row.Get(1);
                end;
            'G2':
                begin
                    Row.Get(2);
                end;
            'G3':
                begin
                    N := Row.Count();
                end;
            'G4':
                begin
                    B := Row.IsEmpty();
                end;
            'G5':
                begin
                    B := Row.FindFirst();
                end;
            'G6':
                begin
                    Row.FindSet();
                    repeat
                    until Row.Next() = 0;
                end;
            'G7':
                begin
                    Row2.Get(1);
                end;
            'F1':
                begin
                    Row.Get(2);
                end;
            'F2':
                begin
                    N := Row.Count();
                end;
            'F3':
                begin
                    B := Row.IsEmpty();
                end;
            'F4':
                begin
                    B := Row.FindFirst();
                end;
            'F5':
                begin
                    Row.FindSet();
                    repeat
                    until Row.Next() = 0;
                end;
            'F6':
                begin
                    N := Row.Count();
                end;
            'F7':
                begin
                    N := Row.Count();
                end;
            'F8':
                begin
                    Row.SetRange(Id, 1, 2);
                    N := Row.Count();
                end;
            'C1':
                begin
                    N := Row.Count();
                end;
            'C2':
                begin
                    B := Row.IsEmpty();
                end;
            'C3':
                begin
                    B := Row.FindFirst();
                end;
            'C4':
                begin
                    Row.Get(1);
                end;
            'K1':
                begin
                    Row.Get(1);
                end;
            'K2':
                begin
                    Commit();
                    Row.Get(1);
                end;
            'K3':
                begin
                    N := Row.Count();
                end;
            'K4':
                begin
                    Row.Get(2);
                end;
            'W1':
                begin
                    Row.Get(1);
                end;
            'W2':
                begin
                    Row.Get(1);
                end;
            'W3':
                begin
                    Row.Get(1);
                end;
            'W4':
                begin
                    Row.Get(1);
                end;
            'W5':
                begin
                    N := Row.Count();
                end;
            'W6':
                begin
                    N := Row.Count();
                end;
            'W7':
                begin
                    Row2.Init();
                    Row2.Id := 10;
                    Row2.Name := 'ten';
                    Row2.Insert();
                    Row.Get(1);
                end;
            'O1':
                begin
                    Row.Get(1);
                end;
            'O2':
                begin
                    Row.Get(1);
                end;
            'O3':
                begin
                    N := Row.Count();
                end;
            'O4':
                begin
                    Row.Get(1);
                end;
            else
                Error('unknown cell %%1', Cell);
        end;
        S3 := SessionInformation.SqlStatementsExecuted();
        R3 := SessionInformation.SqlRowsRead();
        if Full then
            exit(D(S0, R0, S1, R1) + ',' + D(S1, R1, S2, R2) + ',' + D(S2, R2, S3, R3));
        exit(D(S2, R2, S3, R3));
    end;

    procedure Reps(Cell: Text): Text
    begin
        exit(Run(Cell, true) + ' ' + Run(Cell, true) + ' ' + Run(Cell, true));
    end;
}

codeunit 78043 "LT SCR A W"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // nothing before; Get(1)
    [Test]
    procedure Full_Z1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW Z1', Cells.Reps('Z1'));
        Observer.Expect('AW Z1', '0/0,0/0,1/1 0/0,0/0,1/1 0/0,0/0,1/1');
        Observer.Verify();
    end;

    // nothing before; Count
    [Test]
    procedure Full_Z2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW Z2', Cells.Reps('Z2'));
        Observer.Expect('AW Z2', '0/0,0/0,1/1 0/0,0/0,1/1 0/0,0/0,1/1');
        Observer.Verify();
    end;

    // nothing before; FindSet loop
    [Test]
    procedure Full_Z3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW Z3', Cells.Reps('Z3'));
        Observer.Expect('AW Z3', '0/0,0/0,1/4 0/0,0/0,1/4 0/0,0/0,1/4');
        Observer.Verify();
    end;

    // nothing before; Get of a missing row
    [Test]
    procedure Full_N1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW N1', Cells.Reps('N1'));
        Observer.Expect('AW N1', '0/0,0/0,1/0 0/0,0/0,1/0 0/0,0/0,1/0');
        Observer.Verify();
    end;

    // Get of a missing row; the same Get
    [Test]
    procedure Full_N2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW N2', Cells.Reps('N2'));
        Observer.Expect('AW N2', '1/0,0/0,0/0 1/0,0/0,0/0 1/0,0/0,0/0');
        Observer.Verify();
    end;

    // Get(1); Get(1)
    [Test]
    procedure Full_G1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW G1', Cells.Reps('G1'));
        Observer.Expect('AW G1', '1/1,0/0,0/0 1/1,0/0,0/0 1/1,0/0,0/0');
        Observer.Verify();
    end;

    // Get(1); Get(2)
    [Test]
    procedure Full_G2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW G2', Cells.Reps('G2'));
        Observer.Expect('AW G2', '1/1,0/0,1/1 1/1,0/0,1/1 1/1,0/0,1/1');
        Observer.Verify();
    end;

    // Get(1); Count
    [Test]
    procedure Full_G3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW G3', Cells.Reps('G3'));
        Observer.Expect('AW G3', '1/1,0/0,1/1 1/1,0/0,1/1 1/1,0/0,1/1');
        Observer.Verify();
    end;

    // Get(1); IsEmpty
    [Test]
    procedure Full_G4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW G4', Cells.Reps('G4'));
        Observer.Expect('AW G4', '1/1,0/0,1/1 1/1,0/0,1/1 1/1,0/0,1/1');
        Observer.Verify();
    end;

    // Get(1); FindFirst
    [Test]
    procedure Full_G5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW G5', Cells.Reps('G5'));
        Observer.Expect('AW G5', '1/1,0/0,1/1 1/1,0/0,1/1 1/1,0/0,1/1');
        Observer.Verify();
    end;

    // Get(1); FindSet loop
    [Test]
    procedure Full_G6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW G6', Cells.Reps('G6'));
        Observer.Expect('AW G6', '1/1,0/0,1/4 1/1,0/0,1/4 1/1,0/0,1/4');
        Observer.Verify();
    end;

    // Get(1); Get(1) on a second record variable
    [Test]
    procedure Full_G7()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW G7', Cells.Reps('G7'));
        Observer.Expect('AW G7', '1/1,0/0,0/0 1/1,0/0,0/0 1/1,0/0,0/0');
        Observer.Verify();
    end;

    // FindSet loop; Get(2)
    [Test]
    procedure Full_F1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW F1', Cells.Reps('F1'));
        Observer.Expect('AW F1', '1/4,0/0,1/1 1/4,0/0,1/1 1/4,0/0,1/1');
        Observer.Verify();
    end;

    // FindSet loop; Count
    [Test]
    procedure Full_F2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW F2', Cells.Reps('F2'));
        Observer.Expect('AW F2', '1/4,0/0,0/0 1/4,0/0,0/0 1/4,0/0,0/0');
        Observer.Verify();
    end;

    // FindSet loop; IsEmpty
    [Test]
    procedure Full_F3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW F3', Cells.Reps('F3'));
        Observer.Expect('AW F3', '1/4,0/0,0/0 1/4,0/0,0/0 1/4,0/0,0/0');
        Observer.Verify();
    end;

    // FindSet loop; FindFirst
    [Test]
    procedure Full_F4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW F4', Cells.Reps('F4'));
        Observer.Expect('AW F4', '1/4,0/0,0/0 1/4,0/0,0/0 1/4,0/0,0/0');
        Observer.Verify();
    end;

    // FindSet loop; FindSet loop
    [Test]
    procedure Full_F5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW F5', Cells.Reps('F5'));
        Observer.Expect('AW F5', '1/4,0/0,0/0 1/4,0/0,0/0 1/4,0/0,0/0');
        Observer.Verify();
    end;

    // Get(2) and FindSet loop; Count (the reporter's second test)
    [Test]
    procedure Full_F6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW F6', Cells.Reps('F6'));
        Observer.Expect('AW F6', '2/5,0/0,0/0 2/5,0/0,0/0 2/5,0/0,0/0');
        Observer.Verify();
    end;

    // SetRange(Id, 1, 2) and FindSet loop; Count with the same filter
    [Test]
    procedure Full_F7()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW F7', Cells.Reps('F7'));
        Observer.Expect('AW F7', '1/3,0/0,0/0 1/3,0/0,0/0 1/3,0/0,0/0');
        Observer.Verify();
    end;

    // FindSet loop; SetRange(Id, 1, 2) and Count
    [Test]
    procedure Full_F8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW F8', Cells.Reps('F8'));
        Observer.Expect('AW F8', '1/4,0/0,1/1 1/4,0/0,1/1 1/4,0/0,1/1');
        Observer.Verify();
    end;

    // Count; Count
    [Test]
    procedure Full_C1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW C1', Cells.Reps('C1'));
        Observer.Expect('AW C1', '1/1,0/0,0/0 1/1,0/0,0/0 1/1,0/0,0/0');
        Observer.Verify();
    end;

    // IsEmpty; IsEmpty
    [Test]
    procedure Full_C2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW C2', Cells.Reps('C2'));
        Observer.Expect('AW C2', '1/1,0/0,0/0 1/1,0/0,0/0 1/1,0/0,0/0');
        Observer.Verify();
    end;

    // FindFirst; FindFirst
    [Test]
    procedure Full_C3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW C3', Cells.Reps('C3'));
        Observer.Expect('AW C3', '1/1,0/0,0/0 1/1,0/0,0/0 1/1,0/0,0/0');
        Observer.Verify();
    end;

    // Count; Get(1)
    [Test]
    procedure Full_C4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW C4', Cells.Reps('C4'));
        Observer.Expect('AW C4', '1/1,0/0,1/1 1/1,0/0,1/1 1/1,0/0,1/1');
        Observer.Verify();
    end;

    // Get(1), Commit; Get(1)
    [Test]
    procedure Full_K1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW K1', Cells.Reps('K1'));
        Observer.Expect('AW K1', '1/1,0/0,0/0 1/1,0/0,0/0 1/1,0/0,0/0');
        Observer.Verify();
    end;

    // Get(1); Commit and Get(1)
    [Test]
    procedure Full_K2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW K2', Cells.Reps('K2'));
        Observer.Expect('AW K2', '1/1,0/0,0/0 1/1,0/0,0/0 1/1,0/0,0/0');
        Observer.Verify();
    end;

    // FindSet loop, Commit; Count
    [Test]
    procedure Full_K3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW K3', Cells.Reps('K3'));
        Observer.Expect('AW K3', '1/4,0/0,0/0 1/4,0/0,0/0 1/4,0/0,0/0');
        Observer.Verify();
    end;

    // FindSet loop, Commit; Get(2)
    [Test]
    procedure Full_K4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW K4', Cells.Reps('K4'));
        Observer.Expect('AW K4', '1/4,0/0,1/1 1/4,0/0,1/1 1/4,0/0,1/1');
        Observer.Verify();
    end;

    // Get(1), Get(3) and Modify of row 3; Get(1)
    [Test]
    procedure Full_W1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW W1', Cells.Reps('W1'));
        Observer.Expect('AW W1', '1/1,2/2,1/1 1/1,2/2,1/1 1/1,2/2,1/1');
        Observer.Verify();
    end;

    // Get(1), Modify of row 1; Get(1)
    [Test]
    procedure Full_W2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW W2', Cells.Reps('W2'));
        Observer.Expect('AW W2', '1/1,1/1,1/1 1/1,1/1,1/1 1/1,1/1,1/1');
        Observer.Verify();
    end;

    // Get(1), Insert of row 10; Get(1)
    [Test]
    procedure Full_W3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW W3', Cells.Reps('W3'));
        Observer.Expect('AW W3', '1/1,0/0,2/1 1/1,0/0,2/1 1/1,0/0,2/1');
        Observer.Verify();
    end;

    // Get(1), Get(3) and Delete of row 3; Get(1)
    [Test]
    procedure Full_W4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW W4', Cells.Reps('W4'));
        Observer.Expect('AW W4', '1/1,2/1,1/1 1/1,2/1,1/1 1/1,2/1,1/1');
        Observer.Verify();
    end;

    // FindSet loop, Get(3) and Modify of row 3; Count
    [Test]
    procedure Full_W5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW W5', Cells.Reps('W5'));
        Observer.Expect('AW W5', '1/4,2/2,1/1 1/4,2/2,1/1 1/4,2/2,1/1');
        Observer.Verify();
    end;

    // FindSet loop, Insert of row 10; Count
    [Test]
    procedure Full_W6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW W6', Cells.Reps('W6'));
        Observer.Expect('AW W6', '1/4,0/0,2/1 1/4,0/0,2/1 1/4,0/0,2/1');
        Observer.Verify();
    end;

    // Get(1); Insert of row 10 and Get(1)
    [Test]
    procedure Full_W7()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW W7', Cells.Reps('W7'));
        Observer.Expect('AW W7', '1/1,0/0,2/1 1/1,0/0,2/1 1/1,0/0,2/1');
        Observer.Verify();
    end;

    // Get(1), Insert into another table; Get(1)
    [Test]
    procedure Full_O1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW O1', Cells.Reps('O1'));
        Observer.Expect('AW O1', '1/1,0/0,0/0 1/1,0/0,0/0 1/1,0/0,0/0');
        Observer.Verify();
    end;

    // Get(1), Get and Modify in another table; Get(1)
    [Test]
    procedure Full_O2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW O2', Cells.Reps('O2'));
        Observer.Expect('AW O2', '1/1,2/2,0/0 1/1,2/2,0/0 1/1,2/2,0/0');
        Observer.Verify();
    end;

    // FindSet loop, Insert into another table; Count
    [Test]
    procedure Full_O3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW O3', Cells.Reps('O3'));
        Observer.Expect('AW O3', '1/4,0/0,0/0 1/4,0/0,0/0 1/4,0/0,0/0');
        Observer.Verify();
    end;

    // Get(1), Get in another table; Get(1)
    [Test]
    procedure Full_O4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AW O4', Cells.Reps('O4'));
        Observer.Expect('AW O4', '1/1,1/1,0/0 1/1,1/1,0/0 1/1,1/1,0/0');
        Observer.Verify();
    end;
}

codeunit 78044 "LT SCR A H"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "LT SCR Cells";

    // nothing before; Get(1)
    [Test]
    procedure Full_Z1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH Z1', Cells.Reps('Z1'));
        Observer.Expect('AH Z1', '0/0,0/0,1/1 0/0,0/0,1/1 0/0,0/0,1/1');
        Observer.Verify();
    end;

    // nothing before; Count
    [Test]
    procedure Full_Z2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH Z2', Cells.Reps('Z2'));
        Observer.Expect('AH Z2', '0/0,0/0,1/1 0/0,0/0,1/1 0/0,0/0,1/1');
        Observer.Verify();
    end;

    // nothing before; FindSet loop
    [Test]
    procedure Full_Z3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH Z3', Cells.Reps('Z3'));
        Observer.Expect('AH Z3', '0/0,0/0,1/4 0/0,0/0,1/4 0/0,0/0,1/4');
        Observer.Verify();
    end;

    // nothing before; Get of a missing row
    [Test]
    procedure Full_N1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH N1', Cells.Reps('N1'));
        Observer.Expect('AH N1', '0/0,0/0,1/0 0/0,0/0,1/0 0/0,0/0,1/0');
        Observer.Verify();
    end;

    // Get of a missing row; the same Get
    [Test]
    procedure Full_N2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH N2', Cells.Reps('N2'));
        Observer.Expect('AH N2', '1/0,0/0,0/0 1/0,0/0,0/0 1/0,0/0,0/0');
        Observer.Verify();
    end;

    // Get(1); Get(1)
    [Test]
    procedure Full_G1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH G1', Cells.Reps('G1'));
        Observer.Expect('AH G1', '1/1,0/0,0/0 1/1,0/0,0/0 1/1,0/0,0/0');
        Observer.Verify();
    end;

    // Get(1); Get(2)
    [Test]
    procedure Full_G2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH G2', Cells.Reps('G2'));
        Observer.Expect('AH G2', '1/1,0/0,1/1 1/1,0/0,1/1 1/1,0/0,1/1');
        Observer.Verify();
    end;

    // Get(1); Count
    [Test]
    procedure Full_G3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH G3', Cells.Reps('G3'));
        Observer.Expect('AH G3', '1/1,0/0,1/1 1/1,0/0,1/1 1/1,0/0,1/1');
        Observer.Verify();
    end;

    // Get(1); IsEmpty
    [Test]
    procedure Full_G4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH G4', Cells.Reps('G4'));
        Observer.Expect('AH G4', '1/1,0/0,1/1 1/1,0/0,1/1 1/1,0/0,1/1');
        Observer.Verify();
    end;

    // Get(1); FindFirst
    [Test]
    procedure Full_G5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH G5', Cells.Reps('G5'));
        Observer.Expect('AH G5', '1/1,0/0,1/1 1/1,0/0,1/1 1/1,0/0,1/1');
        Observer.Verify();
    end;

    // Get(1); FindSet loop
    [Test]
    procedure Full_G6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH G6', Cells.Reps('G6'));
        Observer.Expect('AH G6', '1/1,0/0,1/4 1/1,0/0,1/4 1/1,0/0,1/4');
        Observer.Verify();
    end;

    // Get(1); Get(1) on a second record variable
    [Test]
    procedure Full_G7()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH G7', Cells.Reps('G7'));
        Observer.Expect('AH G7', '1/1,0/0,0/0 1/1,0/0,0/0 1/1,0/0,0/0');
        Observer.Verify();
    end;

    // FindSet loop; Get(2)
    [Test]
    procedure Full_F1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH F1', Cells.Reps('F1'));
        Observer.Expect('AH F1', '1/4,0/0,1/1 1/4,0/0,1/1 1/4,0/0,1/1');
        Observer.Verify();
    end;

    // FindSet loop; Count
    [Test]
    procedure Full_F2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH F2', Cells.Reps('F2'));
        Observer.Expect('AH F2', '1/4,0/0,0/0 1/4,0/0,0/0 1/4,0/0,0/0');
        Observer.Verify();
    end;

    // FindSet loop; IsEmpty
    [Test]
    procedure Full_F3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH F3', Cells.Reps('F3'));
        Observer.Expect('AH F3', '1/4,0/0,0/0 1/4,0/0,0/0 1/4,0/0,0/0');
        Observer.Verify();
    end;

    // FindSet loop; FindFirst
    [Test]
    procedure Full_F4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH F4', Cells.Reps('F4'));
        Observer.Expect('AH F4', '1/4,0/0,0/0 1/4,0/0,0/0 1/4,0/0,0/0');
        Observer.Verify();
    end;

    // FindSet loop; FindSet loop
    [Test]
    procedure Full_F5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH F5', Cells.Reps('F5'));
        Observer.Expect('AH F5', '1/4,0/0,0/0 1/4,0/0,0/0 1/4,0/0,0/0');
        Observer.Verify();
    end;

    // Get(2) and FindSet loop; Count (the reporter's second test)
    [Test]
    procedure Full_F6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH F6', Cells.Reps('F6'));
        Observer.Expect('AH F6', '2/5,0/0,0/0 2/5,0/0,0/0 2/5,0/0,0/0');
        Observer.Verify();
    end;

    // SetRange(Id, 1, 2) and FindSet loop; Count with the same filter
    [Test]
    procedure Full_F7()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH F7', Cells.Reps('F7'));
        Observer.Expect('AH F7', '1/3,0/0,0/0 1/3,0/0,0/0 1/3,0/0,0/0');
        Observer.Verify();
    end;

    // FindSet loop; SetRange(Id, 1, 2) and Count
    [Test]
    procedure Full_F8()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH F8', Cells.Reps('F8'));
        Observer.Expect('AH F8', '1/4,0/0,1/1 1/4,0/0,1/1 1/4,0/0,1/1');
        Observer.Verify();
    end;

    // Count; Count
    [Test]
    procedure Full_C1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH C1', Cells.Reps('C1'));
        Observer.Expect('AH C1', '1/1,0/0,0/0 1/1,0/0,0/0 1/1,0/0,0/0');
        Observer.Verify();
    end;

    // IsEmpty; IsEmpty
    [Test]
    procedure Full_C2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH C2', Cells.Reps('C2'));
        Observer.Expect('AH C2', '1/1,0/0,0/0 1/1,0/0,0/0 1/1,0/0,0/0');
        Observer.Verify();
    end;

    // FindFirst; FindFirst
    [Test]
    procedure Full_C3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH C3', Cells.Reps('C3'));
        Observer.Expect('AH C3', '1/1,0/0,0/0 1/1,0/0,0/0 1/1,0/0,0/0');
        Observer.Verify();
    end;

    // Count; Get(1)
    [Test]
    procedure Full_C4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH C4', Cells.Reps('C4'));
        Observer.Expect('AH C4', '1/1,0/0,1/1 1/1,0/0,1/1 1/1,0/0,1/1');
        Observer.Verify();
    end;

    // Get(1), Commit; Get(1)
    [Test]
    procedure Full_K1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH K1', Cells.Reps('K1'));
        Observer.Expect('AH K1', '1/1,0/0,0/0 1/1,0/0,0/0 1/1,0/0,0/0');
        Observer.Verify();
    end;

    // Get(1); Commit and Get(1)
    [Test]
    procedure Full_K2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH K2', Cells.Reps('K2'));
        Observer.Expect('AH K2', '1/1,0/0,0/0 1/1,0/0,0/0 1/1,0/0,0/0');
        Observer.Verify();
    end;

    // FindSet loop, Commit; Count
    [Test]
    procedure Full_K3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH K3', Cells.Reps('K3'));
        Observer.Expect('AH K3', '1/4,0/0,0/0 1/4,0/0,0/0 1/4,0/0,0/0');
        Observer.Verify();
    end;

    // FindSet loop, Commit; Get(2)
    [Test]
    procedure Full_K4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH K4', Cells.Reps('K4'));
        Observer.Expect('AH K4', '1/4,0/0,1/1 1/4,0/0,1/1 1/4,0/0,1/1');
        Observer.Verify();
    end;

    // Get(1), Get(3) and Modify of row 3; Get(1)
    [Test]
    procedure Full_W1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH W1', Cells.Reps('W1'));
        Observer.Expect('AH W1', '1/1,2/2,1/1 1/1,2/2,1/1 1/1,2/2,1/1');
        Observer.Verify();
    end;

    // Get(1), Modify of row 1; Get(1)
    [Test]
    procedure Full_W2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH W2', Cells.Reps('W2'));
        Observer.Expect('AH W2', '1/1,1/1,1/1 1/1,1/1,1/1 1/1,1/1,1/1');
        Observer.Verify();
    end;

    // Get(1), Insert of row 10; Get(1)
    [Test]
    procedure Full_W3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH W3', Cells.Reps('W3'));
        Observer.Expect('AH W3', '1/1,0/0,2/1 1/1,0/0,2/1 1/1,0/0,2/1');
        Observer.Verify();
    end;

    // Get(1), Get(3) and Delete of row 3; Get(1)
    [Test]
    procedure Full_W4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH W4', Cells.Reps('W4'));
        Observer.Expect('AH W4', '1/1,2/1,1/1 1/1,2/1,1/1 1/1,2/1,1/1');
        Observer.Verify();
    end;

    // FindSet loop, Get(3) and Modify of row 3; Count
    [Test]
    procedure Full_W5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH W5', Cells.Reps('W5'));
        Observer.Expect('AH W5', '1/4,2/2,1/1 1/4,2/2,1/1 1/4,2/2,1/1');
        Observer.Verify();
    end;

    // FindSet loop, Insert of row 10; Count
    [Test]
    procedure Full_W6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH W6', Cells.Reps('W6'));
        Observer.Expect('AH W6', '1/4,0/0,2/1 1/4,0/0,2/1 1/4,0/0,2/1');
        Observer.Verify();
    end;

    // Get(1); Insert of row 10 and Get(1)
    [Test]
    procedure Full_W7()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH W7', Cells.Reps('W7'));
        Observer.Expect('AH W7', '1/1,0/0,2/1 1/1,0/0,2/1 1/1,0/0,2/1');
        Observer.Verify();
    end;

    // Get(1), Insert into another table; Get(1)
    [Test]
    procedure Full_O1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH O1', Cells.Reps('O1'));
        Observer.Expect('AH O1', '1/1,0/0,0/0 1/1,0/0,0/0 1/1,0/0,0/0');
        Observer.Verify();
    end;

    // Get(1), Get and Modify in another table; Get(1)
    [Test]
    procedure Full_O2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH O2', Cells.Reps('O2'));
        Observer.Expect('AH O2', '1/1,2/2,0/0 1/1,2/2,0/0 1/1,2/2,0/0');
        Observer.Verify();
    end;

    // FindSet loop, Insert into another table; Count
    [Test]
    procedure Full_O3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH O3', Cells.Reps('O3'));
        Observer.Expect('AH O3', '1/4,0/0,0/0 1/4,0/0,0/0 1/4,0/0,0/0');
        Observer.Verify();
    end;

    // Get(1), Get in another table; Get(1)
    [Test]
    procedure Full_O4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('AH O4', Cells.Reps('O4'));
        Observer.Expect('AH O4', '1/1,1/1,0/0 1/1,1/1,0/0 1/1,1/1,0/0');
        Observer.Verify();
    end;
}

codeunit 78045 "LT SCR X W"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Reads row 1 and every row; the next test measures.
    [Test]
    procedure A_Read()
    var
        Row: Record "LT SCR Row";
        Observer: Codeunit "Probe Observer";
    begin
        Cells.Reset();
        Row.Get(1);
        Row.FindSet();
        repeat
        until Row.Next() = 0;
    end;

    [Test]
    procedure B_Measure()
    var
        Row: Record "LT SCR Row";
        Found: Boolean;
        N: Integer;
        Res: Text;
        S0: BigInteger;
        R0: BigInteger;
        S1: BigInteger;
        R1: BigInteger;
        S2: BigInteger;
        R2: BigInteger;
        Observer: Codeunit "Probe Observer";
    begin
        S0 := SessionInformation.SqlStatementsExecuted();
        R0 := SessionInformation.SqlRowsRead();
        Found := Row.Get(1);
        S1 := SessionInformation.SqlStatementsExecuted();
        R1 := SessionInformation.SqlRowsRead();
        N := Row.Count();
        S2 := SessionInformation.SqlStatementsExecuted();
        R2 := SessionInformation.SqlRowsRead();
        Res := 'found=' + Format(Found) + ' count=' + Format(N) + ' get=' + Cells.D(S0, R0, S1, R1) + ' count=' + Cells.D(S1, R1, S2, R2);
        Observer.Observe('XW', Res);
        Observer.Expect('XW', 'found=Yes count=3 get=0/0 count=0/0');
        Observer.Verify();
    end;
}

codeunit 78046 "LT SCR X WC"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Reads row 1 and every row, then commits; the next test measures.
    [Test]
    procedure A_Read()
    var
        Row: Record "LT SCR Row";
        Observer: Codeunit "Probe Observer";
    begin
        Cells.Reset();
        Row.Get(1);
        Row.FindSet();
        repeat
        until Row.Next() = 0;
        Commit();
    end;

    [Test]
    procedure B_Measure()
    var
        Row: Record "LT SCR Row";
        Found: Boolean;
        N: Integer;
        Res: Text;
        S0: BigInteger;
        R0: BigInteger;
        S1: BigInteger;
        R1: BigInteger;
        S2: BigInteger;
        R2: BigInteger;
        Observer: Codeunit "Probe Observer";
    begin
        S0 := SessionInformation.SqlStatementsExecuted();
        R0 := SessionInformation.SqlRowsRead();
        Found := Row.Get(1);
        S1 := SessionInformation.SqlStatementsExecuted();
        R1 := SessionInformation.SqlRowsRead();
        N := Row.Count();
        S2 := SessionInformation.SqlStatementsExecuted();
        R2 := SessionInformation.SqlRowsRead();
        Res := 'found=' + Format(Found) + ' count=' + Format(N) + ' get=' + Cells.D(S0, R0, S1, R1) + ' count=' + Cells.D(S1, R1, S2, R2);
        Observer.Observe('XWC', Res);
        Observer.Expect('XWC', 'found=Yes count=3 get=0/0 count=0/0');
        Observer.Verify();
    end;
}

codeunit 78047 "LT SCR X H"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "LT SCR Cells";

    // Reads row 1 and every row; the next test measures.
    [Test]
    procedure A_Read()
    var
        Row: Record "LT SCR Row";
        Observer: Codeunit "Probe Observer";
    begin
        Cells.Reset();
        Row.Get(1);
        Row.FindSet();
        repeat
        until Row.Next() = 0;
    end;

    [Test]
    procedure B_Measure()
    var
        Row: Record "LT SCR Row";
        Found: Boolean;
        N: Integer;
        Res: Text;
        S0: BigInteger;
        R0: BigInteger;
        S1: BigInteger;
        R1: BigInteger;
        S2: BigInteger;
        R2: BigInteger;
        Observer: Codeunit "Probe Observer";
    begin
        S0 := SessionInformation.SqlStatementsExecuted();
        R0 := SessionInformation.SqlRowsRead();
        Found := Row.Get(1);
        S1 := SessionInformation.SqlStatementsExecuted();
        R1 := SessionInformation.SqlRowsRead();
        N := Row.Count();
        S2 := SessionInformation.SqlStatementsExecuted();
        R2 := SessionInformation.SqlRowsRead();
        Res := 'found=' + Format(Found) + ' count=' + Format(N) + ' get=' + Cells.D(S0, R0, S1, R1) + ' count=' + Cells.D(S1, R1, S2, R2);
        Observer.Observe('XH', Res);
        Observer.Expect('XH', 'found=Yes count=3 get=0/0 count=0/0');
        Observer.Verify();
    end;
}

codeunit 78048 "LT SCR X HC"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "LT SCR Cells";

    // Reads row 1 and every row, then commits; the next test measures.
    [Test]
    procedure A_Read()
    var
        Row: Record "LT SCR Row";
        Observer: Codeunit "Probe Observer";
    begin
        Cells.Reset();
        Row.Get(1);
        Row.FindSet();
        repeat
        until Row.Next() = 0;
        Commit();
    end;

    [Test]
    procedure B_Measure()
    var
        Row: Record "LT SCR Row";
        Found: Boolean;
        N: Integer;
        Res: Text;
        S0: BigInteger;
        R0: BigInteger;
        S1: BigInteger;
        R1: BigInteger;
        S2: BigInteger;
        R2: BigInteger;
        Observer: Codeunit "Probe Observer";
    begin
        S0 := SessionInformation.SqlStatementsExecuted();
        R0 := SessionInformation.SqlRowsRead();
        Found := Row.Get(1);
        S1 := SessionInformation.SqlStatementsExecuted();
        R1 := SessionInformation.SqlRowsRead();
        N := Row.Count();
        S2 := SessionInformation.SqlStatementsExecuted();
        R2 := SessionInformation.SqlRowsRead();
        Res := 'found=' + Format(Found) + ' count=' + Format(N) + ' get=' + Cells.D(S0, R0, S1, R1) + ' count=' + Cells.D(S1, R1, S2, R2);
        Observer.Observe('XHC', Res);
        Observer.Expect('XHC', 'found=Yes count=3 get=0/0 count=0/0');
        Observer.Verify();
    end;
}

codeunit 78049 "LT SCR X F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cells: Codeunit "LT SCR Cells";

    // Reads row 1 and every row; the next test measures.
    [Test]
    procedure A_Read()
    var
        Row: Record "LT SCR Row";
        Observer: Codeunit "Probe Observer";
    begin
        Cells.Reset();
        Row.Get(1);
        Row.FindSet();
        repeat
        until Row.Next() = 0;
    end;

    [Test]
    procedure B_Measure()
    var
        Row: Record "LT SCR Row";
        Found: Boolean;
        N: Integer;
        Res: Text;
        S0: BigInteger;
        R0: BigInteger;
        S1: BigInteger;
        R1: BigInteger;
        S2: BigInteger;
        R2: BigInteger;
        Observer: Codeunit "Probe Observer";
    begin
        Cells.Settle();
        S0 := SessionInformation.SqlStatementsExecuted();
        R0 := SessionInformation.SqlRowsRead();
        Found := Row.Get(1);
        S1 := SessionInformation.SqlStatementsExecuted();
        R1 := SessionInformation.SqlRowsRead();
        N := Row.Count();
        S2 := SessionInformation.SqlStatementsExecuted();
        R2 := SessionInformation.SqlRowsRead();
        Res := 'found=' + Format(Found) + ' count=' + Format(N) + ' get=' + Cells.D(S0, R0, S1, R1) + ' count=' + Cells.D(S1, R1, S2, R2);
        Observer.Observe('XF', Res);
#if BC28PLUS
        Observer.Expect('XF', 'found=No count=0 get=1/0 count=1/1');
#else
        Observer.Expect('XF', 'found=Yes count=3 get=0/0 count=0/0');
#endif
        Observer.Verify();
    end;
}

codeunit 78050 "LT SCR X FC"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cells: Codeunit "LT SCR Cells";

    // Reads row 1 and every row, then commits; the next test measures.
    [Test]
    procedure A_Read()
    var
        Row: Record "LT SCR Row";
        Observer: Codeunit "Probe Observer";
    begin
        Cells.Reset();
        Row.Get(1);
        Row.FindSet();
        repeat
        until Row.Next() = 0;
        Commit();
    end;

    [Test]
    procedure B_Measure()
    var
        Row: Record "LT SCR Row";
        Found: Boolean;
        N: Integer;
        Res: Text;
        S0: BigInteger;
        R0: BigInteger;
        S1: BigInteger;
        R1: BigInteger;
        S2: BigInteger;
        R2: BigInteger;
        Observer: Codeunit "Probe Observer";
    begin
        Cells.Settle();
        S0 := SessionInformation.SqlStatementsExecuted();
        R0 := SessionInformation.SqlRowsRead();
        Found := Row.Get(1);
        S1 := SessionInformation.SqlStatementsExecuted();
        R1 := SessionInformation.SqlRowsRead();
        N := Row.Count();
        S2 := SessionInformation.SqlStatementsExecuted();
        R2 := SessionInformation.SqlRowsRead();
        Res := 'found=' + Format(Found) + ' count=' + Format(N) + ' get=' + Cells.D(S0, R0, S1, R1) + ' count=' + Cells.D(S1, R1, S2, R2);
        Observer.Observe('XFC', Res);
#if BC28PLUS
        Observer.Expect('XFC', 'found=No count=0 get=1/0 count=1/1');
#else
        Observer.Expect('XFC', 'found=Yes count=3 get=0/0 count=0/0');
#endif
        Observer.Verify();
    end;
}

codeunit 78051 "LT SCR Y W1"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Reads row 1 and every row; the next codeunit measures.
    [Test]
    procedure A_Read()
    var
        Row: Record "LT SCR Row";
        Observer: Codeunit "Probe Observer";
    begin
        Cells.Reset();
        Row.Get(1);
        Row.FindSet();
        repeat
        until Row.Next() = 0;
    end;
}

codeunit 78052 "LT SCR Y W2"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    [Test]
    procedure B_Measure()
    var
        Row: Record "LT SCR Row";
        Found: Boolean;
        N: Integer;
        Res: Text;
        S0: BigInteger;
        R0: BigInteger;
        S1: BigInteger;
        R1: BigInteger;
        S2: BigInteger;
        R2: BigInteger;
        Observer: Codeunit "Probe Observer";
    begin
        Cells.Settle();
        S0 := SessionInformation.SqlStatementsExecuted();
        R0 := SessionInformation.SqlRowsRead();
        Found := Row.Get(1);
        S1 := SessionInformation.SqlStatementsExecuted();
        R1 := SessionInformation.SqlRowsRead();
        N := Row.Count();
        S2 := SessionInformation.SqlStatementsExecuted();
        R2 := SessionInformation.SqlRowsRead();
        Res := 'found=' + Format(Found) + ' count=' + Format(N) + ' get=' + Cells.D(S0, R0, S1, R1) + ' count=' + Cells.D(S1, R1, S2, R2);
        Observer.Observe('YW2', Res);
        Observer.Expect('YW2', 'found=No count=0 get=1/0 count=1/1');
        Observer.Verify();
    end;
}

codeunit 78053 "LT SCR B Z1"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // nothing before; Get(1); the counters are first read after the prior part.
    [Test]
    procedure Late_Z1_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B Z1 1', Cells.Run('Z1', false));
        Observer.Expect('B Z1 1', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_Z1_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B Z1 2', Cells.Run('Z1', false));
        Observer.Expect('B Z1 2', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_Z1_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B Z1 3', Cells.Run('Z1', false));
        Observer.Expect('B Z1 3', '1/1');
        Observer.Verify();
    end;
}

codeunit 78054 "LT SCR B Z2"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // nothing before; Count; the counters are first read after the prior part.
    [Test]
    procedure Late_Z2_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B Z2 1', Cells.Run('Z2', false));
        Observer.Expect('B Z2 1', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_Z2_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B Z2 2', Cells.Run('Z2', false));
        Observer.Expect('B Z2 2', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_Z2_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B Z2 3', Cells.Run('Z2', false));
        Observer.Expect('B Z2 3', '1/1');
        Observer.Verify();
    end;
}

codeunit 78055 "LT SCR B Z3"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // nothing before; FindSet loop; the counters are first read after the prior part.
    [Test]
    procedure Late_Z3_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B Z3 1', Cells.Run('Z3', false));
        Observer.Expect('B Z3 1', '1/4');
        Observer.Verify();
    end;

    [Test]
    procedure Late_Z3_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B Z3 2', Cells.Run('Z3', false));
        Observer.Expect('B Z3 2', '1/4');
        Observer.Verify();
    end;

    [Test]
    procedure Late_Z3_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B Z3 3', Cells.Run('Z3', false));
        Observer.Expect('B Z3 3', '1/4');
        Observer.Verify();
    end;
}

codeunit 78056 "LT SCR B N1"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // nothing before; Get of a missing row; the counters are first read after the prior part.
    [Test]
    procedure Late_N1_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B N1 1', Cells.Run('N1', false));
        Observer.Expect('B N1 1', '1/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_N1_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B N1 2', Cells.Run('N1', false));
        Observer.Expect('B N1 2', '1/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_N1_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B N1 3', Cells.Run('N1', false));
        Observer.Expect('B N1 3', '1/0');
        Observer.Verify();
    end;
}

codeunit 78057 "LT SCR B N2"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get of a missing row; the same Get; the counters are first read after the prior part.
    [Test]
    procedure Late_N2_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B N2 1', Cells.Run('N2', false));
        Observer.Expect('B N2 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_N2_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B N2 2', Cells.Run('N2', false));
        Observer.Expect('B N2 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_N2_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B N2 3', Cells.Run('N2', false));
        Observer.Expect('B N2 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78058 "LT SCR B G1"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1); Get(1); the counters are first read after the prior part.
    [Test]
    procedure Late_G1_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G1 1', Cells.Run('G1', false));
        Observer.Expect('B G1 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_G1_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G1 2', Cells.Run('G1', false));
        Observer.Expect('B G1 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_G1_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G1 3', Cells.Run('G1', false));
        Observer.Expect('B G1 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78059 "LT SCR B G2"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1); Get(2); the counters are first read after the prior part.
    [Test]
    procedure Late_G2_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G2 1', Cells.Run('G2', false));
        Observer.Expect('B G2 1', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_G2_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G2 2', Cells.Run('G2', false));
        Observer.Expect('B G2 2', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_G2_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G2 3', Cells.Run('G2', false));
        Observer.Expect('B G2 3', '1/1');
        Observer.Verify();
    end;
}

codeunit 78060 "LT SCR B G3"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1); Count; the counters are first read after the prior part.
    [Test]
    procedure Late_G3_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G3 1', Cells.Run('G3', false));
        Observer.Expect('B G3 1', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_G3_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G3 2', Cells.Run('G3', false));
        Observer.Expect('B G3 2', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_G3_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G3 3', Cells.Run('G3', false));
        Observer.Expect('B G3 3', '1/1');
        Observer.Verify();
    end;
}

codeunit 78061 "LT SCR B G4"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1); IsEmpty; the counters are first read after the prior part.
    [Test]
    procedure Late_G4_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G4 1', Cells.Run('G4', false));
        Observer.Expect('B G4 1', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_G4_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G4 2', Cells.Run('G4', false));
        Observer.Expect('B G4 2', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_G4_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G4 3', Cells.Run('G4', false));
        Observer.Expect('B G4 3', '1/1');
        Observer.Verify();
    end;
}

codeunit 78062 "LT SCR B G5"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1); FindFirst; the counters are first read after the prior part.
    [Test]
    procedure Late_G5_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G5 1', Cells.Run('G5', false));
        Observer.Expect('B G5 1', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_G5_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G5 2', Cells.Run('G5', false));
        Observer.Expect('B G5 2', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_G5_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G5 3', Cells.Run('G5', false));
        Observer.Expect('B G5 3', '1/1');
        Observer.Verify();
    end;
}

codeunit 78063 "LT SCR B G6"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1); FindSet loop; the counters are first read after the prior part.
    [Test]
    procedure Late_G6_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G6 1', Cells.Run('G6', false));
        Observer.Expect('B G6 1', '1/4');
        Observer.Verify();
    end;

    [Test]
    procedure Late_G6_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G6 2', Cells.Run('G6', false));
        Observer.Expect('B G6 2', '1/4');
        Observer.Verify();
    end;

    [Test]
    procedure Late_G6_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G6 3', Cells.Run('G6', false));
        Observer.Expect('B G6 3', '1/4');
        Observer.Verify();
    end;
}

codeunit 78064 "LT SCR B G7"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1); Get(1) on a second record variable; the counters are first read after the prior part.
    [Test]
    procedure Late_G7_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G7 1', Cells.Run('G7', false));
        Observer.Expect('B G7 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_G7_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G7 2', Cells.Run('G7', false));
        Observer.Expect('B G7 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_G7_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B G7 3', Cells.Run('G7', false));
        Observer.Expect('B G7 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78065 "LT SCR B F1"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // FindSet loop; Get(2); the counters are first read after the prior part.
    [Test]
    procedure Late_F1_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F1 1', Cells.Run('F1', false));
        Observer.Expect('B F1 1', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_F1_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F1 2', Cells.Run('F1', false));
        Observer.Expect('B F1 2', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_F1_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F1 3', Cells.Run('F1', false));
        Observer.Expect('B F1 3', '1/1');
        Observer.Verify();
    end;
}

codeunit 78066 "LT SCR B F2"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // FindSet loop; Count; the counters are first read after the prior part.
    [Test]
    procedure Late_F2_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F2 1', Cells.Run('F2', false));
        Observer.Expect('B F2 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_F2_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F2 2', Cells.Run('F2', false));
        Observer.Expect('B F2 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_F2_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F2 3', Cells.Run('F2', false));
        Observer.Expect('B F2 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78067 "LT SCR B F3"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // FindSet loop; IsEmpty; the counters are first read after the prior part.
    [Test]
    procedure Late_F3_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F3 1', Cells.Run('F3', false));
        Observer.Expect('B F3 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_F3_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F3 2', Cells.Run('F3', false));
        Observer.Expect('B F3 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_F3_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F3 3', Cells.Run('F3', false));
        Observer.Expect('B F3 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78068 "LT SCR B F4"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // FindSet loop; FindFirst; the counters are first read after the prior part.
    [Test]
    procedure Late_F4_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F4 1', Cells.Run('F4', false));
        Observer.Expect('B F4 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_F4_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F4 2', Cells.Run('F4', false));
        Observer.Expect('B F4 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_F4_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F4 3', Cells.Run('F4', false));
        Observer.Expect('B F4 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78069 "LT SCR B F5"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // FindSet loop; FindSet loop; the counters are first read after the prior part.
    [Test]
    procedure Late_F5_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F5 1', Cells.Run('F5', false));
        Observer.Expect('B F5 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_F5_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F5 2', Cells.Run('F5', false));
        Observer.Expect('B F5 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_F5_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F5 3', Cells.Run('F5', false));
        Observer.Expect('B F5 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78070 "LT SCR B F6"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(2) and FindSet loop; Count (the reporter's second test); the counters are first read after the prior part.
    [Test]
    procedure Late_F6_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F6 1', Cells.Run('F6', false));
        Observer.Expect('B F6 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_F6_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F6 2', Cells.Run('F6', false));
        Observer.Expect('B F6 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_F6_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F6 3', Cells.Run('F6', false));
        Observer.Expect('B F6 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78071 "LT SCR B F7"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // SetRange(Id, 1, 2) and FindSet loop; Count with the same filter; the counters are first read after the prior part.
    [Test]
    procedure Late_F7_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F7 1', Cells.Run('F7', false));
        Observer.Expect('B F7 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_F7_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F7 2', Cells.Run('F7', false));
        Observer.Expect('B F7 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_F7_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F7 3', Cells.Run('F7', false));
        Observer.Expect('B F7 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78072 "LT SCR B F8"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // FindSet loop; SetRange(Id, 1, 2) and Count; the counters are first read after the prior part.
    [Test]
    procedure Late_F8_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F8 1', Cells.Run('F8', false));
        Observer.Expect('B F8 1', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_F8_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F8 2', Cells.Run('F8', false));
        Observer.Expect('B F8 2', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_F8_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B F8 3', Cells.Run('F8', false));
        Observer.Expect('B F8 3', '1/1');
        Observer.Verify();
    end;
}

codeunit 78073 "LT SCR B C1"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Count; Count; the counters are first read after the prior part.
    [Test]
    procedure Late_C1_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B C1 1', Cells.Run('C1', false));
        Observer.Expect('B C1 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_C1_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B C1 2', Cells.Run('C1', false));
        Observer.Expect('B C1 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_C1_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B C1 3', Cells.Run('C1', false));
        Observer.Expect('B C1 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78074 "LT SCR B C2"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // IsEmpty; IsEmpty; the counters are first read after the prior part.
    [Test]
    procedure Late_C2_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B C2 1', Cells.Run('C2', false));
        Observer.Expect('B C2 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_C2_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B C2 2', Cells.Run('C2', false));
        Observer.Expect('B C2 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_C2_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B C2 3', Cells.Run('C2', false));
        Observer.Expect('B C2 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78075 "LT SCR B C3"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // FindFirst; FindFirst; the counters are first read after the prior part.
    [Test]
    procedure Late_C3_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B C3 1', Cells.Run('C3', false));
        Observer.Expect('B C3 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_C3_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B C3 2', Cells.Run('C3', false));
        Observer.Expect('B C3 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_C3_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B C3 3', Cells.Run('C3', false));
        Observer.Expect('B C3 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78076 "LT SCR B C4"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Count; Get(1); the counters are first read after the prior part.
    [Test]
    procedure Late_C4_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B C4 1', Cells.Run('C4', false));
        Observer.Expect('B C4 1', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_C4_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B C4 2', Cells.Run('C4', false));
        Observer.Expect('B C4 2', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_C4_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B C4 3', Cells.Run('C4', false));
        Observer.Expect('B C4 3', '1/1');
        Observer.Verify();
    end;
}

codeunit 78077 "LT SCR B K1"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1), Commit; Get(1); the counters are first read after the prior part.
    [Test]
    procedure Late_K1_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B K1 1', Cells.Run('K1', false));
        Observer.Expect('B K1 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_K1_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B K1 2', Cells.Run('K1', false));
        Observer.Expect('B K1 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_K1_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B K1 3', Cells.Run('K1', false));
        Observer.Expect('B K1 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78078 "LT SCR B K2"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1); Commit and Get(1); the counters are first read after the prior part.
    [Test]
    procedure Late_K2_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B K2 1', Cells.Run('K2', false));
        Observer.Expect('B K2 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_K2_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B K2 2', Cells.Run('K2', false));
        Observer.Expect('B K2 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_K2_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B K2 3', Cells.Run('K2', false));
        Observer.Expect('B K2 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78079 "LT SCR B K3"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // FindSet loop, Commit; Count; the counters are first read after the prior part.
    [Test]
    procedure Late_K3_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B K3 1', Cells.Run('K3', false));
        Observer.Expect('B K3 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_K3_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B K3 2', Cells.Run('K3', false));
        Observer.Expect('B K3 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_K3_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B K3 3', Cells.Run('K3', false));
        Observer.Expect('B K3 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78080 "LT SCR B K4"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // FindSet loop, Commit; Get(2); the counters are first read after the prior part.
    [Test]
    procedure Late_K4_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B K4 1', Cells.Run('K4', false));
        Observer.Expect('B K4 1', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_K4_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B K4 2', Cells.Run('K4', false));
        Observer.Expect('B K4 2', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_K4_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B K4 3', Cells.Run('K4', false));
        Observer.Expect('B K4 3', '1/1');
        Observer.Verify();
    end;
}

codeunit 78081 "LT SCR B W1"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1), Get(3) and Modify of row 3; Get(1); the counters are first read after the prior part.
    [Test]
    procedure Late_W1_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W1 1', Cells.Run('W1', false));
        Observer.Expect('B W1 1', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_W1_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W1 2', Cells.Run('W1', false));
        Observer.Expect('B W1 2', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_W1_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W1 3', Cells.Run('W1', false));
        Observer.Expect('B W1 3', '1/1');
        Observer.Verify();
    end;
}

codeunit 78082 "LT SCR B W2"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1), Modify of row 1; Get(1); the counters are first read after the prior part.
    [Test]
    procedure Late_W2_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W2 1', Cells.Run('W2', false));
        Observer.Expect('B W2 1', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_W2_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W2 2', Cells.Run('W2', false));
        Observer.Expect('B W2 2', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_W2_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W2 3', Cells.Run('W2', false));
        Observer.Expect('B W2 3', '1/1');
        Observer.Verify();
    end;
}

codeunit 78083 "LT SCR B W3"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1), Insert of row 10; Get(1); the counters are first read after the prior part.
    [Test]
    procedure Late_W3_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W3 1', Cells.Run('W3', false));
        Observer.Expect('B W3 1', '2/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_W3_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W3 2', Cells.Run('W3', false));
        Observer.Expect('B W3 2', '2/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_W3_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W3 3', Cells.Run('W3', false));
        Observer.Expect('B W3 3', '2/1');
        Observer.Verify();
    end;
}

codeunit 78084 "LT SCR B W4"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1), Get(3) and Delete of row 3; Get(1); the counters are first read after the prior part.
    [Test]
    procedure Late_W4_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W4 1', Cells.Run('W4', false));
        Observer.Expect('B W4 1', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_W4_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W4 2', Cells.Run('W4', false));
        Observer.Expect('B W4 2', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_W4_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W4 3', Cells.Run('W4', false));
        Observer.Expect('B W4 3', '1/1');
        Observer.Verify();
    end;
}

codeunit 78085 "LT SCR B W5"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // FindSet loop, Get(3) and Modify of row 3; Count; the counters are first read after the prior part.
    [Test]
    procedure Late_W5_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W5 1', Cells.Run('W5', false));
        Observer.Expect('B W5 1', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_W5_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W5 2', Cells.Run('W5', false));
        Observer.Expect('B W5 2', '1/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_W5_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W5 3', Cells.Run('W5', false));
        Observer.Expect('B W5 3', '1/1');
        Observer.Verify();
    end;
}

codeunit 78086 "LT SCR B W6"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // FindSet loop, Insert of row 10; Count; the counters are first read after the prior part.
    [Test]
    procedure Late_W6_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W6 1', Cells.Run('W6', false));
        Observer.Expect('B W6 1', '2/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_W6_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W6 2', Cells.Run('W6', false));
        Observer.Expect('B W6 2', '2/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_W6_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W6 3', Cells.Run('W6', false));
        Observer.Expect('B W6 3', '2/1');
        Observer.Verify();
    end;
}

codeunit 78087 "LT SCR B W7"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1); Insert of row 10 and Get(1); the counters are first read after the prior part.
    [Test]
    procedure Late_W7_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W7 1', Cells.Run('W7', false));
        Observer.Expect('B W7 1', '2/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_W7_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W7 2', Cells.Run('W7', false));
        Observer.Expect('B W7 2', '2/1');
        Observer.Verify();
    end;

    [Test]
    procedure Late_W7_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B W7 3', Cells.Run('W7', false));
        Observer.Expect('B W7 3', '2/1');
        Observer.Verify();
    end;
}

codeunit 78088 "LT SCR B O1"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1), Insert into another table; Get(1); the counters are first read after the prior part.
    [Test]
    procedure Late_O1_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B O1 1', Cells.Run('O1', false));
        Observer.Expect('B O1 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_O1_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B O1 2', Cells.Run('O1', false));
        Observer.Expect('B O1 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_O1_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B O1 3', Cells.Run('O1', false));
        Observer.Expect('B O1 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78089 "LT SCR B O2"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1), Get and Modify in another table; Get(1); the counters are first read after the prior part.
    [Test]
    procedure Late_O2_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B O2 1', Cells.Run('O2', false));
        Observer.Expect('B O2 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_O2_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B O2 2', Cells.Run('O2', false));
        Observer.Expect('B O2 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_O2_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B O2 3', Cells.Run('O2', false));
        Observer.Expect('B O2 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78090 "LT SCR B O3"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // FindSet loop, Insert into another table; Count; the counters are first read after the prior part.
    [Test]
    procedure Late_O3_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B O3 1', Cells.Run('O3', false));
        Observer.Expect('B O3 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_O3_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B O3 2', Cells.Run('O3', false));
        Observer.Expect('B O3 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_O3_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B O3 3', Cells.Run('O3', false));
        Observer.Expect('B O3 3', '0/0');
        Observer.Verify();
    end;
}

codeunit 78091 "LT SCR B O4"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT SCR Cells";

    // Get(1), Get in another table; Get(1); the counters are first read after the prior part.
    [Test]
    procedure Late_O4_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B O4 1', Cells.Run('O4', false));
        Observer.Expect('B O4 1', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_O4_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B O4 2', Cells.Run('O4', false));
        Observer.Expect('B O4 2', '0/0');
        Observer.Verify();
    end;

    [Test]
    procedure Late_O4_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('B O4 3', Cells.Run('O4', false));
        Observer.Expect('B O4 3', '0/0');
        Observer.Verify();
    end;
}

