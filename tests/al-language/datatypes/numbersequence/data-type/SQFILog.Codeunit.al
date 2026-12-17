// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner PR 10177 review, issue 10157, part of 8002): NumberSequence.Next followed, in the same test, by one of seven
//   kinds of commit, then read by the later tests of the codeunit. SeqCompanyBoundary.al (this folder) measures only AL Commit()
//   after the Next (CCA, FCA), and only under "Test Runner - Isol. Codeunit" (130450, TestIsolation = Codeunit). This file
//   adds the other commit kinds and a Function-isolation leg.
// Commit kinds (tag): CM = a row insert, then AL Commit(); GE = guarded `if Codeunit.Run` of a codeunit that writes nothing;
//   GW = guarded `if Codeunit.Run` of a codeunit that inserts a row; IE = raise of an Isolated = true integration event whose
//   subscriber does nothing; IW = the same with a subscriber that inserts a row; UE = unguarded `Codeunit.Run` of a codeunit that
//   writes nothing; UW = unguarded `Codeunit.Run` of a codeunit that inserts a row.
// Cells: route x kind x sequence x position. Codeunit "SQFI <route> <kind> <C|F> <A|B>":
//   - sequence C = company-specific (the overloads without CompanySpecific), F = CompanySpecific = false. Seed 100, increment 1.
//   - position A: test A takes Next, then the commit kind; B and C read the rows and Current, then take Next.
//     position B: test A takes Next; test B reads, takes Next, then the commit kind; C reads and takes Next.
//   - Z_Report asserts the log of A to C. "SQFI Cross <route>", after the route's cells, reads every sequence of the route
//     again (Current relative to the seed, and the cell's rows).
// Routes (the isolation each CI leg really runs):
//   - W (83482-83509): default TestPermissions, so every leg runs them through 130450 (TestIsolation = Codeunit), as
//     SeqCompanyBoundary.al. The control. W CM position A is SeqCompanyBoundary.al CCA/FCA and is not repeated here.
//   - F (83510-83539): TestPermissions = Disabled, RequiredTestIsolation = Function, no [HandlerFunctions], no asserterror.
//     On BC 28 and later the Linux legs run such a codeunit through the service tier's TestRunnerHub, which takes the isolation
//     from RequiredTestIsolation: these are Function-isolation readings (see SeqNextHubFunction.al for the harness). BC 27.5
//     has no TestRunnerHub: its legs run them through 130450, so the 27.5 readings of route F are Codeunit-isolation readings.
//     The BC28PLUS guards below mark that harness difference, not a platform difference.
//   - "SQFI Setup F" makes the F sequences with RequiredTestIsolation = Disabled and commits. Without the property (the hub's
//     default isolation) its test found the sequences, but the next codeunits did not (measured on 29.0 while writing this file).
// Values: S = the number the cell's first Next returned; later numbers are relative to S. seedoff = S relative to the seed.
//   cur = Current, next = the number Next returned, k = what the commit kind returned (run=Yes: the guarded run returned true;
//   done: no return value), rows = rows of the cell in the table at that point.
// Measured (BC on Linux, standalone app with the same objects; BC 29.0, 28.5, 27.5):
//   - No Next is undone, after any of the seven commit kinds, in either position, company-specific or not, under Function and
//     under Codeunit isolation: B (or C) reads Current one step after the last Next, the next Next continues, and the next
//     codeunit reads Current seed+2 for every cell.
//   - Every guarded run returns true right after the Next.
//   - Rows: the row of CM, GW, IW and UW is there right after the commit kind (rows=1). Under Codeunit isolation (W, and F on
//     27.5) the later tests of the codeunit see it (rows=1); under Function isolation (F on 28.5 and 29.0) the next test sees
//     0 rows: the commit does not survive the test. The next codeunit counts 0 rows on every route.
// Position P (AL Runner PR 10177, review round 2): the commit kind BEFORE the first Next, in the codeunit's FIRST test, on a
//   sequence that existed before the test ("SQFI Setup <route> P" made it). Codeunit "SQFI <route> <kind> <C|F> P":
//   test A runs the commit kind, counts the rows, then takes the first Next; B and C read the rows and Current, then take
//   Next. Route W P = 83785-83798 (W CM P is SeqCompanyBoundary.al CCB/FCB under 130450), route F P = 83799-83814; the
//   routes and the BC28PLUS guards mean the same as above. "SQFI Cross <route> P" reads the P sequences in the next codeunit.
//   Measured (standalone app with the same objects; BC 29.0, 28.5, 27.5):
//   - No commit kind before the first Next changes it: A's Next returns the seed (seedoff S+0), B reads Current S and takes
//     S+1, C reads S+1 and takes S+2; the next codeunit reads seed+2. Every kind, both sequence kinds, both routes.
//   - The guarded runs return true; the row of CM, GW, IW and UW is there right after the kind (rows=1). Later tests see it
//     under Codeunit isolation (W, and F on 27.5) and do not under Function isolation (F on 28.5 and 29.0).
// BC versions: 27.5, 28.5, 29.0

table 83475 "SQFI Row"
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
codeunit 83476 "SQFI Log"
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

codeunit 83477 "SQFI Seq"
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

    // Value relative to Base in steps of 1: S+n.
    procedure Rel(Value: BigInteger; Base: BigInteger): Text
    begin
        if Value >= Base then
            exit('S+' + Format(Value - Base));
        exit('S-' + Format(Base - Value));
    end;

    procedure Rows(Cell: Text): Integer
    var
        R: Record "SQFI Row";
    begin
        R.SetRange(Cell, Cell);
        exit(R.Count());
    end;

    procedure AddRow(Cell: Text; Id: Integer)
    var
        R: Record "SQFI Row";
    begin
        R.Cell := CopyStr(Cell, 1, MaxStrLen(R.Cell));
        R.Id := Id;
        R.Insert();
    end;

    // The commit kind of the cell, right after the Next. Returns what the guarded runs returned.
    procedure CommitKind(Kind: Text; Cell: Text; Id: Integer): Text
    var
        R: Record "SQFI Row";
        Events: Codeunit "SQFI Events";
    begin
        R.Cell := CopyStr(Cell, 1, MaxStrLen(R.Cell));
        R.Id := Id;
        case Kind of
            'CM':
                begin
                    AddRow(Cell, Id);
                    Commit();
                end;
            'GE':
                if Codeunit.Run(Codeunit::"SQFI Empty") then
                    exit('run=Yes')
                else
                    exit('run=No:' + GetLastErrorText());
            'GW':
                if Codeunit.Run(Codeunit::"SQFI Writer", R) then
                    exit('run=Yes')
                else
                    exit('run=No:' + GetLastErrorText());
            'IE':
                Events.OnIsolatedEmpty();
            'IW':
                Events.OnIsolatedWrite(Cell, Id);
            'UE':
                Codeunit.Run(Codeunit::"SQFI Empty");
            'UW':
                Codeunit.Run(Codeunit::"SQFI Writer", R);
        end;
        exit('done');
    end;
}

codeunit 83478 "SQFI Empty"
{
    trigger OnRun()
    begin
    end;
}

codeunit 83479 "SQFI Writer"
{
    TableNo = "SQFI Row";

    trigger OnRun()
    begin
        Rec.Insert();
    end;
}

codeunit 83480 "SQFI Events"
{
    [IntegrationEvent(false, false, true)]
    procedure OnIsolatedEmpty()
    begin
    end;

    [IntegrationEvent(false, false, true)]
    procedure OnIsolatedWrite(Cell: Text; Id: Integer)
    begin
    end;
}

codeunit 83481 "SQFI Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"SQFI Events", 'OnIsolatedEmpty', '', false, false)]
    local procedure DoNothing()
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"SQFI Events", 'OnIsolatedWrite', '', false, false)]
    local procedure InsertRow(Cell: Text; Id: Integer)
    var
        Seq: Codeunit "SQFI Seq";
    begin
        Seq.AddRow(Cell, Id);
    end;
}

codeunit 83482 "SQFI Setup W"
{
    Subtype = Test;

    trigger OnRun()
    begin
        MakeAll();
    end;

    local procedure MakeAll()
    var
        Seq: Codeunit "SQFI Seq";
    begin
        Seq.Make('SQFI-WCMCB', true, 100, 1);
        Seq.Make('SQFI-WCMFB', false, 100, 1);
        Seq.Make('SQFI-WGECA', true, 100, 1);
        Seq.Make('SQFI-WGECB', true, 100, 1);
        Seq.Make('SQFI-WGEFA', false, 100, 1);
        Seq.Make('SQFI-WGEFB', false, 100, 1);
        Seq.Make('SQFI-WGWCA', true, 100, 1);
        Seq.Make('SQFI-WGWCB', true, 100, 1);
        Seq.Make('SQFI-WGWFA', false, 100, 1);
        Seq.Make('SQFI-WGWFB', false, 100, 1);
        Seq.Make('SQFI-WIECA', true, 100, 1);
        Seq.Make('SQFI-WIECB', true, 100, 1);
        Seq.Make('SQFI-WIEFA', false, 100, 1);
        Seq.Make('SQFI-WIEFB', false, 100, 1);
        Seq.Make('SQFI-WIWCA', true, 100, 1);
        Seq.Make('SQFI-WIWCB', true, 100, 1);
        Seq.Make('SQFI-WIWFA', false, 100, 1);
        Seq.Make('SQFI-WIWFB', false, 100, 1);
        Seq.Make('SQFI-WUECA', true, 100, 1);
        Seq.Make('SQFI-WUECB', true, 100, 1);
        Seq.Make('SQFI-WUEFA', false, 100, 1);
        Seq.Make('SQFI-WUEFB', false, 100, 1);
        Seq.Make('SQFI-WUWCA', true, 100, 1);
        Seq.Make('SQFI-WUWCB', true, 100, 1);
        Seq.Make('SQFI-WUWFA', false, 100, 1);
        Seq.Make('SQFI-WUWFB', false, 100, 1);
        Commit();
    end;

    [Test]
    procedure Setup_SequencesExist()
    var
        Seq: Codeunit "SQFI Seq";
        Missing: Text;
        Observer: Codeunit "Probe Observer";
    begin
        MakeAll();
        if not Seq.Ex('SQFI-WCMCB', true) then
            Missing += ' SQFI-WCMCB';
        if not Seq.Ex('SQFI-WCMFB', false) then
            Missing += ' SQFI-WCMFB';
        if not Seq.Ex('SQFI-WGECA', true) then
            Missing += ' SQFI-WGECA';
        if not Seq.Ex('SQFI-WGECB', true) then
            Missing += ' SQFI-WGECB';
        if not Seq.Ex('SQFI-WGEFA', false) then
            Missing += ' SQFI-WGEFA';
        if not Seq.Ex('SQFI-WGEFB', false) then
            Missing += ' SQFI-WGEFB';
        if not Seq.Ex('SQFI-WGWCA', true) then
            Missing += ' SQFI-WGWCA';
        if not Seq.Ex('SQFI-WGWCB', true) then
            Missing += ' SQFI-WGWCB';
        if not Seq.Ex('SQFI-WGWFA', false) then
            Missing += ' SQFI-WGWFA';
        if not Seq.Ex('SQFI-WGWFB', false) then
            Missing += ' SQFI-WGWFB';
        if not Seq.Ex('SQFI-WIECA', true) then
            Missing += ' SQFI-WIECA';
        if not Seq.Ex('SQFI-WIECB', true) then
            Missing += ' SQFI-WIECB';
        if not Seq.Ex('SQFI-WIEFA', false) then
            Missing += ' SQFI-WIEFA';
        if not Seq.Ex('SQFI-WIEFB', false) then
            Missing += ' SQFI-WIEFB';
        if not Seq.Ex('SQFI-WIWCA', true) then
            Missing += ' SQFI-WIWCA';
        if not Seq.Ex('SQFI-WIWCB', true) then
            Missing += ' SQFI-WIWCB';
        if not Seq.Ex('SQFI-WIWFA', false) then
            Missing += ' SQFI-WIWFA';
        if not Seq.Ex('SQFI-WIWFB', false) then
            Missing += ' SQFI-WIWFB';
        if not Seq.Ex('SQFI-WUECA', true) then
            Missing += ' SQFI-WUECA';
        if not Seq.Ex('SQFI-WUECB', true) then
            Missing += ' SQFI-WUECB';
        if not Seq.Ex('SQFI-WUEFA', false) then
            Missing += ' SQFI-WUEFA';
        if not Seq.Ex('SQFI-WUEFB', false) then
            Missing += ' SQFI-WUEFB';
        if not Seq.Ex('SQFI-WUWCA', true) then
            Missing += ' SQFI-WUWCA';
        if not Seq.Ex('SQFI-WUWCB', true) then
            Missing += ' SQFI-WUWCB';
        if not Seq.Ex('SQFI-WUWFA', false) then
            Missing += ' SQFI-WUWFA';
        if not Seq.Ex('SQFI-WUWFB', false) then
            Missing += ' SQFI-WUWFB';
        Observer.Observe('missing', Missing);
        Observer.Expect('missing', '');
        Observer.Verify();
    end;
}

