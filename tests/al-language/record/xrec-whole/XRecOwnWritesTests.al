// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 50730-50736 in XRecOwnWritesObjects.al (table "LT XW Row", its
//   table extension, log, subscribers, helper). Setup: Initialize() empties the table and the log and binds the subscribers.
// Probe (al-runner issue 10170; the shapes al-runner pull request 10173 serves). Observed in a standalone app on BC 27.5, 28.5 and
//   29.0: all 421 tests gave the same values on the three versions. Corpus CI repeats them on the same three versions.
// Test names: <Op>[Tmp]_<site>_<writer>. Op = Insert, Delete or Rename; Tmp = a temporary record; site = where xRec is written: TI,
//   TD, TR = the table's own OnInsert/OnDelete/OnRename trigger; EBI, EI, EAI, EBD, ED, EAD, EBR, ER, EAR = the Before/On/After
//   trigger of the table extension; SBR, SAR = the OnBeforeRename/OnAfterRename event subscriber. A trailing Cf or Ck in the Op
//   (InsertCf, InsertCk, DeleteCf, ...) = the caller's variable has a filter or a current key. Writer = see the action list in
//   XRecOwnWritesObjects.al (C, Txt, Dec, ..., Assign, Init, Var..., Proc...).
// Every site logs "site r=<Rec> x=<xRec>" (K|FldA|FldB|FldC plus the written field) in firing order; REC is the caller's variable
//   after the call, P.X is a table procedure that reads xRec after the call, DB shows the stored rows.
// Facts (the tests are the evidence):
//   1. A write to xRec by the own trigger, an extension trigger, a rename subscriber, a table procedure or a callee with xRec by var
//      is seen immediately and at every later xRec site of the same operation. Never at an earlier site. Holds for all the field types,
//      for two fields, for the key field and for the whole-xRec writers.
//   2. A write to the key field of xRec shows at the later sites; Rec, the stored row and the caller's variable keep their key.
//   3. xRec := Rec, TransferFields(Rec) and Copy(Rec) give xRec the CURRENT values of Rec (changes made earlier in the trigger
//      included; in Rename the new key). xRec.Init keeps the key and clears the rest; Clear(xRec) clears the key too.
//   4. A write to xRec never changes Rec or the stored row. Changes to Rec made in the trigger do reach the caller and the stored row.
//   5. After Insert and Delete a table procedure that reads xRec sees an empty xRec again. After Rename it sees the last written xRec.
//      Same for temporary records.
//   6. Stored records: xRec shares the filters and the current key of Rec. xRec.SetRange, SetCurrentKey and Reset change those of Rec
//      too (visible at later sites and in the caller's variable after the call). In Rename they hold until the extension's OnRename and
//      are back to the caller's at the After sites. Temporary records: xRec keeps its own filter and key; Rec and the caller's are unchanged.
//   7. Otherwise stored and temporary records give the same results. A Blob or Media written to xRec reaches the later sites.
// Not measured: Modify, page triggers, several apps or extensions, Base Application tables, xRec.Insert/Modify/Delete as a write,
//   RecordRef writes to xRec, a record passed through a Variant after the write.
// Fmt_FilterAndKeyOfVarParam: a note on how the log helper (Fmt and FmtV, both take the record by var) shows the filter and current key of a record.
codeunit 50736 "LT XW Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XW Log";
        Subs: Codeunit "LT XW Subs";
        Bound: Boolean;

    local procedure Initialize()
    var
        Row: Record "LT XW Row";
    begin
        if not Bound then
            Bound := BindSubscription(Subs);
        Row.DeleteAll(false);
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

    // The rows of the table after the test's reads.
    local procedure Stored()
    var
        P: Record "LT XW Row";
    begin
        Log.AddText('DB count=' + Format(P.Count()));
        if P.FindSet() then
            repeat
                Log.AddText('DB ' + Log.Fmt(P));
            until P.Next() = 0;
    end;

    // The rows of the temporary table of R after the test's reads.
    local procedure StoredTmp(var R: Record "LT XW Row" temporary)
    var
        P: Record "LT XW Row" temporary;
    begin
        P.Copy(R, true);
        P.Reset();
        Log.AddText('DB count=' + Format(P.Count()));
        if P.FindSet() then
            repeat
                Log.AddText('DB ' + Log.Fmt(P));
            until P.Next() = 0;
    end;

    local procedure Seed(var R: Record "LT XW Row")
    begin
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.Insert(false);
    end;

    [Test]
    procedure Insert_TI_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Txt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Txt');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Dec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Int()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Int');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Date()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Date');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Time()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Time');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Dtm()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Dtm');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Bool()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Bool');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Opt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Opt');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Enum()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Enum');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Guid()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Guid');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Big()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Big');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Blob()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Blob');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Media()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Media');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'S.BI No r=T||0| Blob=MEDIA');
        Observer.Expect('5', 'S.AI No r=T||0| Blob=MEDIA');
        Observer.Expect('6', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('7', 'E.I r=A|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('9', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Two');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Mixed()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Mixed');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Key');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_KeyC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('KeyC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Assign');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.I r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AI r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'P.X r=A|NA|99|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Init');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Transfer()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Transfer');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.I r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AI r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'P.X r=A|NA|99|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Copy()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Copy');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.I r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AI r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'P.X r=A|NA|99|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Clear()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Clear');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=||0|');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=||0|');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=||0|');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Filter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.I r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_CurKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('CurKey');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('5', 'E.I r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('8', 'REC A|NA|1|NC ck=FldA');
        Observer.Expect('9', 'P.X r=A|NA|1|NC ck=FldA x=||0| ck=FldA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Reset()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Reset');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Validate()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Validate');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Var');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_VarDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('VarDec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_VarTwo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('VarTwo');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_VarAssign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('VarAssign');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.I r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AI r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'P.X r=A|NA|99|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_VarInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('VarInit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_VarClear()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('VarClear');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=||0|');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=||0|');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=||0|');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_VarKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('VarKey');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Proc');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('ProcDec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_ProcTwo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('ProcTwo');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_ProcAssign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('ProcAssign');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.I r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AI r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'P.X r=A|NA|99|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('ProcInit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_ProcKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('ProcKey');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_ProcVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('ProcVar');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TI_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('ProcFilter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.I r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('C');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Txt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Txt');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Dec');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Int()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Int');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Date()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Date');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Time()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Time');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Dtm()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Dtm');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Bool()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Bool');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Opt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Opt');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Enum()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Enum');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Guid()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Guid');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Big()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Big');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Blob()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Blob');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Media()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Media');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'S.BI No r=T||0| Blob=MEDIA');
        Observer.Expect('5', 'S.AI No r=T||0| Blob=MEDIA');
        Observer.Expect('6', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('7', 'E.D r=A|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('8', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('9', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Two');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Mixed()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Mixed');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Key');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_KeyC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('KeyC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Assign');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.D r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AD r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Init');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Transfer()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Transfer');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.D r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AD r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Copy()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Copy');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.D r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AD r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Clear()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Clear');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=||0|');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=||0|');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=||0|');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Filter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_CurKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('CurKey');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('5', 'E.D r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('8', 'REC A|NA|1|NC ck=FldA');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Reset()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Reset');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Validate()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Validate');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Var');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_VarDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('VarDec');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_VarTwo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('VarTwo');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_VarAssign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('VarAssign');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.D r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AD r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_VarInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('VarInit');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_VarClear()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('VarClear');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=||0|');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=||0|');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=||0|');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_VarKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('VarKey');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Proc');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('ProcDec');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_ProcTwo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('ProcTwo');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_ProcAssign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('ProcAssign');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.D r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AD r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('ProcInit');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_ProcKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('ProcKey');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_ProcVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('ProcVar');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_TD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('ProcFilter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('C');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Txt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Txt');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Dec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Int()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Int');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Date()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Date');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Time()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Time');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Dtm()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Dtm');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Bool()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Bool');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Opt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Opt');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Enum()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Enum');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Guid()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Guid');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Big()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Big');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Blob()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Blob');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Media()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Media');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'S.BI No r=T||0| Blob=MEDIA');
        Observer.Expect('5', 'S.AI No r=T||0| Blob=MEDIA');
        Observer.Expect('6', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('7', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('8', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('9', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('10', 'REC A9|NA|1|NC');
        Observer.Expect('11', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Two');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Mixed()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Mixed');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Key');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_KeyC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('KeyC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Assign');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('5', 'E.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Init');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A||0|');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Transfer()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Transfer');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('5', 'E.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Copy()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Copy');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('5', 'E.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Clear()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Clear');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=||0|');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=||0|');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=||0|');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=||0|');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Filter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_CurKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('CurKey');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Reset()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Reset');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Validate()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Validate');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Var');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_VarDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('VarDec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_VarTwo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('VarTwo');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_VarAssign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('VarAssign');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('5', 'E.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_VarInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('VarInit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A||0|');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_VarClear()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('VarClear');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=||0|');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=||0|');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=||0|');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=||0|');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_VarKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('VarKey');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Proc');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('ProcDec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_ProcTwo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('ProcTwo');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_ProcAssign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('ProcAssign');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('5', 'E.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('ProcInit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A||0|');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_ProcKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('ProcKey');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_ProcVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('ProcVar');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_TR_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('ProcFilter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|PC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|PC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|PC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Txt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Txt');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Dec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Int()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Int');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Date()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Date');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Time()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Time');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Dtm()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Dtm');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Bool()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Bool');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Opt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Opt');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Enum()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Enum');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Guid()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Guid');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Big()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Big');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Blob()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Blob');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Media()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Media');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'S.BI No r=T||0| Blob=MEDIA');
        Observer.Expect('5', 'S.AI No r=T||0| Blob=MEDIA');
        Observer.Expect('6', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('7', 'E.I r=A|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('9', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Two');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Mixed()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Mixed');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Key');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_KeyC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('KeyC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Assign');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.I r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AI r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'P.X r=A|NA|99|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Init');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Transfer()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Transfer');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.I r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AI r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'P.X r=A|NA|99|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Copy()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Copy');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.I r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AI r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'P.X r=A|NA|99|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Clear()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Clear');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=||0|');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=||0|');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=||0|');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Filter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0| f=FldA: FA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_CurKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('CurKey');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW ck=FldA');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW ck=FldA');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TW ck=FldA');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0| ck=FldA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Reset()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Reset');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Validate()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Validate');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Var');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_VarDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('VarDec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_VarTwo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('VarTwo');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_VarAssign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('VarAssign');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.I r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AI r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'P.X r=A|NA|99|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_VarInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('VarInit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_VarClear()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('VarClear');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=||0|');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=||0|');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=||0|');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_VarKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('VarKey');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Proc');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('ProcDec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_ProcTwo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('ProcTwo');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_ProcAssign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('ProcAssign');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.I r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AI r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'P.X r=A|NA|99|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('ProcInit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_ProcKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('ProcKey');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_ProcVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('ProcVar');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_TI_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('ProcFilter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0| f=FldA: FA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('C');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Txt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Txt');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Dec');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Int()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Int');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Date()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Date');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Time()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Time');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Dtm()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Dtm');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Bool()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Bool');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Opt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Opt');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Enum()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Enum');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Guid()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Guid');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Big()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Big');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Blob()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Blob');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Media()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Media');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'S.BI No r=T||0| Blob=MEDIA');
        Observer.Expect('5', 'S.AI No r=T||0| Blob=MEDIA');
        Observer.Expect('6', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('7', 'E.D r=A|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('8', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('9', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Two');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Mixed()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Mixed');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Key');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_KeyC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('KeyC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Assign');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.D r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AD r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Init');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Transfer()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Transfer');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.D r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AD r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Copy()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Copy');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.D r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AD r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Clear()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Clear');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=||0|');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=||0|');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=||0|');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Filter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_CurKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('CurKey');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW ck=FldA');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TW ck=FldA');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW ck=FldA');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Reset()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Reset');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Validate()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Validate');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Var');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_VarDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('VarDec');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_VarTwo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('VarTwo');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_VarAssign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('VarAssign');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.D r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AD r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_VarInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('VarInit');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_VarClear()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('VarClear');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=||0|');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=||0|');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=||0|');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_VarKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('VarKey');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Proc');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('ProcDec');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_ProcTwo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('ProcTwo');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_ProcAssign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('ProcAssign');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.D r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AD r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('ProcInit');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_ProcKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('ProcKey');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_ProcVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('ProcVar');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_TD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('ProcFilter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('C');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Txt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Txt');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Txt=TXT');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Dec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Int()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Int');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|77|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Date()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Date');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Date=2020-06-05');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Time()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Time');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Time=12:34:56');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Dtm()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Dtm');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dtm=2020-06-05T12:34:56Z');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Bool()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Bool');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Bool');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Opt()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Opt');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Opt=Two');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Enum()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Enum');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Enum=Green');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Guid()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Guid');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Guid={11111111-2222-3333-4444-555555555555}');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Big()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Big');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Big=123456789012');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Blob()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Blob');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Blob=BLOBX');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Media()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Media');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'S.BI No r=T||0| Blob=MEDIA');
        Observer.Expect('5', 'S.AI No r=T||0| Blob=MEDIA');
        Observer.Expect('6', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('7', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('8', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('9', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('10', 'REC A9|NA|1|NC');
        Observer.Expect('11', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Media');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Two');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Mixed()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Mixed');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TC Dec=12.5 Bool');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Key');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_KeyC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('KeyC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=ZZ|NA|1|TC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Assign');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('5', 'E.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Init');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A||0|');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Transfer()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Transfer');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('5', 'E.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Copy()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Copy');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('5', 'E.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Clear()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Clear');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=||0|');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=||0|');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=||0|');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=||0|');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Filter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_CurKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('CurKey');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|TW ck=FldA');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TW ck=FldA');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW ck=FldA');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|TW ck=FldA');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TW ck=FldA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Reset()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Reset');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Validate()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Validate');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|VA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Var');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_VarDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('VarDec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_VarTwo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('VarTwo');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|HA|1|HC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_VarAssign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('VarAssign');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('5', 'E.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_VarInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('VarInit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A||0|');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_VarClear()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('VarClear');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=||0|');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=||0|');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=||0|');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=||0|');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_VarKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('VarKey');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Proc');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('ProcDec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_ProcTwo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('ProcTwo');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|PA|1|PC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_ProcAssign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('ProcAssign');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('5', 'E.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('ProcInit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A||0|');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_ProcKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('ProcKey');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_ProcVar()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('ProcVar');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_TR_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('ProcFilter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertCf_TI_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'T.I r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('5', 'E.I r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('9', 'P.X r=A|NA|1|NC f=FldA: <>ZZ x=||0| f=FldA: <>ZZ');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertCf_TI_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Filter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'T.I r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.I r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertCf_TI_CurKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('CurKey');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'T.I r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC f=FldA: <>ZZ ck=FldA x=A|NA|1|TW f=FldA: <>ZZ ck=FldA');
        Observer.Expect('5', 'E.I r=A|NA|1|NC f=FldA: <>ZZ ck=FldA x=A|NA|1|TW f=FldA: <>ZZ ck=FldA');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC f=FldA: <>ZZ ck=FldA x=A|NA|1|TW f=FldA: <>ZZ ck=FldA');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC f=FldA: <>ZZ ck=FldA');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: <>ZZ ck=FldA');
        Observer.Expect('9', 'P.X r=A|NA|1|NC f=FldA: <>ZZ ck=FldA x=||0| f=FldA: <>ZZ ck=FldA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertCf_TI_Reset()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Reset');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'T.I r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertCf_TI_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('ProcFilter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'T.I r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.I r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmpCf_TI_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Filter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.I r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('9', 'P.X r=A|NA|1|NC f=FldA: <>ZZ x=||0| f=FldA: FA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteCf_TD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('C');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('5', 'E.D r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteCf_TD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Filter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteCf_TD_CurKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('CurKey');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC f=FldA: <>ZZ ck=FldA x=A|NA|1|TW f=FldA: <>ZZ ck=FldA');
        Observer.Expect('5', 'E.D r=A|NA|1|NC f=FldA: <>ZZ ck=FldA x=A|NA|1|TW f=FldA: <>ZZ ck=FldA');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC f=FldA: <>ZZ ck=FldA x=A|NA|1|TW f=FldA: <>ZZ ck=FldA');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC f=FldA: <>ZZ ck=FldA');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: <>ZZ ck=FldA');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteCf_TD_Reset()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Reset');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteCf_TD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('ProcFilter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmpCf_TD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Filter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.D r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure RenameCf_TR_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('C');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('8', 'REC A9|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameCf_TR_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Filter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('8', 'REC A9|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameCf_TR_CurKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('CurKey');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC f=FldA: <>ZZ ck=FldA x=A|NA|1|TW f=FldA: <>ZZ ck=FldA');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ ck=FldA x=A|NA|1|TW f=FldA: <>ZZ ck=FldA');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('8', 'REC A9|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameCf_TR_Reset()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Reset');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('8', 'REC A9|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameCf_TR_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('ProcFilter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PC f=FldA: <>ZZ');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PC f=FldA: <>ZZ');
        Observer.Expect('8', 'REC A9|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PC f=FldA: <>ZZ');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmpCf_TR_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Filter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('8', 'REC A9|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertCk_TI_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('5', 'E.I r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('8', 'REC A|NA|1|NC ck=FldA');
        Observer.Expect('9', 'P.X r=A|NA|1|NC ck=FldA x=||0| ck=FldA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertCk_TI_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Filter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|TW f=FldA: FA ck=FldA');
        Observer.Expect('5', 'E.I r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|TW f=FldA: FA ck=FldA');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|TW f=FldA: FA ck=FldA');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('9', 'P.X r=A|NA|1|NC f=FldA: FA ck=FldA x=||0| f=FldA: FA ck=FldA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertCk_TI_CurKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('CurKey');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('5', 'E.I r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('8', 'REC A|NA|1|NC ck=FldA');
        Observer.Expect('9', 'P.X r=A|NA|1|NC ck=FldA x=||0| ck=FldA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertCk_TI_Reset()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Reset');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertCk_TI_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('ProcFilter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|PC f=FldA: FA ck=FldA');
        Observer.Expect('5', 'E.I r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|PC f=FldA: FA ck=FldA');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|PC f=FldA: FA ck=FldA');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('9', 'P.X r=A|NA|1|NC f=FldA: FA ck=FldA x=||0| f=FldA: FA ck=FldA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmpCk_TI_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.I');
        Log.SetAction('Filter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC ck=FldA x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC ck=FldA x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC ck=FldA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.I r=A|NA|1|NC ck=FldA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC ck=FldA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('8', 'REC A|NA|1|NC ck=FldA');
        Observer.Expect('9', 'P.X r=A|NA|1|NC ck=FldA x=||0| f=FldA: FA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteCk_TD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('C');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('5', 'E.D r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('8', 'REC A|NA|1|NC ck=FldA');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteCk_TD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Filter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|TW f=FldA: FA ck=FldA');
        Observer.Expect('5', 'E.D r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|TW f=FldA: FA ck=FldA');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|TW f=FldA: FA ck=FldA');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteCk_TD_CurKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('CurKey');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('5', 'E.D r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('8', 'REC A|NA|1|NC ck=FldA');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteCk_TD_Reset()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Reset');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteCk_TD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('ProcFilter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|PC f=FldA: FA ck=FldA');
        Observer.Expect('5', 'E.D r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|PC f=FldA: FA ck=FldA');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|PC f=FldA: FA ck=FldA');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('8', 'REC A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmpCk_TD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.D');
        Log.SetAction('Filter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC ck=FldA x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC ck=FldA x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ r=A|NA|1|NC ck=FldA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.D r=A|NA|1|NC ck=FldA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC ck=FldA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC ck=FldA');
        Observer.Expect('8', 'REC A|NA|1|NC ck=FldA');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure RenameCk_TR_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('C');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('8', 'REC A9|NA|1|NC ck=FldA');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameCk_TR_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Filter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|TW f=FldA: FA ck=FldA');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|TW f=FldA: FA ck=FldA');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('8', 'REC A9|NA|1|NC ck=FldA');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameCk_TR_CurKey()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('CurKey');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('8', 'REC A9|NA|1|NC ck=FldA');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameCk_TR_Reset()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Reset');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('8', 'REC A9|NA|1|NC ck=FldA');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC ck=FldA x=A|NA|1|TW ck=FldA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameCk_TR_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('ProcFilter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC ck=FldA x=A|NA|1|NC ck=FldA');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|PC f=FldA: FA ck=FldA');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|PC f=FldA: FA ck=FldA');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC ck=FldA x=A|NA|1|PC ck=FldA');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC ck=FldA x=A|NA|1|PC ck=FldA');
        Observer.Expect('8', 'REC A9|NA|1|NC ck=FldA');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC ck=FldA x=A|NA|1|PC ck=FldA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmpCk_TR_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetCurrentKey(FldA);
        Log.Reset();
        Log.SetWrite('T.R');
        Log.SetAction('Filter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC ck=FldA x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC ck=FldA x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC ck=FldA x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ r=A9|NA|1|NC ck=FldA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC ck=FldA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC ck=FldA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC ck=FldA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('8', 'REC A9|NA|1|NC ck=FldA');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC ck=FldA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EBI_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BI');
        Log.SetAction('C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EBI_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BI');
        Log.SetAction('Dec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EBI_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BI');
        Log.SetAction('Two');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EBI_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BI');
        Log.SetAction('Key');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EBI_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BI');
        Log.SetAction('Assign');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('4', 'T.I r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.I r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AI r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'P.X r=A|NA|99|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EBI_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BI');
        Log.SetAction('Init');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EBI_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BI');
        Log.SetAction('Var');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EBI_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BI');
        Log.SetAction('Proc');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EBI_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BI');
        Log.SetAction('ProcDec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_EBI_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BI');
        Log.SetAction('Dec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_EBI_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BI');
        Log.SetAction('Assign');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('4', 'T.I r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.I r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AI r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'P.X r=A|NA|99|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_EBI_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BI');
        Log.SetAction('Var');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EI_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.I');
        Log.SetAction('C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EI_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.I');
        Log.SetAction('Dec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EI_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.I');
        Log.SetAction('Two');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EI_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.I');
        Log.SetAction('Key');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EI_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.I');
        Log.SetAction('Assign');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AI r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'P.X r=A|NA|99|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EI_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.I');
        Log.SetAction('Init');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EI_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.I');
        Log.SetAction('Var');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EI_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.I');
        Log.SetAction('Proc');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EI_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.I');
        Log.SetAction('ProcDec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_EI_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.I');
        Log.SetAction('Dec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_EI_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.I');
        Log.SetAction('Assign');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AI r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'P.X r=A|NA|99|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_EI_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.I');
        Log.SetAction('Var');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EAI_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AI');
        Log.SetAction('C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EAI_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AI');
        Log.SetAction('Dec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EAI_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AI');
        Log.SetAction('Two');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EAI_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AI');
        Log.SetAction('Key');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EAI_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AI');
        Log.SetAction('Assign');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'P.X r=A|NA|99|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EAI_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AI');
        Log.SetAction('Init');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EAI_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AI');
        Log.SetAction('Var');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EAI_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AI');
        Log.SetAction('Proc');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_EAI_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AI');
        Log.SetAction('ProcDec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_EAI_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AI');
        Log.SetAction('Dec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_EAI_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AI');
        Log.SetAction('Assign');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AI Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'P.X r=A|NA|99|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure InsertTmp_EAI_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AI');
        Log.SetAction('Var');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BI Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AI Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EBD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BD');
        Log.SetAction('C');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EBD_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BD');
        Log.SetAction('Dec');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EBD_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BD');
        Log.SetAction('Two');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EBD_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BD');
        Log.SetAction('Key');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EBD_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BD');
        Log.SetAction('Assign');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BD+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('4', 'T.D r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.D r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AD r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EBD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BD');
        Log.SetAction('Init');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EBD_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BD');
        Log.SetAction('Var');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EBD_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BD');
        Log.SetAction('Proc');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EBD_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BD');
        Log.SetAction('ProcDec');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_EBD_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BD');
        Log.SetAction('Dec');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_EBD_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BD');
        Log.SetAction('Assign');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BD+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('4', 'T.D r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.D r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AD r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_EBD_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BD');
        Log.SetAction('Var');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ED_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.D');
        Log.SetAction('C');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ED_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.D');
        Log.SetAction('Dec');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ED_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.D');
        Log.SetAction('Two');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D+ r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ED_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.D');
        Log.SetAction('Key');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ED_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.D');
        Log.SetAction('Assign');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AD r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ED_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.D');
        Log.SetAction('Init');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ED_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.D');
        Log.SetAction('Var');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ED_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.D');
        Log.SetAction('Proc');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ED_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.D');
        Log.SetAction('ProcDec');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_ED_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.D');
        Log.SetAction('Dec');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_ED_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.D');
        Log.SetAction('Assign');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'E.AD r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_ED_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.D');
        Log.SetAction('Var');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EAD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AD');
        Log.SetAction('C');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EAD_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AD');
        Log.SetAction('Dec');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EAD_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AD');
        Log.SetAction('Two');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD+ r=A|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EAD_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AD');
        Log.SetAction('Key');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD+ r=A|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EAD_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AD');
        Log.SetAction('Assign');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EAD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AD');
        Log.SetAction('Init');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EAD_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AD');
        Log.SetAction('Var');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EAD_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AD');
        Log.SetAction('Proc');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_EAD_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AD');
        Log.SetAction('ProcDec');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_EAD_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AD');
        Log.SetAction('Dec');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD+ r=A|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_EAD_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AD');
        Log.SetAction('Assign');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('7', 'S.AD Yes r=A|NA|99|NC');
        Observer.Expect('8', 'REC A|NA|99|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteTmp_EAD_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AD');
        Log.SetAction('Var');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'S.BD Yes r=A|NA|1|NC');
        Observer.Expect('2', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AD Yes r=A|NA|1|NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EBR_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BR');
        Log.SetAction('C');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EBR_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BR');
        Log.SetAction('Dec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EBR_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BR');
        Log.SetAction('Two');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EBR_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BR');
        Log.SetAction('Key');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EBR_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BR');
        Log.SetAction('Assign');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BR+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('4', 'T.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('5', 'E.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EBR_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BR');
        Log.SetAction('Init');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A||0|');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EBR_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BR');
        Log.SetAction('Var');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EBR_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BR');
        Log.SetAction('Proc');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EBR_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BR');
        Log.SetAction('ProcDec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_EBR_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BR');
        Log.SetAction('Dec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_EBR_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BR');
        Log.SetAction('Assign');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BR+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('4', 'T.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('5', 'E.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_EBR_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.BR');
        Log.SetAction('Var');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ER_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.R');
        Log.SetAction('C');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ER_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.R');
        Log.SetAction('Dec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ER_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.R');
        Log.SetAction('Two');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ER_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.R');
        Log.SetAction('Key');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ER_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.R');
        Log.SetAction('Assign');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ER_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.R');
        Log.SetAction('Init');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A||0|');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ER_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.R');
        Log.SetAction('Var');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ER_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.R');
        Log.SetAction('Proc');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ER_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.R');
        Log.SetAction('ProcDec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_ER_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.R');
        Log.SetAction('Dec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_ER_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.R');
        Log.SetAction('Assign');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_ER_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.R');
        Log.SetAction('Var');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EAR_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AR');
        Log.SetAction('C');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EAR_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AR');
        Log.SetAction('Dec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EAR_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AR');
        Log.SetAction('Two');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EAR_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AR');
        Log.SetAction('Key');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EAR_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AR');
        Log.SetAction('Assign');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EAR_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AR');
        Log.SetAction('Init');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A||0|');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EAR_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AR');
        Log.SetAction('Var');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EAR_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AR');
        Log.SetAction('Proc');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_EAR_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AR');
        Log.SetAction('ProcDec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_EAR_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AR');
        Log.SetAction('Dec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_EAR_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AR');
        Log.SetAction('Assign');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_EAR_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('E.AR');
        Log.SetAction('Var');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SBR_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.BR');
        Log.SetAction('C');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'S.BR+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'E.BR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SBR_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.BR');
        Log.SetAction('Dec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'S.BR+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('3', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SBR_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.BR');
        Log.SetAction('Two');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'S.BR+ r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('3', 'E.BR r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SBR_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.BR');
        Log.SetAction('Key');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'S.BR+ r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('3', 'E.BR r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SBR_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.BR');
        Log.SetAction('Assign');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'S.BR+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('3', 'E.BR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('4', 'T.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('5', 'E.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SBR_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.BR');
        Log.SetAction('Init');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'S.BR+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('3', 'E.BR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A||0|');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SBR_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.BR');
        Log.SetAction('Var');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'S.BR+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('3', 'E.BR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SBR_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.BR');
        Log.SetAction('Proc');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'S.BR+ r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('3', 'E.BR r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SBR_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.BR');
        Log.SetAction('ProcDec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'S.BR+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('3', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_SBR_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.BR');
        Log.SetAction('Dec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'S.BR+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('3', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_SBR_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.BR');
        Log.SetAction('Assign');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'S.BR+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('3', 'E.BR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('4', 'T.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('5', 'E.R r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_SBR_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.BR');
        Log.SetAction('Var');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'S.BR+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('3', 'E.BR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SAR_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.AR');
        Log.SetAction('C');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SAR_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.AR');
        Log.SetAction('Dec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SAR_Two()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.AR');
        Log.SetAction('Two');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR+ r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|TA|1|TC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SAR_Key()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.AR');
        Log.SetAction('Key');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR+ r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=ZZ|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SAR_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.AR');
        Log.SetAction('Assign');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SAR_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.AR');
        Log.SetAction('Init');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SAR_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.AR');
        Log.SetAction('Var');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SAR_Proc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.AR');
        Log.SetAction('Proc');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR+ r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SAR_ProcDec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.AR');
        Log.SetAction('ProcDec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_SAR_Dec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.AR');
        Log.SetAction('Dec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR+ r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC Dec=12.5');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_SAR_Assign()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.AR');
        Log.SetAction('Assign');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR+ r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('8', 'REC A9|NA|99|NC');
        Observer.Expect('9', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure RenameTmp_SAR_Var()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row" temporary;
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetWrite('S.AR');
        Log.SetAction('Var');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'S.BR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR Yes r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure Fmt_FilterAndKeyOfVarParam()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XW Row";
    begin
        Initialize();
        R.SetFilter(FldA, '<>ZZ');
        R.SetCurrentKey(FldA);
        Log.AddText('FMT ' + Log.Fmt(R));
        Log.AddText('FMTV ' + Log.FmtV(R));
        Flush(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'FMT ||0| f=FldA: <>ZZ ck=FldA');
        Observer.Expect('2', 'FMTV FldA: <>ZZ ck=2');
        Observer.Verify();
    end;
}
