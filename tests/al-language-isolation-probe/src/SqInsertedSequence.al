namespace ALLanguage.IsolationProbe;

// Probe: a number sequence that a test inserts itself, read by a later test of the same codeunit, under
// TestIsolation = Codeunit (AL Runner issues 9473 and 12434). The cells and their names are those of SShadowS.
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: in-scope
// Fixtures used: SqInsertedFixture.al
// Run by the job "BC WebService" of ci.yml under Microsoft's "Test Runner - Isol. Codeunit" (130450). Tests named
// _FailsOnPurpose fail by design. Each cell is one test codeunit; its last test reads and asserts.
// W = write a row, C = Commit(), I = insert the sequence, / = next test, X = fails.
// Measured on BC 28.5 (Linux, standalone app, runner 130450). "missing" = the sequence is gone.
// TH1, TH2, TJ1, TK0 and TL2 are H1, H2, J1, K0 and L2 with the error trapped by asserterror: the same readings.

// H0: W C / I W
codeunit 77064 "LT SQT H0"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure H0a() begin Steps.Write('H0'); Commit(); end;

    [Test]
    procedure H0b() begin Steps.Make(Seq); Steps.Write('H0'); end;

    [Test]
    procedure H0c() begin Steps.Check(Seq, 'H0', 'cur=100 next=101 then cur=101 rows=2'); end;
}

// H1: W C / I W X
codeunit 77065 "LT SQT H1"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure H1a() begin Steps.Write('H1'); Commit(); end;

    [Test]
    procedure H1b_FailsOnPurpose() begin Steps.Make(Seq); Steps.Write('H1'); Steps.Fail(); end;

    [Test]
    procedure H1c() begin Steps.Check(Seq, 'H1', 'missing rows=1'); end;
}

// H2: I W / W C W X
codeunit 77066 "LT SQT H2"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure H2a() begin Steps.Make(Seq); Steps.Write('H2'); end;

    [Test]
    procedure H2b_FailsOnPurpose() begin Steps.Write('H2'); Commit(); Steps.Write('H2'); Steps.Fail(); end;

    [Test]
    procedure H2c() begin Steps.Check(Seq, 'H2', 'cur=100 next=101 then cur=101 rows=2'); end;
}

// H5: W C / I, trigger insert, RecordRef Open and Close, C W X
codeunit 77067 "LT SQT H5"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure H5a() begin Steps.Write('H5'); Commit(); end;

    [Test]
    procedure H5b_FailsOnPurpose() begin Steps.Make(Seq); Steps.WriteTrigger('H5'); Steps.OpenClose(); Commit(); Steps.Write('H5'); Steps.Fail(); end;

    [Test]
    procedure H5c() begin Steps.Check(Seq, 'H5', 'cur=100 next=101 then cur=101 rows=1'); end;
}

// J0: W C / W C I / W
codeunit 77068 "LT SQT J0"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure J0a() begin Steps.Write('J0'); Commit(); end;

    [Test]
    procedure J0b() begin Steps.Write('J0'); Commit(); Steps.Make(Seq); end;

    [Test]
    procedure J0c() begin Steps.Write('J0'); end;

    [Test]
    procedure J0d() begin Steps.Check(Seq, 'J0', 'cur=100 next=101 then cur=101 rows=3'); end;
}

// J1: W C / W C I / W X
codeunit 77069 "LT SQT J1"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure J1a() begin Steps.Write('J1'); Commit(); end;

    [Test]
    procedure J1b() begin Steps.Write('J1'); Commit(); Steps.Make(Seq); end;

    [Test]
    procedure J1c_FailsOnPurpose() begin Steps.Write('J1'); Steps.Fail(); end;

    [Test]
    procedure J1d() begin Steps.Check(Seq, 'J1', 'missing rows=2'); end;
}

// J2: J1 with a trapped error in a test before the insert
codeunit 77070 "LT SQT J2"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure J2a() begin Steps.Write('J2'); Commit(); end;

    [Test]
    procedure J2a2() begin Steps.Write('J2'); asserterror Error('trapped'); end;

    [Test]
    procedure J2b() begin Steps.Write('J2'); Commit(); Steps.Make(Seq); end;

    [Test]
    procedure J2c_FailsOnPurpose() begin Steps.Write('J2'); Steps.Fail(); end;

    [Test]
    procedure J2d() begin Steps.Check(Seq, 'J2', 'missing rows=2'); end;
}

// J3: J1 with a trapped error in a test after the insert
codeunit 77071 "LT SQT J3"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure J3a() begin Steps.Write('J3'); Commit(); end;

    [Test]
    procedure J3b() begin Steps.Write('J3'); Commit(); Steps.Make(Seq); end;

    [Test]
    procedure J3b2() begin Steps.Write('J3'); asserterror Error('trapped'); end;

    [Test]
    procedure J3c_FailsOnPurpose() begin Steps.Write('J3'); Steps.Fail(); end;

    [Test]
    procedure J3d() begin Steps.Check(Seq, 'J3', 'missing rows=2'); end;
}