codeunit 83483 "SQFI W CM C B"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WCMCB', true);
        Log.SetStart('SQFI-WCMCB', V);
        Log.Add('SQFI-WCMCB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WCMCB', true), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WCMCB');
        Log.Add('SQFI-WCMCB', 'b:rows=' + Format(Seq.Rows('SQFI-WCMCB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WCMCB', true), S));
        V := Seq.Nx('SQFI-WCMCB', true);
        K := Seq.CommitKind('CM', 'SQFI-WCMCB', 2);
        Log.Add('SQFI-WCMCB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WCMCB', true), S) + ';rows=' + Format(Seq.Rows('SQFI-WCMCB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WCMCB');
        Log.Add('SQFI-WCMCB', 'c:rows=' + Format(Seq.Rows('SQFI-WCMCB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WCMCB', true), S));
        V := Seq.Nx('SQFI-WCMCB', true);
        Log.Add('SQFI-WCMCB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WCMCB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83484 "SQFI W CM F B"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WCMFB', false);
        Log.SetStart('SQFI-WCMFB', V);
        Log.Add('SQFI-WCMFB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WCMFB', false), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WCMFB');
        Log.Add('SQFI-WCMFB', 'b:rows=' + Format(Seq.Rows('SQFI-WCMFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WCMFB', false), S));
        V := Seq.Nx('SQFI-WCMFB', false);
        K := Seq.CommitKind('CM', 'SQFI-WCMFB', 2);
        Log.Add('SQFI-WCMFB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WCMFB', false), S) + ';rows=' + Format(Seq.Rows('SQFI-WCMFB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WCMFB');
        Log.Add('SQFI-WCMFB', 'c:rows=' + Format(Seq.Rows('SQFI-WCMFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WCMFB', false), S));
        V := Seq.Nx('SQFI-WCMFB', false);
        Log.Add('SQFI-WCMFB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WCMFB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83485 "SQFI W GE C A"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WGECA', true);
        Log.SetStart('SQFI-WGECA', V);
        K := Seq.CommitKind('GE', 'SQFI-WGECA', 1);
        Log.Add('SQFI-WGECA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGECA', true), V) + ';rows=' + Format(Seq.Rows('SQFI-WGECA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WGECA');
        Log.Add('SQFI-WGECA', 'b:rows=' + Format(Seq.Rows('SQFI-WGECA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGECA', true), S));
        V := Seq.Nx('SQFI-WGECA', true);
        Log.Add('SQFI-WGECA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WGECA');
        Log.Add('SQFI-WGECA', 'c:rows=' + Format(Seq.Rows('SQFI-WGECA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGECA', true), S));
        V := Seq.Nx('SQFI-WGECA', true);
        Log.Add('SQFI-WGECA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WGECA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=run=Yes;cur=S+0;rows=0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83486 "SQFI W GE C B"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WGECB', true);
        Log.SetStart('SQFI-WGECB', V);
        Log.Add('SQFI-WGECB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGECB', true), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WGECB');
        Log.Add('SQFI-WGECB', 'b:rows=' + Format(Seq.Rows('SQFI-WGECB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGECB', true), S));
        V := Seq.Nx('SQFI-WGECB', true);
        K := Seq.CommitKind('GE', 'SQFI-WGECB', 2);
        Log.Add('SQFI-WGECB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGECB', true), S) + ';rows=' + Format(Seq.Rows('SQFI-WGECB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WGECB');
        Log.Add('SQFI-WGECB', 'c:rows=' + Format(Seq.Rows('SQFI-WGECB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGECB', true), S));
        V := Seq.Nx('SQFI-WGECB', true);
        Log.Add('SQFI-WGECB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WGECB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=run=Yes;cur=S+1;rows=0 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83487 "SQFI W GE F A"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WGEFA', false);
        Log.SetStart('SQFI-WGEFA', V);
        K := Seq.CommitKind('GE', 'SQFI-WGEFA', 1);
        Log.Add('SQFI-WGEFA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGEFA', false), V) + ';rows=' + Format(Seq.Rows('SQFI-WGEFA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WGEFA');
        Log.Add('SQFI-WGEFA', 'b:rows=' + Format(Seq.Rows('SQFI-WGEFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGEFA', false), S));
        V := Seq.Nx('SQFI-WGEFA', false);
        Log.Add('SQFI-WGEFA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WGEFA');
        Log.Add('SQFI-WGEFA', 'c:rows=' + Format(Seq.Rows('SQFI-WGEFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGEFA', false), S));
        V := Seq.Nx('SQFI-WGEFA', false);
        Log.Add('SQFI-WGEFA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WGEFA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=run=Yes;cur=S+0;rows=0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83488 "SQFI W GE F B"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WGEFB', false);
        Log.SetStart('SQFI-WGEFB', V);
        Log.Add('SQFI-WGEFB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGEFB', false), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WGEFB');
        Log.Add('SQFI-WGEFB', 'b:rows=' + Format(Seq.Rows('SQFI-WGEFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGEFB', false), S));
        V := Seq.Nx('SQFI-WGEFB', false);
        K := Seq.CommitKind('GE', 'SQFI-WGEFB', 2);
        Log.Add('SQFI-WGEFB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGEFB', false), S) + ';rows=' + Format(Seq.Rows('SQFI-WGEFB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WGEFB');
        Log.Add('SQFI-WGEFB', 'c:rows=' + Format(Seq.Rows('SQFI-WGEFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGEFB', false), S));
        V := Seq.Nx('SQFI-WGEFB', false);
        Log.Add('SQFI-WGEFB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WGEFB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=run=Yes;cur=S+1;rows=0 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83489 "SQFI W GW C A"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WGWCA', true);
        Log.SetStart('SQFI-WGWCA', V);
        K := Seq.CommitKind('GW', 'SQFI-WGWCA', 1);
        Log.Add('SQFI-WGWCA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWCA', true), V) + ';rows=' + Format(Seq.Rows('SQFI-WGWCA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WGWCA');
        Log.Add('SQFI-WGWCA', 'b:rows=' + Format(Seq.Rows('SQFI-WGWCA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWCA', true), S));
        V := Seq.Nx('SQFI-WGWCA', true);
        Log.Add('SQFI-WGWCA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WGWCA');
        Log.Add('SQFI-WGWCA', 'c:rows=' + Format(Seq.Rows('SQFI-WGWCA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWCA', true), S));
        V := Seq.Nx('SQFI-WGWCA', true);
        Log.Add('SQFI-WGWCA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WGWCA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=run=Yes;cur=S+0;rows=1 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83490 "SQFI W GW C B"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WGWCB', true);
        Log.SetStart('SQFI-WGWCB', V);
        Log.Add('SQFI-WGWCB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWCB', true), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WGWCB');
        Log.Add('SQFI-WGWCB', 'b:rows=' + Format(Seq.Rows('SQFI-WGWCB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWCB', true), S));
        V := Seq.Nx('SQFI-WGWCB', true);
        K := Seq.CommitKind('GW', 'SQFI-WGWCB', 2);
        Log.Add('SQFI-WGWCB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWCB', true), S) + ';rows=' + Format(Seq.Rows('SQFI-WGWCB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WGWCB');
        Log.Add('SQFI-WGWCB', 'c:rows=' + Format(Seq.Rows('SQFI-WGWCB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWCB', true), S));
        V := Seq.Nx('SQFI-WGWCB', true);
        Log.Add('SQFI-WGWCB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WGWCB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=run=Yes;cur=S+1;rows=1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83491 "SQFI W GW F A"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WGWFA', false);
        Log.SetStart('SQFI-WGWFA', V);
        K := Seq.CommitKind('GW', 'SQFI-WGWFA', 1);
        Log.Add('SQFI-WGWFA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWFA', false), V) + ';rows=' + Format(Seq.Rows('SQFI-WGWFA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WGWFA');
        Log.Add('SQFI-WGWFA', 'b:rows=' + Format(Seq.Rows('SQFI-WGWFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWFA', false), S));
        V := Seq.Nx('SQFI-WGWFA', false);
        Log.Add('SQFI-WGWFA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WGWFA');
        Log.Add('SQFI-WGWFA', 'c:rows=' + Format(Seq.Rows('SQFI-WGWFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWFA', false), S));
        V := Seq.Nx('SQFI-WGWFA', false);
        Log.Add('SQFI-WGWFA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WGWFA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=run=Yes;cur=S+0;rows=1 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83492 "SQFI W GW F B"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WGWFB', false);
        Log.SetStart('SQFI-WGWFB', V);
        Log.Add('SQFI-WGWFB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWFB', false), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WGWFB');
        Log.Add('SQFI-WGWFB', 'b:rows=' + Format(Seq.Rows('SQFI-WGWFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWFB', false), S));
        V := Seq.Nx('SQFI-WGWFB', false);
        K := Seq.CommitKind('GW', 'SQFI-WGWFB', 2);
        Log.Add('SQFI-WGWFB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWFB', false), S) + ';rows=' + Format(Seq.Rows('SQFI-WGWFB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WGWFB');
        Log.Add('SQFI-WGWFB', 'c:rows=' + Format(Seq.Rows('SQFI-WGWFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWFB', false), S));
        V := Seq.Nx('SQFI-WGWFB', false);
        Log.Add('SQFI-WGWFB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WGWFB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=run=Yes;cur=S+1;rows=1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83493 "SQFI W IE C A"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WIECA', true);
        Log.SetStart('SQFI-WIECA', V);
        K := Seq.CommitKind('IE', 'SQFI-WIECA', 1);
        Log.Add('SQFI-WIECA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIECA', true), V) + ';rows=' + Format(Seq.Rows('SQFI-WIECA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WIECA');
        Log.Add('SQFI-WIECA', 'b:rows=' + Format(Seq.Rows('SQFI-WIECA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIECA', true), S));
        V := Seq.Nx('SQFI-WIECA', true);
        Log.Add('SQFI-WIECA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WIECA');
        Log.Add('SQFI-WIECA', 'c:rows=' + Format(Seq.Rows('SQFI-WIECA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIECA', true), S));
        V := Seq.Nx('SQFI-WIECA', true);
        Log.Add('SQFI-WIECA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WIECA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83494 "SQFI W IE C B"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WIECB', true);
        Log.SetStart('SQFI-WIECB', V);
        Log.Add('SQFI-WIECB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIECB', true), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WIECB');
        Log.Add('SQFI-WIECB', 'b:rows=' + Format(Seq.Rows('SQFI-WIECB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIECB', true), S));
        V := Seq.Nx('SQFI-WIECB', true);
        K := Seq.CommitKind('IE', 'SQFI-WIECB', 2);
        Log.Add('SQFI-WIECB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIECB', true), S) + ';rows=' + Format(Seq.Rows('SQFI-WIECB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WIECB');
        Log.Add('SQFI-WIECB', 'c:rows=' + Format(Seq.Rows('SQFI-WIECB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIECB', true), S));
        V := Seq.Nx('SQFI-WIECB', true);
        Log.Add('SQFI-WIECB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WIECB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=0 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83495 "SQFI W IE F A"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WIEFA', false);
        Log.SetStart('SQFI-WIEFA', V);
        K := Seq.CommitKind('IE', 'SQFI-WIEFA', 1);
        Log.Add('SQFI-WIEFA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIEFA', false), V) + ';rows=' + Format(Seq.Rows('SQFI-WIEFA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WIEFA');
        Log.Add('SQFI-WIEFA', 'b:rows=' + Format(Seq.Rows('SQFI-WIEFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIEFA', false), S));
        V := Seq.Nx('SQFI-WIEFA', false);
        Log.Add('SQFI-WIEFA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WIEFA');
        Log.Add('SQFI-WIEFA', 'c:rows=' + Format(Seq.Rows('SQFI-WIEFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIEFA', false), S));
        V := Seq.Nx('SQFI-WIEFA', false);
        Log.Add('SQFI-WIEFA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WIEFA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83496 "SQFI W IE F B"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WIEFB', false);
        Log.SetStart('SQFI-WIEFB', V);
        Log.Add('SQFI-WIEFB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIEFB', false), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WIEFB');
        Log.Add('SQFI-WIEFB', 'b:rows=' + Format(Seq.Rows('SQFI-WIEFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIEFB', false), S));
        V := Seq.Nx('SQFI-WIEFB', false);
        K := Seq.CommitKind('IE', 'SQFI-WIEFB', 2);
        Log.Add('SQFI-WIEFB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIEFB', false), S) + ';rows=' + Format(Seq.Rows('SQFI-WIEFB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WIEFB');
        Log.Add('SQFI-WIEFB', 'c:rows=' + Format(Seq.Rows('SQFI-WIEFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIEFB', false), S));
        V := Seq.Nx('SQFI-WIEFB', false);
        Log.Add('SQFI-WIEFB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WIEFB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=0 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83497 "SQFI W IW C A"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WIWCA', true);
        Log.SetStart('SQFI-WIWCA', V);
        K := Seq.CommitKind('IW', 'SQFI-WIWCA', 1);
        Log.Add('SQFI-WIWCA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWCA', true), V) + ';rows=' + Format(Seq.Rows('SQFI-WIWCA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WIWCA');
        Log.Add('SQFI-WIWCA', 'b:rows=' + Format(Seq.Rows('SQFI-WIWCA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWCA', true), S));
        V := Seq.Nx('SQFI-WIWCA', true);
        Log.Add('SQFI-WIWCA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WIWCA');
        Log.Add('SQFI-WIWCA', 'c:rows=' + Format(Seq.Rows('SQFI-WIWCA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWCA', true), S));
        V := Seq.Nx('SQFI-WIWCA', true);
        Log.Add('SQFI-WIWCA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WIWCA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=1 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83498 "SQFI W IW C B"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WIWCB', true);
        Log.SetStart('SQFI-WIWCB', V);
        Log.Add('SQFI-WIWCB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWCB', true), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WIWCB');
        Log.Add('SQFI-WIWCB', 'b:rows=' + Format(Seq.Rows('SQFI-WIWCB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWCB', true), S));
        V := Seq.Nx('SQFI-WIWCB', true);
        K := Seq.CommitKind('IW', 'SQFI-WIWCB', 2);
        Log.Add('SQFI-WIWCB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWCB', true), S) + ';rows=' + Format(Seq.Rows('SQFI-WIWCB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WIWCB');
        Log.Add('SQFI-WIWCB', 'c:rows=' + Format(Seq.Rows('SQFI-WIWCB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWCB', true), S));
        V := Seq.Nx('SQFI-WIWCB', true);
        Log.Add('SQFI-WIWCB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WIWCB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83499 "SQFI W IW F A"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WIWFA', false);
        Log.SetStart('SQFI-WIWFA', V);
        K := Seq.CommitKind('IW', 'SQFI-WIWFA', 1);
        Log.Add('SQFI-WIWFA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWFA', false), V) + ';rows=' + Format(Seq.Rows('SQFI-WIWFA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WIWFA');
        Log.Add('SQFI-WIWFA', 'b:rows=' + Format(Seq.Rows('SQFI-WIWFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWFA', false), S));
        V := Seq.Nx('SQFI-WIWFA', false);
        Log.Add('SQFI-WIWFA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WIWFA');
        Log.Add('SQFI-WIWFA', 'c:rows=' + Format(Seq.Rows('SQFI-WIWFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWFA', false), S));
        V := Seq.Nx('SQFI-WIWFA', false);
        Log.Add('SQFI-WIWFA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WIWFA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=1 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83500 "SQFI W IW F B"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WIWFB', false);
        Log.SetStart('SQFI-WIWFB', V);
        Log.Add('SQFI-WIWFB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWFB', false), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WIWFB');
        Log.Add('SQFI-WIWFB', 'b:rows=' + Format(Seq.Rows('SQFI-WIWFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWFB', false), S));
        V := Seq.Nx('SQFI-WIWFB', false);
        K := Seq.CommitKind('IW', 'SQFI-WIWFB', 2);
        Log.Add('SQFI-WIWFB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWFB', false), S) + ';rows=' + Format(Seq.Rows('SQFI-WIWFB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WIWFB');
        Log.Add('SQFI-WIWFB', 'c:rows=' + Format(Seq.Rows('SQFI-WIWFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWFB', false), S));
        V := Seq.Nx('SQFI-WIWFB', false);
        Log.Add('SQFI-WIWFB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WIWFB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83501 "SQFI W UE C A"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WUECA', true);
        Log.SetStart('SQFI-WUECA', V);
        K := Seq.CommitKind('UE', 'SQFI-WUECA', 1);
        Log.Add('SQFI-WUECA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUECA', true), V) + ';rows=' + Format(Seq.Rows('SQFI-WUECA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WUECA');
        Log.Add('SQFI-WUECA', 'b:rows=' + Format(Seq.Rows('SQFI-WUECA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUECA', true), S));
        V := Seq.Nx('SQFI-WUECA', true);
        Log.Add('SQFI-WUECA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WUECA');
        Log.Add('SQFI-WUECA', 'c:rows=' + Format(Seq.Rows('SQFI-WUECA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUECA', true), S));
        V := Seq.Nx('SQFI-WUECA', true);
        Log.Add('SQFI-WUECA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WUECA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83502 "SQFI W UE C B"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WUECB', true);
        Log.SetStart('SQFI-WUECB', V);
        Log.Add('SQFI-WUECB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUECB', true), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WUECB');
        Log.Add('SQFI-WUECB', 'b:rows=' + Format(Seq.Rows('SQFI-WUECB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUECB', true), S));
        V := Seq.Nx('SQFI-WUECB', true);
        K := Seq.CommitKind('UE', 'SQFI-WUECB', 2);
        Log.Add('SQFI-WUECB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUECB', true), S) + ';rows=' + Format(Seq.Rows('SQFI-WUECB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WUECB');
        Log.Add('SQFI-WUECB', 'c:rows=' + Format(Seq.Rows('SQFI-WUECB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUECB', true), S));
        V := Seq.Nx('SQFI-WUECB', true);
        Log.Add('SQFI-WUECB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WUECB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=0 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83503 "SQFI W UE F A"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WUEFA', false);
        Log.SetStart('SQFI-WUEFA', V);
        K := Seq.CommitKind('UE', 'SQFI-WUEFA', 1);
        Log.Add('SQFI-WUEFA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUEFA', false), V) + ';rows=' + Format(Seq.Rows('SQFI-WUEFA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WUEFA');
        Log.Add('SQFI-WUEFA', 'b:rows=' + Format(Seq.Rows('SQFI-WUEFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUEFA', false), S));
        V := Seq.Nx('SQFI-WUEFA', false);
        Log.Add('SQFI-WUEFA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WUEFA');
        Log.Add('SQFI-WUEFA', 'c:rows=' + Format(Seq.Rows('SQFI-WUEFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUEFA', false), S));
        V := Seq.Nx('SQFI-WUEFA', false);
        Log.Add('SQFI-WUEFA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WUEFA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83504 "SQFI W UE F B"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WUEFB', false);
        Log.SetStart('SQFI-WUEFB', V);
        Log.Add('SQFI-WUEFB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUEFB', false), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WUEFB');
        Log.Add('SQFI-WUEFB', 'b:rows=' + Format(Seq.Rows('SQFI-WUEFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUEFB', false), S));
        V := Seq.Nx('SQFI-WUEFB', false);
        K := Seq.CommitKind('UE', 'SQFI-WUEFB', 2);
        Log.Add('SQFI-WUEFB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUEFB', false), S) + ';rows=' + Format(Seq.Rows('SQFI-WUEFB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WUEFB');
        Log.Add('SQFI-WUEFB', 'c:rows=' + Format(Seq.Rows('SQFI-WUEFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUEFB', false), S));
        V := Seq.Nx('SQFI-WUEFB', false);
        Log.Add('SQFI-WUEFB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WUEFB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=0 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83505 "SQFI W UW C A"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WUWCA', true);
        Log.SetStart('SQFI-WUWCA', V);
        K := Seq.CommitKind('UW', 'SQFI-WUWCA', 1);
        Log.Add('SQFI-WUWCA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWCA', true), V) + ';rows=' + Format(Seq.Rows('SQFI-WUWCA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WUWCA');
        Log.Add('SQFI-WUWCA', 'b:rows=' + Format(Seq.Rows('SQFI-WUWCA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWCA', true), S));
        V := Seq.Nx('SQFI-WUWCA', true);
        Log.Add('SQFI-WUWCA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WUWCA');
        Log.Add('SQFI-WUWCA', 'c:rows=' + Format(Seq.Rows('SQFI-WUWCA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWCA', true), S));
        V := Seq.Nx('SQFI-WUWCA', true);
        Log.Add('SQFI-WUWCA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WUWCA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=1 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83506 "SQFI W UW C B"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WUWCB', true);
        Log.SetStart('SQFI-WUWCB', V);
        Log.Add('SQFI-WUWCB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWCB', true), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WUWCB');
        Log.Add('SQFI-WUWCB', 'b:rows=' + Format(Seq.Rows('SQFI-WUWCB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWCB', true), S));
        V := Seq.Nx('SQFI-WUWCB', true);
        K := Seq.CommitKind('UW', 'SQFI-WUWCB', 2);
        Log.Add('SQFI-WUWCB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWCB', true), S) + ';rows=' + Format(Seq.Rows('SQFI-WUWCB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WUWCB');
        Log.Add('SQFI-WUWCB', 'c:rows=' + Format(Seq.Rows('SQFI-WUWCB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWCB', true), S));
        V := Seq.Nx('SQFI-WUWCB', true);
        Log.Add('SQFI-WUWCB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WUWCB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83507 "SQFI W UW F A"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WUWFA', false);
        Log.SetStart('SQFI-WUWFA', V);
        K := Seq.CommitKind('UW', 'SQFI-WUWFA', 1);
        Log.Add('SQFI-WUWFA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWFA', false), V) + ';rows=' + Format(Seq.Rows('SQFI-WUWFA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WUWFA');
        Log.Add('SQFI-WUWFA', 'b:rows=' + Format(Seq.Rows('SQFI-WUWFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWFA', false), S));
        V := Seq.Nx('SQFI-WUWFA', false);
        Log.Add('SQFI-WUWFA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WUWFA');
        Log.Add('SQFI-WUWFA', 'c:rows=' + Format(Seq.Rows('SQFI-WUWFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWFA', false), S));
        V := Seq.Nx('SQFI-WUWFA', false);
        Log.Add('SQFI-WUWFA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WUWFA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=1 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83508 "SQFI W UW F B"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-WUWFB', false);
        Log.SetStart('SQFI-WUWFB', V);
        Log.Add('SQFI-WUWFB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWFB', false), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-WUWFB');
        Log.Add('SQFI-WUWFB', 'b:rows=' + Format(Seq.Rows('SQFI-WUWFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWFB', false), S));
        V := Seq.Nx('SQFI-WUWFB', false);
        K := Seq.CommitKind('UW', 'SQFI-WUWFB', 2);
        Log.Add('SQFI-WUWFB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWFB', false), S) + ';rows=' + Format(Seq.Rows('SQFI-WUWFB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WUWFB');
        Log.Add('SQFI-WUWFB', 'c:rows=' + Format(Seq.Rows('SQFI-WUWFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWFB', false), S));
        V := Seq.Nx('SQFI-WUWFB', false);
        Log.Add('SQFI-WUWFB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WUWFB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83509 "SQFI Cross W"
{
    Subtype = Test;

    // Reads every sequence of the route again in the next codeunit: Current relative to the seed, and the cell's rows.
    [Test]
    procedure Z_Cross()
    var
        Seq: Codeunit "SQFI Seq";
        L: Text;
        Observer: Codeunit "Probe Observer";
    begin
        L += ' CMCB=' + Seq.Rel(Seq.Cur('SQFI-WCMCB', true), 100) + '/' + Format(Seq.Rows('SQFI-WCMCB'));
        L += ' CMFB=' + Seq.Rel(Seq.Cur('SQFI-WCMFB', false), 100) + '/' + Format(Seq.Rows('SQFI-WCMFB'));
        L += ' GECA=' + Seq.Rel(Seq.Cur('SQFI-WGECA', true), 100) + '/' + Format(Seq.Rows('SQFI-WGECA'));
        L += ' GECB=' + Seq.Rel(Seq.Cur('SQFI-WGECB', true), 100) + '/' + Format(Seq.Rows('SQFI-WGECB'));
        L += ' GEFA=' + Seq.Rel(Seq.Cur('SQFI-WGEFA', false), 100) + '/' + Format(Seq.Rows('SQFI-WGEFA'));
        L += ' GEFB=' + Seq.Rel(Seq.Cur('SQFI-WGEFB', false), 100) + '/' + Format(Seq.Rows('SQFI-WGEFB'));
        L += ' GWCA=' + Seq.Rel(Seq.Cur('SQFI-WGWCA', true), 100) + '/' + Format(Seq.Rows('SQFI-WGWCA'));
        L += ' GWCB=' + Seq.Rel(Seq.Cur('SQFI-WGWCB', true), 100) + '/' + Format(Seq.Rows('SQFI-WGWCB'));
        L += ' GWFA=' + Seq.Rel(Seq.Cur('SQFI-WGWFA', false), 100) + '/' + Format(Seq.Rows('SQFI-WGWFA'));
        L += ' GWFB=' + Seq.Rel(Seq.Cur('SQFI-WGWFB', false), 100) + '/' + Format(Seq.Rows('SQFI-WGWFB'));
        L += ' IECA=' + Seq.Rel(Seq.Cur('SQFI-WIECA', true), 100) + '/' + Format(Seq.Rows('SQFI-WIECA'));
        L += ' IECB=' + Seq.Rel(Seq.Cur('SQFI-WIECB', true), 100) + '/' + Format(Seq.Rows('SQFI-WIECB'));
        L += ' IEFA=' + Seq.Rel(Seq.Cur('SQFI-WIEFA', false), 100) + '/' + Format(Seq.Rows('SQFI-WIEFA'));
        L += ' IEFB=' + Seq.Rel(Seq.Cur('SQFI-WIEFB', false), 100) + '/' + Format(Seq.Rows('SQFI-WIEFB'));
        L += ' IWCA=' + Seq.Rel(Seq.Cur('SQFI-WIWCA', true), 100) + '/' + Format(Seq.Rows('SQFI-WIWCA'));
        L += ' IWCB=' + Seq.Rel(Seq.Cur('SQFI-WIWCB', true), 100) + '/' + Format(Seq.Rows('SQFI-WIWCB'));
        L += ' IWFA=' + Seq.Rel(Seq.Cur('SQFI-WIWFA', false), 100) + '/' + Format(Seq.Rows('SQFI-WIWFA'));
        L += ' IWFB=' + Seq.Rel(Seq.Cur('SQFI-WIWFB', false), 100) + '/' + Format(Seq.Rows('SQFI-WIWFB'));
        L += ' UECA=' + Seq.Rel(Seq.Cur('SQFI-WUECA', true), 100) + '/' + Format(Seq.Rows('SQFI-WUECA'));
        L += ' UECB=' + Seq.Rel(Seq.Cur('SQFI-WUECB', true), 100) + '/' + Format(Seq.Rows('SQFI-WUECB'));
        L += ' UEFA=' + Seq.Rel(Seq.Cur('SQFI-WUEFA', false), 100) + '/' + Format(Seq.Rows('SQFI-WUEFA'));
        L += ' UEFB=' + Seq.Rel(Seq.Cur('SQFI-WUEFB', false), 100) + '/' + Format(Seq.Rows('SQFI-WUEFB'));
        L += ' UWCA=' + Seq.Rel(Seq.Cur('SQFI-WUWCA', true), 100) + '/' + Format(Seq.Rows('SQFI-WUWCA'));
        L += ' UWCB=' + Seq.Rel(Seq.Cur('SQFI-WUWCB', true), 100) + '/' + Format(Seq.Rows('SQFI-WUWCB'));
        L += ' UWFA=' + Seq.Rel(Seq.Cur('SQFI-WUWFA', false), 100) + '/' + Format(Seq.Rows('SQFI-WUWFA'));
        L += ' UWFB=' + Seq.Rel(Seq.Cur('SQFI-WUWFB', false), 100) + '/' + Format(Seq.Rows('SQFI-WUWFB'));
        Observer.Observe('log', L);
        Observer.Expect('log', ' CMCB=S+2/0 CMFB=S+2/0 GECA=S+2/0 GECB=S+2/0 GEFA=S+2/0 GEFB=S+2/0 GWCA=S+2/0 GWCB=S+2/0 GWFA=S+2/0 GWFB=S+2/0 IECA=S+2/0 IECB=S+2/0 IEFA=S+2/0 IEFB=S+2/0 IWCA=S+2/0 IWCB=S+2/0 IWFA=S+2/0 IWFB=S+2/0 UECA=S+2/0 UECB=S+2/0 UEFA=S+2/0 UEFB=S+2/0 UWCA=S+2/0 UWCB=S+2/0 UWFA=S+2/0 UWFB=S+2/0');
        Observer.Verify();
    end;
}

codeunit 83510 "SQFI Setup F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    begin
        MakeAll();
    end;

    local procedure MakeAll()
    var
        Seq: Codeunit "SQFI Seq";
    begin
        Seq.Make('SQFI-FCMCA', true, 100, 1);
        Seq.Make('SQFI-FCMCB', true, 100, 1);
        Seq.Make('SQFI-FCMFA', false, 100, 1);
        Seq.Make('SQFI-FCMFB', false, 100, 1);
        Seq.Make('SQFI-FGECA', true, 100, 1);
        Seq.Make('SQFI-FGECB', true, 100, 1);
        Seq.Make('SQFI-FGEFA', false, 100, 1);
        Seq.Make('SQFI-FGEFB', false, 100, 1);
        Seq.Make('SQFI-FGWCA', true, 100, 1);
        Seq.Make('SQFI-FGWCB', true, 100, 1);
        Seq.Make('SQFI-FGWFA', false, 100, 1);
        Seq.Make('SQFI-FGWFB', false, 100, 1);
        Seq.Make('SQFI-FIECA', true, 100, 1);
        Seq.Make('SQFI-FIECB', true, 100, 1);
        Seq.Make('SQFI-FIEFA', false, 100, 1);
        Seq.Make('SQFI-FIEFB', false, 100, 1);
        Seq.Make('SQFI-FIWCA', true, 100, 1);
        Seq.Make('SQFI-FIWCB', true, 100, 1);
        Seq.Make('SQFI-FIWFA', false, 100, 1);
        Seq.Make('SQFI-FIWFB', false, 100, 1);
        Seq.Make('SQFI-FUECA', true, 100, 1);
        Seq.Make('SQFI-FUECB', true, 100, 1);
        Seq.Make('SQFI-FUEFA', false, 100, 1);
        Seq.Make('SQFI-FUEFB', false, 100, 1);
        Seq.Make('SQFI-FUWCA', true, 100, 1);
        Seq.Make('SQFI-FUWCB', true, 100, 1);
        Seq.Make('SQFI-FUWFA', false, 100, 1);
        Seq.Make('SQFI-FUWFB', false, 100, 1);
        Commit();
    end;

    [Test]
    procedure Setup_SequencesExist()
    var
        Seq: Codeunit "SQFI Seq";
        Missing: Text;
        Observer: Codeunit "Probe Observer";
    begin
        MakeAll();
        if not Seq.Ex('SQFI-FCMCA', true) then
            Missing += ' SQFI-FCMCA';
        if not Seq.Ex('SQFI-FCMCB', true) then
            Missing += ' SQFI-FCMCB';
        if not Seq.Ex('SQFI-FCMFA', false) then
            Missing += ' SQFI-FCMFA';
        if not Seq.Ex('SQFI-FCMFB', false) then
            Missing += ' SQFI-FCMFB';
        if not Seq.Ex('SQFI-FGECA', true) then
            Missing += ' SQFI-FGECA';
        if not Seq.Ex('SQFI-FGECB', true) then
            Missing += ' SQFI-FGECB';
        if not Seq.Ex('SQFI-FGEFA', false) then
            Missing += ' SQFI-FGEFA';
        if not Seq.Ex('SQFI-FGEFB', false) then
            Missing += ' SQFI-FGEFB';
        if not Seq.Ex('SQFI-FGWCA', true) then
            Missing += ' SQFI-FGWCA';
        if not Seq.Ex('SQFI-FGWCB', true) then
            Missing += ' SQFI-FGWCB';
        if not Seq.Ex('SQFI-FGWFA', false) then
            Missing += ' SQFI-FGWFA';
        if not Seq.Ex('SQFI-FGWFB', false) then
            Missing += ' SQFI-FGWFB';
        if not Seq.Ex('SQFI-FIECA', true) then
            Missing += ' SQFI-FIECA';
        if not Seq.Ex('SQFI-FIECB', true) then
            Missing += ' SQFI-FIECB';
        if not Seq.Ex('SQFI-FIEFA', false) then
            Missing += ' SQFI-FIEFA';
        if not Seq.Ex('SQFI-FIEFB', false) then
            Missing += ' SQFI-FIEFB';
        if not Seq.Ex('SQFI-FIWCA', true) then
            Missing += ' SQFI-FIWCA';
        if not Seq.Ex('SQFI-FIWCB', true) then
            Missing += ' SQFI-FIWCB';
        if not Seq.Ex('SQFI-FIWFA', false) then
            Missing += ' SQFI-FIWFA';
        if not Seq.Ex('SQFI-FIWFB', false) then
            Missing += ' SQFI-FIWFB';
        if not Seq.Ex('SQFI-FUECA', true) then
            Missing += ' SQFI-FUECA';
        if not Seq.Ex('SQFI-FUECB', true) then
            Missing += ' SQFI-FUECB';
        if not Seq.Ex('SQFI-FUEFA', false) then
            Missing += ' SQFI-FUEFA';
        if not Seq.Ex('SQFI-FUEFB', false) then
            Missing += ' SQFI-FUEFB';
        if not Seq.Ex('SQFI-FUWCA', true) then
            Missing += ' SQFI-FUWCA';
        if not Seq.Ex('SQFI-FUWCB', true) then
            Missing += ' SQFI-FUWCB';
        if not Seq.Ex('SQFI-FUWFA', false) then
            Missing += ' SQFI-FUWFA';
        if not Seq.Ex('SQFI-FUWFB', false) then
            Missing += ' SQFI-FUWFB';
        Observer.Observe('missing', Missing);
        Observer.Expect('missing', '');
        Observer.Verify();
    end;
}

codeunit 83511 "SQFI F CM C A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FCMCA', true);
        Log.SetStart('SQFI-FCMCA', V);
        K := Seq.CommitKind('CM', 'SQFI-FCMCA', 1);
        Log.Add('SQFI-FCMCA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMCA', true), V) + ';rows=' + Format(Seq.Rows('SQFI-FCMCA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FCMCA');
        Log.Add('SQFI-FCMCA', 'b:rows=' + Format(Seq.Rows('SQFI-FCMCA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMCA', true), S));
        V := Seq.Nx('SQFI-FCMCA', true);
        Log.Add('SQFI-FCMCA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FCMCA');
        Log.Add('SQFI-FCMCA', 'c:rows=' + Format(Seq.Rows('SQFI-FCMCA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMCA', true), S));
        V := Seq.Nx('SQFI-FCMCA', true);
        Log.Add('SQFI-FCMCA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FCMCA'));
