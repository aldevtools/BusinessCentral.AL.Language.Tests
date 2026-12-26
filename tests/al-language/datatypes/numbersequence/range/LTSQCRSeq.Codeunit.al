// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-range-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "LT SQCC Row" (82870) and "LT SQCC Log" (82871) of SeqCompanyChain.al
// Probe (AL Runner issue 8002): NumberSequence.Range in one test, read by the next tests of the same test codeunit, on a
//   COMPANY-SPECIFIC sequence (the overloads without CompanySpecific). This is how Base Application's "Sequence No. Mgt."
//   (codeunit 9500) hands out ledger entry numbers when a posting routine pre-allocates them: GetNextSeqNo takes a block
//   with NumberSequence.Range inside a [TryFunction] (TryGetRange), and a later test's ValidateSeqNo reads Current.
//   SeqCompanyChain.al measures chains of Next only; SqNextNoCommit.al's R1 takes a Range after a Commit() on a sequence
//   with CompanySpecific = false. Neighbours: SeqCompanyChain.al, SeqOverloads.al (this folder).
// Shape: as SeqCompanyChain.al. Codeunit "LT SQCR Setup" makes every sequence in its OnRun and commits, so each cell's
//   sequence exists before the cell's codeunit begins. Each cell is one test codeunit: test A takes Range(Name, 3); tests B
//   and C each read Exists and Current, then take one Next; test Z asserts the log of A to C.
//   - axes: seed 100 or 0; Range directly (N) or inside a [TryFunction] (T); with R: each test also inserts a row of
//     "LT SQCC Row" beside its call and reads how many rows of the cell it finds first.
//   No codeunit has TestPermissions = Disabled, so every CI leg runs them through Microsoft's "Test Runner - Isol. Codeunit"
//   (130450), the route of BcContainerHelper.
// Values: S = the first number of test A's Range; every later number is relative to S (S+3 = three steps after S).
//   seedoff = S relative to the seed. cur = Current, next = the number Next returned, rows = rows of the cell in the table
//   when the test began.
// Measured (BC 28.4 W1, BC on Linux, a standalone app with the same cells, the dev endpoint's test runner):
//   - No number of the Range is undone: test B reads Current = S+2 (the last number of the block) and Next continues at
//     S+3; test C reads S+3 and takes S+4. The same directly and through a TryFunction, with and without a row insert,
//     for seed 100 and 0.
//   - The first Range of a fresh sequence starts at its seed (seedoff=S+0), as the first Next does (SeqCompanyChain.al).
// BC versions: 28.4

codeunit 82914 "LT SQCR Seq"
{
    // The overloads without CompanySpecific: a company-specific sequence (datatypes/numbersequence/data-type/TestNumberSequence.al).
    procedure Make(Name: Text; Seed: BigInteger)
    begin
        if not NumberSequence.Exists(Name) then
            NumberSequence.Insert(Name, Seed, 1);
    end;

    // One block of Count numbers: Range directly, or through the TryFunction as "Sequence No. Mgt." takes it.
    procedure Block(Name: Text; Count: Integer; UseTry: Boolean; var First: BigInteger): Text
    begin
        if UseTry then begin
            if not TryRange(Name, Count, First) then
                exit('tryfail');
            exit('');
        end;
        First := NumberSequence.Range(Name, Count);
        exit('');
    end;

    [TryFunction]
    local procedure TryRange(Name: Text; Count: Integer; var First: BigInteger)
    begin
        First := NumberSequence.Range(Name, Count);
    end;

    // Value relative to Base: S+n (S = Base).
    procedure Rel(Value: BigInteger; Base: BigInteger): Text
    begin
        if Value >= Base then
            exit('S+' + Format(Value - Base));
        exit('S-' + Format(Base - Value));
    end;

    // Exists, Current and one Next of a later test, with the rows of the cell first when Row is true.
    procedure ReadDraw(Name: Text; Tag: Text; Row: Boolean; Id: Integer)
    var
        Log: Codeunit "LT SQCC Log";
        S: BigInteger;
        V: BigInteger;
        L: Text;
    begin
        S := Log.Start(Name);
        if Row then
            L += 'rows=' + Format(Rows(Name)) + ';';
        if not NumberSequence.Exists(Name) then begin
            Log.Add(Name, Tag + ':' + L + 'missing');
            exit;
        end;
        L += 'cur=' + Rel(NumberSequence.Current(Name), S) + ';';
        V := NumberSequence.Next(Name);
        if Row then
            AddRow(Name, Id);
        Log.Add(Name, Tag + ':' + L + 'next=' + Rel(V, S));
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

codeunit 82915 "LT SQCR Setup"
{
    Subtype = Test;

    trigger OnRun()
    var
        Seq: Codeunit "LT SQCR Seq";
    begin
        Seq.Make('LTSQCR-D100N', 100);
        Seq.Make('LTSQCR-D100T', 100);
        Seq.Make('LTSQCR-D100TR', 100);
        Seq.Make('LTSQCR-D0T', 0);
        Commit();
    end;

    [Test]
    procedure Setup_SequencesExist()
    var
        Log: Codeunit "LT SQCC Log";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Add('sqcr-setup', 'D100N=' + Format(NumberSequence.Exists('LTSQCR-D100N')));
        Log.Add('sqcr-setup', 'D100T=' + Format(NumberSequence.Exists('LTSQCR-D100T')));
        Log.Add('sqcr-setup', 'D100TR=' + Format(NumberSequence.Exists('LTSQCR-D100TR')));
        Log.Add('sqcr-setup', 'D0T=' + Format(NumberSequence.Exists('LTSQCR-D0T')));
        Observer.Observe('log', Log.Get('sqcr-setup'));
        Observer.Expect('log', 'D100N=Yes | D100T=Yes | D100TR=Yes | D0T=Yes');
        Observer.Verify();
    end;
}

codeunit 82916 "LT SQCR D100N"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCR Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Range()
    var
        V: BigInteger;
        F: Text;
    begin
        F := Seq.Block('LTSQCR-D100N', 3, false, V);
        Log.SetStart('LTSQCR-D100N', V);
        Log.Add('LTSQCR-D100N', 'a:seedoff=' + Seq.Rel(V, 100) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    begin
        Seq.ReadDraw('LTSQCR-D100N', 'b', false, 2);
    end;

    [Test]
    procedure C_ReadDraw()
    begin
        Seq.ReadDraw('LTSQCR-D100N', 'c', false, 3);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCR-D100N'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:cur=S+2;next=S+3 | c:cur=S+3;next=S+4');
        Observer.Verify();
    end;
}

