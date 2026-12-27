namespace ALLanguage.IsolationProbe;

// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: NumberSequence.Next and Current across the tests of one test codeunit, when a commit of one of seven kinds happens in
//   a test, under a test runner codeunit with TestIsolation = Function (61300) and its TestIsolation = Codeunit control (61301).
// Fixtures used: none (the helpers "LT SQK Seq", "LT SQK Empty", "LT SQK Writer", "LT SQK Events", "LT SQK Subs" are in this file).
// Probe (AL Runner PR 10177, review round 2, HIGH-1 and HIGH-2; issue 10157, part of 8002): the runner-codeunit shape of
//   AL Runner's `--isolation test`. tests/al-language/codeunits/run-onrun/SeqCompanyBoundaryFunction.al asks the same kinds
//   under 130450 and under the TestRunnerHub (RequiredTestIsolation = Function, BC 28 and later); this file asks them under
//   runner 61300, on every BC version.
// Commit kinds (tag): CM = a row insert, then AL Commit(); GE = guarded `if Codeunit.Run` of a codeunit that writes nothing;
//   GW = guarded `if Codeunit.Run` of a codeunit that inserts a row; IE = raise of an Isolated = true integration event whose
//   subscriber does nothing; IW = the same with a subscriber that inserts a row; UE = unguarded `Codeunit.Run` of a codeunit that
//   writes nothing; UW = unguarded `Codeunit.Run` of a codeunit that inserts a row.
// Cells: codeunit "LT SQK <kind> <C|F> <A|B|P>". Sequence C = company-specific (the overloads without CompanySpecific),
//   F = CompanySpecific = false; seed 100, increment 1. OnRun makes the sequence when it is missing and commits, so it exists
//   before test A. Position A: test A takes Next, then the commit kind. B: test A takes Next; test B takes Next, then the
//   commit kind. P: test A (the codeunit's first test) runs the commit kind, then takes the first Next. Every test after the
//   kind reads the rows and Current, then takes Next. Z_Report asserts the log of A to C (codeunit globals). "LT SQK Cross",
//   after the cells, reads every sequence (Current) and its rows in the next codeunit.
// Values: relative to the seed (seed+0 = 100). next = what Next returned, cur = Current, k = what the commit kind returned
//   (run=Yes: the guarded run returned true; done: no return value), rows = rows of the cell at that point.
// Measured (BC on Linux, standalone app with the same objects and its own copy of runner 61300, run through the Test Runner
//   API with TestRunnerId = that runner; BC 27.5, 28.5, 29.0 under TestIsolation = Function, identical on all three; the
//   TestIsolation = Codeunit control on 29.0 and 27.5):
//   - No commit kind undoes or changes a Next, in any position, before or after the Next, company-specific or not: the next
//     test reads Current one step after the last Next and its Next continues; the next codeunit reads seed+2 for every cell.
//   - The guarded runs return true. The row of CM, GW, IW and UW is there right after the kind (rows=1). Under Function
//     isolation the next test of the codeunit counts 0 rows: the committed row does not survive the test end. Under the
//     Codeunit control the later tests count 1 row. The next codeunit counts 0 rows under both runners.
//   - The assertions state the Function readings (runner 61300). Under the control (61301) the cells with a row-writing kind
//     fail, and the failure message carries the Codeunit readings (rows=1 in the later tests); the sequence readings are equal.
// Runs in the Windows nightly and, under runner 61300 in a web-service session, in the job "BC WebService" of ci.yml.
// Object ids 93111-93159.
// BC versions: 27.5, 28.5, 29.0

table 93111 "LT SQK Row"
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