#if BC28PLUS
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=1 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=1 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83512 "SQFI F CM C B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FCMCB', true);
        Log.SetStart('SQFI-FCMCB', V);
        Log.Add('SQFI-FCMCB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMCB', true), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FCMCB');
        Log.Add('SQFI-FCMCB', 'b:rows=' + Format(Seq.Rows('SQFI-FCMCB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMCB', true), S));
        V := Seq.Nx('SQFI-FCMCB', true);
        K := Seq.CommitKind('CM', 'SQFI-FCMCB', 2);
        Log.Add('SQFI-FCMCB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMCB', true), S) + ';rows=' + Format(Seq.Rows('SQFI-FCMCB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FCMCB');
        Log.Add('SQFI-FCMCB', 'c:rows=' + Format(Seq.Rows('SQFI-FCMCB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMCB', true), S));
        V := Seq.Nx('SQFI-FCMCB', true);
        Log.Add('SQFI-FCMCB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FCMCB'));
#if BC28PLUS
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83513 "SQFI F CM F A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FCMFA', false);
        Log.SetStart('SQFI-FCMFA', V);
        K := Seq.CommitKind('CM', 'SQFI-FCMFA', 1);
        Log.Add('SQFI-FCMFA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMFA', false), V) + ';rows=' + Format(Seq.Rows('SQFI-FCMFA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FCMFA');
        Log.Add('SQFI-FCMFA', 'b:rows=' + Format(Seq.Rows('SQFI-FCMFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMFA', false), S));
        V := Seq.Nx('SQFI-FCMFA', false);
        Log.Add('SQFI-FCMFA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FCMFA');
        Log.Add('SQFI-FCMFA', 'c:rows=' + Format(Seq.Rows('SQFI-FCMFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMFA', false), S));
        V := Seq.Nx('SQFI-FCMFA', false);
        Log.Add('SQFI-FCMFA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FCMFA'));
