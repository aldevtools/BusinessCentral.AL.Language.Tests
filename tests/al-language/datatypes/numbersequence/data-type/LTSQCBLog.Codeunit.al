// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner issue 10157, part of 8002): NumberSequence.Next across the tests of one test codeunit at three boundaries
//   that SeqCompanyChain.al (this folder) does not cover: a Commit() in test A, the first Next in a later test, and a Next
//   inside an asserterror. Each shape twice: a company-specific sequence (the overloads without CompanySpecific, tag C) and
//   a sequence with CompanySpecific = false (tag F). Seed 100, increment 1.
// Shape: codeunit "LT SQCB Setup" (the lowest id of this file) makes every sequence in its OnRun and commits. Each cell is
//   one test codeunit; test Z asserts the log of the tests before it:
//   - CA: test A inserts a row, takes one Next, then Commit(). Tests B and C read the cell's rows and Current, then take Next.
//   - CB: as CA, but A calls Commit() before its Next.
//   - LATE: tests A and B do not touch the sequence; test C takes the first Next; test D reads Current and takes Next.
//   - E1: test A takes its only Next inside asserterror (a procedure that calls Next, then Error); B and C read and draw.
//   - E2: test A takes one Next, then one more inside asserterror (inner), then reads Current; B and C read and draw.
//   - "LT SQCB Cross", the codeunit after the cells, reads every sequence again (Current relative to the seed) and counts
//     the cell's rows.
//   No codeunit has TestPermissions = Disabled, so every CI leg runs them through Microsoft's "Test Runner - Isol. Codeunit"
//   (130450), the route of BcContainerHelper and of SeqCompanyChain.al.
// Values: S = the number the cell's first Next returned; later numbers are relative to S. seedoff = S relative to the seed.
//   cur = Current, next = the number Next returned, inner = the number the Next inside asserterror returned, rows = rows of
//   the cell in the table when the test began.
// Measured (BC on Linux, standalone app with the same cells and the same setup by OnRun; BC 29.0, 28.5, 27.5, identical):
//   - No Next is undone, at any of the three boundaries, company-specific or not:
//     - Commit after or before the Next: B reads Current S, takes S+1; C reads S+1, takes S+2.
//     - First Next in test C: it returns the seed; D reads Current S, takes S+1.
//     - Next inside asserterror: the error rolls back nothing of the sequence. E1: A reads Current S after the asserterror,
//       B reads S and takes S+1. E2: the inner Next returns S+1, A reads Current S+1, B takes S+2.
//   - The Commit in test A makes its row visible to B and C (rows=1), but the next codeunit counts 0 rows: the codeunit's
//     rollback removes the committed row. The numbers survive it: Cross reads seed+2 (CA, CB, E1), seed+1 (LATE), seed+3 (E2).
// BC versions: 27.5, 28.5, 29.0

table 82899 "LT SQCB Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Cell; Code[30]) { }
        field(2; Id; Integer) { }
    }

    keys
    {
        key(PK; Cell, Id) { }
    }
}

// singleinstance-shared-on-purpose: the log of every cell codeunit of this file. Each codeunit writes only its own cell's
// entry (keyed by the sequence name) in its tests and reads it in its last test, so no codeunit sees another one's entry.
codeunit 82900 "LT SQCB Log"
{
    SingleInstance = true;

    var
        Lines: Dictionary of [Text, Text];
        Starts: Dictionary of [Text, BigInteger];

    procedure Add(Cell: Text; Line: Text)
    var
        Old: Text;
    begin
        if Lines.Get(Cell, Old) then
            Lines.Set(Cell, Old + ' | ' + Line)
        else
            Lines.Add(Cell, Line);
    end;

    procedure Get(Cell: Text): Text
    var
        Old: Text;
    begin
        if Lines.Get(Cell, Old) then
            exit(Old);
        exit('nolog');
    end;

    procedure SetStart(Cell: Text; Value: BigInteger)
    begin
        Starts.Set(Cell, Value);
    end;

    procedure Start(Cell: Text): BigInteger
    var
        Value: BigInteger;
    begin
        if Starts.Get(Cell, Value) then
            exit(Value);
        Error('no start for %1', Cell);
    end;
}