// J4: J1 with a trapped error inside the failing test
codeunit 77072 "LT SQT J4"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure J4a() begin Steps.Write('J4'); Commit(); end;

    [Test]
    procedure J4b() begin Steps.Write('J4'); Commit(); Steps.Make(Seq); end;

    [Test]
    procedure J4c_FailsOnPurpose() begin Steps.Write('J4'); asserterror Error('trapped'); Steps.Write('J4'); Steps.Fail(); end;

    [Test]
    procedure J4d() begin Steps.Check(Seq, 'J4', 'missing rows=2'); end;
}

// K0: I C / W X
codeunit 77073 "LT SQT K0"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure K0a() begin Steps.Make(Seq); Commit(); end;

    [Test]
    procedure K0b_FailsOnPurpose() begin Steps.Write('K0'); Steps.Fail(); end;

    [Test]
    procedure K0c() begin Steps.Check(Seq, 'K0', 'missing rows=0'); end;
}

// K1: K0 with the insert trigger that calls IsolatedStorage
codeunit 77074 "LT SQT K1"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure K1a() begin Steps.Make(Seq); Commit(); end;

    [Test]
    procedure K1b_FailsOnPurpose() begin Steps.WriteTrigger('K1'); Steps.Fail(); end;

    [Test]
    procedure K1c() begin Steps.Check(Seq, 'K1', 'missing rows=0'); end;
}

// K2: W C I C / W X
codeunit 77075 "LT SQT K2"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure K2a() begin Steps.Write('K2'); Commit(); Steps.Make(Seq); Commit(); end;

    [Test]
    procedure K2b_FailsOnPurpose() begin Steps.Write('K2'); Steps.Fail(); end;

    [Test]
    procedure K2c() begin Steps.Check(Seq, 'K2', 'missing rows=1'); end;
}

// K3: K2 with the insert trigger that calls IsolatedStorage
codeunit 77076 "LT SQT K3"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure K3a() begin Steps.Write('K3'); Commit(); Steps.Make(Seq); Commit(); end;

    [Test]
    procedure K3b_FailsOnPurpose() begin Steps.WriteTrigger('K3'); Steps.Fail(); end;

    [Test]
    procedure K3c() begin Steps.Check(Seq, 'K3', 'missing rows=1'); end;
}

// L0: I X, in the first test
codeunit 77077 "LT SQT L0"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure L0a_FailsOnPurpose() begin Steps.Make(Seq); Steps.Fail(); end;

    [Test]
    procedure L0b() begin Steps.Check(Seq, 'L0', 'cur=100 next=101 then cur=101 rows=0'); end;
}

// L1: I, RecordRef Open and Close, X, in the first test
codeunit 77078 "LT SQT L1"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure L1a_FailsOnPurpose() begin Steps.Make(Seq); Steps.OpenClose(); Steps.Fail(); end;

    [Test]
    procedure L1b() begin Steps.Check(Seq, 'L1', 'cur=100 next=101 then cur=101 rows=0'); end;
}

// L2: W C / I X
codeunit 77079 "LT SQT L2"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure L2a() begin Steps.Write('L2'); Commit(); end;

    [Test]
    procedure L2b_FailsOnPurpose() begin Steps.Make(Seq); Steps.Fail(); end;

    [Test]
    procedure L2c() begin Steps.Check(Seq, 'L2', 'cur=100 next=101 then cur=101 rows=1'); end;
}

// L3: W C / I, RecordRef Open and Close, X
codeunit 77080 "LT SQT L3"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure L3a() begin Steps.Write('L3'); Commit(); end;

    [Test]
    procedure L3b_FailsOnPurpose() begin Steps.Make(Seq); Steps.OpenClose(); Steps.Fail(); end;

    [Test]
    procedure L3c() begin Steps.Check(Seq, 'L3', 'cur=100 next=101 then cur=101 rows=1'); end;
}

// N3: W C I, guarded Codeunit.Run, X
codeunit 77081 "LT SQT N3"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure N3a_FailsOnPurpose()
    begin
        Steps.Write('N3');
        Commit();
        Steps.Make(Seq);
        if not Codeunit.Run(Codeunit::"LT SQT Nothing") then
            Error('guarded run failed');
        Steps.Fail();
    end;

    [Test]
    procedure N3b() begin Steps.Check(Seq, 'N3', 'cur=100 next=101 then cur=101 rows=1'); end;
}

// N4: W C I, isolated event, X
codeunit 77082 "LT SQT N4"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure N4a_FailsOnPurpose() begin Steps.Write('N4'); Commit(); Steps.Make(Seq); Steps.RaiseIsolated(); Steps.Fail(); end;

    [Test]
    procedure N4b() begin Steps.Check(Seq, 'N4', 'cur=100 next=101 then cur=101 rows=1'); end;
}