#if BC28PLUS
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=1 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=1 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83514 "SQFI F CM F B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FCMFB', false);
        Log.SetStart('SQFI-FCMFB', V);
        Log.Add('SQFI-FCMFB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMFB', false), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FCMFB');
        Log.Add('SQFI-FCMFB', 'b:rows=' + Format(Seq.Rows('SQFI-FCMFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMFB', false), S));
        V := Seq.Nx('SQFI-FCMFB', false);
        K := Seq.CommitKind('CM', 'SQFI-FCMFB', 2);
        Log.Add('SQFI-FCMFB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMFB', false), S) + ';rows=' + Format(Seq.Rows('SQFI-FCMFB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FCMFB');
        Log.Add('SQFI-FCMFB', 'c:rows=' + Format(Seq.Rows('SQFI-FCMFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMFB', false), S));
        V := Seq.Nx('SQFI-FCMFB', false);
        Log.Add('SQFI-FCMFB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FCMFB'));
#if BC28PLUS
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83515 "SQFI F GE C A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FGECA', true);
        Log.SetStart('SQFI-FGECA', V);
        K := Seq.CommitKind('GE', 'SQFI-FGECA', 1);
        Log.Add('SQFI-FGECA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGECA', true), V) + ';rows=' + Format(Seq.Rows('SQFI-FGECA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FGECA');
        Log.Add('SQFI-FGECA', 'b:rows=' + Format(Seq.Rows('SQFI-FGECA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGECA', true), S));
        V := Seq.Nx('SQFI-FGECA', true);
        Log.Add('SQFI-FGECA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FGECA');
        Log.Add('SQFI-FGECA', 'c:rows=' + Format(Seq.Rows('SQFI-FGECA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGECA', true), S));
        V := Seq.Nx('SQFI-FGECA', true);
        Log.Add('SQFI-FGECA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FGECA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=run=Yes;cur=S+0;rows=0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83516 "SQFI F GE C B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FGECB', true);
        Log.SetStart('SQFI-FGECB', V);
        Log.Add('SQFI-FGECB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGECB', true), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FGECB');
        Log.Add('SQFI-FGECB', 'b:rows=' + Format(Seq.Rows('SQFI-FGECB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGECB', true), S));
        V := Seq.Nx('SQFI-FGECB', true);
        K := Seq.CommitKind('GE', 'SQFI-FGECB', 2);
        Log.Add('SQFI-FGECB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGECB', true), S) + ';rows=' + Format(Seq.Rows('SQFI-FGECB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FGECB');
        Log.Add('SQFI-FGECB', 'c:rows=' + Format(Seq.Rows('SQFI-FGECB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGECB', true), S));
        V := Seq.Nx('SQFI-FGECB', true);
        Log.Add('SQFI-FGECB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FGECB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=run=Yes;cur=S+1;rows=0 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83517 "SQFI F GE F A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FGEFA', false);
        Log.SetStart('SQFI-FGEFA', V);
        K := Seq.CommitKind('GE', 'SQFI-FGEFA', 1);
        Log.Add('SQFI-FGEFA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGEFA', false), V) + ';rows=' + Format(Seq.Rows('SQFI-FGEFA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FGEFA');
        Log.Add('SQFI-FGEFA', 'b:rows=' + Format(Seq.Rows('SQFI-FGEFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGEFA', false), S));
        V := Seq.Nx('SQFI-FGEFA', false);
        Log.Add('SQFI-FGEFA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FGEFA');
        Log.Add('SQFI-FGEFA', 'c:rows=' + Format(Seq.Rows('SQFI-FGEFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGEFA', false), S));
        V := Seq.Nx('SQFI-FGEFA', false);
        Log.Add('SQFI-FGEFA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FGEFA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=run=Yes;cur=S+0;rows=0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83518 "SQFI F GE F B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FGEFB', false);
        Log.SetStart('SQFI-FGEFB', V);
        Log.Add('SQFI-FGEFB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGEFB', false), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FGEFB');
        Log.Add('SQFI-FGEFB', 'b:rows=' + Format(Seq.Rows('SQFI-FGEFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGEFB', false), S));
        V := Seq.Nx('SQFI-FGEFB', false);
        K := Seq.CommitKind('GE', 'SQFI-FGEFB', 2);
        Log.Add('SQFI-FGEFB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGEFB', false), S) + ';rows=' + Format(Seq.Rows('SQFI-FGEFB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FGEFB');
        Log.Add('SQFI-FGEFB', 'c:rows=' + Format(Seq.Rows('SQFI-FGEFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGEFB', false), S));
        V := Seq.Nx('SQFI-FGEFB', false);
        Log.Add('SQFI-FGEFB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FGEFB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=run=Yes;cur=S+1;rows=0 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83519 "SQFI F GW C A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FGWCA', true);
        Log.SetStart('SQFI-FGWCA', V);
        K := Seq.CommitKind('GW', 'SQFI-FGWCA', 1);
        Log.Add('SQFI-FGWCA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWCA', true), V) + ';rows=' + Format(Seq.Rows('SQFI-FGWCA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FGWCA');
        Log.Add('SQFI-FGWCA', 'b:rows=' + Format(Seq.Rows('SQFI-FGWCA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWCA', true), S));
        V := Seq.Nx('SQFI-FGWCA', true);
        Log.Add('SQFI-FGWCA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FGWCA');
        Log.Add('SQFI-FGWCA', 'c:rows=' + Format(Seq.Rows('SQFI-FGWCA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWCA', true), S));
        V := Seq.Nx('SQFI-FGWCA', true);
        Log.Add('SQFI-FGWCA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FGWCA'));
#if BC28PLUS
        Observer.Expect('log', 'a:seedoff=S+0;k=run=Yes;cur=S+0;rows=1 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:seedoff=S+0;k=run=Yes;cur=S+0;rows=1 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83520 "SQFI F GW C B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FGWCB', true);
        Log.SetStart('SQFI-FGWCB', V);
        Log.Add('SQFI-FGWCB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWCB', true), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FGWCB');
        Log.Add('SQFI-FGWCB', 'b:rows=' + Format(Seq.Rows('SQFI-FGWCB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWCB', true), S));
        V := Seq.Nx('SQFI-FGWCB', true);
        K := Seq.CommitKind('GW', 'SQFI-FGWCB', 2);
        Log.Add('SQFI-FGWCB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWCB', true), S) + ';rows=' + Format(Seq.Rows('SQFI-FGWCB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FGWCB');
        Log.Add('SQFI-FGWCB', 'c:rows=' + Format(Seq.Rows('SQFI-FGWCB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWCB', true), S));
        V := Seq.Nx('SQFI-FGWCB', true);
        Log.Add('SQFI-FGWCB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FGWCB'));
#if BC28PLUS
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=run=Yes;cur=S+1;rows=1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=run=Yes;cur=S+1;rows=1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83521 "SQFI F GW F A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FGWFA', false);
        Log.SetStart('SQFI-FGWFA', V);
        K := Seq.CommitKind('GW', 'SQFI-FGWFA', 1);
        Log.Add('SQFI-FGWFA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWFA', false), V) + ';rows=' + Format(Seq.Rows('SQFI-FGWFA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FGWFA');
        Log.Add('SQFI-FGWFA', 'b:rows=' + Format(Seq.Rows('SQFI-FGWFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWFA', false), S));
        V := Seq.Nx('SQFI-FGWFA', false);
        Log.Add('SQFI-FGWFA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FGWFA');
        Log.Add('SQFI-FGWFA', 'c:rows=' + Format(Seq.Rows('SQFI-FGWFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWFA', false), S));
        V := Seq.Nx('SQFI-FGWFA', false);
        Log.Add('SQFI-FGWFA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FGWFA'));
#if BC28PLUS
        Observer.Expect('log', 'a:seedoff=S+0;k=run=Yes;cur=S+0;rows=1 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:seedoff=S+0;k=run=Yes;cur=S+0;rows=1 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83522 "SQFI F GW F B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FGWFB', false);
        Log.SetStart('SQFI-FGWFB', V);
        Log.Add('SQFI-FGWFB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWFB', false), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FGWFB');
        Log.Add('SQFI-FGWFB', 'b:rows=' + Format(Seq.Rows('SQFI-FGWFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWFB', false), S));
        V := Seq.Nx('SQFI-FGWFB', false);
        K := Seq.CommitKind('GW', 'SQFI-FGWFB', 2);
        Log.Add('SQFI-FGWFB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWFB', false), S) + ';rows=' + Format(Seq.Rows('SQFI-FGWFB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FGWFB');
        Log.Add('SQFI-FGWFB', 'c:rows=' + Format(Seq.Rows('SQFI-FGWFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWFB', false), S));
        V := Seq.Nx('SQFI-FGWFB', false);
        Log.Add('SQFI-FGWFB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FGWFB'));