codeunit 82901 "LT SQCB Seq"
{
    // Def = true: the overloads without CompanySpecific (a company-specific sequence); false: CompanySpecific = false.
    procedure Make(Name: Text; Def: Boolean; Seed: BigInteger; Inc: Integer)
    begin
        if Def then begin
            if not NumberSequence.Exists(Name) then
                NumberSequence.Insert(Name, Seed, Inc);
        end else
            if not NumberSequence.Exists(Name, false) then
                NumberSequence.Insert(Name, Seed, Inc, false);
    end;

    procedure Ex(Name: Text; Def: Boolean): Boolean
    begin
        if Def then
            exit(NumberSequence.Exists(Name));
        exit(NumberSequence.Exists(Name, false));
    end;

    procedure Cur(Name: Text; Def: Boolean): BigInteger
    begin
        if Def then
            exit(NumberSequence.Current(Name));
        exit(NumberSequence.Current(Name, false));
    end;

    procedure Nx(Name: Text; Def: Boolean): BigInteger
    begin
        if Def then
            exit(NumberSequence.Next(Name));
        exit(NumberSequence.Next(Name, false));
    end;

    // Next, then an error: the caller wraps it in asserterror.
    procedure NxThenError(Name: Text; Def: Boolean; var Value: BigInteger)
    begin
        Value := Nx(Name, Def);
        Error('probe error after Next');
    end;

    // Value relative to Base in steps of Inc: S+n.
    procedure Rel(Value: BigInteger; Base: BigInteger; Inc: Integer): Text
    begin
        if (Value - Base) mod Inc <> 0 then
            exit('S+' + Format(Value - Base) + 'raw');
        if Value >= Base then
            exit('S+' + Format((Value - Base) div Inc));
        exit('S-' + Format((Base - Value) div Inc));
    end;

    procedure Rows(Cell: Text): Integer
    var
        R: Record "LT SQCB Row";
    begin
        R.SetRange(Cell, Cell);
        exit(R.Count());
    end;

    procedure AddRow(Cell: Text; Id: Integer)
    var
        R: Record "LT SQCB Row";
    begin
        R.Cell := CopyStr(Cell, 1, MaxStrLen(R.Cell));
        R.Id := Id;
        R.Insert();
    end;
}

codeunit 82902 "LT SQCB Setup"
{
    Subtype = Test;

    trigger OnRun()
    var
        Seq: Codeunit "LT SQCB Seq";
    begin
        Seq.Make('LTSQCB-CCA', true, 100, 1);
        Seq.Make('LTSQCB-FCA', false, 100, 1);
        Seq.Make('LTSQCB-CCB', true, 100, 1);
        Seq.Make('LTSQCB-FCB', false, 100, 1);
        Seq.Make('LTSQCB-CLATE', true, 100, 1);
        Seq.Make('LTSQCB-FLATE', false, 100, 1);
        Seq.Make('LTSQCB-CE1', true, 100, 1);
        Seq.Make('LTSQCB-FE1', false, 100, 1);
        Seq.Make('LTSQCB-CE2', true, 100, 1);
        Seq.Make('LTSQCB-FE2', false, 100, 1);
        Commit();
    end;

    [Test]
    procedure Setup_SequencesExist()
    var
        Seq: Codeunit "LT SQCB Seq";
        Log: Codeunit "LT SQCB Log";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Add('setup', 'CCA=' + Format(Seq.Ex('LTSQCB-CCA', true)));
        Log.Add('setup', 'FCA=' + Format(Seq.Ex('LTSQCB-FCA', false)));
        Log.Add('setup', 'CCB=' + Format(Seq.Ex('LTSQCB-CCB', true)));
        Log.Add('setup', 'FCB=' + Format(Seq.Ex('LTSQCB-FCB', false)));
        Log.Add('setup', 'CLATE=' + Format(Seq.Ex('LTSQCB-CLATE', true)));
        Log.Add('setup', 'FLATE=' + Format(Seq.Ex('LTSQCB-FLATE', false)));
        Log.Add('setup', 'CE1=' + Format(Seq.Ex('LTSQCB-CE1', true)));
        Log.Add('setup', 'FE1=' + Format(Seq.Ex('LTSQCB-FE1', false)));
        Log.Add('setup', 'CE2=' + Format(Seq.Ex('LTSQCB-CE2', true)));
        Log.Add('setup', 'FE2=' + Format(Seq.Ex('LTSQCB-FE2', false)));
        Observer.Observe('log', Log.Get('setup'));
        Observer.Expect('log', 'CCA=Yes | FCA=Yes | CCB=Yes | FCB=Yes | CLATE=Yes | FLATE=Yes | CE1=Yes | FE1=Yes | CE2=Yes | FE2=Yes');
        Observer.Verify();
    end;
}