// Q0: W I / W X
codeunit 77083 "LT SQT Q0"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure Q0a() begin Steps.Write('Q0'); Steps.Make(Seq); end;

    [Test]
    procedure Q0b_FailsOnPurpose() begin Steps.Write('Q0'); Steps.Fail(); end;

    [Test]
    procedure Q0c() begin Steps.Check(Seq, 'Q0', 'cur=100 next=101 then cur=101 rows=1'); end;
}

// Q1: W I / (subscriber: W C) / W X
codeunit 77084 "LT SQT Q1"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure Q1a() begin Steps.Write('Q1'); Steps.Make(Seq); end;

    [Test]
    procedure Q1b_FailsOnPurpose() begin Steps.Write('Q1'); Steps.Fail(); end;

    [Test]
    procedure Q1c() begin Steps.Check(Seq, 'Q1', 'cur=100 next=101 then cur=101 rows=2'); end;
}

// Q3: W C / W C I / (subscriber: W C) / W X. J1 is the same without the subscriber.
codeunit 77085 "LT SQT Q3"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure Q3a() begin Steps.Write('Q3'); Commit(); end;

    [Test]
    procedure Q3b() begin Steps.Write('Q3'); Commit(); Steps.Make(Seq); end;

    [Test]
    procedure Q3c_FailsOnPurpose() begin Steps.Write('Q3'); Steps.Fail(); end;

    [Test]
    procedure Q3d() begin Steps.Check(Seq, 'Q3', 'missing rows=3'); end;
}

// Q3W: control, the subscriber writes and does not commit
codeunit 77086 "LT SQT Q3W"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure Q3a() begin Steps.Write('Q3W'); Commit(); end;

    [Test]
    procedure Q3b() begin Steps.Write('Q3W'); Commit(); Steps.Make(Seq); end;

    [Test]
    procedure Q3c_FailsOnPurpose() begin Steps.Write('Q3W'); Steps.Fail(); end;

    [Test]
    procedure Q3d() begin Steps.Check(Seq, 'Q3W', 'missing rows=3'); end;
}

// Q3C: control, the subscriber commits and does not write
codeunit 77087 "LT SQT Q3C"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure Q3a() begin Steps.Write('Q3C'); Commit(); end;

    [Test]
    procedure Q3b() begin Steps.Write('Q3C'); Commit(); Steps.Make(Seq); end;

    [Test]
    procedure Q3c_FailsOnPurpose() begin Steps.Write('Q3C'); Steps.Fail(); end;

    [Test]
    procedure Q3d() begin Steps.Check(Seq, 'Q3C', 'missing rows=2'); end;
}

// TH1: H1 with the error trapped
codeunit 77088 "LT SQT TH1"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure TH1a() begin Steps.Write('TH1'); Commit(); end;

    [Test]
    procedure TH1b() begin Steps.Make(Seq); Steps.Write('TH1'); asserterror Error('trapped'); end;

    [Test]
    procedure TH1c() begin Steps.Check(Seq, 'TH1', 'missing rows=1'); end;
}

// TH2: H2 with the error trapped
codeunit 77089 "LT SQT TH2"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure TH2a() begin Steps.Make(Seq); Steps.Write('TH2'); end;

    [Test]
    procedure TH2b() begin Steps.Write('TH2'); Commit(); Steps.Write('TH2'); asserterror Error('trapped'); end;

    [Test]
    procedure TH2c() begin Steps.Check(Seq, 'TH2', 'cur=100 next=101 then cur=101 rows=2'); end;
}

// TJ1: J1 with the error trapped
codeunit 77090 "LT SQT TJ1"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure TJ1a() begin Steps.Write('TJ1'); Commit(); end;

    [Test]
    procedure TJ1b() begin Steps.Write('TJ1'); Commit(); Steps.Make(Seq); end;

    [Test]
    procedure TJ1c() begin Steps.Write('TJ1'); asserterror Error('trapped'); end;

    [Test]
    procedure TJ1d() begin Steps.Check(Seq, 'TJ1', 'missing rows=2'); end;
}

// TK0: K0 with the error trapped
codeunit 77091 "LT SQT TK0"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure TK0a() begin Steps.Make(Seq); Commit(); end;

    [Test]
    procedure TK0b() begin Steps.Write('TK0'); asserterror Error('trapped'); end;

    [Test]
    procedure TK0c() begin Steps.Check(Seq, 'TK0', 'missing rows=0'); end;
}

// TL2: L2 with the error trapped
codeunit 77092 "LT SQT TL2"
{
    Subtype = Test;

    var
        Steps: Codeunit "LT SQT Steps";
        Seq: Text;

    trigger OnRun()
    begin
        Seq := 'SQT' + DelChr(Format(CreateGuid()), '=', '{}-');
    end;

    [Test]
    procedure TL2a() begin Steps.Write('TL2'); Commit(); end;

    [Test]
    procedure TL2b() begin Steps.Make(Seq); asserterror Error('trapped'); end;

    [Test]
    procedure TL2c() begin Steps.Check(Seq, 'TL2', 'cur=100 next=101 then cur=101 rows=1'); end;
}