#if BC28PLUS
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=run=Yes;cur=S+1;rows=1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=run=Yes;cur=S+1;rows=1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83523 "SQFI F IE C A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FIECA', true);
        Log.SetStart('SQFI-FIECA', V);
        K := Seq.CommitKind('IE', 'SQFI-FIECA', 1);
        Log.Add('SQFI-FIECA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIECA', true), V) + ';rows=' + Format(Seq.Rows('SQFI-FIECA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FIECA');
        Log.Add('SQFI-FIECA', 'b:rows=' + Format(Seq.Rows('SQFI-FIECA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIECA', true), S));
        V := Seq.Nx('SQFI-FIECA', true);
        Log.Add('SQFI-FIECA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FIECA');
        Log.Add('SQFI-FIECA', 'c:rows=' + Format(Seq.Rows('SQFI-FIECA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIECA', true), S));
        V := Seq.Nx('SQFI-FIECA', true);
        Log.Add('SQFI-FIECA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FIECA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83524 "SQFI F IE C B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FIECB', true);
        Log.SetStart('SQFI-FIECB', V);
        Log.Add('SQFI-FIECB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIECB', true), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FIECB');
        Log.Add('SQFI-FIECB', 'b:rows=' + Format(Seq.Rows('SQFI-FIECB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIECB', true), S));
        V := Seq.Nx('SQFI-FIECB', true);
        K := Seq.CommitKind('IE', 'SQFI-FIECB', 2);
        Log.Add('SQFI-FIECB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIECB', true), S) + ';rows=' + Format(Seq.Rows('SQFI-FIECB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FIECB');
        Log.Add('SQFI-FIECB', 'c:rows=' + Format(Seq.Rows('SQFI-FIECB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIECB', true), S));
        V := Seq.Nx('SQFI-FIECB', true);
        Log.Add('SQFI-FIECB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FIECB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=0 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83525 "SQFI F IE F A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FIEFA', false);
        Log.SetStart('SQFI-FIEFA', V);
        K := Seq.CommitKind('IE', 'SQFI-FIEFA', 1);
        Log.Add('SQFI-FIEFA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIEFA', false), V) + ';rows=' + Format(Seq.Rows('SQFI-FIEFA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FIEFA');
        Log.Add('SQFI-FIEFA', 'b:rows=' + Format(Seq.Rows('SQFI-FIEFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIEFA', false), S));
        V := Seq.Nx('SQFI-FIEFA', false);
        Log.Add('SQFI-FIEFA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FIEFA');
        Log.Add('SQFI-FIEFA', 'c:rows=' + Format(Seq.Rows('SQFI-FIEFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIEFA', false), S));
        V := Seq.Nx('SQFI-FIEFA', false);
        Log.Add('SQFI-FIEFA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FIEFA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83526 "SQFI F IE F B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FIEFB', false);
        Log.SetStart('SQFI-FIEFB', V);
        Log.Add('SQFI-FIEFB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIEFB', false), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FIEFB');
        Log.Add('SQFI-FIEFB', 'b:rows=' + Format(Seq.Rows('SQFI-FIEFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIEFB', false), S));
        V := Seq.Nx('SQFI-FIEFB', false);
        K := Seq.CommitKind('IE', 'SQFI-FIEFB', 2);
        Log.Add('SQFI-FIEFB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIEFB', false), S) + ';rows=' + Format(Seq.Rows('SQFI-FIEFB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FIEFB');
        Log.Add('SQFI-FIEFB', 'c:rows=' + Format(Seq.Rows('SQFI-FIEFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIEFB', false), S));
        V := Seq.Nx('SQFI-FIEFB', false);
        Log.Add('SQFI-FIEFB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FIEFB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=0 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83527 "SQFI F IW C A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FIWCA', true);
        Log.SetStart('SQFI-FIWCA', V);
        K := Seq.CommitKind('IW', 'SQFI-FIWCA', 1);
        Log.Add('SQFI-FIWCA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWCA', true), V) + ';rows=' + Format(Seq.Rows('SQFI-FIWCA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FIWCA');
        Log.Add('SQFI-FIWCA', 'b:rows=' + Format(Seq.Rows('SQFI-FIWCA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWCA', true), S));
        V := Seq.Nx('SQFI-FIWCA', true);
        Log.Add('SQFI-FIWCA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FIWCA');
        Log.Add('SQFI-FIWCA', 'c:rows=' + Format(Seq.Rows('SQFI-FIWCA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWCA', true), S));
        V := Seq.Nx('SQFI-FIWCA', true);
        Log.Add('SQFI-FIWCA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FIWCA'));
#if BC28PLUS
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=1 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=1 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83528 "SQFI F IW C B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FIWCB', true);
        Log.SetStart('SQFI-FIWCB', V);
        Log.Add('SQFI-FIWCB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWCB', true), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FIWCB');
        Log.Add('SQFI-FIWCB', 'b:rows=' + Format(Seq.Rows('SQFI-FIWCB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWCB', true), S));
        V := Seq.Nx('SQFI-FIWCB', true);
        K := Seq.CommitKind('IW', 'SQFI-FIWCB', 2);
        Log.Add('SQFI-FIWCB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWCB', true), S) + ';rows=' + Format(Seq.Rows('SQFI-FIWCB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FIWCB');
        Log.Add('SQFI-FIWCB', 'c:rows=' + Format(Seq.Rows('SQFI-FIWCB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWCB', true), S));
        V := Seq.Nx('SQFI-FIWCB', true);
        Log.Add('SQFI-FIWCB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FIWCB'));
#if BC28PLUS
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83529 "SQFI F IW F A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FIWFA', false);
        Log.SetStart('SQFI-FIWFA', V);
        K := Seq.CommitKind('IW', 'SQFI-FIWFA', 1);
        Log.Add('SQFI-FIWFA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWFA', false), V) + ';rows=' + Format(Seq.Rows('SQFI-FIWFA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FIWFA');
        Log.Add('SQFI-FIWFA', 'b:rows=' + Format(Seq.Rows('SQFI-FIWFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWFA', false), S));
        V := Seq.Nx('SQFI-FIWFA', false);
        Log.Add('SQFI-FIWFA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FIWFA');
        Log.Add('SQFI-FIWFA', 'c:rows=' + Format(Seq.Rows('SQFI-FIWFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWFA', false), S));
        V := Seq.Nx('SQFI-FIWFA', false);
        Log.Add('SQFI-FIWFA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FIWFA'));
#if BC28PLUS
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=1 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=1 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83530 "SQFI F IW F B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FIWFB', false);
        Log.SetStart('SQFI-FIWFB', V);
        Log.Add('SQFI-FIWFB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWFB', false), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FIWFB');
        Log.Add('SQFI-FIWFB', 'b:rows=' + Format(Seq.Rows('SQFI-FIWFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWFB', false), S));
        V := Seq.Nx('SQFI-FIWFB', false);
        K := Seq.CommitKind('IW', 'SQFI-FIWFB', 2);
        Log.Add('SQFI-FIWFB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWFB', false), S) + ';rows=' + Format(Seq.Rows('SQFI-FIWFB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FIWFB');
        Log.Add('SQFI-FIWFB', 'c:rows=' + Format(Seq.Rows('SQFI-FIWFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWFB', false), S));
        V := Seq.Nx('SQFI-FIWFB', false);
        Log.Add('SQFI-FIWFB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FIWFB'));
#if BC28PLUS
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83531 "SQFI F UE C A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FUECA', true);
        Log.SetStart('SQFI-FUECA', V);
        K := Seq.CommitKind('UE', 'SQFI-FUECA', 1);
        Log.Add('SQFI-FUECA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUECA', true), V) + ';rows=' + Format(Seq.Rows('SQFI-FUECA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FUECA');
        Log.Add('SQFI-FUECA', 'b:rows=' + Format(Seq.Rows('SQFI-FUECA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUECA', true), S));
        V := Seq.Nx('SQFI-FUECA', true);
        Log.Add('SQFI-FUECA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FUECA');
        Log.Add('SQFI-FUECA', 'c:rows=' + Format(Seq.Rows('SQFI-FUECA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUECA', true), S));
        V := Seq.Nx('SQFI-FUECA', true);
        Log.Add('SQFI-FUECA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FUECA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83532 "SQFI F UE C B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FUECB', true);
        Log.SetStart('SQFI-FUECB', V);
        Log.Add('SQFI-FUECB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUECB', true), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FUECB');
        Log.Add('SQFI-FUECB', 'b:rows=' + Format(Seq.Rows('SQFI-FUECB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUECB', true), S));
        V := Seq.Nx('SQFI-FUECB', true);
        K := Seq.CommitKind('UE', 'SQFI-FUECB', 2);
        Log.Add('SQFI-FUECB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUECB', true), S) + ';rows=' + Format(Seq.Rows('SQFI-FUECB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FUECB');
        Log.Add('SQFI-FUECB', 'c:rows=' + Format(Seq.Rows('SQFI-FUECB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUECB', true), S));
        V := Seq.Nx('SQFI-FUECB', true);
        Log.Add('SQFI-FUECB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FUECB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=0 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83533 "SQFI F UE F A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FUEFA', false);
        Log.SetStart('SQFI-FUEFA', V);
        K := Seq.CommitKind('UE', 'SQFI-FUEFA', 1);
        Log.Add('SQFI-FUEFA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUEFA', false), V) + ';rows=' + Format(Seq.Rows('SQFI-FUEFA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FUEFA');
        Log.Add('SQFI-FUEFA', 'b:rows=' + Format(Seq.Rows('SQFI-FUEFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUEFA', false), S));
        V := Seq.Nx('SQFI-FUEFA', false);
        Log.Add('SQFI-FUEFA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FUEFA');
        Log.Add('SQFI-FUEFA', 'c:rows=' + Format(Seq.Rows('SQFI-FUEFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUEFA', false), S));
        V := Seq.Nx('SQFI-FUEFA', false);
        Log.Add('SQFI-FUEFA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FUEFA'));
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83534 "SQFI F UE F B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FUEFB', false);
        Log.SetStart('SQFI-FUEFB', V);
        Log.Add('SQFI-FUEFB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUEFB', false), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FUEFB');
        Log.Add('SQFI-FUEFB', 'b:rows=' + Format(Seq.Rows('SQFI-FUEFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUEFB', false), S));
        V := Seq.Nx('SQFI-FUEFB', false);
        K := Seq.CommitKind('UE', 'SQFI-FUEFB', 2);
        Log.Add('SQFI-FUEFB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUEFB', false), S) + ';rows=' + Format(Seq.Rows('SQFI-FUEFB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FUEFB');
        Log.Add('SQFI-FUEFB', 'c:rows=' + Format(Seq.Rows('SQFI-FUEFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUEFB', false), S));
        V := Seq.Nx('SQFI-FUEFB', false);
        Log.Add('SQFI-FUEFB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FUEFB'));
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=0 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83535 "SQFI F UW C A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FUWCA', true);
        Log.SetStart('SQFI-FUWCA', V);
        K := Seq.CommitKind('UW', 'SQFI-FUWCA', 1);
        Log.Add('SQFI-FUWCA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWCA', true), V) + ';rows=' + Format(Seq.Rows('SQFI-FUWCA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FUWCA');
        Log.Add('SQFI-FUWCA', 'b:rows=' + Format(Seq.Rows('SQFI-FUWCA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWCA', true), S));
        V := Seq.Nx('SQFI-FUWCA', true);
        Log.Add('SQFI-FUWCA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FUWCA');
        Log.Add('SQFI-FUWCA', 'c:rows=' + Format(Seq.Rows('SQFI-FUWCA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWCA', true), S));
        V := Seq.Nx('SQFI-FUWCA', true);
        Log.Add('SQFI-FUWCA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FUWCA'));
#if BC28PLUS
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=1 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=1 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83536 "SQFI F UW C B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FUWCB', true);
        Log.SetStart('SQFI-FUWCB', V);
        Log.Add('SQFI-FUWCB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWCB', true), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FUWCB');
        Log.Add('SQFI-FUWCB', 'b:rows=' + Format(Seq.Rows('SQFI-FUWCB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWCB', true), S));
        V := Seq.Nx('SQFI-FUWCB', true);
        K := Seq.CommitKind('UW', 'SQFI-FUWCB', 2);
        Log.Add('SQFI-FUWCB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWCB', true), S) + ';rows=' + Format(Seq.Rows('SQFI-FUWCB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FUWCB');
        Log.Add('SQFI-FUWCB', 'c:rows=' + Format(Seq.Rows('SQFI-FUWCB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWCB', true), S));
        V := Seq.Nx('SQFI-FUWCB', true);
        Log.Add('SQFI-FUWCB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FUWCB'));