codeunit 93112 "LT SQK Seq"
{
    // Def = true: the overloads without CompanySpecific (a company-specific sequence); false: CompanySpecific = false.
    // Called by the OnRun of each cell: makes the sequence (seed 100, increment 1) when it is missing, and commits.
    procedure Prepare(Name: Text; Def: Boolean): Text
    begin
        if Def then begin
            if NumberSequence.Exists(Name) then
                exit('found');
            NumberSequence.Insert(Name, 100, 1);
        end else begin
            if NumberSequence.Exists(Name, false) then
                exit('found');
            NumberSequence.Insert(Name, 100, 1, false);
        end;
        Commit();
        exit('created');
    end;

    // Current relative to the seed 100, or 'missing'.
    procedure Cur(Name: Text; Def: Boolean): Text
    begin
        if Def then begin
            if not NumberSequence.Exists(Name) then
                exit('missing');
            exit(Rel(NumberSequence.Current(Name)));
        end;
        if not NumberSequence.Exists(Name, false) then
            exit('missing');
        exit(Rel(NumberSequence.Current(Name, false)));
    end;

    // Next relative to the seed 100.
    procedure Nx(Name: Text; Def: Boolean): Text
    begin
        if Def then
            exit(Rel(NumberSequence.Next(Name)));
        exit(Rel(NumberSequence.Next(Name, false)));
    end;

    procedure Rel(Value: BigInteger): Text
    begin
        if Value >= 100 then
            exit('seed+' + Format(Value - 100));
        exit('seed-' + Format(100 - Value));
    end;

    procedure Rows(Cell: Text): Integer
    var
        R: Record "LT SQK Row";
    begin
        R.SetRange(Cell, Cell);
        exit(R.Count());
    end;

    procedure AddRow(Cell: Text; Id: Integer)
    var
        R: Record "LT SQK Row";
    begin
        R.Cell := CopyStr(Cell, 1, MaxStrLen(R.Cell));
        R.Id := Id;
        R.Insert();
    end;

    // The commit kind of the cell. Returns what the guarded runs returned, else 'done'.
    procedure CommitKind(Kind: Text; Cell: Text; Id: Integer): Text
    var
        R: Record "LT SQK Row";
        Events: Codeunit "LT SQK Events";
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
                if Codeunit.Run(Codeunit::"LT SQK Empty") then
                    exit('run=Yes')
                else
                    exit('run=No:' + GetLastErrorText());
            'GW':
                if Codeunit.Run(Codeunit::"LT SQK Writer", R) then
                    exit('run=Yes')
                else
                    exit('run=No:' + GetLastErrorText());
            'IE':
                Events.OnIsolatedEmpty();
            'IW':
                Events.OnIsolatedWrite(Cell, Id);
            'UE':
                Codeunit.Run(Codeunit::"LT SQK Empty");
            'UW':
                Codeunit.Run(Codeunit::"LT SQK Writer", R);
        end;
        exit('done');
    end;
}

codeunit 93113 "LT SQK Empty"
{
    trigger OnRun()
    begin
    end;
}

codeunit 93114 "LT SQK Writer"
{
    TableNo = "LT SQK Row";

    trigger OnRun()
    begin
        Rec.Insert();
    end;
}

codeunit 93115 "LT SQK Events"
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

codeunit 93116 "LT SQK Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SQK Events", 'OnIsolatedEmpty', '', false, false)]
    local procedure DoNothing()
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SQK Events", 'OnIsolatedWrite', '', false, false)]
    local procedure InsertRow(Cell: Text; Id: Integer)
    var
        Seq: Codeunit "LT SQK Seq";
    begin
        Seq.AddRow(Cell, Id);
    end;
}