codeunit 82903 "LT SQCB CCA"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCB Seq";
        Log: Codeunit "LT SQCB Log";

    [Test]
    procedure A_DrawThenCommit()
    var
        V: BigInteger;
    begin
        Seq.AddRow('LTSQCB-CCA', 1);
        V := Seq.Nx('LTSQCB-CCA', true);
        Log.SetStart('LTSQCB-CCA', V);
        Commit();
        Log.Add('LTSQCB-CCA', 'a:seedoff=' + Seq.Rel(V, 100, 1) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-CCA', true), V, 1));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-CCA');
        Log.Add('LTSQCB-CCA', 'b:rows=' + Format(Seq.Rows('LTSQCB-CCA')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-CCA', true), S, 1));
        V := Seq.Nx('LTSQCB-CCA', true);
        Log.Add('LTSQCB-CCA', 'b:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-CCA');
        Log.Add('LTSQCB-CCA', 'c:rows=' + Format(Seq.Rows('LTSQCB-CCA')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-CCA', true), S, 1));
        V := Seq.Nx('LTSQCB-CCA', true);
        Log.Add('LTSQCB-CCA', 'c:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCB-CCA'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 82904 "LT SQCB FCA"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCB Seq";
        Log: Codeunit "LT SQCB Log";

    [Test]
    procedure A_DrawThenCommit()
    var
        V: BigInteger;
    begin
        Seq.AddRow('LTSQCB-FCA', 1);
        V := Seq.Nx('LTSQCB-FCA', false);
        Log.SetStart('LTSQCB-FCA', V);
        Commit();
        Log.Add('LTSQCB-FCA', 'a:seedoff=' + Seq.Rel(V, 100, 1) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-FCA', false), V, 1));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-FCA');
        Log.Add('LTSQCB-FCA', 'b:rows=' + Format(Seq.Rows('LTSQCB-FCA')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-FCA', false), S, 1));
        V := Seq.Nx('LTSQCB-FCA', false);
        Log.Add('LTSQCB-FCA', 'b:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-FCA');
        Log.Add('LTSQCB-FCA', 'c:rows=' + Format(Seq.Rows('LTSQCB-FCA')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-FCA', false), S, 1));
        V := Seq.Nx('LTSQCB-FCA', false);
        Log.Add('LTSQCB-FCA', 'c:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCB-FCA'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 82905 "LT SQCB CCB"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCB Seq";
        Log: Codeunit "LT SQCB Log";

    [Test]
    procedure A_CommitThenDraw()
    var
        V: BigInteger;
    begin
        Seq.AddRow('LTSQCB-CCB', 1);
        Commit();
        V := Seq.Nx('LTSQCB-CCB', true);
        Log.SetStart('LTSQCB-CCB', V);
        Log.Add('LTSQCB-CCB', 'a:seedoff=' + Seq.Rel(V, 100, 1) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-CCB', true), V, 1));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-CCB');
        Log.Add('LTSQCB-CCB', 'b:rows=' + Format(Seq.Rows('LTSQCB-CCB')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-CCB', true), S, 1));
        V := Seq.Nx('LTSQCB-CCB', true);
        Log.Add('LTSQCB-CCB', 'b:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-CCB');
        Log.Add('LTSQCB-CCB', 'c:rows=' + Format(Seq.Rows('LTSQCB-CCB')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-CCB', true), S, 1));
        V := Seq.Nx('LTSQCB-CCB', true);
        Log.Add('LTSQCB-CCB', 'c:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCB-CCB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 82906 "LT SQCB FCB"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCB Seq";
        Log: Codeunit "LT SQCB Log";

    [Test]
    procedure A_CommitThenDraw()
    var
        V: BigInteger;
    begin
        Seq.AddRow('LTSQCB-FCB', 1);
        Commit();
        V := Seq.Nx('LTSQCB-FCB', false);
        Log.SetStart('LTSQCB-FCB', V);
        Log.Add('LTSQCB-FCB', 'a:seedoff=' + Seq.Rel(V, 100, 1) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-FCB', false), V, 1));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-FCB');
        Log.Add('LTSQCB-FCB', 'b:rows=' + Format(Seq.Rows('LTSQCB-FCB')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-FCB', false), S, 1));
        V := Seq.Nx('LTSQCB-FCB', false);
        Log.Add('LTSQCB-FCB', 'b:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-FCB');
        Log.Add('LTSQCB-FCB', 'c:rows=' + Format(Seq.Rows('LTSQCB-FCB')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-FCB', false), S, 1));
        V := Seq.Nx('LTSQCB-FCB', false);
        Log.Add('LTSQCB-FCB', 'c:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCB-FCB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 82907 "LT SQCB CLATE"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCB Seq";
        Log: Codeunit "LT SQCB Log";

    [Test]
    procedure A_NoTouch()
    begin
        Log.Add('LTSQCB-CLATE', 'a:none');
    end;

    [Test]
    procedure B_NoTouch()
    begin
        Log.Add('LTSQCB-CLATE', 'b:none');
    end;

    [Test]
    procedure C_FirstDraw()
    var
        V: BigInteger;
    begin
        V := Seq.Nx('LTSQCB-CLATE', true);
        Log.SetStart('LTSQCB-CLATE', V);
        Log.Add('LTSQCB-CLATE', 'c:seedoff=' + Seq.Rel(V, 100, 1));
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-CLATE');
        Log.Add('LTSQCB-CLATE', 'd:rows=' + Format(Seq.Rows('LTSQCB-CLATE')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-CLATE', true), S, 1));
        V := Seq.Nx('LTSQCB-CLATE', true);
        Log.Add('LTSQCB-CLATE', 'd:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCB-CLATE'));
        Observer.Expect('log', 'a:none | b:none | c:seedoff=S+0 | d:rows=0;cur=S+0 | d:next=S+1');
        Observer.Verify();
    end;
}

codeunit 82908 "LT SQCB FLATE"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCB Seq";
        Log: Codeunit "LT SQCB Log";

    [Test]
    procedure A_NoTouch()
    begin
        Log.Add('LTSQCB-FLATE', 'a:none');
    end;

    [Test]
    procedure B_NoTouch()
    begin
        Log.Add('LTSQCB-FLATE', 'b:none');
    end;

    [Test]
    procedure C_FirstDraw()
    var
        V: BigInteger;
    begin
        V := Seq.Nx('LTSQCB-FLATE', false);
        Log.SetStart('LTSQCB-FLATE', V);
        Log.Add('LTSQCB-FLATE', 'c:seedoff=' + Seq.Rel(V, 100, 1));
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-FLATE');
        Log.Add('LTSQCB-FLATE', 'd:rows=' + Format(Seq.Rows('LTSQCB-FLATE')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-FLATE', false), S, 1));
        V := Seq.Nx('LTSQCB-FLATE', false);
        Log.Add('LTSQCB-FLATE', 'd:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCB-FLATE'));
        Observer.Expect('log', 'a:none | b:none | c:seedoff=S+0 | d:rows=0;cur=S+0 | d:next=S+1');
        Observer.Verify();
    end;
}

codeunit 82909 "LT SQCB CE1"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCB Seq";
        Log: Codeunit "LT SQCB Log";

    [Test]
    procedure A_DrawInAsserterror()
    var
        V: BigInteger;
    begin
        asserterror Seq.NxThenError('LTSQCB-CE1', true, V);
        Log.SetStart('LTSQCB-CE1', V);
        Log.Add('LTSQCB-CE1', 'a:seedoff=' + Seq.Rel(V, 100, 1) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-CE1', true), V, 1));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-CE1');
        Log.Add('LTSQCB-CE1', 'b:rows=' + Format(Seq.Rows('LTSQCB-CE1')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-CE1', true), S, 1));
        V := Seq.Nx('LTSQCB-CE1', true);
        Log.Add('LTSQCB-CE1', 'b:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-CE1');
        Log.Add('LTSQCB-CE1', 'c:rows=' + Format(Seq.Rows('LTSQCB-CE1')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-CE1', true), S, 1));
        V := Seq.Nx('LTSQCB-CE1', true);
        Log.Add('LTSQCB-CE1', 'c:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCB-CE1'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 82910 "LT SQCB FE1"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCB Seq";
        Log: Codeunit "LT SQCB Log";

    [Test]
    procedure A_DrawInAsserterror()
    var
        V: BigInteger;
    begin
        asserterror Seq.NxThenError('LTSQCB-FE1', false, V);
        Log.SetStart('LTSQCB-FE1', V);
        Log.Add('LTSQCB-FE1', 'a:seedoff=' + Seq.Rel(V, 100, 1) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-FE1', false), V, 1));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-FE1');
        Log.Add('LTSQCB-FE1', 'b:rows=' + Format(Seq.Rows('LTSQCB-FE1')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-FE1', false), S, 1));
        V := Seq.Nx('LTSQCB-FE1', false);
        Log.Add('LTSQCB-FE1', 'b:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-FE1');
        Log.Add('LTSQCB-FE1', 'c:rows=' + Format(Seq.Rows('LTSQCB-FE1')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-FE1', false), S, 1));
        V := Seq.Nx('LTSQCB-FE1', false);
        Log.Add('LTSQCB-FE1', 'c:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCB-FE1'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 82911 "LT SQCB CE2"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCB Seq";
        Log: Codeunit "LT SQCB Log";

    [Test]
    procedure A_DrawThenDrawInAsserterror()
    var
        V: BigInteger;
        W: BigInteger;
    begin
        V := Seq.Nx('LTSQCB-CE2', true);
        Log.SetStart('LTSQCB-CE2', V);
        asserterror Seq.NxThenError('LTSQCB-CE2', true, W);
        Log.Add('LTSQCB-CE2', 'a:seedoff=' + Seq.Rel(V, 100, 1) + ';inner=' + Seq.Rel(W, V, 1) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-CE2', true), V, 1));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-CE2');
        Log.Add('LTSQCB-CE2', 'b:rows=' + Format(Seq.Rows('LTSQCB-CE2')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-CE2', true), S, 1));
        V := Seq.Nx('LTSQCB-CE2', true);
        Log.Add('LTSQCB-CE2', 'b:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-CE2');
        Log.Add('LTSQCB-CE2', 'c:rows=' + Format(Seq.Rows('LTSQCB-CE2')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-CE2', true), S, 1));
        V := Seq.Nx('LTSQCB-CE2', true);
        Log.Add('LTSQCB-CE2', 'c:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCB-CE2'));
        Observer.Expect('log', 'a:seedoff=S+0;inner=S+1;cur=S+1 | b:rows=0;cur=S+1 | b:next=S+2 | c:rows=0;cur=S+2 | c:next=S+3');
        Observer.Verify();
    end;
}

codeunit 82912 "LT SQCB FE2"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCB Seq";
        Log: Codeunit "LT SQCB Log";

    [Test]
    procedure A_DrawThenDrawInAsserterror()
    var
        V: BigInteger;
        W: BigInteger;
    begin
        V := Seq.Nx('LTSQCB-FE2', false);
        Log.SetStart('LTSQCB-FE2', V);
        asserterror Seq.NxThenError('LTSQCB-FE2', false, W);
        Log.Add('LTSQCB-FE2', 'a:seedoff=' + Seq.Rel(V, 100, 1) + ';inner=' + Seq.Rel(W, V, 1) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-FE2', false), V, 1));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-FE2');
        Log.Add('LTSQCB-FE2', 'b:rows=' + Format(Seq.Rows('LTSQCB-FE2')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-FE2', false), S, 1));
        V := Seq.Nx('LTSQCB-FE2', false);
        Log.Add('LTSQCB-FE2', 'b:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('LTSQCB-FE2');
        Log.Add('LTSQCB-FE2', 'c:rows=' + Format(Seq.Rows('LTSQCB-FE2')) + ';cur=' + Seq.Rel(Seq.Cur('LTSQCB-FE2', false), S, 1));
        V := Seq.Nx('LTSQCB-FE2', false);
        Log.Add('LTSQCB-FE2', 'c:next=' + Seq.Rel(V, S, 1));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCB-FE2'));
        Observer.Expect('log', 'a:seedoff=S+0;inner=S+1;cur=S+1 | b:rows=0;cur=S+1 | b:next=S+2 | c:rows=0;cur=S+2 | c:next=S+3');
        Observer.Verify();
    end;
}

codeunit 82913 "LT SQCB Cross"
{
    Subtype = Test;

    [Test]
    procedure Cross_ReadAll()
    var
        Seq: Codeunit "LT SQCB Seq";
        Log: Codeunit "LT SQCB Log";
        Observer: Codeunit "Probe Observer";
    begin
        if Seq.Ex('LTSQCB-CCA', true) then
            Log.Add('cross', 'CCA:cur=' + Seq.Rel(Seq.Cur('LTSQCB-CCA', true), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCB-CCA')))
        else
            Log.Add('cross', 'CCA:missing');
        if Seq.Ex('LTSQCB-FCA', false) then
            Log.Add('cross', 'FCA:cur=' + Seq.Rel(Seq.Cur('LTSQCB-FCA', false), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCB-FCA')))
        else
            Log.Add('cross', 'FCA:missing');
        if Seq.Ex('LTSQCB-CCB', true) then
            Log.Add('cross', 'CCB:cur=' + Seq.Rel(Seq.Cur('LTSQCB-CCB', true), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCB-CCB')))
        else
            Log.Add('cross', 'CCB:missing');
        if Seq.Ex('LTSQCB-FCB', false) then
            Log.Add('cross', 'FCB:cur=' + Seq.Rel(Seq.Cur('LTSQCB-FCB', false), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCB-FCB')))
        else
            Log.Add('cross', 'FCB:missing');
        if Seq.Ex('LTSQCB-CLATE', true) then
            Log.Add('cross', 'CLATE:cur=' + Seq.Rel(Seq.Cur('LTSQCB-CLATE', true), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCB-CLATE')))
        else
            Log.Add('cross', 'CLATE:missing');
        if Seq.Ex('LTSQCB-FLATE', false) then
            Log.Add('cross', 'FLATE:cur=' + Seq.Rel(Seq.Cur('LTSQCB-FLATE', false), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCB-FLATE')))
        else
            Log.Add('cross', 'FLATE:missing');
        if Seq.Ex('LTSQCB-CE1', true) then
            Log.Add('cross', 'CE1:cur=' + Seq.Rel(Seq.Cur('LTSQCB-CE1', true), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCB-CE1')))
        else
            Log.Add('cross', 'CE1:missing');
        if Seq.Ex('LTSQCB-FE1', false) then
            Log.Add('cross', 'FE1:cur=' + Seq.Rel(Seq.Cur('LTSQCB-FE1', false), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCB-FE1')))
        else
            Log.Add('cross', 'FE1:missing');
        if Seq.Ex('LTSQCB-CE2', true) then
            Log.Add('cross', 'CE2:cur=' + Seq.Rel(Seq.Cur('LTSQCB-CE2', true), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCB-CE2')))
        else
            Log.Add('cross', 'CE2:missing');
        if Seq.Ex('LTSQCB-FE2', false) then
            Log.Add('cross', 'FE2:cur=' + Seq.Rel(Seq.Cur('LTSQCB-FE2', false), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCB-FE2')))
        else
            Log.Add('cross', 'FE2:missing');
        Observer.Observe('log', Log.Get('cross'));
        Observer.Expect('log', 'CCA:cur=seed+2,rows=0 | FCA:cur=seed+2,rows=0 | CCB:cur=seed+2,rows=0 | FCB:cur=seed+2,rows=0 | CLATE:cur=seed+1,rows=0 | FLATE:cur=seed+1,rows=0 | CE1:cur=seed+2,rows=0 | FE1:cur=seed+2,rows=0 | CE2:cur=seed+3,rows=0 | FE2:cur=seed+3,rows=0');
        Observer.Verify();
    end;
}
