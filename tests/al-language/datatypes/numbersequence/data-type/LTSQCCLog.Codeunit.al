// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner issue 10157, part of 8002): a chain of NumberSequence.Next over the tests of one test codeunit, with no Commit()
//   in any test, on a COMPANY-SPECIFIC sequence (the overloads without CompanySpecific, as No. Series' "Sequence" implementation
//   calls them; datatypes/numbersequence/data-type/TestNumberSequence.al pins that they make a company-specific sequence). Corpus PR 1749 measures
//   such chains only for sequences with CompanySpecific = false (its cell C1); its company-specific cells D1 and D2 change the
//   sequence only in test a. Neighbours: SeqCarry.al and SeqOverloads.al (this folder).
// Shape: codeunit "LT SQCC Setup" (the lowest id of this file) makes every sequence in its OnRun and commits, so each cell's
//   sequence exists before the cell's codeunit begins and the cell's OnRun does not touch it. Each cell is one test codeunit:
//   - chain cells: test A takes one Next; tests B, C and D each read Exists and Current, then take one more Next; test Z
//     asserts the log of A to D. So test B reads after a chain of one Next (in A), C after two (A, B), D after three.
//   - reader cells (R*): A and B take one Next each; test C only reads, with Current (RCUR), Exists (REX) or Next (RNX).
//   - axes: D* = company-specific (overloads without CompanySpecific), F* = CompanySpecific false (the control, C1's shape);
//     seed 0 or 100; increment 1 (i1) or 10 (i10); Next directly (N) or inside a [TryFunction] (T); with R: each test also
//     inserts a row of the file's own table beside its Next and reads how many rows of the cell it finds first.
//   - "LT SQCC Cross", the codeunit after the cells, reads every cell's sequence again (Current relative to the seed) and
//     counts the cell's rows.
//   No codeunit has TestPermissions = Disabled, so every CI leg runs them through Microsoft's "Test Runner - Isol. Codeunit"
//   (130450), the route of BcContainerHelper.
// Values: S = the number test A's Next returned; every later number is relative to S in steps of the increment (S+2 = two
//   steps after S). seedoff = S relative to the seed. cur = Current, next = the number Next returned, rows = rows of the
//   cell in the table when the test began.
// Measured (BC on Linux, standalone app with the same cells, the sequences made by an install codeunit; BC 29.0, 28.5, 27.5):
//   - No Next is undone: not between the tests of a codeunit, not at the end of the codeunit. Test B reads Current = S, C reads
//     S+1, D reads S+2; each Next continues from the last one. The same for seed 0 and 100, increment 1 and 10, directly and
//     through a TryFunction, with and without a row insert, company-specific and CompanySpecific = false.
//   - The first Next of a fresh sequence returns its seed (seedoff=S+0).
//   - A reader test after two Nexts reads Current S+1, Exists Yes, Next S+2.
//   - The next codeunit reads Current seed+3 (seed+1 after a reader cell's two Nexts, seed+2 after RNX): the numbers survive
//     the codeunit's rollback. The rows do not: it counts 0 rows of every cell. Inside the codeunit the rows carry (1, 2, 3).
// BC versions: 27.5, 28.5, 29.0

table 82870 "LT SQCC Row"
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
codeunit 82871 "LT SQCC Log"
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
        Error('test a of %1 did not run', Cell);
    end;
}

codeunit 82872 "LT SQCC Seq"
{
    // Def = true: the overloads without CompanySpecific (a company-specific sequence, datatypes/numbersequence/data-type/TestNumberSequence.al);
    // false: the overloads with CompanySpecific = false (a sequence of every company), the control.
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

    [TryFunction]
    procedure TryNx(Name: Text; Def: Boolean; var Value: BigInteger)
    begin
        if Def then
            Value := NumberSequence.Next(Name)
        else
            Value := NumberSequence.Next(Name, false);
    end;

    // Value relative to Base in steps of Inc: S+n (S = Base).
    procedure Rel(Value: BigInteger; Base: BigInteger; Inc: Integer): Text
    begin
        if (Value - Base) mod Inc <> 0 then
            exit('S+' + Format(Value - Base) + 'raw');
        if Value >= Base then
            exit('S+' + Format((Value - Base) div Inc));
        exit('S-' + Format((Base - Value) div Inc));
    end;

    // One draw of the chain: Next directly, or through the TryFunction as No. Series' "Sequence" implementation draws.
    procedure Draw(Name: Text; Def: Boolean; UseTry: Boolean; var Value: BigInteger): Text
    begin
        if UseTry then begin
            if not TryNx(Name, Def, Value) then
                exit('tryfail');
            exit('');
        end;
        Value := Nx(Name, Def);
        exit('');
    end;

    procedure Rows(Cell: Text): Integer
    var
        R: Record "LT SQCC Row";
    begin
        R.SetRange(Cell, Cell);
        exit(R.Count());
    end;

    procedure AddRow(Cell: Text; Id: Integer)
    var
        R: Record "LT SQCC Row";
    begin
        R.Cell := CopyStr(Cell, 1, MaxStrLen(R.Cell));
        R.Id := Id;
        R.Insert();
    end;
}