// CM C A: test a takes Next, then the commit kind.
codeunit 93117 "LT SQK CM C A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-CMCA';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, true);
        Log += ';k=' + Seq.CommitKind('CM', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;k=done;rows=1;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-CMCA: expected %1, got %2', 'a:next=seed+0;k=done;rows=1;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// CM C B: test b takes Next, then the commit kind.
codeunit 93118 "LT SQK CM C B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-CMCB';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, true) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
        Log += ';k=' + Seq.CommitKind('CM', Name, 2);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=1;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-CMCB: expected %1, got %2', 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=1;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// CM C P: test a (the first test) runs the commit kind, then takes the first Next.
codeunit 93119 "LT SQK CM C P"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-CMCP';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:k=' + Seq.CommitKind('CM', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';next=' + Seq.Nx(Name, true) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:k=done;rows=1;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-CMCP: expected %1, got %2', 'a:k=done;rows=1;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// CM F A: test a takes Next, then the commit kind.
codeunit 93120 "LT SQK CM F A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-CMFA';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, false);
        Log += ';k=' + Seq.CommitKind('CM', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;k=done;rows=1;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-CMFA: expected %1, got %2', 'a:next=seed+0;k=done;rows=1;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// CM F B: test b takes Next, then the commit kind.
codeunit 93121 "LT SQK CM F B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-CMFB';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, false) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
        Log += ';k=' + Seq.CommitKind('CM', Name, 2);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=1;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-CMFB: expected %1, got %2', 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=1;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// CM F P: test a (the first test) runs the commit kind, then takes the first Next.
codeunit 93122 "LT SQK CM F P"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-CMFP';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:k=' + Seq.CommitKind('CM', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';next=' + Seq.Nx(Name, false) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:k=done;rows=1;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-CMFP: expected %1, got %2', 'a:k=done;rows=1;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// GE C A: test a takes Next, then the commit kind.
codeunit 93123 "LT SQK GE C A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-GECA';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, true);
        Log += ';k=' + Seq.CommitKind('GE', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;k=run=Yes;rows=0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-GECA: expected %1, got %2', 'a:next=seed+0;k=run=Yes;rows=0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// GE C B: test b takes Next, then the commit kind.
codeunit 93124 "LT SQK GE C B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-GECB';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, true) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
        Log += ';k=' + Seq.CommitKind('GE', Name, 2);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=run=Yes;rows=0;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-GECB: expected %1, got %2', 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=run=Yes;rows=0;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// GE C P: test a (the first test) runs the commit kind, then takes the first Next.
codeunit 93125 "LT SQK GE C P"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-GECP';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:k=' + Seq.CommitKind('GE', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';next=' + Seq.Nx(Name, true) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:k=run=Yes;rows=0;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-GECP: expected %1, got %2', 'a:k=run=Yes;rows=0;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// GE F A: test a takes Next, then the commit kind.
codeunit 93126 "LT SQK GE F A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-GEFA';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, false);
        Log += ';k=' + Seq.CommitKind('GE', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;k=run=Yes;rows=0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-GEFA: expected %1, got %2', 'a:next=seed+0;k=run=Yes;rows=0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// GE F B: test b takes Next, then the commit kind.
codeunit 93127 "LT SQK GE F B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-GEFB';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, false) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
        Log += ';k=' + Seq.CommitKind('GE', Name, 2);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=run=Yes;rows=0;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-GEFB: expected %1, got %2', 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=run=Yes;rows=0;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// GE F P: test a (the first test) runs the commit kind, then takes the first Next.
codeunit 93128 "LT SQK GE F P"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-GEFP';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:k=' + Seq.CommitKind('GE', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';next=' + Seq.Nx(Name, false) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:k=run=Yes;rows=0;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-GEFP: expected %1, got %2', 'a:k=run=Yes;rows=0;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// GW C A: test a takes Next, then the commit kind.
codeunit 93129 "LT SQK GW C A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-GWCA';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, true);
        Log += ';k=' + Seq.CommitKind('GW', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;k=run=Yes;rows=1;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-GWCA: expected %1, got %2', 'a:next=seed+0;k=run=Yes;rows=1;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// GW C B: test b takes Next, then the commit kind.
codeunit 93130 "LT SQK GW C B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-GWCB';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, true) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
        Log += ';k=' + Seq.CommitKind('GW', Name, 2);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=run=Yes;rows=1;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-GWCB: expected %1, got %2', 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=run=Yes;rows=1;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// GW C P: test a (the first test) runs the commit kind, then takes the first Next.
codeunit 93131 "LT SQK GW C P"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-GWCP';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:k=' + Seq.CommitKind('GW', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';next=' + Seq.Nx(Name, true) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:k=run=Yes;rows=1;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-GWCP: expected %1, got %2', 'a:k=run=Yes;rows=1;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// GW F A: test a takes Next, then the commit kind.
codeunit 93132 "LT SQK GW F A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-GWFA';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, false);
        Log += ';k=' + Seq.CommitKind('GW', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;k=run=Yes;rows=1;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-GWFA: expected %1, got %2', 'a:next=seed+0;k=run=Yes;rows=1;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// GW F B: test b takes Next, then the commit kind.
codeunit 93133 "LT SQK GW F B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-GWFB';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, false) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
        Log += ';k=' + Seq.CommitKind('GW', Name, 2);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=run=Yes;rows=1;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-GWFB: expected %1, got %2', 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=run=Yes;rows=1;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// GW F P: test a (the first test) runs the commit kind, then takes the first Next.
codeunit 93134 "LT SQK GW F P"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-GWFP';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:k=' + Seq.CommitKind('GW', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';next=' + Seq.Nx(Name, false) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:k=run=Yes;rows=1;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-GWFP: expected %1, got %2', 'a:k=run=Yes;rows=1;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// IE C A: test a takes Next, then the commit kind.
codeunit 93135 "LT SQK IE C A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-IECA';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, true);
        Log += ';k=' + Seq.CommitKind('IE', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;k=done;rows=0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-IECA: expected %1, got %2', 'a:next=seed+0;k=done;rows=0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// IE C B: test b takes Next, then the commit kind.
codeunit 93136 "LT SQK IE C B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-IECB';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, true) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
        Log += ';k=' + Seq.CommitKind('IE', Name, 2);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=0;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-IECB: expected %1, got %2', 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=0;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// IE C P: test a (the first test) runs the commit kind, then takes the first Next.
codeunit 93137 "LT SQK IE C P"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-IECP';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:k=' + Seq.CommitKind('IE', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';next=' + Seq.Nx(Name, true) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:k=done;rows=0;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-IECP: expected %1, got %2', 'a:k=done;rows=0;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// IE F A: test a takes Next, then the commit kind.
codeunit 93138 "LT SQK IE F A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-IEFA';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, false);
        Log += ';k=' + Seq.CommitKind('IE', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;k=done;rows=0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-IEFA: expected %1, got %2', 'a:next=seed+0;k=done;rows=0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// IE F B: test b takes Next, then the commit kind.
codeunit 93139 "LT SQK IE F B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-IEFB';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, false) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
        Log += ';k=' + Seq.CommitKind('IE', Name, 2);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=0;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-IEFB: expected %1, got %2', 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=0;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// IE F P: test a (the first test) runs the commit kind, then takes the first Next.
codeunit 93140 "LT SQK IE F P"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-IEFP';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:k=' + Seq.CommitKind('IE', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';next=' + Seq.Nx(Name, false) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:k=done;rows=0;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-IEFP: expected %1, got %2', 'a:k=done;rows=0;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// IW C A: test a takes Next, then the commit kind.
codeunit 93141 "LT SQK IW C A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-IWCA';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, true);
        Log += ';k=' + Seq.CommitKind('IW', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;k=done;rows=1;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-IWCA: expected %1, got %2', 'a:next=seed+0;k=done;rows=1;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// IW C B: test b takes Next, then the commit kind.
codeunit 93142 "LT SQK IW C B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-IWCB';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, true) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
        Log += ';k=' + Seq.CommitKind('IW', Name, 2);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=1;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-IWCB: expected %1, got %2', 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=1;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// IW C P: test a (the first test) runs the commit kind, then takes the first Next.
codeunit 93143 "LT SQK IW C P"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-IWCP';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:k=' + Seq.CommitKind('IW', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';next=' + Seq.Nx(Name, true) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:k=done;rows=1;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-IWCP: expected %1, got %2', 'a:k=done;rows=1;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// IW F A: test a takes Next, then the commit kind.
codeunit 93144 "LT SQK IW F A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-IWFA';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, false);
        Log += ';k=' + Seq.CommitKind('IW', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;k=done;rows=1;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-IWFA: expected %1, got %2', 'a:next=seed+0;k=done;rows=1;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// IW F B: test b takes Next, then the commit kind.
codeunit 93145 "LT SQK IW F B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-IWFB';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, false) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
        Log += ';k=' + Seq.CommitKind('IW', Name, 2);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=1;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-IWFB: expected %1, got %2', 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=1;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// IW F P: test a (the first test) runs the commit kind, then takes the first Next.
codeunit 93146 "LT SQK IW F P"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-IWFP';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:k=' + Seq.CommitKind('IW', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';next=' + Seq.Nx(Name, false) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:k=done;rows=1;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-IWFP: expected %1, got %2', 'a:k=done;rows=1;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// UE C A: test a takes Next, then the commit kind.
codeunit 93147 "LT SQK UE C A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-UECA';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, true);
        Log += ';k=' + Seq.CommitKind('UE', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;k=done;rows=0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-UECA: expected %1, got %2', 'a:next=seed+0;k=done;rows=0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// UE C B: test b takes Next, then the commit kind.
codeunit 93148 "LT SQK UE C B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-UECB';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, true) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
        Log += ';k=' + Seq.CommitKind('UE', Name, 2);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=0;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-UECB: expected %1, got %2', 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=0;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// UE C P: test a (the first test) runs the commit kind, then takes the first Next.
codeunit 93149 "LT SQK UE C P"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-UECP';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:k=' + Seq.CommitKind('UE', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';next=' + Seq.Nx(Name, true) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:k=done;rows=0;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-UECP: expected %1, got %2', 'a:k=done;rows=0;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// UE F A: test a takes Next, then the commit kind.
codeunit 93150 "LT SQK UE F A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-UEFA';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, false);
        Log += ';k=' + Seq.CommitKind('UE', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;k=done;rows=0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-UEFA: expected %1, got %2', 'a:next=seed+0;k=done;rows=0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// UE F B: test b takes Next, then the commit kind.
codeunit 93151 "LT SQK UE F B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-UEFB';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, false) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
        Log += ';k=' + Seq.CommitKind('UE', Name, 2);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=0;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-UEFB: expected %1, got %2', 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=0;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// UE F P: test a (the first test) runs the commit kind, then takes the first Next.
codeunit 93152 "LT SQK UE F P"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-UEFP';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:k=' + Seq.CommitKind('UE', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';next=' + Seq.Nx(Name, false) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:k=done;rows=0;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-UEFP: expected %1, got %2', 'a:k=done;rows=0;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// UW C A: test a takes Next, then the commit kind.
codeunit 93153 "LT SQK UW C A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-UWCA';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, true);
        Log += ';k=' + Seq.CommitKind('UW', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;k=done;rows=1;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-UWCA: expected %1, got %2', 'a:next=seed+0;k=done;rows=1;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// UW C B: test b takes Next, then the commit kind.
codeunit 93154 "LT SQK UW C B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-UWCB';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, true) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
        Log += ';k=' + Seq.CommitKind('UW', Name, 2);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=1;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-UWCB: expected %1, got %2', 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=1;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// UW C P: test a (the first test) runs the commit kind, then takes the first Next.
codeunit 93155 "LT SQK UW C P"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-UWCP';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, true) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:k=' + Seq.CommitKind('UW', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';next=' + Seq.Nx(Name, true) + ';cur=' + Seq.Cur(Name, true);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, true) + ';next=' + Seq.Nx(Name, true);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:k=done;rows=1;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-UWCP: expected %1, got %2', 'a:k=done;rows=1;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// UW F A: test a takes Next, then the commit kind.
codeunit 93156 "LT SQK UW F A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-UWFA';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, false);
        Log += ';k=' + Seq.CommitKind('UW', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;k=done;rows=1;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-UWFA: expected %1, got %2', 'a:next=seed+0;k=done;rows=1;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// UW F B: test b takes Next, then the commit kind.
codeunit 93157 "LT SQK UW F B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-UWFB';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:next=' + Seq.Nx(Name, false) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
        Log += ';k=' + Seq.CommitKind('UW', Name, 2);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=1;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-UWFB: expected %1, got %2', 'a:next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1;k=done;rows=1;cur=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// UW F P: test a (the first test) runs the commit kind, then takes the first Next.
codeunit 93158 "LT SQK UW F P"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seq: Codeunit "LT SQK Seq";
        Log: Text;
        Name: Text;

    trigger OnRun()
    begin
        Name := 'SQK-UWFP';
        // The sequence exists before test a: made here (seed 100, increment 1) and committed, or found when the
        // discovery run of the test tool already ran this trigger.
        if Seq.Prepare(Name, false) = '' then;
    end;

    [Test]
    procedure A_First()
    begin
        Log += 'a:k=' + Seq.CommitKind('UW', Name, 1);
        Log += ';rows=' + Format(Seq.Rows(Name)) + ';next=' + Seq.Nx(Name, false) + ';cur=' + Seq.Cur(Name, false);
    end;

    [Test]
    procedure B_Second()
    begin
        Log += ' | b:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure C_Third()
    begin
        Log += ' | c:rows=' + Format(Seq.Rows(Name)) + ';cur=' + Seq.Cur(Name, false) + ';next=' + Seq.Nx(Name, false);
    end;

    [Test]
    procedure Z_Report()
    begin
        if Log <> 'a:k=done;rows=1;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2' then
            Error('SQK-UWFP: expected %1, got %2', 'a:k=done;rows=1;next=seed+0;cur=seed+0 | b:rows=0;cur=seed+0;next=seed+1 | c:rows=0;cur=seed+1;next=seed+2', Log);
    end;
}

// After every cell: each sequence again (Current relative to the seed) and its rows, in the next codeunit.
codeunit 93159 "LT SQK Cross"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Z_Cross()
    var
        Seq: Codeunit "LT SQK Seq";
        L: Text;
    begin
        L += 'CMCA=' + Seq.Cur('SQK-CMCA', true) + '/' + Format(Seq.Rows('SQK-CMCA'));
        L += ' CMCB=' + Seq.Cur('SQK-CMCB', true) + '/' + Format(Seq.Rows('SQK-CMCB'));
        L += ' CMCP=' + Seq.Cur('SQK-CMCP', true) + '/' + Format(Seq.Rows('SQK-CMCP'));
        L += ' CMFA=' + Seq.Cur('SQK-CMFA', false) + '/' + Format(Seq.Rows('SQK-CMFA'));
        L += ' CMFB=' + Seq.Cur('SQK-CMFB', false) + '/' + Format(Seq.Rows('SQK-CMFB'));
        L += ' CMFP=' + Seq.Cur('SQK-CMFP', false) + '/' + Format(Seq.Rows('SQK-CMFP'));
        L += ' GECA=' + Seq.Cur('SQK-GECA', true) + '/' + Format(Seq.Rows('SQK-GECA'));
        L += ' GECB=' + Seq.Cur('SQK-GECB', true) + '/' + Format(Seq.Rows('SQK-GECB'));
        L += ' GECP=' + Seq.Cur('SQK-GECP', true) + '/' + Format(Seq.Rows('SQK-GECP'));
        L += ' GEFA=' + Seq.Cur('SQK-GEFA', false) + '/' + Format(Seq.Rows('SQK-GEFA'));
        L += ' GEFB=' + Seq.Cur('SQK-GEFB', false) + '/' + Format(Seq.Rows('SQK-GEFB'));
        L += ' GEFP=' + Seq.Cur('SQK-GEFP', false) + '/' + Format(Seq.Rows('SQK-GEFP'));
        L += ' GWCA=' + Seq.Cur('SQK-GWCA', true) + '/' + Format(Seq.Rows('SQK-GWCA'));
        L += ' GWCB=' + Seq.Cur('SQK-GWCB', true) + '/' + Format(Seq.Rows('SQK-GWCB'));
        L += ' GWCP=' + Seq.Cur('SQK-GWCP', true) + '/' + Format(Seq.Rows('SQK-GWCP'));
        L += ' GWFA=' + Seq.Cur('SQK-GWFA', false) + '/' + Format(Seq.Rows('SQK-GWFA'));
        L += ' GWFB=' + Seq.Cur('SQK-GWFB', false) + '/' + Format(Seq.Rows('SQK-GWFB'));
        L += ' GWFP=' + Seq.Cur('SQK-GWFP', false) + '/' + Format(Seq.Rows('SQK-GWFP'));
        L += ' IECA=' + Seq.Cur('SQK-IECA', true) + '/' + Format(Seq.Rows('SQK-IECA'));
        L += ' IECB=' + Seq.Cur('SQK-IECB', true) + '/' + Format(Seq.Rows('SQK-IECB'));
        L += ' IECP=' + Seq.Cur('SQK-IECP', true) + '/' + Format(Seq.Rows('SQK-IECP'));
        L += ' IEFA=' + Seq.Cur('SQK-IEFA', false) + '/' + Format(Seq.Rows('SQK-IEFA'));
        L += ' IEFB=' + Seq.Cur('SQK-IEFB', false) + '/' + Format(Seq.Rows('SQK-IEFB'));
        L += ' IEFP=' + Seq.Cur('SQK-IEFP', false) + '/' + Format(Seq.Rows('SQK-IEFP'));
        L += ' IWCA=' + Seq.Cur('SQK-IWCA', true) + '/' + Format(Seq.Rows('SQK-IWCA'));
        L += ' IWCB=' + Seq.Cur('SQK-IWCB', true) + '/' + Format(Seq.Rows('SQK-IWCB'));
        L += ' IWCP=' + Seq.Cur('SQK-IWCP', true) + '/' + Format(Seq.Rows('SQK-IWCP'));
        L += ' IWFA=' + Seq.Cur('SQK-IWFA', false) + '/' + Format(Seq.Rows('SQK-IWFA'));
        L += ' IWFB=' + Seq.Cur('SQK-IWFB', false) + '/' + Format(Seq.Rows('SQK-IWFB'));
        L += ' IWFP=' + Seq.Cur('SQK-IWFP', false) + '/' + Format(Seq.Rows('SQK-IWFP'));
        L += ' UECA=' + Seq.Cur('SQK-UECA', true) + '/' + Format(Seq.Rows('SQK-UECA'));
        L += ' UECB=' + Seq.Cur('SQK-UECB', true) + '/' + Format(Seq.Rows('SQK-UECB'));
        L += ' UECP=' + Seq.Cur('SQK-UECP', true) + '/' + Format(Seq.Rows('SQK-UECP'));
        L += ' UEFA=' + Seq.Cur('SQK-UEFA', false) + '/' + Format(Seq.Rows('SQK-UEFA'));
        L += ' UEFB=' + Seq.Cur('SQK-UEFB', false) + '/' + Format(Seq.Rows('SQK-UEFB'));
        L += ' UEFP=' + Seq.Cur('SQK-UEFP', false) + '/' + Format(Seq.Rows('SQK-UEFP'));
        L += ' UWCA=' + Seq.Cur('SQK-UWCA', true) + '/' + Format(Seq.Rows('SQK-UWCA'));
        L += ' UWCB=' + Seq.Cur('SQK-UWCB', true) + '/' + Format(Seq.Rows('SQK-UWCB'));
        L += ' UWCP=' + Seq.Cur('SQK-UWCP', true) + '/' + Format(Seq.Rows('SQK-UWCP'));
        L += ' UWFA=' + Seq.Cur('SQK-UWFA', false) + '/' + Format(Seq.Rows('SQK-UWFA'));
        L += ' UWFB=' + Seq.Cur('SQK-UWFB', false) + '/' + Format(Seq.Rows('SQK-UWFB'));
        L += ' UWFP=' + Seq.Cur('SQK-UWFP', false) + '/' + Format(Seq.Rows('SQK-UWFP'));
        if L <> 'CMCA=seed+2/0 CMCB=seed+2/0 CMCP=seed+2/0 CMFA=seed+2/0 CMFB=seed+2/0 CMFP=seed+2/0 GECA=seed+2/0 GECB=seed+2/0 GECP=seed+2/0 GEFA=seed+2/0 GEFB=seed+2/0 GEFP=seed+2/0 GWCA=seed+2/0 GWCB=seed+2/0 GWCP=seed+2/0 GWFA=seed+2/0 GWFB=seed+2/0 GWFP=seed+2/0 IECA=seed+2/0 IECB=seed+2/0 IECP=seed+2/0 IEFA=seed+2/0 IEFB=seed+2/0 IEFP=seed+2/0 IWCA=seed+2/0 IWCB=seed+2/0 IWCP=seed+2/0 IWFA=seed+2/0 IWFB=seed+2/0 IWFP=seed+2/0 UECA=seed+2/0 UECB=seed+2/0 UECP=seed+2/0 UEFA=seed+2/0 UEFB=seed+2/0 UEFP=seed+2/0 UWCA=seed+2/0 UWCB=seed+2/0 UWCP=seed+2/0 UWFA=seed+2/0 UWFB=seed+2/0 UWFP=seed+2/0' then
            Error('cross: expected %1, got %2', 'CMCA=seed+2/0 CMCB=seed+2/0 CMCP=seed+2/0 CMFA=seed+2/0 CMFB=seed+2/0 CMFP=seed+2/0 GECA=seed+2/0 GECB=seed+2/0 GECP=seed+2/0 GEFA=seed+2/0 GEFB=seed+2/0 GEFP=seed+2/0 GWCA=seed+2/0 GWCB=seed+2/0 GWCP=seed+2/0 GWFA=seed+2/0 GWFB=seed+2/0 GWFP=seed+2/0 IECA=seed+2/0 IECB=seed+2/0 IECP=seed+2/0 IEFA=seed+2/0 IEFB=seed+2/0 IEFP=seed+2/0 IWCA=seed+2/0 IWCB=seed+2/0 IWCP=seed+2/0 IWFA=seed+2/0 IWFB=seed+2/0 IWFP=seed+2/0 UECA=seed+2/0 UECB=seed+2/0 UECP=seed+2/0 UEFA=seed+2/0 UEFB=seed+2/0 UEFP=seed+2/0 UWCA=seed+2/0 UWCB=seed+2/0 UWCP=seed+2/0 UWFA=seed+2/0 UWFB=seed+2/0 UWFP=seed+2/0', L);
    end;
}