#if BC28PLUS
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83537 "SQFI F UW F A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_DrawThenCommitKind()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FUWFA', false);
        Log.SetStart('SQFI-FUWFA', V);
        K := Seq.CommitKind('UW', 'SQFI-FUWFA', 1);
        Log.Add('SQFI-FUWFA', 'a:seedoff=' + Seq.Rel(V, 100) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWFA', false), V) + ';rows=' + Format(Seq.Rows('SQFI-FUWFA')));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FUWFA');
        Log.Add('SQFI-FUWFA', 'b:rows=' + Format(Seq.Rows('SQFI-FUWFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWFA', false), S));
        V := Seq.Nx('SQFI-FUWFA', false);
        Log.Add('SQFI-FUWFA', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FUWFA');
        Log.Add('SQFI-FUWFA', 'c:rows=' + Format(Seq.Rows('SQFI-FUWFA')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWFA', false), S));
        V := Seq.Nx('SQFI-FUWFA', false);
        Log.Add('SQFI-FUWFA', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FUWFA'));
#if BC28PLUS
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=1 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:seedoff=S+0;k=done;cur=S+0;rows=1 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83538 "SQFI F UW F B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    [Test]
    procedure A_Draw()
    var
        V: BigInteger;
        K: Text;
    begin
        V := Seq.Nx('SQFI-FUWFB', false);
        Log.SetStart('SQFI-FUWFB', V);
        Log.Add('SQFI-FUWFB', 'a:seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWFB', false), V));
    end;

    [Test]
    procedure B_ReadDrawThenCommitKind()
    var
        V: BigInteger;
        S: BigInteger;
        K: Text;
    begin
        S := Log.Start('SQFI-FUWFB');
        Log.Add('SQFI-FUWFB', 'b:rows=' + Format(Seq.Rows('SQFI-FUWFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWFB', false), S));
        V := Seq.Nx('SQFI-FUWFB', false);
        K := Seq.CommitKind('UW', 'SQFI-FUWFB', 2);
        Log.Add('SQFI-FUWFB', 'b:next=' + Seq.Rel(V, S) + ';k=' + K + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWFB', false), S) + ';rows=' + Format(Seq.Rows('SQFI-FUWFB')));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FUWFB');
        Log.Add('SQFI-FUWFB', 'c:rows=' + Format(Seq.Rows('SQFI-FUWFB')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWFB', false), S));
        V := Seq.Nx('SQFI-FUWFB', false);
        Log.Add('SQFI-FUWFB', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FUWFB'));
#if BC28PLUS
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1;k=done;cur=S+1;rows=1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83539 "SQFI Cross F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    // Reads every sequence of the route again in the next codeunit: Current relative to the seed, and the cell's rows.
    [Test]
    procedure Z_Cross()
    var
        Seq: Codeunit "SQFI Seq";
        L: Text;
        Observer: Codeunit "Probe Observer";
    begin
        L += ' CMCA=' + Seq.Rel(Seq.Cur('SQFI-FCMCA', true), 100) + '/' + Format(Seq.Rows('SQFI-FCMCA'));
        L += ' CMCB=' + Seq.Rel(Seq.Cur('SQFI-FCMCB', true), 100) + '/' + Format(Seq.Rows('SQFI-FCMCB'));
        L += ' CMFA=' + Seq.Rel(Seq.Cur('SQFI-FCMFA', false), 100) + '/' + Format(Seq.Rows('SQFI-FCMFA'));
        L += ' CMFB=' + Seq.Rel(Seq.Cur('SQFI-FCMFB', false), 100) + '/' + Format(Seq.Rows('SQFI-FCMFB'));
        L += ' GECA=' + Seq.Rel(Seq.Cur('SQFI-FGECA', true), 100) + '/' + Format(Seq.Rows('SQFI-FGECA'));
        L += ' GECB=' + Seq.Rel(Seq.Cur('SQFI-FGECB', true), 100) + '/' + Format(Seq.Rows('SQFI-FGECB'));
        L += ' GEFA=' + Seq.Rel(Seq.Cur('SQFI-FGEFA', false), 100) + '/' + Format(Seq.Rows('SQFI-FGEFA'));
        L += ' GEFB=' + Seq.Rel(Seq.Cur('SQFI-FGEFB', false), 100) + '/' + Format(Seq.Rows('SQFI-FGEFB'));
        L += ' GWCA=' + Seq.Rel(Seq.Cur('SQFI-FGWCA', true), 100) + '/' + Format(Seq.Rows('SQFI-FGWCA'));
        L += ' GWCB=' + Seq.Rel(Seq.Cur('SQFI-FGWCB', true), 100) + '/' + Format(Seq.Rows('SQFI-FGWCB'));
        L += ' GWFA=' + Seq.Rel(Seq.Cur('SQFI-FGWFA', false), 100) + '/' + Format(Seq.Rows('SQFI-FGWFA'));
        L += ' GWFB=' + Seq.Rel(Seq.Cur('SQFI-FGWFB', false), 100) + '/' + Format(Seq.Rows('SQFI-FGWFB'));
        L += ' IECA=' + Seq.Rel(Seq.Cur('SQFI-FIECA', true), 100) + '/' + Format(Seq.Rows('SQFI-FIECA'));
        L += ' IECB=' + Seq.Rel(Seq.Cur('SQFI-FIECB', true), 100) + '/' + Format(Seq.Rows('SQFI-FIECB'));
        L += ' IEFA=' + Seq.Rel(Seq.Cur('SQFI-FIEFA', false), 100) + '/' + Format(Seq.Rows('SQFI-FIEFA'));
        L += ' IEFB=' + Seq.Rel(Seq.Cur('SQFI-FIEFB', false), 100) + '/' + Format(Seq.Rows('SQFI-FIEFB'));
        L += ' IWCA=' + Seq.Rel(Seq.Cur('SQFI-FIWCA', true), 100) + '/' + Format(Seq.Rows('SQFI-FIWCA'));
        L += ' IWCB=' + Seq.Rel(Seq.Cur('SQFI-FIWCB', true), 100) + '/' + Format(Seq.Rows('SQFI-FIWCB'));
        L += ' IWFA=' + Seq.Rel(Seq.Cur('SQFI-FIWFA', false), 100) + '/' + Format(Seq.Rows('SQFI-FIWFA'));
        L += ' IWFB=' + Seq.Rel(Seq.Cur('SQFI-FIWFB', false), 100) + '/' + Format(Seq.Rows('SQFI-FIWFB'));
        L += ' UECA=' + Seq.Rel(Seq.Cur('SQFI-FUECA', true), 100) + '/' + Format(Seq.Rows('SQFI-FUECA'));
        L += ' UECB=' + Seq.Rel(Seq.Cur('SQFI-FUECB', true), 100) + '/' + Format(Seq.Rows('SQFI-FUECB'));
        L += ' UEFA=' + Seq.Rel(Seq.Cur('SQFI-FUEFA', false), 100) + '/' + Format(Seq.Rows('SQFI-FUEFA'));
        L += ' UEFB=' + Seq.Rel(Seq.Cur('SQFI-FUEFB', false), 100) + '/' + Format(Seq.Rows('SQFI-FUEFB'));
        L += ' UWCA=' + Seq.Rel(Seq.Cur('SQFI-FUWCA', true), 100) + '/' + Format(Seq.Rows('SQFI-FUWCA'));
        L += ' UWCB=' + Seq.Rel(Seq.Cur('SQFI-FUWCB', true), 100) + '/' + Format(Seq.Rows('SQFI-FUWCB'));
        L += ' UWFA=' + Seq.Rel(Seq.Cur('SQFI-FUWFA', false), 100) + '/' + Format(Seq.Rows('SQFI-FUWFA'));
        L += ' UWFB=' + Seq.Rel(Seq.Cur('SQFI-FUWFB', false), 100) + '/' + Format(Seq.Rows('SQFI-FUWFB'));
        Observer.Observe('log', L);
        Observer.Expect('log', ' CMCA=S+2/0 CMCB=S+2/0 CMFA=S+2/0 CMFB=S+2/0 GECA=S+2/0 GECB=S+2/0 GEFA=S+2/0 GEFB=S+2/0 GWCA=S+2/0 GWCB=S+2/0 GWFA=S+2/0 GWFB=S+2/0 IECA=S+2/0 IECB=S+2/0 IEFA=S+2/0 IEFB=S+2/0 IWCA=S+2/0 IWCB=S+2/0 IWFA=S+2/0 IWFB=S+2/0 UECA=S+2/0 UECB=S+2/0 UEFA=S+2/0 UEFB=S+2/0 UWCA=S+2/0 UWCB=S+2/0 UWFA=S+2/0 UWFB=S+2/0');
        Observer.Verify();
    end;
}


codeunit 83785 "SQFI Setup W P"
{
    Subtype = Test;

    trigger OnRun()
    begin
        MakeAll();
    end;

    local procedure MakeAll()
    var
        Seq: Codeunit "SQFI Seq";
    begin
        Seq.Make('SQFI-WGECP', true, 100, 1);
        Seq.Make('SQFI-WGEFP', false, 100, 1);
        Seq.Make('SQFI-WGWCP', true, 100, 1);
        Seq.Make('SQFI-WGWFP', false, 100, 1);
        Seq.Make('SQFI-WIECP', true, 100, 1);
        Seq.Make('SQFI-WIEFP', false, 100, 1);
        Seq.Make('SQFI-WIWCP', true, 100, 1);
        Seq.Make('SQFI-WIWFP', false, 100, 1);
        Seq.Make('SQFI-WUECP', true, 100, 1);
        Seq.Make('SQFI-WUEFP', false, 100, 1);
        Seq.Make('SQFI-WUWCP', true, 100, 1);
        Seq.Make('SQFI-WUWFP', false, 100, 1);
        Commit();
    end;

    [Test]
    procedure Setup_SequencesExist()
    var
        Seq: Codeunit "SQFI Seq";
        Missing: Text;
        Observer: Codeunit "Probe Observer";
    begin
        MakeAll();
        if not Seq.Ex('SQFI-WGECP', true) then
            Missing += ' SQFI-WGECP';
        if not Seq.Ex('SQFI-WGEFP', false) then
            Missing += ' SQFI-WGEFP';
        if not Seq.Ex('SQFI-WGWCP', true) then
            Missing += ' SQFI-WGWCP';
        if not Seq.Ex('SQFI-WGWFP', false) then
            Missing += ' SQFI-WGWFP';
        if not Seq.Ex('SQFI-WIECP', true) then
            Missing += ' SQFI-WIECP';
        if not Seq.Ex('SQFI-WIEFP', false) then
            Missing += ' SQFI-WIEFP';
        if not Seq.Ex('SQFI-WIWCP', true) then
            Missing += ' SQFI-WIWCP';
        if not Seq.Ex('SQFI-WIWFP', false) then
            Missing += ' SQFI-WIWFP';
        if not Seq.Ex('SQFI-WUECP', true) then
            Missing += ' SQFI-WUECP';
        if not Seq.Ex('SQFI-WUEFP', false) then
            Missing += ' SQFI-WUEFP';
        if not Seq.Ex('SQFI-WUWCP', true) then
            Missing += ' SQFI-WUWCP';
        if not Seq.Ex('SQFI-WUWFP', false) then
            Missing += ' SQFI-WUWFP';
        Observer.Observe('missing', Missing);
        Observer.Expect('missing', '');
        Observer.Verify();
    end;
}

codeunit 83786 "SQFI W GE C P"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('GE', 'SQFI-WGECP', 1);
        RowsAfterKind := Seq.Rows('SQFI-WGECP');
        V := Seq.Nx('SQFI-WGECP', true);
        Log.SetStart('SQFI-WGECP', V);
        Log.Add('SQFI-WGECP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGECP', true), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WGECP');
        Log.Add('SQFI-WGECP', 'b:rows=' + Format(Seq.Rows('SQFI-WGECP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGECP', true), S));
        V := Seq.Nx('SQFI-WGECP', true);
        Log.Add('SQFI-WGECP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WGECP');
        Log.Add('SQFI-WGECP', 'c:rows=' + Format(Seq.Rows('SQFI-WGECP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGECP', true), S));
        V := Seq.Nx('SQFI-WGECP', true);
        Log.Add('SQFI-WGECP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WGECP'));
        Observer.Expect('log', 'a:k=run=Yes;rows=0;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83787 "SQFI W GE F P"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('GE', 'SQFI-WGEFP', 1);
        RowsAfterKind := Seq.Rows('SQFI-WGEFP');
        V := Seq.Nx('SQFI-WGEFP', false);
        Log.SetStart('SQFI-WGEFP', V);
        Log.Add('SQFI-WGEFP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGEFP', false), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WGEFP');
        Log.Add('SQFI-WGEFP', 'b:rows=' + Format(Seq.Rows('SQFI-WGEFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGEFP', false), S));
        V := Seq.Nx('SQFI-WGEFP', false);
        Log.Add('SQFI-WGEFP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WGEFP');
        Log.Add('SQFI-WGEFP', 'c:rows=' + Format(Seq.Rows('SQFI-WGEFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGEFP', false), S));
        V := Seq.Nx('SQFI-WGEFP', false);
        Log.Add('SQFI-WGEFP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WGEFP'));
        Observer.Expect('log', 'a:k=run=Yes;rows=0;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83788 "SQFI W GW C P"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('GW', 'SQFI-WGWCP', 1);
        RowsAfterKind := Seq.Rows('SQFI-WGWCP');
        V := Seq.Nx('SQFI-WGWCP', true);
        Log.SetStart('SQFI-WGWCP', V);
        Log.Add('SQFI-WGWCP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWCP', true), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WGWCP');
        Log.Add('SQFI-WGWCP', 'b:rows=' + Format(Seq.Rows('SQFI-WGWCP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWCP', true), S));
        V := Seq.Nx('SQFI-WGWCP', true);
        Log.Add('SQFI-WGWCP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WGWCP');
        Log.Add('SQFI-WGWCP', 'c:rows=' + Format(Seq.Rows('SQFI-WGWCP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWCP', true), S));
        V := Seq.Nx('SQFI-WGWCP', true);
        Log.Add('SQFI-WGWCP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WGWCP'));
        Observer.Expect('log', 'a:k=run=Yes;rows=1;seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83789 "SQFI W GW F P"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('GW', 'SQFI-WGWFP', 1);
        RowsAfterKind := Seq.Rows('SQFI-WGWFP');
        V := Seq.Nx('SQFI-WGWFP', false);
        Log.SetStart('SQFI-WGWFP', V);
        Log.Add('SQFI-WGWFP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWFP', false), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WGWFP');
        Log.Add('SQFI-WGWFP', 'b:rows=' + Format(Seq.Rows('SQFI-WGWFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWFP', false), S));
        V := Seq.Nx('SQFI-WGWFP', false);
        Log.Add('SQFI-WGWFP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WGWFP');
        Log.Add('SQFI-WGWFP', 'c:rows=' + Format(Seq.Rows('SQFI-WGWFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WGWFP', false), S));
        V := Seq.Nx('SQFI-WGWFP', false);
        Log.Add('SQFI-WGWFP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WGWFP'));
        Observer.Expect('log', 'a:k=run=Yes;rows=1;seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83790 "SQFI W IE C P"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('IE', 'SQFI-WIECP', 1);
        RowsAfterKind := Seq.Rows('SQFI-WIECP');
        V := Seq.Nx('SQFI-WIECP', true);
        Log.SetStart('SQFI-WIECP', V);
        Log.Add('SQFI-WIECP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIECP', true), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WIECP');
        Log.Add('SQFI-WIECP', 'b:rows=' + Format(Seq.Rows('SQFI-WIECP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIECP', true), S));
        V := Seq.Nx('SQFI-WIECP', true);
        Log.Add('SQFI-WIECP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WIECP');
        Log.Add('SQFI-WIECP', 'c:rows=' + Format(Seq.Rows('SQFI-WIECP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIECP', true), S));
        V := Seq.Nx('SQFI-WIECP', true);
        Log.Add('SQFI-WIECP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WIECP'));
        Observer.Expect('log', 'a:k=done;rows=0;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83791 "SQFI W IE F P"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('IE', 'SQFI-WIEFP', 1);
        RowsAfterKind := Seq.Rows('SQFI-WIEFP');
        V := Seq.Nx('SQFI-WIEFP', false);
        Log.SetStart('SQFI-WIEFP', V);
        Log.Add('SQFI-WIEFP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIEFP', false), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WIEFP');
        Log.Add('SQFI-WIEFP', 'b:rows=' + Format(Seq.Rows('SQFI-WIEFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIEFP', false), S));
        V := Seq.Nx('SQFI-WIEFP', false);
        Log.Add('SQFI-WIEFP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WIEFP');
        Log.Add('SQFI-WIEFP', 'c:rows=' + Format(Seq.Rows('SQFI-WIEFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIEFP', false), S));
        V := Seq.Nx('SQFI-WIEFP', false);
        Log.Add('SQFI-WIEFP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WIEFP'));
        Observer.Expect('log', 'a:k=done;rows=0;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83792 "SQFI W IW C P"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('IW', 'SQFI-WIWCP', 1);
        RowsAfterKind := Seq.Rows('SQFI-WIWCP');
        V := Seq.Nx('SQFI-WIWCP', true);
        Log.SetStart('SQFI-WIWCP', V);
        Log.Add('SQFI-WIWCP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWCP', true), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WIWCP');
        Log.Add('SQFI-WIWCP', 'b:rows=' + Format(Seq.Rows('SQFI-WIWCP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWCP', true), S));
        V := Seq.Nx('SQFI-WIWCP', true);
        Log.Add('SQFI-WIWCP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WIWCP');
        Log.Add('SQFI-WIWCP', 'c:rows=' + Format(Seq.Rows('SQFI-WIWCP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWCP', true), S));
        V := Seq.Nx('SQFI-WIWCP', true);
        Log.Add('SQFI-WIWCP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WIWCP'));
        Observer.Expect('log', 'a:k=done;rows=1;seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83793 "SQFI W IW F P"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('IW', 'SQFI-WIWFP', 1);
        RowsAfterKind := Seq.Rows('SQFI-WIWFP');
        V := Seq.Nx('SQFI-WIWFP', false);
        Log.SetStart('SQFI-WIWFP', V);
        Log.Add('SQFI-WIWFP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWFP', false), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WIWFP');
        Log.Add('SQFI-WIWFP', 'b:rows=' + Format(Seq.Rows('SQFI-WIWFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWFP', false), S));
        V := Seq.Nx('SQFI-WIWFP', false);
        Log.Add('SQFI-WIWFP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WIWFP');
        Log.Add('SQFI-WIWFP', 'c:rows=' + Format(Seq.Rows('SQFI-WIWFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WIWFP', false), S));
        V := Seq.Nx('SQFI-WIWFP', false);
        Log.Add('SQFI-WIWFP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WIWFP'));
        Observer.Expect('log', 'a:k=done;rows=1;seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83794 "SQFI W UE C P"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('UE', 'SQFI-WUECP', 1);
        RowsAfterKind := Seq.Rows('SQFI-WUECP');
        V := Seq.Nx('SQFI-WUECP', true);
        Log.SetStart('SQFI-WUECP', V);
        Log.Add('SQFI-WUECP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUECP', true), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WUECP');
        Log.Add('SQFI-WUECP', 'b:rows=' + Format(Seq.Rows('SQFI-WUECP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUECP', true), S));
        V := Seq.Nx('SQFI-WUECP', true);
        Log.Add('SQFI-WUECP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WUECP');
        Log.Add('SQFI-WUECP', 'c:rows=' + Format(Seq.Rows('SQFI-WUECP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUECP', true), S));
        V := Seq.Nx('SQFI-WUECP', true);
        Log.Add('SQFI-WUECP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WUECP'));
        Observer.Expect('log', 'a:k=done;rows=0;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83795 "SQFI W UE F P"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('UE', 'SQFI-WUEFP', 1);
        RowsAfterKind := Seq.Rows('SQFI-WUEFP');
        V := Seq.Nx('SQFI-WUEFP', false);
        Log.SetStart('SQFI-WUEFP', V);
        Log.Add('SQFI-WUEFP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUEFP', false), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WUEFP');
        Log.Add('SQFI-WUEFP', 'b:rows=' + Format(Seq.Rows('SQFI-WUEFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUEFP', false), S));
        V := Seq.Nx('SQFI-WUEFP', false);
        Log.Add('SQFI-WUEFP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WUEFP');
        Log.Add('SQFI-WUEFP', 'c:rows=' + Format(Seq.Rows('SQFI-WUEFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUEFP', false), S));
        V := Seq.Nx('SQFI-WUEFP', false);
        Log.Add('SQFI-WUEFP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WUEFP'));
        Observer.Expect('log', 'a:k=done;rows=0;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83796 "SQFI W UW C P"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('UW', 'SQFI-WUWCP', 1);
        RowsAfterKind := Seq.Rows('SQFI-WUWCP');
        V := Seq.Nx('SQFI-WUWCP', true);
        Log.SetStart('SQFI-WUWCP', V);
        Log.Add('SQFI-WUWCP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWCP', true), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WUWCP');
        Log.Add('SQFI-WUWCP', 'b:rows=' + Format(Seq.Rows('SQFI-WUWCP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWCP', true), S));
        V := Seq.Nx('SQFI-WUWCP', true);
        Log.Add('SQFI-WUWCP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WUWCP');
        Log.Add('SQFI-WUWCP', 'c:rows=' + Format(Seq.Rows('SQFI-WUWCP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWCP', true), S));
        V := Seq.Nx('SQFI-WUWCP', true);
        Log.Add('SQFI-WUWCP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WUWCP'));
        Observer.Expect('log', 'a:k=done;rows=1;seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83797 "SQFI W UW F P"
{
    Subtype = Test;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('UW', 'SQFI-WUWFP', 1);
        RowsAfterKind := Seq.Rows('SQFI-WUWFP');
        V := Seq.Nx('SQFI-WUWFP', false);
        Log.SetStart('SQFI-WUWFP', V);
        Log.Add('SQFI-WUWFP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWFP', false), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WUWFP');
        Log.Add('SQFI-WUWFP', 'b:rows=' + Format(Seq.Rows('SQFI-WUWFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWFP', false), S));
        V := Seq.Nx('SQFI-WUWFP', false);
        Log.Add('SQFI-WUWFP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-WUWFP');
        Log.Add('SQFI-WUWFP', 'c:rows=' + Format(Seq.Rows('SQFI-WUWFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-WUWFP', false), S));
        V := Seq.Nx('SQFI-WUWFP', false);
        Log.Add('SQFI-WUWFP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-WUWFP'));
        Observer.Expect('log', 'a:k=done;rows=1;seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83798 "SQFI Cross W P"
{
    Subtype = Test;

    // Reads every position P sequence of the route again in the next codeunit: Current relative to the seed, and the rows.
    [Test]
    procedure Z_Cross()
    var
        Seq: Codeunit "SQFI Seq";
        L: Text;
        Observer: Codeunit "Probe Observer";
    begin
        L += 'GECP=' + Seq.Rel(Seq.Cur('SQFI-WGECP', true), 100) + '/' + Format(Seq.Rows('SQFI-WGECP'));
        L += ' GEFP=' + Seq.Rel(Seq.Cur('SQFI-WGEFP', false), 100) + '/' + Format(Seq.Rows('SQFI-WGEFP'));
        L += ' GWCP=' + Seq.Rel(Seq.Cur('SQFI-WGWCP', true), 100) + '/' + Format(Seq.Rows('SQFI-WGWCP'));
        L += ' GWFP=' + Seq.Rel(Seq.Cur('SQFI-WGWFP', false), 100) + '/' + Format(Seq.Rows('SQFI-WGWFP'));
        L += ' IECP=' + Seq.Rel(Seq.Cur('SQFI-WIECP', true), 100) + '/' + Format(Seq.Rows('SQFI-WIECP'));
        L += ' IEFP=' + Seq.Rel(Seq.Cur('SQFI-WIEFP', false), 100) + '/' + Format(Seq.Rows('SQFI-WIEFP'));
        L += ' IWCP=' + Seq.Rel(Seq.Cur('SQFI-WIWCP', true), 100) + '/' + Format(Seq.Rows('SQFI-WIWCP'));
        L += ' IWFP=' + Seq.Rel(Seq.Cur('SQFI-WIWFP', false), 100) + '/' + Format(Seq.Rows('SQFI-WIWFP'));
        L += ' UECP=' + Seq.Rel(Seq.Cur('SQFI-WUECP', true), 100) + '/' + Format(Seq.Rows('SQFI-WUECP'));
        L += ' UEFP=' + Seq.Rel(Seq.Cur('SQFI-WUEFP', false), 100) + '/' + Format(Seq.Rows('SQFI-WUEFP'));
        L += ' UWCP=' + Seq.Rel(Seq.Cur('SQFI-WUWCP', true), 100) + '/' + Format(Seq.Rows('SQFI-WUWCP'));
        L += ' UWFP=' + Seq.Rel(Seq.Cur('SQFI-WUWFP', false), 100) + '/' + Format(Seq.Rows('SQFI-WUWFP'));
        Observer.Observe('log', L);
        Observer.Expect('log', 'GECP=S+2/0 GEFP=S+2/0 GWCP=S+2/0 GWFP=S+2/0 IECP=S+2/0 IEFP=S+2/0 IWCP=S+2/0 IWFP=S+2/0 UECP=S+2/0 UEFP=S+2/0 UWCP=S+2/0 UWFP=S+2/0');
        Observer.Verify();
    end;
}

codeunit 83799 "SQFI Setup F P"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    begin
        MakeAll();
    end;

    local procedure MakeAll()
    var
        Seq: Codeunit "SQFI Seq";
    begin
        Seq.Make('SQFI-FCMCP', true, 100, 1);
        Seq.Make('SQFI-FCMFP', false, 100, 1);
        Seq.Make('SQFI-FGECP', true, 100, 1);
        Seq.Make('SQFI-FGEFP', false, 100, 1);
        Seq.Make('SQFI-FGWCP', true, 100, 1);
        Seq.Make('SQFI-FGWFP', false, 100, 1);
        Seq.Make('SQFI-FIECP', true, 100, 1);
        Seq.Make('SQFI-FIEFP', false, 100, 1);
        Seq.Make('SQFI-FIWCP', true, 100, 1);
        Seq.Make('SQFI-FIWFP', false, 100, 1);
        Seq.Make('SQFI-FUECP', true, 100, 1);
        Seq.Make('SQFI-FUEFP', false, 100, 1);
        Seq.Make('SQFI-FUWCP', true, 100, 1);
        Seq.Make('SQFI-FUWFP', false, 100, 1);
        Commit();
    end;

    [Test]
    procedure Setup_SequencesExist()
    var
        Seq: Codeunit "SQFI Seq";
        Missing: Text;
        Observer: Codeunit "Probe Observer";
    begin
        MakeAll();
        if not Seq.Ex('SQFI-FCMCP', true) then
            Missing += ' SQFI-FCMCP';
        if not Seq.Ex('SQFI-FCMFP', false) then
            Missing += ' SQFI-FCMFP';
        if not Seq.Ex('SQFI-FGECP', true) then
            Missing += ' SQFI-FGECP';
        if not Seq.Ex('SQFI-FGEFP', false) then
            Missing += ' SQFI-FGEFP';
        if not Seq.Ex('SQFI-FGWCP', true) then
            Missing += ' SQFI-FGWCP';
        if not Seq.Ex('SQFI-FGWFP', false) then
            Missing += ' SQFI-FGWFP';
        if not Seq.Ex('SQFI-FIECP', true) then
            Missing += ' SQFI-FIECP';
        if not Seq.Ex('SQFI-FIEFP', false) then
            Missing += ' SQFI-FIEFP';
        if not Seq.Ex('SQFI-FIWCP', true) then
            Missing += ' SQFI-FIWCP';
        if not Seq.Ex('SQFI-FIWFP', false) then
            Missing += ' SQFI-FIWFP';
        if not Seq.Ex('SQFI-FUECP', true) then
            Missing += ' SQFI-FUECP';
        if not Seq.Ex('SQFI-FUEFP', false) then
            Missing += ' SQFI-FUEFP';
        if not Seq.Ex('SQFI-FUWCP', true) then
            Missing += ' SQFI-FUWCP';
        if not Seq.Ex('SQFI-FUWFP', false) then
            Missing += ' SQFI-FUWFP';
        Observer.Observe('missing', Missing);
        Observer.Expect('missing', '');
        Observer.Verify();
    end;
}

codeunit 83800 "SQFI F CM C P"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('CM', 'SQFI-FCMCP', 1);
        RowsAfterKind := Seq.Rows('SQFI-FCMCP');
        V := Seq.Nx('SQFI-FCMCP', true);
        Log.SetStart('SQFI-FCMCP', V);
        Log.Add('SQFI-FCMCP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMCP', true), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FCMCP');
        Log.Add('SQFI-FCMCP', 'b:rows=' + Format(Seq.Rows('SQFI-FCMCP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMCP', true), S));
        V := Seq.Nx('SQFI-FCMCP', true);
        Log.Add('SQFI-FCMCP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FCMCP');
        Log.Add('SQFI-FCMCP', 'c:rows=' + Format(Seq.Rows('SQFI-FCMCP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMCP', true), S));
        V := Seq.Nx('SQFI-FCMCP', true);
        Log.Add('SQFI-FCMCP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FCMCP'));
#if BC28PLUS
        Observer.Expect('log', 'a:k=done;rows=1;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:k=done;rows=1;seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83801 "SQFI F CM F P"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('CM', 'SQFI-FCMFP', 1);
        RowsAfterKind := Seq.Rows('SQFI-FCMFP');
        V := Seq.Nx('SQFI-FCMFP', false);
        Log.SetStart('SQFI-FCMFP', V);
        Log.Add('SQFI-FCMFP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMFP', false), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FCMFP');
        Log.Add('SQFI-FCMFP', 'b:rows=' + Format(Seq.Rows('SQFI-FCMFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMFP', false), S));
        V := Seq.Nx('SQFI-FCMFP', false);
        Log.Add('SQFI-FCMFP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FCMFP');
        Log.Add('SQFI-FCMFP', 'c:rows=' + Format(Seq.Rows('SQFI-FCMFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FCMFP', false), S));
        V := Seq.Nx('SQFI-FCMFP', false);
        Log.Add('SQFI-FCMFP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FCMFP'));
#if BC28PLUS
        Observer.Expect('log', 'a:k=done;rows=1;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:k=done;rows=1;seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83802 "SQFI F GE C P"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('GE', 'SQFI-FGECP', 1);
        RowsAfterKind := Seq.Rows('SQFI-FGECP');
        V := Seq.Nx('SQFI-FGECP', true);
        Log.SetStart('SQFI-FGECP', V);
        Log.Add('SQFI-FGECP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGECP', true), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FGECP');
        Log.Add('SQFI-FGECP', 'b:rows=' + Format(Seq.Rows('SQFI-FGECP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGECP', true), S));
        V := Seq.Nx('SQFI-FGECP', true);
        Log.Add('SQFI-FGECP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FGECP');
        Log.Add('SQFI-FGECP', 'c:rows=' + Format(Seq.Rows('SQFI-FGECP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGECP', true), S));
        V := Seq.Nx('SQFI-FGECP', true);
        Log.Add('SQFI-FGECP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FGECP'));
        Observer.Expect('log', 'a:k=run=Yes;rows=0;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83803 "SQFI F GE F P"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('GE', 'SQFI-FGEFP', 1);
        RowsAfterKind := Seq.Rows('SQFI-FGEFP');
        V := Seq.Nx('SQFI-FGEFP', false);
        Log.SetStart('SQFI-FGEFP', V);
        Log.Add('SQFI-FGEFP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGEFP', false), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FGEFP');
        Log.Add('SQFI-FGEFP', 'b:rows=' + Format(Seq.Rows('SQFI-FGEFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGEFP', false), S));
        V := Seq.Nx('SQFI-FGEFP', false);
        Log.Add('SQFI-FGEFP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FGEFP');
        Log.Add('SQFI-FGEFP', 'c:rows=' + Format(Seq.Rows('SQFI-FGEFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGEFP', false), S));
        V := Seq.Nx('SQFI-FGEFP', false);
        Log.Add('SQFI-FGEFP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FGEFP'));
        Observer.Expect('log', 'a:k=run=Yes;rows=0;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83804 "SQFI F GW C P"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('GW', 'SQFI-FGWCP', 1);
        RowsAfterKind := Seq.Rows('SQFI-FGWCP');
        V := Seq.Nx('SQFI-FGWCP', true);
        Log.SetStart('SQFI-FGWCP', V);
        Log.Add('SQFI-FGWCP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWCP', true), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FGWCP');
        Log.Add('SQFI-FGWCP', 'b:rows=' + Format(Seq.Rows('SQFI-FGWCP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWCP', true), S));
        V := Seq.Nx('SQFI-FGWCP', true);
        Log.Add('SQFI-FGWCP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FGWCP');
        Log.Add('SQFI-FGWCP', 'c:rows=' + Format(Seq.Rows('SQFI-FGWCP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWCP', true), S));
        V := Seq.Nx('SQFI-FGWCP', true);
        Log.Add('SQFI-FGWCP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FGWCP'));
#if BC28PLUS
        Observer.Expect('log', 'a:k=run=Yes;rows=1;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:k=run=Yes;rows=1;seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83805 "SQFI F GW F P"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('GW', 'SQFI-FGWFP', 1);
        RowsAfterKind := Seq.Rows('SQFI-FGWFP');
        V := Seq.Nx('SQFI-FGWFP', false);
        Log.SetStart('SQFI-FGWFP', V);
        Log.Add('SQFI-FGWFP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWFP', false), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FGWFP');
        Log.Add('SQFI-FGWFP', 'b:rows=' + Format(Seq.Rows('SQFI-FGWFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWFP', false), S));
        V := Seq.Nx('SQFI-FGWFP', false);
        Log.Add('SQFI-FGWFP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FGWFP');
        Log.Add('SQFI-FGWFP', 'c:rows=' + Format(Seq.Rows('SQFI-FGWFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FGWFP', false), S));
        V := Seq.Nx('SQFI-FGWFP', false);
        Log.Add('SQFI-FGWFP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FGWFP'));
#if BC28PLUS
        Observer.Expect('log', 'a:k=run=Yes;rows=1;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:k=run=Yes;rows=1;seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83806 "SQFI F IE C P"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('IE', 'SQFI-FIECP', 1);
        RowsAfterKind := Seq.Rows('SQFI-FIECP');
        V := Seq.Nx('SQFI-FIECP', true);
        Log.SetStart('SQFI-FIECP', V);
        Log.Add('SQFI-FIECP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIECP', true), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FIECP');
        Log.Add('SQFI-FIECP', 'b:rows=' + Format(Seq.Rows('SQFI-FIECP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIECP', true), S));
        V := Seq.Nx('SQFI-FIECP', true);
        Log.Add('SQFI-FIECP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FIECP');
        Log.Add('SQFI-FIECP', 'c:rows=' + Format(Seq.Rows('SQFI-FIECP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIECP', true), S));
        V := Seq.Nx('SQFI-FIECP', true);
        Log.Add('SQFI-FIECP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FIECP'));
        Observer.Expect('log', 'a:k=done;rows=0;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83807 "SQFI F IE F P"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('IE', 'SQFI-FIEFP', 1);
        RowsAfterKind := Seq.Rows('SQFI-FIEFP');
        V := Seq.Nx('SQFI-FIEFP', false);
        Log.SetStart('SQFI-FIEFP', V);
        Log.Add('SQFI-FIEFP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIEFP', false), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FIEFP');
        Log.Add('SQFI-FIEFP', 'b:rows=' + Format(Seq.Rows('SQFI-FIEFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIEFP', false), S));
        V := Seq.Nx('SQFI-FIEFP', false);
        Log.Add('SQFI-FIEFP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FIEFP');
        Log.Add('SQFI-FIEFP', 'c:rows=' + Format(Seq.Rows('SQFI-FIEFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIEFP', false), S));
        V := Seq.Nx('SQFI-FIEFP', false);
        Log.Add('SQFI-FIEFP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FIEFP'));
        Observer.Expect('log', 'a:k=done;rows=0;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83808 "SQFI F IW C P"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('IW', 'SQFI-FIWCP', 1);
        RowsAfterKind := Seq.Rows('SQFI-FIWCP');
        V := Seq.Nx('SQFI-FIWCP', true);
        Log.SetStart('SQFI-FIWCP', V);
        Log.Add('SQFI-FIWCP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWCP', true), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FIWCP');
        Log.Add('SQFI-FIWCP', 'b:rows=' + Format(Seq.Rows('SQFI-FIWCP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWCP', true), S));
        V := Seq.Nx('SQFI-FIWCP', true);
        Log.Add('SQFI-FIWCP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FIWCP');
        Log.Add('SQFI-FIWCP', 'c:rows=' + Format(Seq.Rows('SQFI-FIWCP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWCP', true), S));
        V := Seq.Nx('SQFI-FIWCP', true);
        Log.Add('SQFI-FIWCP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FIWCP'));
#if BC28PLUS
        Observer.Expect('log', 'a:k=done;rows=1;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:k=done;rows=1;seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83809 "SQFI F IW F P"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('IW', 'SQFI-FIWFP', 1);
        RowsAfterKind := Seq.Rows('SQFI-FIWFP');
        V := Seq.Nx('SQFI-FIWFP', false);
        Log.SetStart('SQFI-FIWFP', V);
        Log.Add('SQFI-FIWFP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWFP', false), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FIWFP');
        Log.Add('SQFI-FIWFP', 'b:rows=' + Format(Seq.Rows('SQFI-FIWFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWFP', false), S));
        V := Seq.Nx('SQFI-FIWFP', false);
        Log.Add('SQFI-FIWFP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FIWFP');
        Log.Add('SQFI-FIWFP', 'c:rows=' + Format(Seq.Rows('SQFI-FIWFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FIWFP', false), S));
        V := Seq.Nx('SQFI-FIWFP', false);
        Log.Add('SQFI-FIWFP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FIWFP'));
#if BC28PLUS
        Observer.Expect('log', 'a:k=done;rows=1;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:k=done;rows=1;seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83810 "SQFI F UE C P"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('UE', 'SQFI-FUECP', 1);
        RowsAfterKind := Seq.Rows('SQFI-FUECP');
        V := Seq.Nx('SQFI-FUECP', true);
        Log.SetStart('SQFI-FUECP', V);
        Log.Add('SQFI-FUECP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUECP', true), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FUECP');
        Log.Add('SQFI-FUECP', 'b:rows=' + Format(Seq.Rows('SQFI-FUECP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUECP', true), S));
        V := Seq.Nx('SQFI-FUECP', true);
        Log.Add('SQFI-FUECP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FUECP');
        Log.Add('SQFI-FUECP', 'c:rows=' + Format(Seq.Rows('SQFI-FUECP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUECP', true), S));
        V := Seq.Nx('SQFI-FUECP', true);
        Log.Add('SQFI-FUECP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FUECP'));
        Observer.Expect('log', 'a:k=done;rows=0;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83811 "SQFI F UE F P"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('UE', 'SQFI-FUEFP', 1);
        RowsAfterKind := Seq.Rows('SQFI-FUEFP');
        V := Seq.Nx('SQFI-FUEFP', false);
        Log.SetStart('SQFI-FUEFP', V);
        Log.Add('SQFI-FUEFP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUEFP', false), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FUEFP');
        Log.Add('SQFI-FUEFP', 'b:rows=' + Format(Seq.Rows('SQFI-FUEFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUEFP', false), S));
        V := Seq.Nx('SQFI-FUEFP', false);
        Log.Add('SQFI-FUEFP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FUEFP');
        Log.Add('SQFI-FUEFP', 'c:rows=' + Format(Seq.Rows('SQFI-FUEFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUEFP', false), S));
        V := Seq.Nx('SQFI-FUEFP', false);
        Log.Add('SQFI-FUEFP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FUEFP'));
        Observer.Expect('log', 'a:k=done;rows=0;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
        Observer.Verify();
    end;
}

codeunit 83812 "SQFI F UW C P"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('UW', 'SQFI-FUWCP', 1);
        RowsAfterKind := Seq.Rows('SQFI-FUWCP');
        V := Seq.Nx('SQFI-FUWCP', true);
        Log.SetStart('SQFI-FUWCP', V);
        Log.Add('SQFI-FUWCP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWCP', true), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FUWCP');
        Log.Add('SQFI-FUWCP', 'b:rows=' + Format(Seq.Rows('SQFI-FUWCP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWCP', true), S));
        V := Seq.Nx('SQFI-FUWCP', true);
        Log.Add('SQFI-FUWCP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FUWCP');
        Log.Add('SQFI-FUWCP', 'c:rows=' + Format(Seq.Rows('SQFI-FUWCP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWCP', true), S));
        V := Seq.Nx('SQFI-FUWCP', true);
        Log.Add('SQFI-FUWCP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FUWCP'));
#if BC28PLUS
        Observer.Expect('log', 'a:k=done;rows=1;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:k=done;rows=1;seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83813 "SQFI F UW F P"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Seq: Codeunit "SQFI Seq";
        Log: Codeunit "SQFI Log";

    // The codeunit's first test: the commit kind, then the first Next of the sequence.
    [Test]
    procedure A_CommitKindThenDraw()
    var
        V: BigInteger;
        K: Text;
        RowsAfterKind: Integer;
    begin
        K := Seq.CommitKind('UW', 'SQFI-FUWFP', 1);
        RowsAfterKind := Seq.Rows('SQFI-FUWFP');
        V := Seq.Nx('SQFI-FUWFP', false);
        Log.SetStart('SQFI-FUWFP', V);
        Log.Add('SQFI-FUWFP', 'a:k=' + K + ';rows=' + Format(RowsAfterKind) + ';seedoff=' + Seq.Rel(V, 100) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWFP', false), V));
    end;

    [Test]
    procedure B_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FUWFP');
        Log.Add('SQFI-FUWFP', 'b:rows=' + Format(Seq.Rows('SQFI-FUWFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWFP', false), S));
        V := Seq.Nx('SQFI-FUWFP', false);
        Log.Add('SQFI-FUWFP', 'b:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure C_ReadDraw()
    var
        V: BigInteger;
        S: BigInteger;
    begin
        S := Log.Start('SQFI-FUWFP');
        Log.Add('SQFI-FUWFP', 'c:rows=' + Format(Seq.Rows('SQFI-FUWFP')) + ';cur=' + Seq.Rel(Seq.Cur('SQFI-FUWFP', false), S));
        V := Seq.Nx('SQFI-FUWFP', false);
        Log.Add('SQFI-FUWFP', 'c:next=' + Seq.Rel(V, S));
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Log.Get('SQFI-FUWFP'));
#if BC28PLUS
        Observer.Expect('log', 'a:k=done;rows=1;seedoff=S+0;cur=S+0 | b:rows=0;cur=S+0 | b:next=S+1 | c:rows=0;cur=S+1 | c:next=S+2');
#else
        Observer.Expect('log', 'a:k=done;rows=1;seedoff=S+0;cur=S+0 | b:rows=1;cur=S+0 | b:next=S+1 | c:rows=1;cur=S+1 | c:next=S+2');
#endif
        Observer.Verify();
    end;
}

codeunit 83814 "SQFI Cross F P"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    // Reads every position P sequence of the route again in the next codeunit: Current relative to the seed, and the rows.
    [Test]
    procedure Z_Cross()
    var
        Seq: Codeunit "SQFI Seq";
        L: Text;
        Observer: Codeunit "Probe Observer";
    begin
        L += 'CMCP=' + Seq.Rel(Seq.Cur('SQFI-FCMCP', true), 100) + '/' + Format(Seq.Rows('SQFI-FCMCP'));
        L += ' CMFP=' + Seq.Rel(Seq.Cur('SQFI-FCMFP', false), 100) + '/' + Format(Seq.Rows('SQFI-FCMFP'));
        L += ' GECP=' + Seq.Rel(Seq.Cur('SQFI-FGECP', true), 100) + '/' + Format(Seq.Rows('SQFI-FGECP'));
        L += ' GEFP=' + Seq.Rel(Seq.Cur('SQFI-FGEFP', false), 100) + '/' + Format(Seq.Rows('SQFI-FGEFP'));
        L += ' GWCP=' + Seq.Rel(Seq.Cur('SQFI-FGWCP', true), 100) + '/' + Format(Seq.Rows('SQFI-FGWCP'));
        L += ' GWFP=' + Seq.Rel(Seq.Cur('SQFI-FGWFP', false), 100) + '/' + Format(Seq.Rows('SQFI-FGWFP'));
        L += ' IECP=' + Seq.Rel(Seq.Cur('SQFI-FIECP', true), 100) + '/' + Format(Seq.Rows('SQFI-FIECP'));
        L += ' IEFP=' + Seq.Rel(Seq.Cur('SQFI-FIEFP', false), 100) + '/' + Format(Seq.Rows('SQFI-FIEFP'));
        L += ' IWCP=' + Seq.Rel(Seq.Cur('SQFI-FIWCP', true), 100) + '/' + Format(Seq.Rows('SQFI-FIWCP'));
        L += ' IWFP=' + Seq.Rel(Seq.Cur('SQFI-FIWFP', false), 100) + '/' + Format(Seq.Rows('SQFI-FIWFP'));
        L += ' UECP=' + Seq.Rel(Seq.Cur('SQFI-FUECP', true), 100) + '/' + Format(Seq.Rows('SQFI-FUECP'));
        L += ' UEFP=' + Seq.Rel(Seq.Cur('SQFI-FUEFP', false), 100) + '/' + Format(Seq.Rows('SQFI-FUEFP'));
        L += ' UWCP=' + Seq.Rel(Seq.Cur('SQFI-FUWCP', true), 100) + '/' + Format(Seq.Rows('SQFI-FUWCP'));
        L += ' UWFP=' + Seq.Rel(Seq.Cur('SQFI-FUWFP', false), 100) + '/' + Format(Seq.Rows('SQFI-FUWFP'));
        Observer.Observe('log', L);
        Observer.Expect('log', 'CMCP=S+2/0 CMFP=S+2/0 GECP=S+2/0 GEFP=S+2/0 GWCP=S+2/0 GWFP=S+2/0 IECP=S+2/0 IEFP=S+2/0 IWCP=S+2/0 IWFP=S+2/0 UECP=S+2/0 UEFP=S+2/0 UWCP=S+2/0 UWFP=S+2/0');
        Observer.Verify();
    end;
}