codeunit 82873 "LT SQCC Setup"
{
    Subtype = Test;

    trigger OnRun()
    var
        Seq: Codeunit "LT SQCC Seq";
    begin
        Seq.Make('LTSQCC-D0i1N', true, 0, 1);
        Seq.Make('LTSQCC-D0i1NR', true, 0, 1);
        Seq.Make('LTSQCC-D0i1T', true, 0, 1);
        Seq.Make('LTSQCC-D0i1TR', true, 0, 1);
        Seq.Make('LTSQCC-D0i10N', true, 0, 10);
        Seq.Make('LTSQCC-D0i10NR', true, 0, 10);
        Seq.Make('LTSQCC-D0i10T', true, 0, 10);
        Seq.Make('LTSQCC-D0i10TR', true, 0, 10);
        Seq.Make('LTSQCC-D100i1N', true, 100, 1);
        Seq.Make('LTSQCC-D100i1NR', true, 100, 1);
        Seq.Make('LTSQCC-D100i1T', true, 100, 1);
        Seq.Make('LTSQCC-D100i1TR', true, 100, 1);
        Seq.Make('LTSQCC-D100i10N', true, 100, 10);
        Seq.Make('LTSQCC-D100i10NR', true, 100, 10);
        Seq.Make('LTSQCC-D100i10T', true, 100, 10);
        Seq.Make('LTSQCC-D100i10TR', true, 100, 10);
        Seq.Make('LTSQCC-F100N', false, 100, 1);
        Seq.Make('LTSQCC-F100T', false, 100, 1);
        Seq.Make('LTSQCC-F0N', false, 0, 1);
        Seq.Make('LTSQCC-RCUR100', true, 100, 1);
        Seq.Make('LTSQCC-REX100', true, 100, 1);
        Seq.Make('LTSQCC-RNX100', true, 100, 1);
        Seq.Make('LTSQCC-RCUR0', true, 0, 1);
        Seq.Make('LTSQCC-RCUR100T', true, 100, 1);
        Commit();
    end;

    [Test]
    procedure Setup_SequencesExist()
    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Add('setup', 'D0i1N=' + Format(Seq.Ex('LTSQCC-D0i1N', true)));
        Log.Add('setup', 'D0i1NR=' + Format(Seq.Ex('LTSQCC-D0i1NR', true)));
        Log.Add('setup', 'D0i1T=' + Format(Seq.Ex('LTSQCC-D0i1T', true)));
        Log.Add('setup', 'D0i1TR=' + Format(Seq.Ex('LTSQCC-D0i1TR', true)));
        Log.Add('setup', 'D0i10N=' + Format(Seq.Ex('LTSQCC-D0i10N', true)));
        Log.Add('setup', 'D0i10NR=' + Format(Seq.Ex('LTSQCC-D0i10NR', true)));
        Log.Add('setup', 'D0i10T=' + Format(Seq.Ex('LTSQCC-D0i10T', true)));
        Log.Add('setup', 'D0i10TR=' + Format(Seq.Ex('LTSQCC-D0i10TR', true)));
        Log.Add('setup', 'D100i1N=' + Format(Seq.Ex('LTSQCC-D100i1N', true)));
        Log.Add('setup', 'D100i1NR=' + Format(Seq.Ex('LTSQCC-D100i1NR', true)));
        Log.Add('setup', 'D100i1T=' + Format(Seq.Ex('LTSQCC-D100i1T', true)));
        Log.Add('setup', 'D100i1TR=' + Format(Seq.Ex('LTSQCC-D100i1TR', true)));
        Log.Add('setup', 'D100i10N=' + Format(Seq.Ex('LTSQCC-D100i10N', true)));
        Log.Add('setup', 'D100i10NR=' + Format(Seq.Ex('LTSQCC-D100i10NR', true)));
        Log.Add('setup', 'D100i10T=' + Format(Seq.Ex('LTSQCC-D100i10T', true)));
        Log.Add('setup', 'D100i10TR=' + Format(Seq.Ex('LTSQCC-D100i10TR', true)));
        Log.Add('setup', 'F100N=' + Format(Seq.Ex('LTSQCC-F100N', false)));
        Log.Add('setup', 'F100T=' + Format(Seq.Ex('LTSQCC-F100T', false)));
        Log.Add('setup', 'F0N=' + Format(Seq.Ex('LTSQCC-F0N', false)));
        Log.Add('setup', 'RCUR100=' + Format(Seq.Ex('LTSQCC-RCUR100', true)));
        Log.Add('setup', 'REX100=' + Format(Seq.Ex('LTSQCC-REX100', true)));
        Log.Add('setup', 'RNX100=' + Format(Seq.Ex('LTSQCC-RNX100', true)));
        Log.Add('setup', 'RCUR0=' + Format(Seq.Ex('LTSQCC-RCUR0', true)));
        Log.Add('setup', 'RCUR100T=' + Format(Seq.Ex('LTSQCC-RCUR100T', true)));
        Observer.Observe('log', Log.Get('setup'));
        Observer.Expect('log', 'D0i1N=Yes | D0i1NR=Yes | D0i1T=Yes | D0i1TR=Yes | D0i10N=Yes | D0i10NR=Yes | D0i10T=Yes | D0i10TR=Yes | D100i1N=Yes | D100i1NR=Yes | D100i1T=Yes | D100i1TR=Yes | D100i10N=Yes | D100i10NR=Yes | D100i10T=Yes | D100i10TR=Yes | F100N=Yes | F100T=Yes | F0N=Yes | RCUR100=Yes | REX100=Yes | RNX100=Yes | RCUR0=Yes | RCUR100T=Yes');
        Observer.Verify();
    end;
}

