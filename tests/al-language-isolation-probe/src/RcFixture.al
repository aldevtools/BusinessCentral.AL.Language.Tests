namespace ALLanguage.IsolationProbe;

// singleinstance-shared-on-purpose: "LT RC Log" (79476) is written by the cell codeunits 79478-79497 and read by "LT RC Reader" (79499) in a later one; that is the measurement.

// Probe P-RC (AL Runner issue 9473): a number sequence call and a table access in a test that passes with no Commit(), then a
// test that fails, then a later test of the same codeunit and a later test codeunit. Cells RC1 to RC20 (Rc01 to Rc20
// .Codeunit.al, 79478 to 79497), the reader "LT RC Reader" (79499, RcReader.Codeunit.al). Each cell codeunit has A (the
// sequence call and the table access, passes), optionally A2 (a second passing test), B (a table access, then Error, or
// asserterror, or nothing), and C (reads the sequence and the rows, asserts). Shapes only; no Microsoft code.
// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: NumberSequence.Insert / Restart / Delete / Next / Exists / Current, the rollback of a failed test and of the end of a test codeunit.
// Fixtures used: this file ("LT RC Row", "LT RC Log", "LT RC Help").
// Probe: measured on BC 27.5, 28.5 and 29.0 (the same readings on all three), runner 130450 (Test Runner - Isol. Codeunit)
// through BcContainerHelper's route (page 130455, one session, discovery pass in the same session). Like SqPlainRow.al, this
// app runs only in the Windows nightly; the B tests fail on purpose.
// What BC does (A's sequence call in a passing test with no Commit(), B fails, C reads in the same codeunit):
// - A reaches a table after the sequence call (write: RC1-RC3, RC9-RC11, RC13, RC18; read: RC4; RecordRef read: RC5), or
//   reached it before the call (RC8, a row insert before the Insert): the sequence call is kept after B fails, whatever B
//   does (B inserts a row RC1; B reads RC2; B reaches no table RC3). Insert, Insert plus Next (the Next counter stays),
//   Restart (cur=500) and Delete of a committed sequence are all kept. A's row is kept, B's row is gone.
// - A reaches no table after the call, or only a temporary table (RC6, RC7): B inserts a row and fails: the sequence is gone.
//   Restart and Delete of a committed sequence are undone (RC16 cur=1, RC17 exists with cur=1). B reaches no table and fails
//   (RC14): kept. B only reads and fails (RC15): gone.
// - A second passing test A2 that inserts a row after the call keeps it (RC19, RC20 Restart cur=500). A2 that reaches no
//   table (RC18, A wrote a row) keeps it.
// - B passes (RC12) or runs an asserterror inside a passing test (RC13): kept, B's row too (RC12); the asserterror's row is gone.
// - A later test codeunit finds no sequence and no row of any cell (RC1-RC20 later): the end of the test codeunit undoes all.
// Control: each cell counts its Initialize calls in "LT RC Log"; C asserts the count is 1 (A, B and C ran on one codeunit instance, so C reads the sequence name A made).
// C reads four values in one string: state and rows are the measured reading; next and after are a control of the same reading (Next is a side effect of the read).
// local object: the tests fail on purpose and read the table in a later test of the same codeunit.
// Every A calls Initialize first; Initialize writes the INIT row and commits it before the sequence call. So "reaches no table after
// the call" (RC6, RC7, RC14-RC17) means: no table access after that commit; and "reached it before the call" (RC8) means a row
// inserted between that commit and the sequence call, in the same test.
// One run per session: "LT RC Log" counts Initialize calls per session and never resets; a second run of a cell in one session
// (a rerun, or a runner that runs a codeunit twice) fails C with "Initialize ran 2 times".
// Not measured: runners 61301 and 61300 (the readers fail there, no reading); no CI leg other than the Windows nightly runs this
// app (the isolation app has no BC leg elsewhere); the extension-id and range-only modes gave the same readings.
// History: the ids moved here from the range of the open pull request 1749 (AL Runner issue 9473), which keeps its own cells.

table 79475 "LT RC Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[30]) { }
        field(2; Data; Blob) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// The names of the sequences the cell codeunits made. SingleInstance: no rollback of a test or a test codeunit erases it.
codeunit 79476 "LT RC Log"
{
    SingleInstance = true;

    procedure Remember(Cell: Text; Name: Text)
    begin
        Names.Set(Cell, Name);
    end;

    procedure CountInit(Cell: Text)
    begin
        if Inits.ContainsKey(Cell) then
            Inits.Set(Cell, Inits.Get(Cell) + 1)
        else
            Inits.Add(Cell, 1);
    end;

    procedure InitCount(Cell: Text): Integer
    begin
        if Inits.ContainsKey(Cell) then
            exit(Inits.Get(Cell));
        exit(0);
    end;

    procedure Has(Cell: Text): Boolean
    begin
        exit(Names.ContainsKey(Cell));
    end;

    procedure Name(Cell: Text): Text
    begin
        if Names.ContainsKey(Cell) then
            exit(Names.Get(Cell));
        exit('LTRCunknown');
    end;

    var
        Names: Dictionary of [Text, Text];
        Inits: Dictionary of [Text, Integer];
}

codeunit 79477 "LT RC Help"
{
    procedure NewToken(): Text
    begin
        exit(CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 10));
    end;

    procedure SeqName(Cell: Text; Token: Text): Text
    begin
        exit('LTRC' + Cell + Token);
    end;

    procedure State(Name: Text): Text
    begin
        if not NumberSequence.Exists(Name) then
            exit('missing');
        exit('cur=' + Format(NumberSequence.Current(Name)));
    end;

    // The next number, or 'missing' when the sequence is not there.
    procedure NextText(Name: Text): Text
    begin
        if not NumberSequence.Exists(Name) then
            exit('missing');
        exit(Format(NumberSequence.Next(Name)));
    end;

    procedure WriteRow(Cell: Text; "Key": Text)
    var
        Row: Record "LT RC Row";
    begin
        Row.Init();
        Row."Key" := CopyStr(Cell + ':' + "Key", 1, MaxStrLen(Row."Key"));
        Row.Insert();
    end;

    procedure TempWrite("Key": Text)
    var
        Row: Record "LT RC Row" temporary;
    begin
        Row.Init();
        Row."Key" := CopyStr("Key", 1, MaxStrLen(Row."Key"));
        Row.Insert();
    end;

    // A read of the table: FindFirst on the cell's rows.
    procedure ReadRows(Cell: Text)
    var
        Row: Record "LT RC Row";
    begin
        Row.SetFilter("Key", Cell + ':*');
        if Row.FindFirst() then;
    end;

    // A read through a RecordRef.
    procedure RefRead(Cell: Text)
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(Database::"LT RC Row");
        if RecRef.FindFirst() then;
        RecRef.Close();
    end;

    procedure DeleteRows(Cell: Text)
    var
        Row: Record "LT RC Row";
    begin
        Row.SetFilter("Key", Cell + ':*');
        Row.DeleteAll();
    end;

    // The keys of the cell's rows, without the cell prefix.
    procedure Rows(Cell: Text): Text
    var
        Row: Record "LT RC Row";
        Result: Text;
    begin
        Row.SetFilter("Key", Cell + ':*');
        if Row.FindSet() then
            repeat
                if Result <> '' then
                    Result += ',';
                Result += CopyStr(Row."Key", StrLen(Cell) + 2);
            until Row.Next() = 0;
        if Result = '' then
            exit('none');
        exit(Result);
    end;
}
