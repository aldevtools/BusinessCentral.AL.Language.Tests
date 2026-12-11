// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 55450-55469 in XRecGapsObjects.al (log, subscribers, helper, tables
//   Kept Row, Write Row and the eight Rename L<t><e><s> layout tables, their table extensions). Setup: Initialize() empties all ten
//   tables and the log.
// Probe (al-runner issue 6924; the shapes al-runner pull request 10133 serves that XRecWholeTests.al does not measure). Observed in a
//   standalone app on BC 27.5, 28.5 and 29.0, and the first 108 tests in corpus CI on the same three versions: every test gave the
//   same values on the three versions.
// Every site logs "site r=<Rec> x=<xRec>" in firing order, fields K/FldA/FldB/FldC. Sites: T.* table trigger, E.* table extension
//   trigger (B before, A after), S.* trigger event subscriber (Yes/No = RunTrigger; the Insert and Delete events have no xRec),
//   P.X / P.XK a table procedure that reads xRec (through GetTable / field by field), P.N / P.A the same in a call argument,
//   REC the test's record variable, DB the stored rows. k= the xRec Variant kept at the named site, read through RecordRef.GetTable.
// Facts:
//   - Kept_*: an xRec kept in a Variant is a copy taken when it is kept. It keeps those values at every later site of the same
//     operation, after the operation, and during and after a later Insert(false/true), Modify(false/true), Delete(true) or Rename
//     of another row. A later write to xRec in the same operation (Kept_*_ThenTriggerWrites) does not reach the kept copy.
//   - Insert(false) and Modify(false) still fire the trigger events (RunTrigger No); no table or extension trigger runs.
//   - RenameWrite_*: after a Rename, the table procedure reads the xRec as the last write left it, whoever wrote it during the
//     Rename: a table procedure or a codeunit by var called from OnRename, a direct write in OnRename, an OnBefore/OnAfterRenameEvent
//     subscriber, the extension's OnBeforeRename, OnRename or OnAfterRename trigger; also a write to the key field. Every later site
//     of the Rename sees the write. Rec and the stored row do not change. Same for temporary records.
//   - RenameRest_*, RenamePlain_*, RenameMore_*: after a Rename the old-key xRec stays with the record variable for every later
//     table procedure call on that variable, until the next Rename of it. Same for temporary records (RenameRest_Tmp_*) and for a
//     table with no OnRename trigger, no extension and no subscriber (RenamePlain_*). It survives a second call, a call in an
//     argument, a field assignment, another statement, an if, a codeunit call with the record by var, another variable's Get,
//     Modify(false/true), Validate, Get of the same or another row, Find, FindFirst, FindLast, FindSet, Next, SetRange, Reset,
//     SetCurrentKey, SetLoadFields, Count, IsEmpty, TestField, Init, Clear, Delete(false/true), Insert(false/true) of a new key,
//     and a write into the variable from another record (R := O, R.Copy(O), R.TransferFields(O), RecordRef.SetTable). The Rename
//     also leaves it when it runs in an if condition, in a local procedure or in a codeunit with the record by var. A procedure
//     called with the record by var (codeunit or local) reads it too; one called with the record by value reads an empty xRec,
//     and the caller's variable keeps it. A write to xRec in a table procedure stays for the next call (ProcWritesXRec). The
//     triggers of a later operation see their own xRec (the record as passed); the procedure afterwards still reads the
//     Rename's old key. O := R, O.Copy(R) and O.TransferFields(R) do not carry it: O reads an empty xRec. A procedure that
//     inserts xRec inserts the old-key row (into the temporary table for a temporary record).
//   - RenameLayout_*: after a Rename the table procedure reads the old-key record in all eight layouts, for normal and temporary
//     records (as XRecWholeTests.al Row_Get_Rename / Tmp_Get_Rename on the full layout).
// Not measured: page triggers; extensions in several apps; Base Application tables; the record passed through a Variant, a
//   RecordRef or an event parameter after the Rename; record arrays and table globals.
// BC versions: 27, 28, 29
codeunit 55469 "LT XRG Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XRG Log";
        Subs: Codeunit "LT XRG Subs";
        Bound: Boolean;

    local procedure Initialize()
    var
        KeptRow: Record "LT XRG Kept Row";
        WriteRow: Record "LT XRG Write Row";
        L111: Record "LT XRG Rename L111";
        L110: Record "LT XRG Rename L110";
        L101: Record "LT XRG Rename L101";
        L100: Record "LT XRG Rename L100";
        L011: Record "LT XRG Rename L011";
        L010: Record "LT XRG Rename L010";
        L001: Record "LT XRG Rename L001";
        L000: Record "LT XRG Rename L000";
    begin
        if not Bound then
            Bound := BindSubscription(Subs);
        KeptRow.DeleteAll(false);
        WriteRow.DeleteAll(false);
        L111.DeleteAll(false);
        L110.DeleteAll(false);
        L101.DeleteAll(false);
        L100.DeleteAll(false);
        L011.DeleteAll(false);
        L010.DeleteAll(false);
        L001.DeleteAll(false);
        L000.DeleteAll(false);
        Log.Reset();
    end;

    local procedure Flush(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe(Format(i), Log.Line(i));
        Log.Reset();
    end;

    local procedure SeedKept(KeyValue: Code[10]; AValue: Code[10]; BValue: Integer)
    var
        O: Record "LT XRG Kept Row";
    begin
        O.Init();
        O.K := KeyValue;
        O.FldA := AValue;
        O.FldB := BValue;
        O.FldC := 'OC';
        O.Insert(false);
    end;

    local procedure SeedWrite(var R: Record "LT XRG Write Row")
    begin
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
    end;

    // The rows of the table (of the temporary table when R is temporary) after the test's reads.
    local procedure StoredWrite(var R: Record "LT XRG Write Row")
    begin
        R.Reset();
        Log.AddText('DB count=' + Format(R.Count()));
        if R.FindSet() then
            repeat
                Log.AddText('DB ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
            until R.Next() = 0;
    end;

    local procedure SeedPlain(var R: Record "LT XRG Rename L000")
    begin
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
    end;

    local procedure StoredPlain(var R: Record "LT XRG Rename L000")
    begin
        R.Reset();
        Log.AddText('DB count=' + Format(R.Count()));
        if R.FindSet() then
            repeat
                Log.AddText('DB ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
            until R.Next() = 0;
    end;

    local procedure ReadVarHere(var R: Record "LT XRG Write Row")
    begin
        R.ReadX();
    end;

    local procedure ReadValHere(R: Record "LT XRG Write Row")
    begin
        R.ReadX();
    end;

    local procedure RenameHere(var R: Record "LT XRG Write Row")
    begin
        R.Rename('K9');
        R.ReadX();
    end;

    [Test]
    procedure Kept_Insert_AtEBI()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BI');
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.Insert(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BI Yes r=A/NA/1/NC');
        Observer.Expect('2', 'E.BI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('3', 'T.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('4', 'E.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('5', 'E.AI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('6', 'S.AI Yes r=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('7', 'END k=A/NA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Insert_AtTI()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('T.I');
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.Insert(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BI Yes r=A/NA/1/NC');
        Observer.Expect('2', 'E.BI r=A/NA/1/NC x=A/NA/1/NC');
        Observer.Expect('3', 'T.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('4', 'E.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('5', 'E.AI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('6', 'S.AI Yes r=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('7', 'END k=A/NA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Insert_AtEI()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.I');
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.Insert(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BI Yes r=A/NA/1/NC');
        Observer.Expect('2', 'E.BI r=A/NA/1/NC x=A/NA/1/NC');
        Observer.Expect('3', 'T.I r=A/NA/1/NC x=A/NA/1/NC');
        Observer.Expect('4', 'E.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('5', 'E.AI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('6', 'S.AI Yes r=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('7', 'END k=A/NA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Insert_AtEAI()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.AI');
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.Insert(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BI Yes r=A/NA/1/NC');
        Observer.Expect('2', 'E.BI r=A/NA/1/NC x=A/NA/1/NC');
        Observer.Expect('3', 'T.I r=A/NA/1/NC x=A/NA/1/NC');
        Observer.Expect('4', 'E.I r=A/NA/1/NC x=A/NA/1/NC');
        Observer.Expect('5', 'E.AI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('6', 'S.AI Yes r=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('7', 'END k=A/NA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Modify_AtSBM()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('S.BM Yes');
        R.Get('A');
        R.FldA := 'NA';
        R.Modify(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BM Yes r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('2', 'E.BM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('3', 'T.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('4', 'E.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('5', 'E.AM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('6', 'S.AM Yes r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('7', 'END k=A/NA/1/OC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Modify_AtEBM()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BM');
        R.Get('A');
        R.FldA := 'NA';
        R.Modify(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BM Yes r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('2', 'E.BM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('3', 'T.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('4', 'E.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('5', 'E.AM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('6', 'S.AM Yes r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('7', 'END k=A/NA/1/OC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Modify_AtTM()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('T.M');
        R.Get('A');
        R.FldA := 'NA';
        R.Modify(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BM Yes r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('2', 'E.BM r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('3', 'T.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('4', 'E.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('5', 'E.AM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('6', 'S.AM Yes r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('7', 'END k=A/NA/1/OC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Modify_AtEM()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.M');
        R.Get('A');
        R.FldA := 'NA';
        R.Modify(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BM Yes r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('2', 'E.BM r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('3', 'T.M r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('4', 'E.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('5', 'E.AM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('6', 'S.AM Yes r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('7', 'END k=A/NA/1/OC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Modify_AtEAM()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.AM');
        R.Get('A');
        R.FldA := 'NA';
        R.Modify(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BM Yes r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('2', 'E.BM r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('3', 'T.M r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('4', 'E.M r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('5', 'E.AM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('6', 'S.AM Yes r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('7', 'END k=A/NA/1/OC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Modify_AtSAM()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('S.AM Yes');
        R.Get('A');
        R.FldA := 'NA';
        R.Modify(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BM Yes r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('2', 'E.BM r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('3', 'T.M r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('4', 'E.M r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('5', 'E.AM r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('6', 'S.AM Yes r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('7', 'END k=A/NA/1/OC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Delete_AtEBD()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BD');
        R.Get('A');
        R.FldC := 'NC';
        R.Delete(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BD Yes r=A/OA/1/NC');
        Observer.Expect('2', 'E.BD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AD Yes r=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Delete_AtTD()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('T.D');
        R.Get('A');
        R.FldC := 'NC';
        R.Delete(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BD Yes r=A/OA/1/NC');
        Observer.Expect('2', 'E.BD r=A/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('3', 'T.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AD Yes r=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Delete_AtED()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.D');
        R.Get('A');
        R.FldC := 'NC';
        R.Delete(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BD Yes r=A/OA/1/NC');
        Observer.Expect('2', 'E.BD r=A/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('3', 'T.D r=A/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('4', 'E.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AD Yes r=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Delete_AtEAD()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.AD');
        R.Get('A');
        R.FldC := 'NC';
        R.Delete(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BD Yes r=A/OA/1/NC');
        Observer.Expect('2', 'E.BD r=A/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('3', 'T.D r=A/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('4', 'E.D r=A/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('5', 'E.AD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AD Yes r=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Rename_AtSBR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('S.BR Yes');
        R.Get('A');
        R.FldC := 'NC';
        R.Rename('A9');
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BR Yes r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('2', 'E.BR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Rename_AtEBR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BR');
        R.Get('A');
        R.FldC := 'NC';
        R.Rename('A9');
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('2', 'E.BR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Rename_AtTR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('T.R');
        R.Get('A');
        R.FldC := 'NC';
        R.Rename('A9');
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('2', 'E.BR r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('3', 'T.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Rename_AtER()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.R');
        R.Get('A');
        R.FldC := 'NC';
        R.Rename('A9');
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('2', 'E.BR r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('3', 'T.R r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('4', 'E.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Rename_AtEAR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.AR');
        R.Get('A');
        R.FldC := 'NC';
        R.Rename('A9');
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('2', 'E.BR r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('3', 'T.R r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('4', 'E.R r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('5', 'E.AR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Rename_AtSAR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('S.AR Yes');
        R.Get('A');
        R.FldC := 'NC';
        R.Rename('A9');
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('2', 'E.BR r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('3', 'T.R r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('4', 'E.R r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('5', 'E.AR r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Insert_ThenInsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BI');
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.Insert(true);
        Log.AddKept('END1');
        R2.Init();
        R2.K := 'C';
        R2.FldA := 'NC2';
        R2.FldB := 3;
        R2.Insert(false);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BI Yes r=A/NA/1/NC');
        Observer.Expect('2', 'E.BI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('3', 'T.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('4', 'E.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('5', 'E.AI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('6', 'S.AI Yes r=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('7', 'END1 k=A/NA/1/NC');
        Observer.Expect('8', 'S.BI No r=C/NC2/3/ k=A/NA/1/NC');
        Observer.Expect('9', 'S.AI No r=C/NC2/3/ k=A/NA/1/NC');
        Observer.Expect('10', 'END2 k=A/NA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Insert_ThenInsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BI');
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.Insert(true);
        Log.AddKept('END1');
        R2.Init();
        R2.K := 'C';
        R2.FldA := 'NC2';
        R2.FldB := 3;
        R2.Insert(true);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BI Yes r=A/NA/1/NC');
        Observer.Expect('2', 'E.BI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('3', 'T.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('4', 'E.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('5', 'E.AI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('6', 'S.AI Yes r=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('7', 'END1 k=A/NA/1/NC');
        Observer.Expect('8', 'S.BI Yes r=C/NC2/3/ k=A/NA/1/NC');
        Observer.Expect('9', 'E.BI r=C/NC2/3/ x=C/NC2/3/ k=A/NA/1/NC');
        Observer.Expect('10', 'T.I r=C/NC2/3/ x=C/NC2/3/ k=A/NA/1/NC');
        Observer.Expect('11', 'E.I r=C/NC2/3/ x=C/NC2/3/ k=A/NA/1/NC');
        Observer.Expect('12', 'E.AI r=C/NC2/3/ x=C/NC2/3/ k=A/NA/1/NC');
        Observer.Expect('13', 'S.AI Yes r=C/NC2/3/ k=A/NA/1/NC');
        Observer.Expect('14', 'END2 k=A/NA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Insert_ThenModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BI');
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.Insert(true);
        Log.AddKept('END1');
        R2.Get('B');
        R2.FldA := 'NB';
        R2.Modify(false);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BI Yes r=A/NA/1/NC');
        Observer.Expect('2', 'E.BI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('3', 'T.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('4', 'E.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('5', 'E.AI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('6', 'S.AI Yes r=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('7', 'END1 k=A/NA/1/NC');
        Observer.Expect('8', 'S.BM No r=B/NB/2/OC x=B/NB/2/OC k=A/NA/1/NC');
        Observer.Expect('9', 'S.AM No r=B/NB/2/OC x=B/NB/2/OC k=A/NA/1/NC');
        Observer.Expect('10', 'END2 k=A/NA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Insert_ThenModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BI');
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.Insert(true);
        Log.AddKept('END1');
        R2.Get('B');
        R2.FldA := 'NB';
        R2.Modify(true);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BI Yes r=A/NA/1/NC');
        Observer.Expect('2', 'E.BI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('3', 'T.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('4', 'E.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('5', 'E.AI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('6', 'S.AI Yes r=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('7', 'END1 k=A/NA/1/NC');
        Observer.Expect('8', 'S.BM Yes r=B/NB/2/OC x=B/NB/2/OC k=A/NA/1/NC');
        Observer.Expect('9', 'E.BM r=B/NB/2/OC x=B/NB/2/OC k=A/NA/1/NC');
        Observer.Expect('10', 'T.M r=B/NB/2/OC x=B/NB/2/OC k=A/NA/1/NC');
        Observer.Expect('11', 'E.M r=B/NB/2/OC x=B/NB/2/OC k=A/NA/1/NC');
        Observer.Expect('12', 'E.AM r=B/NB/2/OC x=B/NB/2/OC k=A/NA/1/NC');
        Observer.Expect('13', 'S.AM Yes r=B/NB/2/OC x=B/NB/2/OC k=A/NA/1/NC');
        Observer.Expect('14', 'END2 k=A/NA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Insert_ThenDeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BI');
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.Insert(true);
        Log.AddKept('END1');
        R2.Get('B');
        R2.Delete(true);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BI Yes r=A/NA/1/NC');
        Observer.Expect('2', 'E.BI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('3', 'T.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('4', 'E.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('5', 'E.AI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('6', 'S.AI Yes r=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('7', 'END1 k=A/NA/1/NC');
        Observer.Expect('8', 'S.BD Yes r=B/OB/2/OC k=A/NA/1/NC');
        Observer.Expect('9', 'E.BD r=B/OB/2/OC x=B/OB/2/OC k=A/NA/1/NC');
        Observer.Expect('10', 'T.D r=B/OB/2/OC x=B/OB/2/OC k=A/NA/1/NC');
        Observer.Expect('11', 'E.D r=B/OB/2/OC x=B/OB/2/OC k=A/NA/1/NC');
        Observer.Expect('12', 'E.AD r=B/OB/2/OC x=B/OB/2/OC k=A/NA/1/NC');
        Observer.Expect('13', 'S.AD Yes r=B/OB/2/OC k=A/NA/1/NC');
        Observer.Expect('14', 'END2 k=A/NA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Insert_ThenRename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BI');
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.Insert(true);
        Log.AddKept('END1');
        R2.Get('B');
        R2.Rename('B9');
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BI Yes r=A/NA/1/NC');
        Observer.Expect('2', 'E.BI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('3', 'T.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('4', 'E.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('5', 'E.AI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('6', 'S.AI Yes r=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('7', 'END1 k=A/NA/1/NC');
        Observer.Expect('8', 'S.BR Yes r=B9/OB/2/OC x=B/OB/2/OC k=A/NA/1/NC');
        Observer.Expect('9', 'E.BR r=B9/OB/2/OC x=B/OB/2/OC k=A/NA/1/NC');
        Observer.Expect('10', 'T.R r=B9/OB/2/OC x=B/OB/2/OC k=A/NA/1/NC');
        Observer.Expect('11', 'E.R r=B9/OB/2/OC x=B/OB/2/OC k=A/NA/1/NC');
        Observer.Expect('12', 'E.AR r=B9/OB/2/OC x=B/OB/2/OC k=A/NA/1/NC');
        Observer.Expect('13', 'S.AR Yes r=B9/OB/2/OC x=B/OB/2/OC k=A/NA/1/NC');
        Observer.Expect('14', 'END2 k=A/NA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Modify_ThenInsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BM');
        R.Get('A');
        R.FldA := 'NA';
        R.Modify(true);
        Log.AddKept('END1');
        R2.Init();
        R2.K := 'C';
        R2.FldA := 'NC2';
        R2.FldB := 3;
        R2.Insert(false);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('2', 'E.BM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('3', 'T.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('4', 'E.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('5', 'E.AM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('6', 'S.AM Yes r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('7', 'END1 k=A/NA/1/OC');
        Observer.Expect('8', 'S.BI No r=C/NC2/3/ k=A/NA/1/OC');
        Observer.Expect('9', 'S.AI No r=C/NC2/3/ k=A/NA/1/OC');
        Observer.Expect('10', 'END2 k=A/NA/1/OC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Modify_ThenInsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BM');
        R.Get('A');
        R.FldA := 'NA';
        R.Modify(true);
        Log.AddKept('END1');
        R2.Init();
        R2.K := 'C';
        R2.FldA := 'NC2';
        R2.FldB := 3;
        R2.Insert(true);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BM Yes r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('2', 'E.BM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('3', 'T.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('4', 'E.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('5', 'E.AM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('6', 'S.AM Yes r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('7', 'END1 k=A/NA/1/OC');
        Observer.Expect('8', 'S.BI Yes r=C/NC2/3/ k=A/NA/1/OC');
        Observer.Expect('9', 'E.BI r=C/NC2/3/ x=C/NC2/3/ k=A/NA/1/OC');
        Observer.Expect('10', 'T.I r=C/NC2/3/ x=C/NC2/3/ k=A/NA/1/OC');
        Observer.Expect('11', 'E.I r=C/NC2/3/ x=C/NC2/3/ k=A/NA/1/OC');
        Observer.Expect('12', 'E.AI r=C/NC2/3/ x=C/NC2/3/ k=A/NA/1/OC');
        Observer.Expect('13', 'S.AI Yes r=C/NC2/3/ k=A/NA/1/OC');
        Observer.Expect('14', 'END2 k=A/NA/1/OC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Modify_ThenModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BM');
        R.Get('A');
        R.FldA := 'NA';
        R.Modify(true);
        Log.AddKept('END1');
        R2.Get('B');
        R2.FldA := 'NB';
        R2.Modify(false);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BM Yes r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('2', 'E.BM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('3', 'T.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('4', 'E.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('5', 'E.AM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('6', 'S.AM Yes r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('7', 'END1 k=A/NA/1/OC');
        Observer.Expect('8', 'S.BM No r=B/NB/2/OC x=B/NB/2/OC k=A/NA/1/OC');
        Observer.Expect('9', 'S.AM No r=B/NB/2/OC x=B/NB/2/OC k=A/NA/1/OC');
        Observer.Expect('10', 'END2 k=A/NA/1/OC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Modify_ThenModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BM');
        R.Get('A');
        R.FldA := 'NA';
        R.Modify(true);
        Log.AddKept('END1');
        R2.Get('B');
        R2.FldA := 'NB';
        R2.Modify(true);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BM Yes r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('2', 'E.BM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('3', 'T.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('4', 'E.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('5', 'E.AM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('6', 'S.AM Yes r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('7', 'END1 k=A/NA/1/OC');
        Observer.Expect('8', 'S.BM Yes r=B/NB/2/OC x=B/NB/2/OC k=A/NA/1/OC');
        Observer.Expect('9', 'E.BM r=B/NB/2/OC x=B/NB/2/OC k=A/NA/1/OC');
        Observer.Expect('10', 'T.M r=B/NB/2/OC x=B/NB/2/OC k=A/NA/1/OC');
        Observer.Expect('11', 'E.M r=B/NB/2/OC x=B/NB/2/OC k=A/NA/1/OC');
        Observer.Expect('12', 'E.AM r=B/NB/2/OC x=B/NB/2/OC k=A/NA/1/OC');
        Observer.Expect('13', 'S.AM Yes r=B/NB/2/OC x=B/NB/2/OC k=A/NA/1/OC');
        Observer.Expect('14', 'END2 k=A/NA/1/OC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Modify_ThenDeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BM');
        R.Get('A');
        R.FldA := 'NA';
        R.Modify(true);
        Log.AddKept('END1');
        R2.Get('B');
        R2.Delete(true);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BM Yes r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('2', 'E.BM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('3', 'T.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('4', 'E.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('5', 'E.AM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('6', 'S.AM Yes r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('7', 'END1 k=A/NA/1/OC');
        Observer.Expect('8', 'S.BD Yes r=B/OB/2/OC k=A/NA/1/OC');
        Observer.Expect('9', 'E.BD r=B/OB/2/OC x=B/OB/2/OC k=A/NA/1/OC');
        Observer.Expect('10', 'T.D r=B/OB/2/OC x=B/OB/2/OC k=A/NA/1/OC');
        Observer.Expect('11', 'E.D r=B/OB/2/OC x=B/OB/2/OC k=A/NA/1/OC');
        Observer.Expect('12', 'E.AD r=B/OB/2/OC x=B/OB/2/OC k=A/NA/1/OC');
        Observer.Expect('13', 'S.AD Yes r=B/OB/2/OC k=A/NA/1/OC');
        Observer.Expect('14', 'END2 k=A/NA/1/OC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Modify_ThenRename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BM');
        R.Get('A');
        R.FldA := 'NA';
        R.Modify(true);
        Log.AddKept('END1');
        R2.Get('B');
        R2.Rename('B9');
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BM Yes r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('2', 'E.BM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('3', 'T.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('4', 'E.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('5', 'E.AM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('6', 'S.AM Yes r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('7', 'END1 k=A/NA/1/OC');
        Observer.Expect('8', 'S.BR Yes r=B9/OB/2/OC x=B/OB/2/OC k=A/NA/1/OC');
        Observer.Expect('9', 'E.BR r=B9/OB/2/OC x=B/OB/2/OC k=A/NA/1/OC');
        Observer.Expect('10', 'T.R r=B9/OB/2/OC x=B/OB/2/OC k=A/NA/1/OC');
        Observer.Expect('11', 'E.R r=B9/OB/2/OC x=B/OB/2/OC k=A/NA/1/OC');
        Observer.Expect('12', 'E.AR r=B9/OB/2/OC x=B/OB/2/OC k=A/NA/1/OC');
        Observer.Expect('13', 'S.AR Yes r=B9/OB/2/OC x=B/OB/2/OC k=A/NA/1/OC');
        Observer.Expect('14', 'END2 k=A/NA/1/OC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Delete_ThenInsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BD');
        R.Get('A');
        R.FldC := 'NC';
        R.Delete(true);
        Log.AddKept('END1');
        R2.Init();
        R2.K := 'C';
        R2.FldA := 'NC2';
        R2.FldB := 3;
        R2.Insert(false);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BD Yes r=A/OA/1/NC');
        Observer.Expect('2', 'E.BD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AD Yes r=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END1 k=A/OA/1/NC');
        Observer.Expect('8', 'S.BI No r=C/NC2/3/ k=A/OA/1/NC');
        Observer.Expect('9', 'S.AI No r=C/NC2/3/ k=A/OA/1/NC');
        Observer.Expect('10', 'END2 k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Delete_ThenInsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BD');
        R.Get('A');
        R.FldC := 'NC';
        R.Delete(true);
        Log.AddKept('END1');
        R2.Init();
        R2.K := 'C';
        R2.FldA := 'NC2';
        R2.FldB := 3;
        R2.Insert(true);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BD Yes r=A/OA/1/NC');
        Observer.Expect('2', 'E.BD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AD Yes r=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END1 k=A/OA/1/NC');
        Observer.Expect('8', 'S.BI Yes r=C/NC2/3/ k=A/OA/1/NC');
        Observer.Expect('9', 'E.BI r=C/NC2/3/ x=C/NC2/3/ k=A/OA/1/NC');
        Observer.Expect('10', 'T.I r=C/NC2/3/ x=C/NC2/3/ k=A/OA/1/NC');
        Observer.Expect('11', 'E.I r=C/NC2/3/ x=C/NC2/3/ k=A/OA/1/NC');
        Observer.Expect('12', 'E.AI r=C/NC2/3/ x=C/NC2/3/ k=A/OA/1/NC');
        Observer.Expect('13', 'S.AI Yes r=C/NC2/3/ k=A/OA/1/NC');
        Observer.Expect('14', 'END2 k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Delete_ThenModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BD');
        R.Get('A');
        R.FldC := 'NC';
        R.Delete(true);
        Log.AddKept('END1');
        R2.Get('B');
        R2.FldA := 'NB';
        R2.Modify(false);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BD Yes r=A/OA/1/NC');
        Observer.Expect('2', 'E.BD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AD Yes r=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END1 k=A/OA/1/NC');
        Observer.Expect('8', 'S.BM No r=B/NB/2/OC x=B/NB/2/OC k=A/OA/1/NC');
        Observer.Expect('9', 'S.AM No r=B/NB/2/OC x=B/NB/2/OC k=A/OA/1/NC');
        Observer.Expect('10', 'END2 k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Delete_ThenModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BD');
        R.Get('A');
        R.FldC := 'NC';
        R.Delete(true);
        Log.AddKept('END1');
        R2.Get('B');
        R2.FldA := 'NB';
        R2.Modify(true);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BD Yes r=A/OA/1/NC');
        Observer.Expect('2', 'E.BD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AD Yes r=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END1 k=A/OA/1/NC');
        Observer.Expect('8', 'S.BM Yes r=B/NB/2/OC x=B/NB/2/OC k=A/OA/1/NC');
        Observer.Expect('9', 'E.BM r=B/NB/2/OC x=B/NB/2/OC k=A/OA/1/NC');
        Observer.Expect('10', 'T.M r=B/NB/2/OC x=B/NB/2/OC k=A/OA/1/NC');
        Observer.Expect('11', 'E.M r=B/NB/2/OC x=B/NB/2/OC k=A/OA/1/NC');
        Observer.Expect('12', 'E.AM r=B/NB/2/OC x=B/NB/2/OC k=A/OA/1/NC');
        Observer.Expect('13', 'S.AM Yes r=B/NB/2/OC x=B/NB/2/OC k=A/OA/1/NC');
        Observer.Expect('14', 'END2 k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Delete_ThenDeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BD');
        R.Get('A');
        R.FldC := 'NC';
        R.Delete(true);
        Log.AddKept('END1');
        R2.Get('B');
        R2.Delete(true);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BD Yes r=A/OA/1/NC');
        Observer.Expect('2', 'E.BD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AD Yes r=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END1 k=A/OA/1/NC');
        Observer.Expect('8', 'S.BD Yes r=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('9', 'E.BD r=B/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('10', 'T.D r=B/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('11', 'E.D r=B/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('12', 'E.AD r=B/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('13', 'S.AD Yes r=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('14', 'END2 k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Delete_ThenRename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BD');
        R.Get('A');
        R.FldC := 'NC';
        R.Delete(true);
        Log.AddKept('END1');
        R2.Get('B');
        R2.Rename('B9');
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BD Yes r=A/OA/1/NC');
        Observer.Expect('2', 'E.BD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AD Yes r=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END1 k=A/OA/1/NC');
        Observer.Expect('8', 'S.BR Yes r=B9/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('9', 'E.BR r=B9/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('10', 'T.R r=B9/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('11', 'E.R r=B9/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('12', 'E.AR r=B9/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('13', 'S.AR Yes r=B9/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('14', 'END2 k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Rename_ThenInsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BR');
        R.Get('A');
        R.FldC := 'NC';
        R.Rename('A9');
        Log.AddKept('END1');
        R2.Init();
        R2.K := 'C';
        R2.FldA := 'NC2';
        R2.FldB := 3;
        R2.Insert(false);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('2', 'E.BR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END1 k=A/OA/1/NC');
        Observer.Expect('8', 'S.BI No r=C/NC2/3/ k=A/OA/1/NC');
        Observer.Expect('9', 'S.AI No r=C/NC2/3/ k=A/OA/1/NC');
        Observer.Expect('10', 'END2 k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Rename_ThenInsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BR');
        R.Get('A');
        R.FldC := 'NC';
        R.Rename('A9');
        Log.AddKept('END1');
        R2.Init();
        R2.K := 'C';
        R2.FldA := 'NC2';
        R2.FldB := 3;
        R2.Insert(true);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('2', 'E.BR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END1 k=A/OA/1/NC');
        Observer.Expect('8', 'S.BI Yes r=C/NC2/3/ k=A/OA/1/NC');
        Observer.Expect('9', 'E.BI r=C/NC2/3/ x=C/NC2/3/ k=A/OA/1/NC');
        Observer.Expect('10', 'T.I r=C/NC2/3/ x=C/NC2/3/ k=A/OA/1/NC');
        Observer.Expect('11', 'E.I r=C/NC2/3/ x=C/NC2/3/ k=A/OA/1/NC');
        Observer.Expect('12', 'E.AI r=C/NC2/3/ x=C/NC2/3/ k=A/OA/1/NC');
        Observer.Expect('13', 'S.AI Yes r=C/NC2/3/ k=A/OA/1/NC');
        Observer.Expect('14', 'END2 k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Rename_ThenModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BR');
        R.Get('A');
        R.FldC := 'NC';
        R.Rename('A9');
        Log.AddKept('END1');
        R2.Get('B');
        R2.FldA := 'NB';
        R2.Modify(false);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('2', 'E.BR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END1 k=A/OA/1/NC');
        Observer.Expect('8', 'S.BM No r=B/NB/2/OC x=B/NB/2/OC k=A/OA/1/NC');
        Observer.Expect('9', 'S.AM No r=B/NB/2/OC x=B/NB/2/OC k=A/OA/1/NC');
        Observer.Expect('10', 'END2 k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Rename_ThenModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BR');
        R.Get('A');
        R.FldC := 'NC';
        R.Rename('A9');
        Log.AddKept('END1');
        R2.Get('B');
        R2.FldA := 'NB';
        R2.Modify(true);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('2', 'E.BR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END1 k=A/OA/1/NC');
        Observer.Expect('8', 'S.BM Yes r=B/NB/2/OC x=B/NB/2/OC k=A/OA/1/NC');
        Observer.Expect('9', 'E.BM r=B/NB/2/OC x=B/NB/2/OC k=A/OA/1/NC');
        Observer.Expect('10', 'T.M r=B/NB/2/OC x=B/NB/2/OC k=A/OA/1/NC');
        Observer.Expect('11', 'E.M r=B/NB/2/OC x=B/NB/2/OC k=A/OA/1/NC');
        Observer.Expect('12', 'E.AM r=B/NB/2/OC x=B/NB/2/OC k=A/OA/1/NC');
        Observer.Expect('13', 'S.AM Yes r=B/NB/2/OC x=B/NB/2/OC k=A/OA/1/NC');
        Observer.Expect('14', 'END2 k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Rename_ThenDeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BR');
        R.Get('A');
        R.FldC := 'NC';
        R.Rename('A9');
        Log.AddKept('END1');
        R2.Get('B');
        R2.Delete(true);
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('2', 'E.BR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END1 k=A/OA/1/NC');
        Observer.Expect('8', 'S.BD Yes r=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('9', 'E.BD r=B/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('10', 'T.D r=B/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('11', 'E.D r=B/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('12', 'E.AD r=B/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('13', 'S.AD Yes r=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('14', 'END2 k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Rename_ThenRename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
        R2: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BR');
        R.Get('A');
        R.FldC := 'NC';
        R.Rename('A9');
        Log.AddKept('END1');
        R2.Get('B');
        R2.Rename('B9');
        Log.AddKept('END2');
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('2', 'E.BR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('5', 'E.AR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END1 k=A/OA/1/NC');
        Observer.Expect('8', 'S.BR Yes r=B9/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('9', 'E.BR r=B9/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('10', 'T.R r=B9/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('11', 'E.R r=B9/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('12', 'E.AR r=B9/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('13', 'S.AR Yes r=B9/OB/2/OC x=B/OB/2/OC k=A/OA/1/NC');
        Observer.Expect('14', 'END2 k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Insert_ThenTriggerWrites()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BI');
        Log.SetWrite('T.I');
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.Insert(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BI Yes r=A/NA/1/NC');
        Observer.Expect('2', 'E.BI r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('3', 'T.I r=A/NA/1/NC x=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('4', 'E.I r=A/NA/1/NC x=A/NA/1/TW k=A/NA/1/NC');
        Observer.Expect('5', 'E.AI r=A/NA/1/NC x=A/NA/1/TW k=A/NA/1/NC');
        Observer.Expect('6', 'S.AI Yes r=A/NA/1/NC k=A/NA/1/NC');
        Observer.Expect('7', 'END k=A/NA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Modify_ThenTriggerWrites()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BM');
        Log.SetWrite('T.M');
        R.Get('A');
        R.FldA := 'NA';
        R.Modify(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BM Yes r=A/NA/1/OC x=A/NA/1/OC');
        Observer.Expect('2', 'E.BM r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('3', 'T.M r=A/NA/1/OC x=A/NA/1/OC k=A/NA/1/OC');
        Observer.Expect('4', 'E.M r=A/NA/1/OC x=A/NA/1/TW k=A/NA/1/OC');
        Observer.Expect('5', 'E.AM r=A/NA/1/OC x=A/NA/1/TW k=A/NA/1/OC');
        Observer.Expect('6', 'S.AM Yes r=A/NA/1/OC x=A/NA/1/TW k=A/NA/1/OC');
        Observer.Expect('7', 'END k=A/NA/1/OC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Delete_ThenTriggerWrites()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BD');
        Log.SetWrite('T.D');
        R.Get('A');
        R.FldC := 'NC';
        R.Delete(true);
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BD Yes r=A/OA/1/NC');
        Observer.Expect('2', 'E.BD r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.D r=A/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.D r=A/OA/1/NC x=A/OA/1/TW k=A/OA/1/NC');
        Observer.Expect('5', 'E.AD r=A/OA/1/NC x=A/OA/1/TW k=A/OA/1/NC');
        Observer.Expect('6', 'S.AD Yes r=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('7', 'END k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure Kept_Rename_ThenTriggerWrites()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        SeedKept('B', 'OB', 2);
        Log.Reset();
        Log.SetKeep('E.BR');
        Log.SetWrite('T.R');
        R.Get('A');
        R.FldC := 'NC';
        R.Rename('A9');
        Log.AddKept('END');
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('2', 'E.BR r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('3', 'T.R r=A9/OA/1/NC x=A/OA/1/NC k=A/OA/1/NC');
        Observer.Expect('4', 'E.R r=A9/OA/1/NC x=A/OA/1/TW k=A/OA/1/NC');
        Observer.Expect('5', 'E.AR r=A9/OA/1/NC x=A/OA/1/TW k=A/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=A9/OA/1/NC x=A/OA/1/TW k=A/OA/1/NC');
        Observer.Expect('7', 'END k=A/OA/1/NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Row_NoWrite()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('10', 'P.XK K1|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Row_TableProc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R.proc');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'P.AX r=K9/OA/1/NC x=K1/OA/1/PMUT');
        Observer.Expect('5', 'E.R r=K9/OA/1/NC x=K1/OA/1/PMUT');
        Observer.Expect('6', 'E.AR r=K9/OA/1/NC x=K1/OA/1/PMUT');
        Observer.Expect('7', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/PMUT');
        Observer.Expect('8', 'P.X r=K9/OA/1/NC x=K1/OA/1/PMUT');
        Observer.Expect('9', 'P.XK K1|OA|1|PMUT');
        Observer.Expect('10', 'P.X r=K9/OA/1/NC x=K1/OA/1/PMUT');
        Observer.Expect('11', 'P.XK K1|OA|1|PMUT');
        Observer.Expect('12', 'REC K9|OA|1|NC');
        Observer.Expect('13', 'DB count=1');
        Observer.Expect('14', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Row_TriggerDirect()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/TD');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/TD');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/TD');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/TD');
        Observer.Expect('8', 'P.XK K1|OA|1|TD');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/TD');
        Observer.Expect('10', 'P.XK K1|OA|1|TD');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Row_HelperVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R.helper');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/HW');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/HW');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/HW');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/HW');
        Observer.Expect('8', 'P.XK K1|OA|1|HW');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/HW');
        Observer.Expect('10', 'P.XK K1|OA|1|HW');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Row_SubscriberBefore()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.BR');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/SW');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/SW');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/SW');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/SW');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/SW');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/SW');
        Observer.Expect('8', 'P.XK K1|OA|1|SW');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/SW');
        Observer.Expect('10', 'P.XK K1|OA|1|SW');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Row_SubscriberAfter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.AR');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/SAW');
        Observer.Expect('8', 'P.XK K1|OA|1|SAW');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/SAW');
        Observer.Expect('10', 'P.XK K1|OA|1|SAW');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Row_SubscriberBeforeKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.BR.key');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=ZZ/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=ZZ/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=ZZ/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=ZZ/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=ZZ/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=ZZ/OA/1/NC');
        Observer.Expect('8', 'P.XK ZZ|OA|1|NC');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=ZZ/OA/1/NC');
        Observer.Expect('10', 'P.XK ZZ|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Row_ExtBefore()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BR');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/EBW');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/EBW');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/EBW');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/EBW');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/EBW');
        Observer.Expect('8', 'P.XK K1|OA|1|EBW');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/EBW');
        Observer.Expect('10', 'P.XK K1|OA|1|EBW');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Row_ExtOnRename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.R');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/ERW');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/ERW');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/ERW');
        Observer.Expect('8', 'P.XK K1|OA|1|ERW');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/ERW');
        Observer.Expect('10', 'P.XK K1|OA|1|ERW');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Row_ExtAfter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AR');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/EAW');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/EAW');
        Observer.Expect('8', 'P.XK K1|OA|1|EAW');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/EAW');
        Observer.Expect('10', 'P.XK K1|OA|1|EAW');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Tmp_NoWrite()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('10', 'P.XK K1|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Tmp_TableProc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R.proc');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'P.AX r=K9/OA/1/NC x=K1/OA/1/PMUT');
        Observer.Expect('5', 'E.R r=K9/OA/1/NC x=K1/OA/1/PMUT');
        Observer.Expect('6', 'E.AR r=K9/OA/1/NC x=K1/OA/1/PMUT');
        Observer.Expect('7', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/PMUT');
        Observer.Expect('8', 'P.X r=K9/OA/1/NC x=K1/OA/1/PMUT');
        Observer.Expect('9', 'P.XK K1|OA|1|PMUT');
        Observer.Expect('10', 'P.X r=K9/OA/1/NC x=K1/OA/1/PMUT');
        Observer.Expect('11', 'P.XK K1|OA|1|PMUT');
        Observer.Expect('12', 'REC K9|OA|1|NC');
        Observer.Expect('13', 'DB count=1');
        Observer.Expect('14', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Tmp_TriggerDirect()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/TD');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/TD');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/TD');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/TD');
        Observer.Expect('8', 'P.XK K1|OA|1|TD');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/TD');
        Observer.Expect('10', 'P.XK K1|OA|1|TD');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Tmp_HelperVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R.helper');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/HW');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/HW');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/HW');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/HW');
        Observer.Expect('8', 'P.XK K1|OA|1|HW');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/HW');
        Observer.Expect('10', 'P.XK K1|OA|1|HW');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Tmp_SubscriberBefore()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.BR');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/SW');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/SW');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/SW');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/SW');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/SW');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/SW');
        Observer.Expect('8', 'P.XK K1|OA|1|SW');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/SW');
        Observer.Expect('10', 'P.XK K1|OA|1|SW');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Tmp_SubscriberAfter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.AR');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/SAW');
        Observer.Expect('8', 'P.XK K1|OA|1|SAW');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/SAW');
        Observer.Expect('10', 'P.XK K1|OA|1|SAW');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Tmp_SubscriberBeforeKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.BR.key');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=ZZ/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=ZZ/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=ZZ/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=ZZ/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=ZZ/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=ZZ/OA/1/NC');
        Observer.Expect('8', 'P.XK ZZ|OA|1|NC');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=ZZ/OA/1/NC');
        Observer.Expect('10', 'P.XK ZZ|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Tmp_ExtBefore()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BR');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/EBW');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/EBW');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/EBW');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/EBW');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/EBW');
        Observer.Expect('8', 'P.XK K1|OA|1|EBW');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/EBW');
        Observer.Expect('10', 'P.XK K1|OA|1|EBW');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Tmp_ExtOnRename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.R');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/ERW');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/ERW');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/ERW');
        Observer.Expect('8', 'P.XK K1|OA|1|ERW');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/ERW');
        Observer.Expect('10', 'P.XK K1|OA|1|ERW');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameWrite_Tmp_ExtAfter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AR');
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        Log.SetWrite('');
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/EAW');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/EAW');
        Observer.Expect('8', 'P.XK K1|OA|1|EAW');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/EAW');
        Observer.Expect('10', 'P.XK K1|OA|1|EAW');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_ProcInArgument()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.ReadXArg(R.XName());
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.N K1|NC');
        Observer.Expect('8', 'P.A K1|NC arg=NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_FieldAssignment()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.FldA := 'ZA';
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/ZA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|ZA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_OtherStatement()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Log.AddText('mid');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'mid');
        Observer.Expect('8', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('9', 'P.XK K1|OA|1|NC');
        Observer.Expect('10', 'REC K9|OA|1|NC');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_IfBranch()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        if R.K = 'K9' then
            R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_OtherVariableGet()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
        O: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O.Get('K9');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_HelperCallVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
        Helper: Codeunit "LT XRG Helper";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Helper.Touch(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Modify(false);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_GetSameKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Get('K9');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_FindSame()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Find('=');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_ProcInsertsXRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.InsertX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'REC K9|OA|1|NC');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB K1|OA|1|NC');
        Observer.Expect('10', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Modify(true);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_ValidateField()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Validate(FldA, 'VA');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/VA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|VA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_GetOtherRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
        O: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O.Init();
        O.K := 'K5';
        O.FldA := 'OA5';
        O.Insert(false);
        R.Get('K5');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K5/OA5/0/ x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K5|OA5|0|');
        Observer.Expect('10', 'DB count=2');
        Observer.Expect('11', 'DB K5|OA5|0|');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_InitRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Init();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9//0/ x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_ClearRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Clear(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=//0/ x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC ||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_RenameAgain()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Rename('K7');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'S.BR Yes r=K7/OA/1/NC x=K9/OA/1/NC');
        Observer.Expect('8', 'E.BR r=K7/OA/1/NC x=K9/OA/1/NC');
        Observer.Expect('9', 'T.R r=K7/OA/1/NC x=K9/OA/1/NC');
        Observer.Expect('10', 'E.R r=K7/OA/1/NC x=K9/OA/1/NC');
        Observer.Expect('11', 'E.AR r=K7/OA/1/NC x=K9/OA/1/NC');
        Observer.Expect('12', 'S.AR Yes r=K7/OA/1/NC x=K9/OA/1/NC');
        Observer.Expect('13', 'P.X r=K7/OA/1/NC x=K9/OA/1/NC');
        Observer.Expect('14', 'P.XK K9|OA|1|NC');
        Observer.Expect('15', 'REC K7|OA|1|NC');
        Observer.Expect('16', 'DB count=1');
        Observer.Expect('17', 'DB K7|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Delete(true);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_InsertTrueOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.K := 'K6';
        R.Insert(true);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K6/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K6|OA|1|NC');
        Observer.Expect('10', 'DB count=2');
        Observer.Expect('11', 'DB K6|OA|1|NC');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_AssignToOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
        O: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O := R;
        O.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=//0/');
        Observer.Expect('8', 'P.XK ||0|');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_CopyToOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
        O: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O.Copy(R);
        O.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=//0/');
        Observer.Expect('8', 'P.XK ||0|');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_TransferFieldsToOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
        O: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O.TransferFields(R);
        O.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=//0/');
        Observer.Expect('8', 'P.XK ||0|');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Triggers_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        R.Get('A');
        R.FldC := 'NC';
        R.Rename('A9');
        R.FldA := 'NA';
        R.Modify(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'S.BI No r=A/OA/1/OC');
        Observer.Expect('2', 'S.AI No r=A/OA/1/OC');
        Observer.Expect('3', 'S.BR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('4', 'E.BR r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('5', 'T.R r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('6', 'E.R r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('7', 'E.AR r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('8', 'S.AR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('9', 'S.BM Yes r=A9/NA/1/NC x=A9/NA/1/NC');
        Observer.Expect('10', 'E.BM r=A9/NA/1/NC x=A9/NA/1/NC');
        Observer.Expect('11', 'T.M r=A9/NA/1/NC x=A9/NA/1/NC');
        Observer.Expect('12', 'E.M r=A9/NA/1/NC x=A9/NA/1/NC');
        Observer.Expect('13', 'E.AM r=A9/NA/1/NC x=A9/NA/1/NC');
        Observer.Expect('14', 'S.AM Yes r=A9/NA/1/NC x=A9/NA/1/NC');
        Observer.Expect('15', 'P.X r=A9/NA/1/NC x=A/OA/1/NC');
        Observer.Expect('16', 'P.XK A|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Triggers_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        R.Get('A');
        R.FldC := 'NC';
        R.Rename('A9');
        R.Delete(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'S.BI No r=A/OA/1/OC');
        Observer.Expect('2', 'S.AI No r=A/OA/1/OC');
        Observer.Expect('3', 'S.BR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('4', 'E.BR r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('5', 'T.R r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('6', 'E.R r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('7', 'E.AR r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('8', 'S.AR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('9', 'S.BD Yes r=A9/OA/1/NC');
        Observer.Expect('10', 'E.BD r=A9/OA/1/NC x=A9/OA/1/NC');
        Observer.Expect('11', 'T.D r=A9/OA/1/NC x=A9/OA/1/NC');
        Observer.Expect('12', 'E.D r=A9/OA/1/NC x=A9/OA/1/NC');
        Observer.Expect('13', 'E.AD r=A9/OA/1/NC x=A9/OA/1/NC');
        Observer.Expect('14', 'S.AD Yes r=A9/OA/1/NC');
        Observer.Expect('15', 'P.X r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('16', 'P.XK A|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Triggers_InsertTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Kept Row";
    begin
        Initialize();
        SeedKept('A', 'OA', 1);
        R.Get('A');
        R.FldC := 'NC';
        R.Rename('A9');
        R.K := 'C';
        R.Insert(true);
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'S.BI No r=A/OA/1/OC');
        Observer.Expect('2', 'S.AI No r=A/OA/1/OC');
        Observer.Expect('3', 'S.BR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('4', 'E.BR r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('5', 'T.R r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('6', 'E.R r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('7', 'E.AR r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('8', 'S.AR Yes r=A9/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('9', 'S.BI Yes r=C/OA/1/NC');
        Observer.Expect('10', 'E.BI r=C/OA/1/NC x=C/OA/1/NC');
        Observer.Expect('11', 'T.I r=C/OA/1/NC x=C/OA/1/NC');
        Observer.Expect('12', 'E.I r=C/OA/1/NC x=C/OA/1/NC');
        Observer.Expect('13', 'E.AI r=C/OA/1/NC x=C/OA/1/NC');
        Observer.Expect('14', 'S.AI Yes r=C/OA/1/NC');
        Observer.Expect('15', 'P.X r=C/OA/1/NC x=A/OA/1/NC');
        Observer.Expect('16', 'P.XK A|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameLayout_Row_TrigYes_ExtYes_SubsYes()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L111";
    begin
        Initialize();
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameLayout_Tmp_TrigYes_ExtYes_SubsYes()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L111" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameLayout_Row_TrigYes_ExtYes_SubsNo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L110";
    begin
        Initialize();
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameLayout_Tmp_TrigYes_ExtYes_SubsNo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L110" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameLayout_Row_TrigYes_ExtNo_SubsYes()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L101";
    begin
        Initialize();
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameLayout_Tmp_TrigYes_ExtNo_SubsYes()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L101" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameLayout_Row_TrigYes_ExtNo_SubsNo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L100";
    begin
        Initialize();
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameLayout_Tmp_TrigYes_ExtNo_SubsNo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L100" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '3');
        Observer.Expect('1', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameLayout_Row_TrigNo_ExtYes_SubsYes()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L011";
    begin
        Initialize();
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameLayout_Tmp_TrigNo_ExtYes_SubsYes()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L011" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameLayout_Row_TrigNo_ExtYes_SubsNo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L010";
    begin
        Initialize();
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameLayout_Tmp_TrigNo_ExtYes_SubsNo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L010" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameLayout_Row_TrigNo_ExtNo_SubsYes()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L001";
    begin
        Initialize();
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameLayout_Tmp_TrigNo_ExtNo_SubsYes()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L001" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameLayout_Row_TrigNo_ExtNo_SubsNo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
    begin
        Initialize();
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameLayout_Tmp_TrigNo_ExtNo_SubsNo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'K1';
        R.FldA := 'OA';
        R.FldB := 1;
        R.FldC := 'OC';
        R.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        Log.Reset();
        R.Rename('K9');
        R.ReadX();
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_ProcInArgument()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.ReadXArg(R.XName());
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.N K1|NC');
        Observer.Expect('8', 'P.A K1|NC arg=NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_FieldAssignment()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.FldA := 'ZA';
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/ZA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|ZA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_OtherStatement()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Log.AddText('mid');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'mid');
        Observer.Expect('8', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('9', 'P.XK K1|OA|1|NC');
        Observer.Expect('10', 'REC K9|OA|1|NC');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_IfBranch()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        if R.K = 'K9' then
            R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_OtherVariableGet()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
        O: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        O.Copy(R, true);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O.Get('K9');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_HelperCallVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
        Helper: Codeunit "LT XRG Helper";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Helper.Touch(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Modify(false);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_GetSameKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Get('K9');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_FindSame()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Find('=');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_ProcInsertsXRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.InsertX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'REC K9|OA|1|NC');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB K1|OA|1|NC');
        Observer.Expect('10', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Modify(true);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_ValidateField()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Validate(FldA, 'VA');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/VA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|VA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_GetOtherRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
        O: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        O.Copy(R, true);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O.Init();
        O.K := 'K5';
        O.FldA := 'OA5';
        O.Insert(false);
        R.Get('K5');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K5/OA5/0/ x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K5|OA5|0|');
        Observer.Expect('10', 'DB count=2');
        Observer.Expect('11', 'DB K5|OA5|0|');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_InitRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Init();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9//0/ x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_ClearRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Clear(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=//0/ x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC ||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_RenameAgain()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Rename('K7');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'S.BR Yes r=K7/OA/1/NC x=K9/OA/1/NC');
        Observer.Expect('8', 'E.BR r=K7/OA/1/NC x=K9/OA/1/NC');
        Observer.Expect('9', 'T.R r=K7/OA/1/NC x=K9/OA/1/NC');
        Observer.Expect('10', 'E.R r=K7/OA/1/NC x=K9/OA/1/NC');
        Observer.Expect('11', 'E.AR r=K7/OA/1/NC x=K9/OA/1/NC');
        Observer.Expect('12', 'S.AR Yes r=K7/OA/1/NC x=K9/OA/1/NC');
        Observer.Expect('13', 'P.X r=K7/OA/1/NC x=K9/OA/1/NC');
        Observer.Expect('14', 'P.XK K9|OA|1|NC');
        Observer.Expect('15', 'REC K7|OA|1|NC');
        Observer.Expect('16', 'DB count=1');
        Observer.Expect('17', 'DB K7|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Delete(true);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_InsertTrueOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.K := 'K6';
        R.Insert(true);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K6/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K6|OA|1|NC');
        Observer.Expect('10', 'DB count=2');
        Observer.Expect('11', 'DB K6|OA|1|NC');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_AssignToOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
        O: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O := R;
        O.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=//0/');
        Observer.Expect('8', 'P.XK ||0|');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_CopyToOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
        O: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O.Copy(R);
        O.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=//0/');
        Observer.Expect('8', 'P.XK ||0|');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameRest_Tmp_TransferFieldsToOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
        O: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O.TransferFields(R);
        O.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=//0/');
        Observer.Expect('8', 'P.XK ||0|');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_SecondCall()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'P.XK K1|OA|1|NC');
        Observer.Expect('5', 'REC K9|OA|1|NC');
        Observer.Expect('6', 'DB count=1');
        Observer.Expect('7', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_FieldAssignment()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.FldA := 'ZA';
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/ZA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|ZA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_OtherStatement()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Log.AddText('mid');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'mid');
        Observer.Expect('2', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'P.XK K1|OA|1|NC');
        Observer.Expect('4', 'REC K9|OA|1|NC');
        Observer.Expect('5', 'DB count=1');
        Observer.Expect('6', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_IfBranch()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        if R.K = 'K9' then
            R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_OtherVariableGet()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
        O: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O.Get('K9');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Modify(false);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Modify(true);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_GetSameKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Get('K9');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_FindSame()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Find('=');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_ValidateField()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Validate(FldA, 'VA');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/VA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|VA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_GetOtherRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
        O: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O.Init();
        O.K := 'K5';
        O.FldA := 'OA5';
        O.Insert(false);
        R.Get('K5');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'P.X r=K5/OA5/0/ x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K5|OA5|0|');
        Observer.Expect('4', 'DB count=2');
        Observer.Expect('5', 'DB K5|OA5|0|');
        Observer.Expect('6', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_InitRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Init();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9//0/ x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9||0|');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_ClearRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Clear(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=//0/ x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC ||0|');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_RenameAgain()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Rename('K7');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K7/OA/1/NC x=K9/OA/1/NC');
        Observer.Expect('2', 'P.XK K9|OA|1|NC');
        Observer.Expect('3', 'REC K7|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K7|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Delete(true);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_InsertTrueOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.K := 'K6';
        R.Insert(true);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'P.X r=K6/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K6|OA|1|NC');
        Observer.Expect('4', 'DB count=2');
        Observer.Expect('5', 'DB K6|OA|1|NC');
        Observer.Expect('6', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_AssignToOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
        O: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O := R;
        O.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=//0/');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_CopyToOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
        O: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O.Copy(R);
        O.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=//0/');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Row_TransferFieldsToOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000";
        O: Record "LT XRG Rename L000";
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O.TransferFields(R);
        O.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=//0/');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_SecondCall()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'P.XK K1|OA|1|NC');
        Observer.Expect('5', 'REC K9|OA|1|NC');
        Observer.Expect('6', 'DB count=1');
        Observer.Expect('7', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_FieldAssignment()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.FldA := 'ZA';
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/ZA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|ZA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_OtherStatement()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Log.AddText('mid');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'mid');
        Observer.Expect('2', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'P.XK K1|OA|1|NC');
        Observer.Expect('4', 'REC K9|OA|1|NC');
        Observer.Expect('5', 'DB count=1');
        Observer.Expect('6', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_IfBranch()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        if R.K = 'K9' then
            R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_OtherVariableGet()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
        O: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        O.Copy(R, true);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O.Get('K9');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_ModifyFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Modify(false);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Modify(true);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_GetSameKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Get('K9');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_FindSame()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Find('=');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_ValidateField()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Validate(FldA, 'VA');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/VA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|VA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_GetOtherRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
        O: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        O.Copy(R, true);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O.Init();
        O.K := 'K5';
        O.FldA := 'OA5';
        O.Insert(false);
        R.Get('K5');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'P.X r=K5/OA5/0/ x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K5|OA5|0|');
        Observer.Expect('4', 'DB count=2');
        Observer.Expect('5', 'DB K5|OA5|0|');
        Observer.Expect('6', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_InitRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Init();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9//0/ x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9||0|');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_ClearRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Clear(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=//0/ x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC ||0|');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_RenameAgain()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Rename('K7');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K7/OA/1/NC x=K9/OA/1/NC');
        Observer.Expect('2', 'P.XK K9|OA|1|NC');
        Observer.Expect('3', 'REC K7|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K7|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_DeleteTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Delete(true);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_InsertTrueOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.K := 'K6';
        R.Insert(true);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('1', 'P.X r=K6/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'P.XK K1|OA|1|NC');
        Observer.Expect('3', 'REC K6|OA|1|NC');
        Observer.Expect('4', 'DB count=2');
        Observer.Expect('5', 'DB K6|OA|1|NC');
        Observer.Expect('6', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_AssignToOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
        O: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O := R;
        O.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=//0/');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_CopyToOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
        O: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O.Copy(R);
        O.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=//0/');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenamePlain_Tmp_TransferFieldsToOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Rename L000" temporary;
        O: Record "LT XRG Rename L000" temporary;
    begin
        Initialize();
        SeedPlain(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        O.TransferFields(R);
        O.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredPlain(R);
        Flush(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('1', 'P.X r=K9/OA/1/NC x=//0/');
        Observer.Expect('2', 'P.XK ||0|');
        Observer.Expect('3', 'REC K9|OA|1|NC');
        Observer.Expect('4', 'DB count=1');
        Observer.Expect('5', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_AssignFromOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
        O: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        O.Init();
        O.K := 'K5';
        O.FldA := 'OA5';
        O.FldB := 5;
        O.FldC := 'OC5';
        O.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R := O;
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K5/OA5/5/OC5 x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K5|OA5|5|OC5');
        Observer.Expect('10', 'DB count=2');
        Observer.Expect('11', 'DB K5|OA5|5|OC5');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_CopyFromOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
        O: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        O.Init();
        O.K := 'K5';
        O.FldA := 'OA5';
        O.FldB := 5;
        O.FldC := 'OC5';
        O.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Copy(O);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K5/OA5/5/OC5 x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K5|OA5|5|OC5');
        Observer.Expect('10', 'DB count=2');
        Observer.Expect('11', 'DB K5|OA5|5|OC5');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_TransferFieldsFromOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
        O: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        O.Init();
        O.K := 'K5';
        O.FldA := 'OA5';
        O.FldB := 5;
        O.FldC := 'OC5';
        O.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.TransferFields(O);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K5/OA5/5/OC5 x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K5|OA5|5|OC5');
        Observer.Expect('10', 'DB count=2');
        Observer.Expect('11', 'DB K5|OA5|5|OC5');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_SetTableFromOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
        O: Record "LT XRG Write Row";
        RR: RecordRef;
    begin
        Initialize();
        SeedWrite(R);
        O.Init();
        O.K := 'K5';
        O.FldA := 'OA5';
        O.FldB := 5;
        O.FldC := 'OC5';
        O.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        RR.GetTable(O);
        RR.SetTable(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K5/OA5/5/OC5 x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K5|OA5|5|OC5');
        Observer.Expect('10', 'DB count=2');
        Observer.Expect('11', 'DB K5|OA5|5|OC5');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_CodeunitByVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
        Helper: Codeunit "LT XRG Helper";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Helper.ReadVar(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('10', 'P.XK K1|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_CodeunitByValue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
        Helper: Codeunit "LT XRG Helper";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Helper.ReadVal(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=//0/');
        Observer.Expect('8', 'P.XK ||0|');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('10', 'P.XK K1|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_LocalProcByVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        ReadVarHere(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('10', 'P.XK K1|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_LocalProcByValue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        ReadValHere(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=//0/');
        Observer.Expect('8', 'P.XK ||0|');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('10', 'P.XK K1|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_SetRange()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.SetRange(K, 'K9');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_Reset()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Reset();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.FindFirst();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_FindLast()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.FindLast();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_FindSet()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.FindSet();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_NextRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.FindFirst();
        R.Next();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_Count()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Log.AddText('count=' + Format(R.Count()));
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'count=1');
        Observer.Expect('8', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('9', 'P.XK K1|OA|1|NC');
        Observer.Expect('10', 'REC K9|OA|1|NC');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_IsEmpty()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Log.AddText('empty=' + Format(R.IsEmpty()));
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'empty=No');
        Observer.Expect('8', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('9', 'P.XK K1|OA|1|NC');
        Observer.Expect('10', 'REC K9|OA|1|NC');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.SetCurrentKey(K);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_SetLoadFields()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.SetLoadFields(FldA);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_TestField()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.TestField(FldA);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_InsertFalseOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.K := 'K6';
        R.Insert(false);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K6/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K6|OA|1|NC');
        Observer.Expect('10', 'DB count=2');
        Observer.Expect('11', 'DB K6|OA|1|NC');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Delete(false);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_ProcWritesXRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.AssignXRec();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.AX r=K9/OA/1/NC x=K1/OA/1/PMUT');
        Observer.Expect('8', 'P.X r=K9/OA/1/NC x=K1/OA/1/PMUT');
        Observer.Expect('9', 'P.XK K1|OA|1|PMUT');
        Observer.Expect('10', 'REC K9|OA|1|NC');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_RenameInIf()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        if R.Rename('K9') then
            R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('10', 'P.XK K1|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_RenameInLocalProc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        RenameHere(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('10', 'P.XK K1|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Row_RenameInCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row";
        Helper: Codeunit "LT XRG Helper";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Helper.RenameVar(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('10', 'P.XK K1|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_AssignFromOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
        O: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        O.Copy(R, true);
        O.Init();
        O.K := 'K5';
        O.FldA := 'OA5';
        O.FldB := 5;
        O.FldC := 'OC5';
        O.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R := O;
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K5/OA5/5/OC5 x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K5|OA5|5|OC5');
        Observer.Expect('10', 'DB count=2');
        Observer.Expect('11', 'DB K5|OA5|5|OC5');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_CopyFromOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
        O: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        O.Copy(R, true);
        O.Init();
        O.K := 'K5';
        O.FldA := 'OA5';
        O.FldB := 5;
        O.FldC := 'OC5';
        O.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Copy(O);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K5/OA5/5/OC5 x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K5|OA5|5|OC5');
        Observer.Expect('10', 'DB count=2');
        Observer.Expect('11', 'DB K5|OA5|5|OC5');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_TransferFieldsFromOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
        O: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        O.Copy(R, true);
        O.Init();
        O.K := 'K5';
        O.FldA := 'OA5';
        O.FldB := 5;
        O.FldC := 'OC5';
        O.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.TransferFields(O);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K5/OA5/5/OC5 x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K5|OA5|5|OC5');
        Observer.Expect('10', 'DB count=2');
        Observer.Expect('11', 'DB K5|OA5|5|OC5');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_SetTableFromOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
        O: Record "LT XRG Write Row" temporary;
        RR: RecordRef;
    begin
        Initialize();
        SeedWrite(R);
        O.Copy(R, true);
        O.Init();
        O.K := 'K5';
        O.FldA := 'OA5';
        O.FldB := 5;
        O.FldC := 'OC5';
        O.Insert(false);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        RR.GetTable(O);
        RR.SetTable(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K5/OA5/5/OC5 x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K5|OA5|5|OC5');
        Observer.Expect('10', 'DB count=2');
        Observer.Expect('11', 'DB K5|OA5|5|OC5');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_CodeunitByVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
        Helper: Codeunit "LT XRG Helper";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Helper.ReadVar(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('10', 'P.XK K1|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_CodeunitByValue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
        Helper: Codeunit "LT XRG Helper";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Helper.ReadVal(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=//0/');
        Observer.Expect('8', 'P.XK ||0|');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('10', 'P.XK K1|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_LocalProcByVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        ReadVarHere(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('10', 'P.XK K1|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_LocalProcByValue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        ReadValHere(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=//0/');
        Observer.Expect('8', 'P.XK ||0|');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('10', 'P.XK K1|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_SetRange()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.SetRange(K, 'K9');
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_Reset()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Reset();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_FindFirst()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.FindFirst();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_FindLast()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.FindLast();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_FindSet()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.FindSet();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_NextRow()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.FindFirst();
        R.Next();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_Count()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Log.AddText('count=' + Format(R.Count()));
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'count=1');
        Observer.Expect('8', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('9', 'P.XK K1|OA|1|NC');
        Observer.Expect('10', 'REC K9|OA|1|NC');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_IsEmpty()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        Log.AddText('empty=' + Format(R.IsEmpty()));
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'empty=No');
        Observer.Expect('8', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('9', 'P.XK K1|OA|1|NC');
        Observer.Expect('10', 'REC K9|OA|1|NC');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_SetCurrentKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.SetCurrentKey(K);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_SetLoadFields()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.SetLoadFields(FldA);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_TestField()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.TestField(FldA);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_InsertFalseOther()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.K := 'K6';
        R.Insert(false);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K6/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K6|OA|1|NC');
        Observer.Expect('10', 'DB count=2');
        Observer.Expect('11', 'DB K6|OA|1|NC');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_DeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.Delete(false);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'REC K9|OA|1|NC');
        Observer.Expect('10', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_ProcWritesXRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        R.Rename('K9');
        R.AssignXRec();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.AX r=K9/OA/1/NC x=K1/OA/1/PMUT');
        Observer.Expect('8', 'P.X r=K9/OA/1/NC x=K1/OA/1/PMUT');
        Observer.Expect('9', 'P.XK K1|OA|1|PMUT');
        Observer.Expect('10', 'REC K9|OA|1|NC');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_RenameInIf()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        if R.Rename('K9') then
            R.ReadX();
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('10', 'P.XK K1|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_RenameInLocalProc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        RenameHere(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('10', 'P.XK K1|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameMore_Tmp_RenameInCodeunit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRG Write Row" temporary;
        Helper: Codeunit "LT XRG Helper";
    begin
        Initialize();
        SeedWrite(R);
        R.Get('K1');
        R.FldC := 'NC';
        Helper.RenameVar(R);
        R.ReadX();
        Log.AddText('REC ' + R.K + '|' + R.FldA + '|' + Format(R.FldB) + '|' + R.FldC);
        StoredWrite(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('2', 'E.BR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('3', 'T.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('4', 'E.R r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('5', 'E.AR r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('6', 'S.AR Yes r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('7', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('8', 'P.XK K1|OA|1|NC');
        Observer.Expect('9', 'P.X r=K9/OA/1/NC x=K1/OA/1/NC');
        Observer.Expect('10', 'P.XK K1|OA|1|NC');
        Observer.Expect('11', 'REC K9|OA|1|NC');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB K9|OA|1|NC');
        Observer.Verify();
    end;
}