codeunit 82874 "LT SQCC D0i1N"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        F := Seq.Draw('LTSQCC-D0i1N', true, false, V);
        Log.SetStart('LTSQCC-D0i1N', V);
        Log.Add('LTSQCC-D0i1N', 'a:' + L + 'seedoff=' + Seq.Rel(V, 0, 1) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i1N');
        if not Seq.Ex('LTSQCC-D0i1N', true) then begin
            Log.Add('LTSQCC-D0i1N', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i1N', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D0i1N', true, false, V);
        Log.Add('LTSQCC-D0i1N', 'b:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i1N');
        if not Seq.Ex('LTSQCC-D0i1N', true) then begin
            Log.Add('LTSQCC-D0i1N', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i1N', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D0i1N', true, false, V);
        Log.Add('LTSQCC-D0i1N', 'c:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i1N');
        if not Seq.Ex('LTSQCC-D0i1N', true) then begin
            Log.Add('LTSQCC-D0i1N', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i1N', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D0i1N', true, false, V);
        Log.Add('LTSQCC-D0i1N', 'd:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-D0i1N'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:cur=S+0;next=S+1 | c:cur=S+1;next=S+2 | d:cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82875 "LT SQCC D0i1NR"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D0i1NR')) + ';';
        Seq.AddRow('LTSQCC-D0i1NR', 1);
        F := Seq.Draw('LTSQCC-D0i1NR', true, false, V);
        Log.SetStart('LTSQCC-D0i1NR', V);
        Log.Add('LTSQCC-D0i1NR', 'a:' + L + 'seedoff=' + Seq.Rel(V, 0, 1) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i1NR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D0i1NR')) + ';';
        Seq.AddRow('LTSQCC-D0i1NR', 2);
        if not Seq.Ex('LTSQCC-D0i1NR', true) then begin
            Log.Add('LTSQCC-D0i1NR', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i1NR', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D0i1NR', true, false, V);
        Log.Add('LTSQCC-D0i1NR', 'b:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i1NR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D0i1NR')) + ';';
        Seq.AddRow('LTSQCC-D0i1NR', 3);
        if not Seq.Ex('LTSQCC-D0i1NR', true) then begin
            Log.Add('LTSQCC-D0i1NR', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i1NR', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D0i1NR', true, false, V);
        Log.Add('LTSQCC-D0i1NR', 'c:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i1NR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D0i1NR')) + ';';
        Seq.AddRow('LTSQCC-D0i1NR', 4);
        if not Seq.Ex('LTSQCC-D0i1NR', true) then begin
            Log.Add('LTSQCC-D0i1NR', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i1NR', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D0i1NR', true, false, V);
        Log.Add('LTSQCC-D0i1NR', 'd:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-D0i1NR'));
        Observer.Expect('log', 'a:rows=0;seedoff=S+0 | b:rows=1;cur=S+0;next=S+1 | c:rows=2;cur=S+1;next=S+2 | d:rows=3;cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82876 "LT SQCC D0i1T"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        F := Seq.Draw('LTSQCC-D0i1T', true, true, V);
        Log.SetStart('LTSQCC-D0i1T', V);
        Log.Add('LTSQCC-D0i1T', 'a:' + L + 'seedoff=' + Seq.Rel(V, 0, 1) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i1T');
        if not Seq.Ex('LTSQCC-D0i1T', true) then begin
            Log.Add('LTSQCC-D0i1T', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i1T', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D0i1T', true, true, V);
        Log.Add('LTSQCC-D0i1T', 'b:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i1T');
        if not Seq.Ex('LTSQCC-D0i1T', true) then begin
            Log.Add('LTSQCC-D0i1T', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i1T', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D0i1T', true, true, V);
        Log.Add('LTSQCC-D0i1T', 'c:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i1T');
        if not Seq.Ex('LTSQCC-D0i1T', true) then begin
            Log.Add('LTSQCC-D0i1T', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i1T', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D0i1T', true, true, V);
        Log.Add('LTSQCC-D0i1T', 'd:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-D0i1T'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:cur=S+0;next=S+1 | c:cur=S+1;next=S+2 | d:cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82877 "LT SQCC D0i1TR"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D0i1TR')) + ';';
        Seq.AddRow('LTSQCC-D0i1TR', 1);
        F := Seq.Draw('LTSQCC-D0i1TR', true, true, V);
        Log.SetStart('LTSQCC-D0i1TR', V);
        Log.Add('LTSQCC-D0i1TR', 'a:' + L + 'seedoff=' + Seq.Rel(V, 0, 1) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i1TR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D0i1TR')) + ';';
        Seq.AddRow('LTSQCC-D0i1TR', 2);
        if not Seq.Ex('LTSQCC-D0i1TR', true) then begin
            Log.Add('LTSQCC-D0i1TR', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i1TR', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D0i1TR', true, true, V);
        Log.Add('LTSQCC-D0i1TR', 'b:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i1TR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D0i1TR')) + ';';
        Seq.AddRow('LTSQCC-D0i1TR', 3);
        if not Seq.Ex('LTSQCC-D0i1TR', true) then begin
            Log.Add('LTSQCC-D0i1TR', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i1TR', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D0i1TR', true, true, V);
        Log.Add('LTSQCC-D0i1TR', 'c:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i1TR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D0i1TR')) + ';';
        Seq.AddRow('LTSQCC-D0i1TR', 4);
        if not Seq.Ex('LTSQCC-D0i1TR', true) then begin
            Log.Add('LTSQCC-D0i1TR', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i1TR', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D0i1TR', true, true, V);
        Log.Add('LTSQCC-D0i1TR', 'd:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-D0i1TR'));
        Observer.Expect('log', 'a:rows=0;seedoff=S+0 | b:rows=1;cur=S+0;next=S+1 | c:rows=2;cur=S+1;next=S+2 | d:rows=3;cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82878 "LT SQCC D0i10N"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        F := Seq.Draw('LTSQCC-D0i10N', true, false, V);
        Log.SetStart('LTSQCC-D0i10N', V);
        Log.Add('LTSQCC-D0i10N', 'a:' + L + 'seedoff=' + Seq.Rel(V, 0, 10) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i10N');
        if not Seq.Ex('LTSQCC-D0i10N', true) then begin
            Log.Add('LTSQCC-D0i10N', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i10N', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D0i10N', true, false, V);
        Log.Add('LTSQCC-D0i10N', 'b:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i10N');
        if not Seq.Ex('LTSQCC-D0i10N', true) then begin
            Log.Add('LTSQCC-D0i10N', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i10N', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D0i10N', true, false, V);
        Log.Add('LTSQCC-D0i10N', 'c:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i10N');
        if not Seq.Ex('LTSQCC-D0i10N', true) then begin
            Log.Add('LTSQCC-D0i10N', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i10N', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D0i10N', true, false, V);
        Log.Add('LTSQCC-D0i10N', 'd:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-D0i10N'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:cur=S+0;next=S+1 | c:cur=S+1;next=S+2 | d:cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82879 "LT SQCC D0i10NR"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D0i10NR')) + ';';
        Seq.AddRow('LTSQCC-D0i10NR', 1);
        F := Seq.Draw('LTSQCC-D0i10NR', true, false, V);
        Log.SetStart('LTSQCC-D0i10NR', V);
        Log.Add('LTSQCC-D0i10NR', 'a:' + L + 'seedoff=' + Seq.Rel(V, 0, 10) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i10NR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D0i10NR')) + ';';
        Seq.AddRow('LTSQCC-D0i10NR', 2);
        if not Seq.Ex('LTSQCC-D0i10NR', true) then begin
            Log.Add('LTSQCC-D0i10NR', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i10NR', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D0i10NR', true, false, V);
        Log.Add('LTSQCC-D0i10NR', 'b:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i10NR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D0i10NR')) + ';';
        Seq.AddRow('LTSQCC-D0i10NR', 3);
        if not Seq.Ex('LTSQCC-D0i10NR', true) then begin
            Log.Add('LTSQCC-D0i10NR', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i10NR', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D0i10NR', true, false, V);
        Log.Add('LTSQCC-D0i10NR', 'c:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i10NR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D0i10NR')) + ';';
        Seq.AddRow('LTSQCC-D0i10NR', 4);
        if not Seq.Ex('LTSQCC-D0i10NR', true) then begin
            Log.Add('LTSQCC-D0i10NR', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i10NR', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D0i10NR', true, false, V);
        Log.Add('LTSQCC-D0i10NR', 'd:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-D0i10NR'));
        Observer.Expect('log', 'a:rows=0;seedoff=S+0 | b:rows=1;cur=S+0;next=S+1 | c:rows=2;cur=S+1;next=S+2 | d:rows=3;cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82880 "LT SQCC D0i10T"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        F := Seq.Draw('LTSQCC-D0i10T', true, true, V);
        Log.SetStart('LTSQCC-D0i10T', V);
        Log.Add('LTSQCC-D0i10T', 'a:' + L + 'seedoff=' + Seq.Rel(V, 0, 10) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i10T');
        if not Seq.Ex('LTSQCC-D0i10T', true) then begin
            Log.Add('LTSQCC-D0i10T', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i10T', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D0i10T', true, true, V);
        Log.Add('LTSQCC-D0i10T', 'b:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i10T');
        if not Seq.Ex('LTSQCC-D0i10T', true) then begin
            Log.Add('LTSQCC-D0i10T', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i10T', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D0i10T', true, true, V);
        Log.Add('LTSQCC-D0i10T', 'c:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i10T');
        if not Seq.Ex('LTSQCC-D0i10T', true) then begin
            Log.Add('LTSQCC-D0i10T', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i10T', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D0i10T', true, true, V);
        Log.Add('LTSQCC-D0i10T', 'd:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-D0i10T'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:cur=S+0;next=S+1 | c:cur=S+1;next=S+2 | d:cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82881 "LT SQCC D0i10TR"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D0i10TR')) + ';';
        Seq.AddRow('LTSQCC-D0i10TR', 1);
        F := Seq.Draw('LTSQCC-D0i10TR', true, true, V);
        Log.SetStart('LTSQCC-D0i10TR', V);
        Log.Add('LTSQCC-D0i10TR', 'a:' + L + 'seedoff=' + Seq.Rel(V, 0, 10) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i10TR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D0i10TR')) + ';';
        Seq.AddRow('LTSQCC-D0i10TR', 2);
        if not Seq.Ex('LTSQCC-D0i10TR', true) then begin
            Log.Add('LTSQCC-D0i10TR', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i10TR', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D0i10TR', true, true, V);
        Log.Add('LTSQCC-D0i10TR', 'b:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i10TR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D0i10TR')) + ';';
        Seq.AddRow('LTSQCC-D0i10TR', 3);
        if not Seq.Ex('LTSQCC-D0i10TR', true) then begin
            Log.Add('LTSQCC-D0i10TR', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i10TR', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D0i10TR', true, true, V);
        Log.Add('LTSQCC-D0i10TR', 'c:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D0i10TR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D0i10TR')) + ';';
        Seq.AddRow('LTSQCC-D0i10TR', 4);
        if not Seq.Ex('LTSQCC-D0i10TR', true) then begin
            Log.Add('LTSQCC-D0i10TR', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i10TR', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D0i10TR', true, true, V);
        Log.Add('LTSQCC-D0i10TR', 'd:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-D0i10TR'));
        Observer.Expect('log', 'a:rows=0;seedoff=S+0 | b:rows=1;cur=S+0;next=S+1 | c:rows=2;cur=S+1;next=S+2 | d:rows=3;cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82882 "LT SQCC D100i1N"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        F := Seq.Draw('LTSQCC-D100i1N', true, false, V);
        Log.SetStart('LTSQCC-D100i1N', V);
        Log.Add('LTSQCC-D100i1N', 'a:' + L + 'seedoff=' + Seq.Rel(V, 100, 1) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i1N');
        if not Seq.Ex('LTSQCC-D100i1N', true) then begin
            Log.Add('LTSQCC-D100i1N', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i1N', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D100i1N', true, false, V);
        Log.Add('LTSQCC-D100i1N', 'b:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i1N');
        if not Seq.Ex('LTSQCC-D100i1N', true) then begin
            Log.Add('LTSQCC-D100i1N', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i1N', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D100i1N', true, false, V);
        Log.Add('LTSQCC-D100i1N', 'c:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i1N');
        if not Seq.Ex('LTSQCC-D100i1N', true) then begin
            Log.Add('LTSQCC-D100i1N', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i1N', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D100i1N', true, false, V);
        Log.Add('LTSQCC-D100i1N', 'd:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-D100i1N'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:cur=S+0;next=S+1 | c:cur=S+1;next=S+2 | d:cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82883 "LT SQCC D100i1NR"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D100i1NR')) + ';';
        Seq.AddRow('LTSQCC-D100i1NR', 1);
        F := Seq.Draw('LTSQCC-D100i1NR', true, false, V);
        Log.SetStart('LTSQCC-D100i1NR', V);
        Log.Add('LTSQCC-D100i1NR', 'a:' + L + 'seedoff=' + Seq.Rel(V, 100, 1) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i1NR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D100i1NR')) + ';';
        Seq.AddRow('LTSQCC-D100i1NR', 2);
        if not Seq.Ex('LTSQCC-D100i1NR', true) then begin
            Log.Add('LTSQCC-D100i1NR', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i1NR', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D100i1NR', true, false, V);
        Log.Add('LTSQCC-D100i1NR', 'b:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i1NR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D100i1NR')) + ';';
        Seq.AddRow('LTSQCC-D100i1NR', 3);
        if not Seq.Ex('LTSQCC-D100i1NR', true) then begin
            Log.Add('LTSQCC-D100i1NR', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i1NR', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D100i1NR', true, false, V);
        Log.Add('LTSQCC-D100i1NR', 'c:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i1NR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D100i1NR')) + ';';
        Seq.AddRow('LTSQCC-D100i1NR', 4);
        if not Seq.Ex('LTSQCC-D100i1NR', true) then begin
            Log.Add('LTSQCC-D100i1NR', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i1NR', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D100i1NR', true, false, V);
        Log.Add('LTSQCC-D100i1NR', 'd:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-D100i1NR'));
        Observer.Expect('log', 'a:rows=0;seedoff=S+0 | b:rows=1;cur=S+0;next=S+1 | c:rows=2;cur=S+1;next=S+2 | d:rows=3;cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82884 "LT SQCC D100i1T"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        F := Seq.Draw('LTSQCC-D100i1T', true, true, V);
        Log.SetStart('LTSQCC-D100i1T', V);
        Log.Add('LTSQCC-D100i1T', 'a:' + L + 'seedoff=' + Seq.Rel(V, 100, 1) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i1T');
        if not Seq.Ex('LTSQCC-D100i1T', true) then begin
            Log.Add('LTSQCC-D100i1T', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i1T', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D100i1T', true, true, V);
        Log.Add('LTSQCC-D100i1T', 'b:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i1T');
        if not Seq.Ex('LTSQCC-D100i1T', true) then begin
            Log.Add('LTSQCC-D100i1T', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i1T', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D100i1T', true, true, V);
        Log.Add('LTSQCC-D100i1T', 'c:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i1T');
        if not Seq.Ex('LTSQCC-D100i1T', true) then begin
            Log.Add('LTSQCC-D100i1T', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i1T', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D100i1T', true, true, V);
        Log.Add('LTSQCC-D100i1T', 'd:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-D100i1T'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:cur=S+0;next=S+1 | c:cur=S+1;next=S+2 | d:cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82885 "LT SQCC D100i1TR"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D100i1TR')) + ';';
        Seq.AddRow('LTSQCC-D100i1TR', 1);
        F := Seq.Draw('LTSQCC-D100i1TR', true, true, V);
        Log.SetStart('LTSQCC-D100i1TR', V);
        Log.Add('LTSQCC-D100i1TR', 'a:' + L + 'seedoff=' + Seq.Rel(V, 100, 1) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i1TR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D100i1TR')) + ';';
        Seq.AddRow('LTSQCC-D100i1TR', 2);
        if not Seq.Ex('LTSQCC-D100i1TR', true) then begin
            Log.Add('LTSQCC-D100i1TR', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i1TR', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D100i1TR', true, true, V);
        Log.Add('LTSQCC-D100i1TR', 'b:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i1TR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D100i1TR')) + ';';
        Seq.AddRow('LTSQCC-D100i1TR', 3);
        if not Seq.Ex('LTSQCC-D100i1TR', true) then begin
            Log.Add('LTSQCC-D100i1TR', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i1TR', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D100i1TR', true, true, V);
        Log.Add('LTSQCC-D100i1TR', 'c:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i1TR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D100i1TR')) + ';';
        Seq.AddRow('LTSQCC-D100i1TR', 4);
        if not Seq.Ex('LTSQCC-D100i1TR', true) then begin
            Log.Add('LTSQCC-D100i1TR', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i1TR', true), S, 1) + ';';
        F := Seq.Draw('LTSQCC-D100i1TR', true, true, V);
        Log.Add('LTSQCC-D100i1TR', 'd:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-D100i1TR'));
        Observer.Expect('log', 'a:rows=0;seedoff=S+0 | b:rows=1;cur=S+0;next=S+1 | c:rows=2;cur=S+1;next=S+2 | d:rows=3;cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82886 "LT SQCC D100i10N"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        F := Seq.Draw('LTSQCC-D100i10N', true, false, V);
        Log.SetStart('LTSQCC-D100i10N', V);
        Log.Add('LTSQCC-D100i10N', 'a:' + L + 'seedoff=' + Seq.Rel(V, 100, 10) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i10N');
        if not Seq.Ex('LTSQCC-D100i10N', true) then begin
            Log.Add('LTSQCC-D100i10N', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i10N', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D100i10N', true, false, V);
        Log.Add('LTSQCC-D100i10N', 'b:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i10N');
        if not Seq.Ex('LTSQCC-D100i10N', true) then begin
            Log.Add('LTSQCC-D100i10N', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i10N', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D100i10N', true, false, V);
        Log.Add('LTSQCC-D100i10N', 'c:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i10N');
        if not Seq.Ex('LTSQCC-D100i10N', true) then begin
            Log.Add('LTSQCC-D100i10N', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i10N', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D100i10N', true, false, V);
        Log.Add('LTSQCC-D100i10N', 'd:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-D100i10N'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:cur=S+0;next=S+1 | c:cur=S+1;next=S+2 | d:cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82887 "LT SQCC D100i10NR"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D100i10NR')) + ';';
        Seq.AddRow('LTSQCC-D100i10NR', 1);
        F := Seq.Draw('LTSQCC-D100i10NR', true, false, V);
        Log.SetStart('LTSQCC-D100i10NR', V);
        Log.Add('LTSQCC-D100i10NR', 'a:' + L + 'seedoff=' + Seq.Rel(V, 100, 10) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i10NR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D100i10NR')) + ';';
        Seq.AddRow('LTSQCC-D100i10NR', 2);
        if not Seq.Ex('LTSQCC-D100i10NR', true) then begin
            Log.Add('LTSQCC-D100i10NR', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i10NR', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D100i10NR', true, false, V);
        Log.Add('LTSQCC-D100i10NR', 'b:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i10NR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D100i10NR')) + ';';
        Seq.AddRow('LTSQCC-D100i10NR', 3);
        if not Seq.Ex('LTSQCC-D100i10NR', true) then begin
            Log.Add('LTSQCC-D100i10NR', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i10NR', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D100i10NR', true, false, V);
        Log.Add('LTSQCC-D100i10NR', 'c:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i10NR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D100i10NR')) + ';';
        Seq.AddRow('LTSQCC-D100i10NR', 4);
        if not Seq.Ex('LTSQCC-D100i10NR', true) then begin
            Log.Add('LTSQCC-D100i10NR', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i10NR', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D100i10NR', true, false, V);
        Log.Add('LTSQCC-D100i10NR', 'd:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-D100i10NR'));
        Observer.Expect('log', 'a:rows=0;seedoff=S+0 | b:rows=1;cur=S+0;next=S+1 | c:rows=2;cur=S+1;next=S+2 | d:rows=3;cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82888 "LT SQCC D100i10T"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        F := Seq.Draw('LTSQCC-D100i10T', true, true, V);
        Log.SetStart('LTSQCC-D100i10T', V);
        Log.Add('LTSQCC-D100i10T', 'a:' + L + 'seedoff=' + Seq.Rel(V, 100, 10) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i10T');
        if not Seq.Ex('LTSQCC-D100i10T', true) then begin
            Log.Add('LTSQCC-D100i10T', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i10T', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D100i10T', true, true, V);
        Log.Add('LTSQCC-D100i10T', 'b:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i10T');
        if not Seq.Ex('LTSQCC-D100i10T', true) then begin
            Log.Add('LTSQCC-D100i10T', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i10T', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D100i10T', true, true, V);
        Log.Add('LTSQCC-D100i10T', 'c:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i10T');
        if not Seq.Ex('LTSQCC-D100i10T', true) then begin
            Log.Add('LTSQCC-D100i10T', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i10T', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D100i10T', true, true, V);
        Log.Add('LTSQCC-D100i10T', 'd:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-D100i10T'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:cur=S+0;next=S+1 | c:cur=S+1;next=S+2 | d:cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82889 "LT SQCC D100i10TR"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D100i10TR')) + ';';
        Seq.AddRow('LTSQCC-D100i10TR', 1);
        F := Seq.Draw('LTSQCC-D100i10TR', true, true, V);
        Log.SetStart('LTSQCC-D100i10TR', V);
        Log.Add('LTSQCC-D100i10TR', 'a:' + L + 'seedoff=' + Seq.Rel(V, 100, 10) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i10TR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D100i10TR')) + ';';
        Seq.AddRow('LTSQCC-D100i10TR', 2);
        if not Seq.Ex('LTSQCC-D100i10TR', true) then begin
            Log.Add('LTSQCC-D100i10TR', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i10TR', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D100i10TR', true, true, V);
        Log.Add('LTSQCC-D100i10TR', 'b:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i10TR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D100i10TR')) + ';';
        Seq.AddRow('LTSQCC-D100i10TR', 3);
        if not Seq.Ex('LTSQCC-D100i10TR', true) then begin
            Log.Add('LTSQCC-D100i10TR', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i10TR', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D100i10TR', true, true, V);
        Log.Add('LTSQCC-D100i10TR', 'c:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-D100i10TR');
        L := 'rows=' + Format(Seq.Rows('LTSQCC-D100i10TR')) + ';';
        Seq.AddRow('LTSQCC-D100i10TR', 4);
        if not Seq.Ex('LTSQCC-D100i10TR', true) then begin
            Log.Add('LTSQCC-D100i10TR', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i10TR', true), S, 10) + ';';
        F := Seq.Draw('LTSQCC-D100i10TR', true, true, V);
        Log.Add('LTSQCC-D100i10TR', 'd:' + L + 'next=' + Seq.Rel(V, S, 10) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-D100i10TR'));
        Observer.Expect('log', 'a:rows=0;seedoff=S+0 | b:rows=1;cur=S+0;next=S+1 | c:rows=2;cur=S+1;next=S+2 | d:rows=3;cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82890 "LT SQCC F100N"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        F := Seq.Draw('LTSQCC-F100N', false, false, V);
        Log.SetStart('LTSQCC-F100N', V);
        Log.Add('LTSQCC-F100N', 'a:' + L + 'seedoff=' + Seq.Rel(V, 100, 1) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-F100N');
        if not Seq.Ex('LTSQCC-F100N', false) then begin
            Log.Add('LTSQCC-F100N', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-F100N', false), S, 1) + ';';
        F := Seq.Draw('LTSQCC-F100N', false, false, V);
        Log.Add('LTSQCC-F100N', 'b:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-F100N');
        if not Seq.Ex('LTSQCC-F100N', false) then begin
            Log.Add('LTSQCC-F100N', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-F100N', false), S, 1) + ';';
        F := Seq.Draw('LTSQCC-F100N', false, false, V);
        Log.Add('LTSQCC-F100N', 'c:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-F100N');
        if not Seq.Ex('LTSQCC-F100N', false) then begin
            Log.Add('LTSQCC-F100N', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-F100N', false), S, 1) + ';';
        F := Seq.Draw('LTSQCC-F100N', false, false, V);
        Log.Add('LTSQCC-F100N', 'd:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-F100N'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:cur=S+0;next=S+1 | c:cur=S+1;next=S+2 | d:cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82891 "LT SQCC F100T"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        F := Seq.Draw('LTSQCC-F100T', false, true, V);
        Log.SetStart('LTSQCC-F100T', V);
        Log.Add('LTSQCC-F100T', 'a:' + L + 'seedoff=' + Seq.Rel(V, 100, 1) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-F100T');
        if not Seq.Ex('LTSQCC-F100T', false) then begin
            Log.Add('LTSQCC-F100T', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-F100T', false), S, 1) + ';';
        F := Seq.Draw('LTSQCC-F100T', false, true, V);
        Log.Add('LTSQCC-F100T', 'b:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-F100T');
        if not Seq.Ex('LTSQCC-F100T', false) then begin
            Log.Add('LTSQCC-F100T', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-F100T', false), S, 1) + ';';
        F := Seq.Draw('LTSQCC-F100T', false, true, V);
        Log.Add('LTSQCC-F100T', 'c:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-F100T');
        if not Seq.Ex('LTSQCC-F100T', false) then begin
            Log.Add('LTSQCC-F100T', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-F100T', false), S, 1) + ';';
        F := Seq.Draw('LTSQCC-F100T', false, true, V);
        Log.Add('LTSQCC-F100T', 'd:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-F100T'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:cur=S+0;next=S+1 | c:cur=S+1;next=S+2 | d:cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82892 "LT SQCC F0N"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        F := Seq.Draw('LTSQCC-F0N', false, false, V);
        Log.SetStart('LTSQCC-F0N', V);
        Log.Add('LTSQCC-F0N', 'a:' + L + 'seedoff=' + Seq.Rel(V, 0, 1) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-F0N');
        if not Seq.Ex('LTSQCC-F0N', false) then begin
            Log.Add('LTSQCC-F0N', 'b:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-F0N', false), S, 1) + ';';
        F := Seq.Draw('LTSQCC-F0N', false, false, V);
        Log.Add('LTSQCC-F0N', 'b:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-F0N');
        if not Seq.Ex('LTSQCC-F0N', false) then begin
            Log.Add('LTSQCC-F0N', 'c:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-F0N', false), S, 1) + ';';
        F := Seq.Draw('LTSQCC-F0N', false, false, V);
        Log.Add('LTSQCC-F0N', 'c:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure D_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        F: Text;
        L: Text;
    begin
        S := Log.Start('LTSQCC-F0N');
        if not Seq.Ex('LTSQCC-F0N', false) then begin
            Log.Add('LTSQCC-F0N', 'd:' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Seq.Rel(Seq.Cur('LTSQCC-F0N', false), S, 1) + ';';
        F := Seq.Draw('LTSQCC-F0N', false, false, V);
        Log.Add('LTSQCC-F0N', 'd:' + L + 'next=' + Seq.Rel(V, S, 1) + F);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-F0N'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:cur=S+0;next=S+1 | c:cur=S+1;next=S+2 | d:cur=S+2;next=S+3');
        Observer.Verify();
    end;
}

codeunit 82893 "LT SQCC RCUR100"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        F := Seq.Draw('LTSQCC-RCUR100', true, false, V);
        Log.SetStart('LTSQCC-RCUR100', V);
        Log.Add('LTSQCC-RCUR100', 'a:' + L + 'seedoff=' + Seq.Rel(V, 100, 1) + F);
    end;

    [Test]
    procedure B_Draw()
    var
        V: BigInteger;
        F: Text;
    begin
        F := Seq.Draw('LTSQCC-RCUR100', true, false, V);
        Log.Add('LTSQCC-RCUR100', 'b:next=' + Seq.Rel(V, Log.Start('LTSQCC-RCUR100'), 1) + F);
    end;

    [Test]
    procedure C_Read()
    begin
        Log.Add('LTSQCC-RCUR100', 'c:cur=' + Seq.Rel(Seq.Cur('LTSQCC-RCUR100', true), Log.Start('LTSQCC-RCUR100'), 1));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-RCUR100'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:next=S+1 | c:cur=S+1');
        Observer.Verify();
    end;
}

codeunit 82894 "LT SQCC REX100"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        F := Seq.Draw('LTSQCC-REX100', true, false, V);
        Log.SetStart('LTSQCC-REX100', V);
        Log.Add('LTSQCC-REX100', 'a:' + L + 'seedoff=' + Seq.Rel(V, 100, 1) + F);
    end;

    [Test]
    procedure B_Draw()
    var
        V: BigInteger;
        F: Text;
    begin
        F := Seq.Draw('LTSQCC-REX100', true, false, V);
        Log.Add('LTSQCC-REX100', 'b:next=' + Seq.Rel(V, Log.Start('LTSQCC-REX100'), 1) + F);
    end;

    [Test]
    procedure C_Read()
    begin
        Log.Add('LTSQCC-REX100', 'c:ex=' + Format(Seq.Ex('LTSQCC-REX100', true)));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-REX100'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:next=S+1 | c:ex=Yes');
        Observer.Verify();
    end;
}

codeunit 82895 "LT SQCC RNX100"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        F := Seq.Draw('LTSQCC-RNX100', true, false, V);
        Log.SetStart('LTSQCC-RNX100', V);
        Log.Add('LTSQCC-RNX100', 'a:' + L + 'seedoff=' + Seq.Rel(V, 100, 1) + F);
    end;

    [Test]
    procedure B_Draw()
    var
        V: BigInteger;
        F: Text;
    begin
        F := Seq.Draw('LTSQCC-RNX100', true, false, V);
        Log.Add('LTSQCC-RNX100', 'b:next=' + Seq.Rel(V, Log.Start('LTSQCC-RNX100'), 1) + F);
    end;

    [Test]
    procedure C_Read()
    begin
        Log.Add('LTSQCC-RNX100', 'c:next=' + Seq.Rel(Seq.Nx('LTSQCC-RNX100', true), Log.Start('LTSQCC-RNX100'), 1));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-RNX100'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:next=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 82896 "LT SQCC RCUR0"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        F := Seq.Draw('LTSQCC-RCUR0', true, false, V);
        Log.SetStart('LTSQCC-RCUR0', V);
        Log.Add('LTSQCC-RCUR0', 'a:' + L + 'seedoff=' + Seq.Rel(V, 0, 1) + F);
    end;

    [Test]
    procedure B_Draw()
    var
        V: BigInteger;
        F: Text;
    begin
        F := Seq.Draw('LTSQCC-RCUR0', true, false, V);
        Log.Add('LTSQCC-RCUR0', 'b:next=' + Seq.Rel(V, Log.Start('LTSQCC-RCUR0'), 1) + F);
    end;

    [Test]
    procedure C_Read()
    begin
        Log.Add('LTSQCC-RCUR0', 'c:cur=' + Seq.Rel(Seq.Cur('LTSQCC-RCUR0', true), Log.Start('LTSQCC-RCUR0'), 1));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-RCUR0'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:next=S+1 | c:cur=S+1');
        Observer.Verify();
    end;
}

codeunit 82897 "LT SQCC RCUR100T"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        F: Text;
        L: Text;
    begin
        F := Seq.Draw('LTSQCC-RCUR100T', true, true, V);
        Log.SetStart('LTSQCC-RCUR100T', V);
        Log.Add('LTSQCC-RCUR100T', 'a:' + L + 'seedoff=' + Seq.Rel(V, 100, 1) + F);
    end;

    [Test]
    procedure B_Draw()
    var
        V: BigInteger;
        F: Text;
    begin
        F := Seq.Draw('LTSQCC-RCUR100T', true, true, V);
        Log.Add('LTSQCC-RCUR100T', 'b:next=' + Seq.Rel(V, Log.Start('LTSQCC-RCUR100T'), 1) + F);
    end;

    [Test]
    procedure C_Read()
    begin
        Log.Add('LTSQCC-RCUR100T', 'c:cur=' + Seq.Rel(Seq.Cur('LTSQCC-RCUR100T', true), Log.Start('LTSQCC-RCUR100T'), 1));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCC-RCUR100T'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:next=S+1 | c:cur=S+1');
        Observer.Verify();
    end;
}

codeunit 82898 "LT SQCC Cross"
{
    Subtype = Test;

    [Test]
    procedure Cross_ReadAll()
    var
        Seq: Codeunit "LT SQCC Seq";
        Log: Codeunit "LT SQCC Log";
        Observer: Codeunit "Probe Observer";
    begin
        if Seq.Ex('LTSQCC-D0i1N', true) then
            Log.Add('cross', 'D0i1N:cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i1N', true), 0, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-D0i1N')))
        else
            Log.Add('cross', 'D0i1N:missing');
        if Seq.Ex('LTSQCC-D0i1NR', true) then
            Log.Add('cross', 'D0i1NR:cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i1NR', true), 0, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-D0i1NR')))
        else
            Log.Add('cross', 'D0i1NR:missing');
        if Seq.Ex('LTSQCC-D0i1T', true) then
            Log.Add('cross', 'D0i1T:cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i1T', true), 0, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-D0i1T')))
        else
            Log.Add('cross', 'D0i1T:missing');
        if Seq.Ex('LTSQCC-D0i1TR', true) then
            Log.Add('cross', 'D0i1TR:cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i1TR', true), 0, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-D0i1TR')))
        else
            Log.Add('cross', 'D0i1TR:missing');
        if Seq.Ex('LTSQCC-D0i10N', true) then
            Log.Add('cross', 'D0i10N:cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i10N', true), 0, 10).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-D0i10N')))
        else
            Log.Add('cross', 'D0i10N:missing');
        if Seq.Ex('LTSQCC-D0i10NR', true) then
            Log.Add('cross', 'D0i10NR:cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i10NR', true), 0, 10).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-D0i10NR')))
        else
            Log.Add('cross', 'D0i10NR:missing');
        if Seq.Ex('LTSQCC-D0i10T', true) then
            Log.Add('cross', 'D0i10T:cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i10T', true), 0, 10).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-D0i10T')))
        else
            Log.Add('cross', 'D0i10T:missing');
        if Seq.Ex('LTSQCC-D0i10TR', true) then
            Log.Add('cross', 'D0i10TR:cur=' + Seq.Rel(Seq.Cur('LTSQCC-D0i10TR', true), 0, 10).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-D0i10TR')))
        else
            Log.Add('cross', 'D0i10TR:missing');
        if Seq.Ex('LTSQCC-D100i1N', true) then
            Log.Add('cross', 'D100i1N:cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i1N', true), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-D100i1N')))
        else
            Log.Add('cross', 'D100i1N:missing');
        if Seq.Ex('LTSQCC-D100i1NR', true) then
            Log.Add('cross', 'D100i1NR:cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i1NR', true), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-D100i1NR')))
        else
            Log.Add('cross', 'D100i1NR:missing');
        if Seq.Ex('LTSQCC-D100i1T', true) then
            Log.Add('cross', 'D100i1T:cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i1T', true), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-D100i1T')))
        else
            Log.Add('cross', 'D100i1T:missing');
        if Seq.Ex('LTSQCC-D100i1TR', true) then
            Log.Add('cross', 'D100i1TR:cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i1TR', true), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-D100i1TR')))
        else
            Log.Add('cross', 'D100i1TR:missing');
        if Seq.Ex('LTSQCC-D100i10N', true) then
            Log.Add('cross', 'D100i10N:cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i10N', true), 100, 10).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-D100i10N')))
        else
            Log.Add('cross', 'D100i10N:missing');
        if Seq.Ex('LTSQCC-D100i10NR', true) then
            Log.Add('cross', 'D100i10NR:cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i10NR', true), 100, 10).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-D100i10NR')))
        else
            Log.Add('cross', 'D100i10NR:missing');
        if Seq.Ex('LTSQCC-D100i10T', true) then
            Log.Add('cross', 'D100i10T:cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i10T', true), 100, 10).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-D100i10T')))
        else
            Log.Add('cross', 'D100i10T:missing');
        if Seq.Ex('LTSQCC-D100i10TR', true) then
            Log.Add('cross', 'D100i10TR:cur=' + Seq.Rel(Seq.Cur('LTSQCC-D100i10TR', true), 100, 10).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-D100i10TR')))
        else
            Log.Add('cross', 'D100i10TR:missing');
        if Seq.Ex('LTSQCC-F100N', false) then
            Log.Add('cross', 'F100N:cur=' + Seq.Rel(Seq.Cur('LTSQCC-F100N', false), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-F100N')))
        else
            Log.Add('cross', 'F100N:missing');
        if Seq.Ex('LTSQCC-F100T', false) then
            Log.Add('cross', 'F100T:cur=' + Seq.Rel(Seq.Cur('LTSQCC-F100T', false), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-F100T')))
        else
            Log.Add('cross', 'F100T:missing');
        if Seq.Ex('LTSQCC-F0N', false) then
            Log.Add('cross', 'F0N:cur=' + Seq.Rel(Seq.Cur('LTSQCC-F0N', false), 0, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-F0N')))
        else
            Log.Add('cross', 'F0N:missing');
        if Seq.Ex('LTSQCC-RCUR100', true) then
            Log.Add('cross', 'RCUR100:cur=' + Seq.Rel(Seq.Cur('LTSQCC-RCUR100', true), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-RCUR100')))
        else
            Log.Add('cross', 'RCUR100:missing');
        if Seq.Ex('LTSQCC-REX100', true) then
            Log.Add('cross', 'REX100:cur=' + Seq.Rel(Seq.Cur('LTSQCC-REX100', true), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-REX100')))
        else
            Log.Add('cross', 'REX100:missing');
        if Seq.Ex('LTSQCC-RNX100', true) then
            Log.Add('cross', 'RNX100:cur=' + Seq.Rel(Seq.Cur('LTSQCC-RNX100', true), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-RNX100')))
        else
            Log.Add('cross', 'RNX100:missing');
        if Seq.Ex('LTSQCC-RCUR0', true) then
            Log.Add('cross', 'RCUR0:cur=' + Seq.Rel(Seq.Cur('LTSQCC-RCUR0', true), 0, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-RCUR0')))
        else
            Log.Add('cross', 'RCUR0:missing');
        if Seq.Ex('LTSQCC-RCUR100T', true) then
            Log.Add('cross', 'RCUR100T:cur=' + Seq.Rel(Seq.Cur('LTSQCC-RCUR100T', true), 100, 1).Replace('S', 'seed') + ',rows=' + Format(Seq.Rows('LTSQCC-RCUR100T')))
        else
            Log.Add('cross', 'RCUR100T:missing');
        Observer.Observe('log', Log.Get('cross'));
        Observer.Expect('log', 'D0i1N:cur=seed+3,rows=0 | D0i1NR:cur=seed+3,rows=0 | D0i1T:cur=seed+3,rows=0 | D0i1TR:cur=seed+3,rows=0 | D0i10N:cur=seed+3,rows=0 | D0i10NR:cur=seed+3,rows=0 | D0i10T:cur=seed+3,rows=0 | D0i10TR:cur=seed+3,rows=0 | D100i1N:cur=seed+3,rows=0 | D100i1NR:cur=seed+3,rows=0 | D100i1T:cur=seed+3,rows=0 | D100i1TR:cur=seed+3,rows=0 | D100i10N:cur=seed+3,rows=0 | D100i10NR:cur=seed+3,rows=0 | D100i10T:cur=seed+3,rows=0 | D100i10TR:cur=seed+3,rows=0 | F100N:cur=seed+3,rows=0 | F100T:cur=seed+3,rows=0 | F0N:cur=seed+3,rows=0 | RCUR100:cur=seed+1,rows=0 | REX100:cur=seed+1,rows=0 | RNX100:cur=seed+2,rows=0 | RCUR0:cur=seed+1,rows=0 | RCUR100T:cur=seed+1,rows=0');
        Observer.Verify();
    end;
}