codeunit 82917 "LT SQCR D100T"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCR Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Range()
    var
        V: BigInteger;
        F: Text;
    begin
        F := Seq.Block('LTSQCR-D100T', 3, true, V);
        Log.SetStart('LTSQCR-D100T', V);
        Log.Add('LTSQCR-D100T', 'a:seedoff=' + Seq.Rel(V, 100) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    begin
        Seq.ReadDraw('LTSQCR-D100T', 'b', false, 2);
    end;

    [Test]
    procedure C_ReadDraw()
    begin
        Seq.ReadDraw('LTSQCR-D100T', 'c', false, 3);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCR-D100T'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:cur=S+2;next=S+3 | c:cur=S+3;next=S+4');
        Observer.Verify();
    end;
}

codeunit 82918 "LT SQCR D100TR"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCR Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Range()
    var
        V: BigInteger;
        F: Text;
    begin
        F := Seq.Block('LTSQCR-D100TR', 3, true, V);
        Seq.AddRow('LTSQCR-D100TR', 1);
        Log.SetStart('LTSQCR-D100TR', V);
        Log.Add('LTSQCR-D100TR', 'a:seedoff=' + Seq.Rel(V, 100) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    begin
        Seq.ReadDraw('LTSQCR-D100TR', 'b', true, 2);
    end;

    [Test]
    procedure C_ReadDraw()
    begin
        Seq.ReadDraw('LTSQCR-D100TR', 'c', true, 3);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCR-D100TR'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:rows=1;cur=S+2;next=S+3 | c:rows=2;cur=S+3;next=S+4');
        Observer.Verify();
    end;
}

codeunit 82919 "LT SQCR D0T"
{
    Subtype = Test;

    var
        Seq: Codeunit "LT SQCR Seq";
        Log: Codeunit "LT SQCC Log";

    [Test]
    procedure A_Range()
    var
        V: BigInteger;
        F: Text;
    begin
        F := Seq.Block('LTSQCR-D0T', 3, true, V);
        Log.SetStart('LTSQCR-D0T', V);
        Log.Add('LTSQCR-D0T', 'a:seedoff=' + Seq.Rel(V, 0) + F);
    end;

    [Test]
    procedure B_ReadDraw()
    begin
        Seq.ReadDraw('LTSQCR-D0T', 'b', false, 2);
    end;

    [Test]
    procedure C_ReadDraw()
    begin
        Seq.ReadDraw('LTSQCR-D0T', 'c', false, 3);
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('LTSQCR-D0T'));
        Observer.Expect('log', 'a:seedoff=S+0 | b:cur=S+2;next=S+3 | c:cur=S+3;next=S+4');
        Observer.Verify();
    end;
}
